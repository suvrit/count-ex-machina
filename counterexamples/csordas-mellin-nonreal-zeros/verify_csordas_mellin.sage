# SageMath (Arb ball arithmetic) cross-check of csordas-mellin-nonreal-zeros.
#
# M(z) = int_0^oo t^(z-1) Phi(sqrt t) dt is Csordas's (4.8), with Phi the
# kernel (1.2) = (2.1)-(2.2).  This recomputes both claims of verify.py and
# shares none of its numerics: Taylor coefficients come from Arb power series
# (not a hand recurrence), the Cauchy circle is |x| = 1/4 (not 1/8), the
# continuation subtracts a Taylor polynomial on [0, 1] (not a full series on
# [0, 1/32]), the integrals are Arb's rigorous adaptive integrator (not
# Gauss-Legendre with a hand remainder), Rouche is
# applied through an enclosure of M' on the whole disk (not a degree-12
# Taylor polynomial), and the trigamma value is Arb's.
#
# Continuation.  Phi(sqrt t) = sum_k c_k t^k for |t| < (pi/8)^2 (Csordas,
# p. 49).  With P(t) = sum_{k<9} c_k t^k and h = 1/64, for Re z > 0
#   M(z) = sum_{k<9} c_k/(z+k) + sum_{k>=9} c_k h^(z+k)/(z+k)
#          + int_h^1 t^(z-1) (Phi(sqrt t) - P(t)) dt + int_1^oo t^(z-1) Phi(sqrt t) dt
# (int_0^1 t^(z-1) P = the first sum; int_0^h t^(z-1)(Phi - P) = the second,
# termwise).  Every piece continues analytically to Re z > -9 off the poles
# -k, so this is M there; M^(j)(z) differentiates term by term.  Nothing is
# scaled by h^z, so the pieces stay small and a ball in z stays narrow.
#
# Every truncation is bounded below and added to the enclosure as a radius.
# Throughout, s = Re z lies in (-9, -7].

CBF = ComplexBallField(640)   # 640 bits: the evenness check below resolves ~1e-161
RBF = RealBallField(640)
pi = RBF.pi()

L = 24             # theta terms kept, n = 1..L
r = RBF(1)/4       # Cauchy circle in x
h = RBF(1)/64      # split point in t; q = h/r^2 = 1/4
q = h/r^2
KP = 9             # Taylor terms subtracted on [0, 1]; needs Re z > -9
K = 80             # Taylor terms kept in t
T = RBF(4)         # integrate [h, T]; t >= T is bounded
lh = h.log()


def a(x, n):
    """The n-th summand (2.2) of Phi at the ball x."""
    e4 = (4*x).exp()
    return pi*n^2*(2*pi*n^2*e4 - 3)*(5*x - pi*n^2*e4).exp()


def Phi_L(x):
    return sum(a(x, n) for n in range(1, L+1))


# (T1) Tail n > L on the closed disk |x| <= 1/4.  There |e^(4x)| <= e and
# Re e^(4x) = e^(4 Re x) cos(4 Im x) >= e^-1 cos 1 =: gam, so
# |a_n(x)| <= beta_n := pi n^2 (2 pi n^2 e + 3) e^(5/4) e^(-pi n^2 gam).
# Each factor of beta_(n+1)/beta_n decreases in n, so the ratio at n = L+1
# bounds all later ones; it is < 1/2, hence the tail is <= 2 beta_(L+1).
gam = RBF(-1).exp()*RBF(1).cos()
def beta(n):
    return pi*n^2*(2*pi*n^2*RBF(1).exp() + 3)*RBF(5/4).exp()*(-pi*n^2*gam).exp()
assert (beta(L+2)/beta(L+1)).upper() < 1/2
B_tail = 2*beta(L+1)

# (T2) Tail n > L for real x >= 0.  There 0 < a_n(x) <= 2 pi^2 n^4 u^(9/4)
# e^(-pi n^2 u) with u = e^(4x) >= 1, which decreases in u (pi n^2 > 9/4),
# so a_n(x) <= 2 pi^2 n^4 e^(-pi n^2); ratio < 1/2 again.
def alpha(n):
    return 2*pi^2*n^4*(-pi*n^2).exp()
assert (alpha(L+2)/alpha(L+1)).upper() < 1/2
E_tail = 2*alpha(L+1)

# (T3) The whole of Phi for real x >= 2 (t >= T): with u = e^(4x) >= e^8 the
# same bound summed over n is <= 4 pi^2 u^(9/4) e^(-pi u) <= 4 pi^2 e^18
# e^(-pi e^8), decreasing in u.
E_far = 4*pi^2*RBF(18).exp()*(-pi*RBF(8).exp()).exp()

# B >= sup_{|x| = 1/4} |Phi|, by covering the circle with 512 arcs; by the
# maximum principle it bounds |Phi| on the disk, and Cauchy gives
# |[x^m] Phi| <= B r^-m.
N_ARC = 512
B = RBF(0)
for k in range(N_ARC):
    th = (2*pi*(k + RBF(1)/2)/N_ARC).add_error((pi/N_ARC).upper())
    x = r*CBF(0, th).exp()
    B = B.max(abs(Phi_L(x)))
