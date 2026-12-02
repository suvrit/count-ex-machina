# csordas-mellin-nonreal-zeros

Repackaged by the maintainers from a contributor draft that was not in this
format (its agent could not fetch SUBMIT.md); the draft is kept privately.
Mathematics, proof and `verify.py` are the draft's, unchanged except for the
`__main__` block (artifact = witness only, sorted keys, PASS line). Changed
otherwise: `case.json` schema, credits, theorem-title order.

- **Provenance checked** against the PDF on 2026-12-02: Problem 4, p. 49, quoted
  verbatim; (4.8) is the transform used; the Section 4 kernel (2.1)–(2.2)
  equals (1.2). No prior answer found (limited search).
- **Sage cross-check** is the sibling file `submissions/csordas-mellin-nonreal-zeros.sage`.
  The unpacker refuses non-standard block tags, so after `make unpack` copy it
  to `counterexamples/csordas-mellin-nonreal-zeros/verify_csordas_mellin.sage`.
- **TODO:** `\formalizedby` and `\auditedby`. `\foundby` month 2026-12 is
  the draft's.

```json file=case.json
{
  "id": "csordas-mellin-nonreal-zeros",
  "title": "Nonreal zeros of the Mellin transform of the Riemann kernel",
  "status": "refuted",
  "prose": "case.tex",
  "bib_keys": [
    "Csordas1998Convexity"
  ],
  "results": [
    {
      "id": "csordas-mellin-nonreal-zeros",
      "uid": null,
      "class": "external formal problem",
      "certificate_level": "computer-assisted",
      "theorem_label": "thm:csordas-mellin-nonreal-zeros",
      "provenance": {
        "url": "https://web.math.pmf.unizg.hr/glasnik/33.1/33105.pdf#page=13",
        "retrieved": "2026-12-01",
        "fidelity": "verbatim"
      }
    }
  ],
  "verify": {
    "python": "verify.py",
    "sage": [
      "verify_csordas_mellin.sage"
    ],
    "requires": [
      "mpmath"
    ]
  },
  "artifacts": [
    {
      "file": "artifacts/certificate.json",
      "description": "Interval enclosures of the Rouche ratio on the zero disk, of M, M' and M'' at -17/2, and of the logarithmic curvature of M/Gamma there; the disk center and radius; the uniform error bounds used."
    }
  ]
}
```

