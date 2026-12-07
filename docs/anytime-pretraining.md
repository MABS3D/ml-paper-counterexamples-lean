# Anytime Pretraining

[Meterez et al., arXiv v2](https://arxiv.org/abs/2602.03702v2) · [Lean proof](../PaperCounterexamples/AnytimePretraining.lean) · [Prior work](prior-work.md#anytime-pretraining)

## Theorem 1 and Appendix A.1

The [theorem on page 7](https://arxiv.org/pdf/2602.03702v2#page=7) uses the spectral cutoff $\log(N)/(\eta N^{1-\gamma})$. The [bias proof on page 23](https://arxiv.org/pdf/2602.03702v2#page=23) and [variance proof on page 24](https://arxiv.org/pdf/2602.03702v2#page=24) use $s^{1-\gamma}$ in that denominator. Proportional values of $N$ and $s$ need not select the same eigenmodes.

| Paper quantity | Lean name | Witness value |
|---|---|---|
| $s$ | `windowStart` | Starting iterate, allowed to tend to infinity |
| $N$ | `windowLength` | $32s$ |
| Two nonzero eigenvalues | `covarianceEigenvalue` | $2\log N/N^{3/4}$ for each |
| Risk before the hidden constant | `printedRiskBound` | $3/N$ |

Use step multiplier $\eta=1/2$, exponent $\gamma=1/4$, independent unit Gaussian label noise and unit signal energy on the first coordinate. Both eigenvalues meet the theorem's cutoff. The bias alone is eventually at least $N^{-2/3}/2048$. Dividing by $3/N$ gives a lower bound that tends to infinity.

`noUniformMultipleOfPrintedBound` checks the cutoff and trace condition for the very same Gaussian design whose online-SGD risk it bounds. For each fixed multiplier, the inequality fails for every sufficiently large window start in this family. The covariance and signal change with $N$. The example leaves open a bound for one fixed covariance, and both cutoffs agree when $s=N$.