B = B + B_tail

# Taylor coefficients of Phi_L at 0, up to x^(2K-1), from Arb power series.
P.<y> = PolynomialRing(CBF)
NS = 2*K
ser = P(0)
for n in range(1, L+1):
    e4 = (4*y)._exp_series(NS)
    ser += (pi*n^2*(2*pi*n^2*e4 - 3))._mul_trunc_((5*y - pi*n^2*e4)._exp_series(NS), NS)
# Phi is even, so its odd coefficients vanish; those of Phi_L are minus the
# tail's, hence <= B_tail r^-m.  A failure here means a wrong tail bound.
for m in range(1, NS, 2):
    assert abs(ser[m]) <= B_tail/r^m
c = [ser[2*k].real().add_error((B_tail/r^(2*k)).upper()) for k in range(K)]


def near(z, j):
    """d^j/dz^j of the two sums, with the k >= K tail bounded."""
    tot = sum(c[k]*(-1)^j*factorial(j)/(z + k)^(j+1) for k in range(KP))
    for k in range(KP, K):
        w = z + k
        hw = (w*lh).exp()
        d = [hw/w, hw*(lh/w - 1/w^2), hw*(lh^2/w - 2*lh/w^2 + 2/w^3)][j]
        tot += c[k]*d
    # |d^j/dw^j h^w/w| <= h^(Re w) j! (|log h| + 1)^j / |w| for |w| >= 1, and
    # |c_k| <= B r^(-2k), h^(Re z) <= h^-9, |z + k| >= K - 9.
    err = (B*h^-9*q^K/(1 - q)*factorial(j)*(abs(lh) + 1)^j/(K - 9)).upper()
    return tot + CBF(RBF(0).add_error(err), RBF(0).add_error(err))


def far(z, j, rel_tol):
    """The two integrals, with (log t)^j for the j-th derivative."""
    def f(t, analytic, low):
        lt = t.log(analytic=analytic)
        v = Phi_L(t.sqrt(analytic=analytic))
        if low:
            v -= sum(c[k]*t^k for k in range(KP))
        return ((z - 1)*lt).exp()*lt^j*v
    val = (CBF.integral(lambda t, an: f(t, an, True), CBF(h), CBF(1), rel_tol=rel_tol)
           + CBF.integral(lambda t, an: f(t, an, False), CBF(1), CBF(T), rel_tol=rel_tol))
    # int_h^oo t^(s-1) |log t|^j dt <= |log h|^j h^s/|s| + j!/|s|^(j+1)
    # <= |log h|^j h^-9/7 + j!/7^(j+1); the t >= T part has the same tail.
    tail = (E_tail*(abs(lh)^j*h^-9/7 + factorial(j)/RBF(7)^(j+1))
            + E_far*factorial(j)/RBF(7)^(j+1)).upper()
    return val + CBF(RBF(0).add_error(tail), RBF(0).add_error(tail))


def M(z, j, rel_tol=2^-120):
    assert (z.real() > -9) and (z.real() <= -7)
    return near(z, j) + far(z, j, rel_tol)


# Claim 1: exactly one zero of M in |z - c| < 10^-6, by Rouche against
# g(z) = m1 (z - c), m1 the midpoint of M'(c).  For |z - c| = rho,
#   |M(z) - g(z)| <= |M(c)| + rho sup_{|w-c| <= rho} |M'(w) - m1|,
# and the sup is bounded by enclosing M' on a ball D covering the disk.
cre = RBF('-7.994182256992558498108284968')
cim = RBF('2.937767068567584128327422975')
cc = CBF(cre, cim)
rho = RBF(1)/10^6
D = CBF(cre.add_error(rho), cim.add_error(rho))
M0 = M(cc, 0)
m1 = CBF(M(cc, 1).mid())
M1D = M(D, 1, rel_tol=2^-40)
lhs = abs(M0) + rho*abs(M1D - m1)
rhs = abs(m1)*rho
print("M(c)            =", M0)
print("Rouche ratio    <=", (lhs/rhs).upper())
assert lhs.upper() < rhs.lower()
assert cim - rho > 0   # the zero is nonreal, and so is its conjugate

# Claim 2: (log|M/Gamma|)''(-17/2) in (0.135, 0.137), and the rational
# enclosures of M, M', M'' printed in the proof.
zs = CBF(-17)/2
V = [M(zs, j).real() for j in range(3)]
for v, (lo, hi) in zip(V, [('937139122.63303', '937139122.63304'),
                           ('-1942031788.22434', '-1942031788.22433'),
                           ('13296980006.03237', '13296980006.03238')]):
    assert v > RBF(lo) and v < RBF(hi)
curv = V[2]/V[0] - (V[1]/V[0])^2 - zs.psi(1).real()
print("M, M', M'' at -17/2 =", V)
print("curvature       =", curv)
assert curv > RBF('0.135') and curv < RBF('0.137')

print("PASS csordas-mellin-nonreal-zeros sage cross-check: one zero in |z-c|<1e-6; curvature in (0.135, 0.137)")