```latex file=case.tex
\cxtitle{Nonreal zeros of the Mellin transform of the Riemann kernel}

\begin{cxcredits}
\posedby{George Csordas \citeyearpar{Csordas1998Convexity}}
\foundby{Astra 6.2}{2026-12}
\formalizedby{TODO}
\auditedby{TODO}
\contributedby{Suvrit Sra}
\end{cxcredits}

\begin{cxcontext}
In the normalization of \cite[(1.2)]{Csordas1998Convexity}, the kernel is
\[
 \Phi(x)=\sum_{m=1}^\infty\pi m^2(2\pi m^2e^{4x}-3)
                    e^{5x-\pi m^2e^{4x}}.
\]
Set $M(z)=\int_0^\infty t^{z-1}\Phi(\sqrt t)\,dt$
for $\Re z>0$, and elsewhere use its meromorphic continuation. Equivalently,
$M(z)=2\int_0^\infty x^{2z-1}\Phi(x)\,dx$ in the initial half-plane.
P\'olya's observation, recalled after Problem 4 in the source, makes negative-real
Mellin zeros a sufficient condition for real zeros of the Riemann Fourier transform.
\end{cxcontext}

\begin{cxsource}{csordas-mellin-nonreal-zeros}
G.~Csordas \citeyearpar{Csordas1998Convexity}, Problem~4 on p.~49, following (4.8)
\end{cxsource}

\begin{cxstatement}{csordas-mellin-nonreal-zeros}
Does $M(z)$ have only real negative zeros?
\end{cxstatement}

\begin{cxsummary}{csordas-mellin-nonreal-zeros}
Negative answer: the original Mellin transform has a nonreal conjugate pair of zeros.
\end{cxsummary}

\begin{cxcertificate}{csordas-mellin-nonreal-zeros}
Rigorous intervals: Rouch\'e on a radius-$10^{-6}$ nonreal disk; independently, positive logarithmic curvature of $M/\Gamma$ at $-17/2$.
\end{cxcertificate}

\begin{cxrefutation}
We answer Problem 4 of \cite{Csordas1998Convexity} in the negative, without making any alteration to its kernel or transform.

\begin{theorem}[\statusfalse: Csordas's Mellin zero question]
\label{thm:csordas-mellin-nonreal-zeros}
The meromorphic function $M$ in (4.8) of \cite{Csordas1998Convexity} has exactly one zero, counted with multiplicity, in
\[
 |z-c|<10^{-6},\qquad
 c=-7.994182256992558498108284968
       +2.937767068567584128327422975\,i .
\]
In particular, $M$ has a nonreal conjugate pair of zeros.
Also, for the entire function $P=M/\Gamma$,
\[
 \frac{135}{1000}< (\log|P|)''(-17/2)<\frac{137}{1000}.
\]
All decimals in the disk specification denote exact rationals.
\end{theorem}

\begin{proof}
We give the analytic bounds used by the executable interval certificate.
Only the finite arithmetic is delegated to the verifier.

\paragraph{Continuation and theta bounds.}
Write $\Phi(x)=\sum_{k\ge0}a_kx^{2k}$. Evenness and analyticity in the strip
$|\Im x|<\pi/8$ follow from Jacobi inversion, as recalled in
\cite[Theorem 2.1]{Csordas1998Convexity}. Put $h=1/32$. Splitting the original
integral at $h$ gives the exact continuation
\begin{equation}
 M(z)=\sum_{k\ge0}\frac{a_kh^{2(z+k)}}{z+k}
              +2\int_h^\infty x^{2z-1}\Phi(x)\,dx .
 \label{eq:csordas-mellin-continuation}
\end{equation}
It first holds in the original half-plane and continues meromorphically to the plane, with at most simple poles at the nonpositive integers. The series converges locally uniformly away from these integers. The large-variable integral is entire by rapid decay.

For $|x|\le1/8$ put $A=\pi e^{4x}$. Then $|A|<8$, $\Re A>1$, and $|e^x|<2$. The modulus of the $m$-th summand of $\Phi$ is at most
$400m^4e^{-m^2}$. Since $\sum_{m\ge1}m^4 2^{-m}=150$, we have
$|\Phi(x)|<10^5$ on this disk. The omitted series after $m=20$ is bounded by
\[
 800\cdot21^4 e^{-441}<10^{-180};
\]
indeed the successive upper bounds have ratio less than $1/2$.
Cauchy's estimate therefore bounds each omitted theta contribution to $a_k$ by
$10^{-180}8^{2k}$. The same theta-tail bound applies for real $x\ge0$: for $m\ge21$ the individual positive summand is decreasing there, as is seen by differentiating $e^x b(2b-3)e^{-b}$ with $b=\pi m^2e^{4x}$.
The verifier computes the coefficients of the first twenty summands by interval power series. In particular, if $E_j=[x^j]e^{-b e^{4x}}$ for $b=\pi m^2$, it uses
\[
 E_0=e^{-b},\qquad E_j=-\frac b j\sum_{l=1}^j l\frac{4^l}{l!}E_{j-l}.
\]
The odd coefficients of the full theta kernel vanish exactly.
After retaining $a_0,\ldots,a_{40}$, the remaining density on $0\le x\le h$ satisfies
\[
 \left|\Phi(x)-\sum_{k=0}^{40}a_kx^{2k}\right|
 \le \frac{10^5(8x)^{82}}{1-1/16}.
\]

\paragraph{Finite quadrature.}
Partition $[h,2]$ into twenty consecutive panels $[a,b]$ using
$b=\min\{2,a+\min(a/2,1/8)\}$. On disks of radius $R=\min(a/2,1/8)$ about points of a panel, $\Re x\ge1/64$, $\Re x\le17/8$, $|\Im x|\le1/8$, and $1/64\le |x|<3$.
For $q=|\pi m^2e^{4x}|$, we have $q\ge3m^2$, and the real part of $\pi m^2e^{4x}$ is at least $q/2$. Consequently each theta summand has modulus at most $10(2q^2+3q)e^{-q/2}$. Using $(2q^2+3q)e^{-q/4}<140$ and summing $e^{-3m^2/4}$ gives $|\Phi(x)|<10^4$ on these disks.
All powers use the analytic principal logarithm in $\Re x>0$.

For an analytic integrand bounded by $D$ on these disks, Cauchy's derivative estimate and the $N$-node Gauss--Legendre remainder formula bound the error on a real panel by
\[
 (b-a)D\,\frac{(N!)^4}{(2N+1)((2N)!)^2}.
\]
Here $b-a\le R$; this formula follows by inserting the Cauchy bound $(2N)!D/R^{2N}$ into the standard derivative remainder for Gauss quadrature. For complex integrands a factor two suffices, applying the bound to real and imaginary parts. We take $N=64$ and write $\gamma_N=(N!)^4/((2N+1)((2N)!)^2)$.
Every Gauss node is bracketed by dyadic rationals of denominator $2^{200}$ with strictly opposite Legendre-polynomial signs. These $N$ disjoint brackets certify all the nodes by the degree bound. Their weights are enclosed using $2/((1-t^2)P_N'(t)^2)$, where $P_N$ is the Legendre polynomial on $[-1,1]$. Ordinary high-precision Newton iteration proposes brackets only; the acceptance tests and all subsequent arithmetic are interval operations.

For real $x\ge2$, summing the theta terms gives
\[
 0<\Phi(x)\le4\pi^2 e^{9x-\pi e^{4x}}\le40e^{-1000x}.
\]
For the first inequality, bound each term by $2\pi^2m^4e^{9x-\pi m^2e^{4x}}$ and use a geometric ratio bound on successive terms. The second follows at $x=2$ and by differentiation of the exponents. The contribution from $x\ge2$ in either of the computations below, including up to two logarithmic factors for the real computation, is less than $10^{-100}$.

\paragraph{Direct nonreal zero certificate.}
The disk $|z-c|\le1/8$ is contained in $-9<\Re z<-7$, $2<\Im z<4$; in particular, it contains no pole of $M$. The outer integrand in \eqref{eq:csordas-mellin-continuation} has modulus below $10^{48}$ on the complex $x$-disks, by $|x^{2z-1}|\le64^{19}e^{4\pi}$ and the theta bound above. The difference between the exact analytic function $M$ and its approximation (the first 41 terms of the small-$x$ series and the finite Gauss rule) has uniform modulus at most
\[
 E_c=\frac{2\cdot10^5\,8^{82}h^{64}}{64(1-1/16)}+4\cdot10^{48}\gamma_N+10^{-100}.
\]
The approximation here uses the exact full $a_k$ and exact full theta function at the Gauss nodes; the interval evaluation encloses these values using the twenty-term estimates. The first term bounds the small-$x$ remainder by integrating $x^{63}$.
Cauchy's estimate bounds the difference of the $j$-th Taylor coefficients of the exact and approximate functions at $c$ by $E_c 8^j$.

Also $|M|<10^{40}$ on $|z-c|\le1/8$: the small-$x$ series is bounded by $10^5h^{-18}/(1-1/16)$ since $|z+k|>2$; the integral over $[h,2]$ is bounded by $4\cdot10^4h^{-19}$, and the remaining tail is negligible. Thus the remainder of the Taylor series of $M(c+v)$ beyond degree 12 on $|v|=r=10^{-6}$ is at most
\[
 T=10^{40}\frac{(8r)^{13}}{1-8r}.
\]
Write $m_j=M^{(j)}(c)/j!$. By interval evaluation of the continuation and the Cauchy errors just derived, the verifier proves $|m_1|r>0$ and
\[
 \frac{|m_0|+\sum_{j=2}^{12}|m_j|r^j+T}{|m_1|r}<\frac1{100}.
\]
The executed enclosure is contained in $(0,0.000003092)$.
Hence on the boundary of the small disk the difference between $M(c+v)$ and $m_1v$ has modulus strictly less than $|m_1v|$. Rouch\'e's theorem proves that $M$ has exactly one zero there, counted with multiplicity. Its conjugate is another zero, since $M$ is real under conjugation. This proves the negative answer directly, without any zero-location or growth conjecture.

\paragraph{Independent real-axis obstruction.}
At $z_*=-17/2$ the three outer integrands for $M^{(j)}$, $j=0,1,2$, are $2x^{-18}(2\log x)^j\Phi(x)$. On the quadrature disks they have modulus less than $10^{42}$, since $|2\log x|<12$ and $|x|\ge1/64$. For the omitted small-$x$ series, $|2\log x|^j\le4(\log x)^2$ on $[0,h]$. Integrating the Taylor-tail bound gives a common absolute error
\[
 E_* =\frac{8\cdot10^5\,8^{82}h^{65}}{1-1/16}
 \left(\frac{(\log h)^2}{65}-\frac{2\log h}{65^2}+\frac2{65^3}\right)
 +2\cdot10^{42}\gamma_N+10^{-100}.
\]
The finite approximation is differentiated term by term, with all node, weight and theta values enclosed. In particular the verifier proves the following coarse rational enclosures (with errors included):
\[
\begin{array}{rcl}
937139122.63303&<&M(z_*)<937139122.63304,\\
-1942031788.22434&<&M'(z_*)<-1942031788.22433,\\
13296980006.03237&<&M''(z_*)<13296980006.03238.
\end{array}
\]
By the trigamma recurrence, $\psi_1(z_*)=\pi^2/2+\sum_{j=0}^8(z_*+j)^{-2}$. Evaluating with the full interval enclosures yields
\[
 0.135<\frac{M''(z_*)}{M(z_*)}-\left(\frac{M'(z_*)}{M(z_*)}\right)^2-\psi_1(z_*)<0.137.
\]
This is the asserted logarithmic curvature of $P$. For completeness, $P$ is entire because reciprocal gamma cancels the possible simple poles of $M$. It has order at most one: on $|z|=N+1/2$ every $|z+k|\ge1/2$, the small-variable part of \eqref{eq:csordas-mellin-continuation} is bounded by $e^{O(N)}$, the outer integral by $e^{O(N\log N)}$ (using the faster-than-exponential decay in the original variable $t=x^2$), and $1/\Gamma(z)$ by $e^{O(N\log N)}$. Maximum modulus gives this order bound at all radii. If all $P$-zeros were real, Hadamard factorization of genus at most one would imply $(\log|P|)''(x)=-\sum_\rho(x-\rho)^{-2}\le0$ away from its real zeros. The certified positive curvature thus gives a second refutation of real-rootedness. Nonreal zeros of $P$ are also nonreal zeros of $M$.
\end{proof}

\begin{remark}[Scope]
This refutes the proposed Mellin zero-location property, not the Riemann hypothesis. P\'olya's sufficient condition is not necessary. No claim is made about the total number of nonreal Mellin zeros or about the multiplier property of the full transform.
\end{remark}
\end{cxrefutation}
```

