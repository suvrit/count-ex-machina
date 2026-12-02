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
impossible if every zero of M/Γ is real. A further argument in `case.tex`, with
no computation, shows that M has infinitely many nonreal zeros: for every
ϑ < π/4, infinitely many lie outside the cone |arg(−z)| ≤ ϑ.

## How to verify
`python verify.py` (mpmath 1.3.0 interval arithmetic) raises on any failed check
and writes the artifact. `sage verify_csordas_mellin.sage` re-derives both
claims in Arb ball arithmetic and shares none of `verify.py`'s numerics: its own
Taylor coefficients, Cauchy circle, form of the continuation, rigorous adaptive
integration, and form of the Rouché test.

## Artifacts
- `artifacts/certificate.json` — interval enclosures of the Rouché ratio, of
  M, M′, M″ and the log-curvature of M/Γ at −17/2, and the error bounds used.
