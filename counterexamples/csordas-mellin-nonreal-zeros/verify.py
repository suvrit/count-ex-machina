"""Rigorous interval refutation of Csordas (1998), Problem 4.
Dependency: mpmath==1.3.0. Ordinary mp arithmetic only proposes Gauss nodes;
all node brackets, weights, coefficients and proof inequalities are enclosed.
The analytic truncation and quadrature bounds are proved in case.tex.
"""
import json
from fractions import Fraction
from math import factorial
from pathlib import Path
import mpmath as mp

CASE = 'csordas-mellin-nonreal-zeros'
iv = mp.iv
I, C = iv.mpf, iv.mpc
N, K, L = 64, 40, 20  # Gauss order, even Taylor order, theta cutoff


def rational(q):
    q = Fraction(q)
    return I(q.numerator) / q.denominator


def symmetric_error(e):
    e = I(e).b
    return I([-e, e])


def legendre(n, x):
    a, b = I(1), x
    for j in range(2, n+1):
        a, b = b, ((2*j-1)*x*b-(j-1)*a)/j
    return a, b


def gauss_nodes():
    # Newton is used ONLY to choose dyadic brackets. The tests below certify
    # all N real roots, so correctness does not depend on Newton's accuracy.
    scale = 2**200
    boxes = []
    for k in range(1, N+1):
        x = mp.cos(mp.pi*(k-mp.mpf('0.25'))/(N+mp.mpf('0.5')))
        for _ in range(60):
            p = mp.legendre(N, x)
            dp = N*(x*p-mp.legendre(N-1, x))/(x*x-1)
            step = p/dp
            x -= step
            if abs(step) < mp.mpf('1e-120'):
                break
        m = int(mp.floor(x*scale))
        boxes.append(m)
    boxes.sort()
    assert len(set(boxes)) == N
    assert all(-scale < m < m+1 < scale for m in boxes)
    assert all(a+1 < b for a,b in zip(boxes, boxes[1:]))
    out = []
    for m in boxes:
        l, r = I(m)/scale, I(m+1)/scale
        pl, pr = legendre(N,l)[1], legendre(N,r)[1]
        assert (pl.b < 0 and pr.a > 0) or (pr.b < 0 and pl.a > 0)
        X = I([l.a,r.b]); pm,pn = legendre(N,X)
        dp = N*(X*pn-pm)/(X*X-1)
        assert dp.a > 0 or dp.b < 0
        W = 2/((1-X*X)*dp*dp)
        assert W.a > 0
        out.append((X,W))
    return out


def phi(x):
    a = iv.pi*iv.exp(4*x)
    return sum((iv.exp(x)*a*m*m*(2*a*m*m-3)*iv.exp(-a*m*m)
                for m in range(1,L+1)), I(0)) + symmetric_error('1e-180')


def phi_coefficients():
    # The heat trace is even after applying (d^2/dx^2-1)/8 to
    # e^x times the positive-index theta series. Odd coefficients vanish.
    e4 = [I(1)]; e5 = [I(1)]; e9 = [I(1)]
    for j in range(1,2*K+1):
        e4.append(e4[-1]*4/j)
        e5.append(e5[-1]*5/j)
        e9.append(e9[-1]*9/j)
    a = [I(0) for _ in range(K+1)]
    for m in range(1,L+1):
        b = iv.pi*m*m; E = [iv.exp(-b)]
        for j in range(1,2*K+1):
            E.append(-b/j*sum((k*e4[k]*E[j-k] for k in range(1,j+1)),I(0)))
        for j in range(K+1):
            a[j] += sum((E[k]*(2*b*b*e9[2*j-k]-3*b*e5[2*j-k])
                        for k in range(2*j+1)),I(0))
    return [v+symmetric_error(I('1e-180')*8**(2*j)) for j,v in enumerate(a)]