```python file=verify.py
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
```

```markdown file=README.md
# Nonreal zeros of the Mellin transform of the Riemann kernel

**Status:** refuted
**Certificate level:** computer-assisted

## Statement
G. Csordas, *Convexity and the Riemann ξ-function*, Glasnik Matematički 33(53)
(1998), 37–50, Problem 4 on p. 49
([PDF](https://web.math.pmf.unizg.hr/glasnik/33.1/33105.pdf#page=13)). With Φ the
Riemann kernel (1.2) and M(z) = ∫₀^∞ t^(z−1) Φ(√t) dt its Mellin transform (4.8),
continued to a meromorphic function with simple poles at z = −k: “Does M(z) have
only real negative zeros?”

## Counterexample
No. The disk of radius 10⁻⁶ about
c = −7.994182256992558498108284968 + 2.937767068567584128327422975 i contains
exactly one zero of M (Rouché), so M has a nonreal conjugate pair of zeros.
Independently, (log|M/Γ|)″(−17/2) lies in (0.135, 0.137); a positive value is
impossible if every zero of M/Γ is real.

## How to verify
`python verify.py` (mpmath 1.3.0 interval arithmetic) raises on any failed check
and writes the artifact. `sage verify_csordas_mellin.sage` re-derives both
claims in Arb ball arithmetic and shares none of `verify.py`'s numerics: its own
Taylor coefficients, Cauchy circle, form of the continuation, rigorous adaptive
integration, and form of the Rouché test.

## Artifacts
- `artifacts/certificate.json` — interval enclosures of the Rouché ratio, of
  M, M′, M″ and the log-curvature of M/Γ at −17/2, and the error bounds used.
```

```bibtex file=references.bib.add
@article{Csordas1998Convexity,
  author = {Csordas, George},
  title = {Convexity and the {Riemann} {$\xi$}-function},
  journal = {Glasnik Matemati\v{c}ki},
  volume = {33(53)},
  number = {1},
  pages = {37--50},
  year = {1998},
  url = {https://web.math.pmf.unizg.hr/glasnik/33.1/33105.pdf}
}
```