def verify():
    mp.mp.dps = 150
    iv.dps = 90
    h = I(1)/32; logh = iv.ln(h); l = 2*logh
    assert (800*I(21)**4*iv.exp(-441)).b < I('1e-180').a
    a = phi_coefficients()
    nodes = []
    # Panel endpoints are exact rational numbers.
    left = Fraction(1,32)
    gw = gauss_nodes()
    while left < 2:
        right = min(left+min(left/2,Fraction(1,8)),Fraction(2))
        A,B = rational(left),rational(right)
        for t,W in gw:
            X = (A+B+(B-A)*t)/2
            wt = (B-A)*W/2
            nodes.append((2*iv.ln(X), 2*wt*phi(X)/X))
        left = right
    assert len(nodes) == 20*N

    def series(z, d, real):
        """Taylor coefficients of the finite analytic approximation at z."""
        zero = I(0) if real else C(0)
        ans = [zero for _ in range(d+1)]
        el = [I(1)]
        for j in range(1,d+1):
            el.append(el[-1]*l/j)
        for k,ak in enumerate(a):
            b = z+k; pref = ak*iv.exp(b*l)
            inv = [1/b]
            for j in range(1,d+1):
                inv.append(-inv[-1]/b)
            for j in range(d+1):
                ans[j] += pref*sum((el[p]*inv[j-p] for p in range(j+1)),zero)
        for lx,base in nodes:
            v = base*iv.exp(z*lx)
            for j in range(d+1):
                ans[j] += v
                v *= lx/(j+1)
        return ans

    # Certificate 1: a violation of the first Laguerre inequality for M/Gamma.
    z = I(-17)/2
    gauss_factor = I(factorial(N))**4/((2*N+1)*I(factorial(2*N))**2)
    small = (8*I(10)**5*8**82*h**65/(1-I(1)/16)
             *(logh**2/65-2*logh/65**2+I(2)/65**3))
    err = small+2*I(10)**42*gauss_factor+I('1e-100')
    assert err.b < I('1e-10').a
    vals = [v*factorial(j)+symmetric_error(err)
            for j,v in enumerate(series(z,2,True))]
    psi = iv.pi**2/2+sum((1/(z+j)**2 for j in range(9)),I(0))
    assert vals[0].a > 0
    curv = vals[2]/vals[0]-(vals[1]/vals[0])**2-psi
    assert curv.a > I('0.135').b and curv.b < I('0.137').a
    # Check the coarsened, rational enclosures printed in the proof.
    ranges = [('937139122.63303','937139122.63304'),
              ('-1942031788.22434','-1942031788.22433'),
              ('13296980006.03237','13296980006.03238')]
    for v,(lo,hi) in zip(vals,ranges):
        assert v.a > I(lo).b and v.b < I(hi).a

    # Certificate 2: independently locate a nonreal zero by Rouche's theorem.
    # On |z-c|<=1/8, -9<=Re z<=-7, 2<Im z<4, |M(z)|<10^40.
    # Cauchy bounds the analytic approximation error in each coefficient.
    center = ['-7.994182256992558498108284968',
              '2.937767068567584128327422975']
    c = C(I(center[0]), I(center[1])); R=I(1)/8; r=I('0.000001'); d=12
    assert (c.real-R).a > -9 and (c.real+R).b < -7
    assert (c.imag-R).a > 2 and (c.imag+R).b < 4
    err_c = (2*I(10)**5*8**82*h**64/(64*(1-I(1)/16))
             +4*I(10)**48*gauss_factor+I('1e-100'))
    v = series(c,d,False)
    m = [t+C(symmetric_error(err_c/R**j),symmetric_error(err_c/R**j))
         for j,t in enumerate(v)]
    tail = I(10)**40*(r/R)**(d+1)/(1-r/R)
    rest = abs(m[0])+sum((abs(m[j])*r**j for j in range(2,d+1)),I(0))+tail
    main = abs(m[1])*r
    assert main.a > 0
    ratio = rest/main
    assert ratio.b < I('0.01').a
    return {'id':CASE,'ok':True,
            'summary':'Positive log curvature of M/Gamma; a nonreal Mellin zero is also enclosed by Rouche.',
            'witness':{'z':'-17/2','curvature_interval':['0.135','0.137'],
                       'm_derivative_intervals':ranges,'curvature_full':str(curv),
                       'zero_disk_center':center,'zero_disk_radius':'1/1000000',
                       'rouche_ratio_upper':'1/100','rouche_ratio_full':str(ratio),
                       'real_integral_error':str(err),'complex_uniform_error':str(err_c),
                       'mpmath_version':mp.__version__}}


if __name__ == '__main__':
    out = verify()
    p = Path(__file__).resolve().parent/'artifacts'/'certificate.json'
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(out['witness'],indent=2,sort_keys=True)+'\n')
    print(f"PASS {out['id']}: {out['summary']}")
