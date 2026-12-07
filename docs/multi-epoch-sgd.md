# Larger Datasets Can Be Repeated More

[Yan et al., arXiv v2](https://arxiv.org/abs/2511.13421v2) · [Lean proofs](../PaperCounterexamples/MultiEpochSGD.lean) · [Prior work](prior-work.md#multi-epoch-sgd)

Theorem 4.1 on page 4 and Lemma 4.1 on page 6 are different results. Likewise, Theorem K.1 on page 65 differs from Lemma K.1 on the following page. Page numbers below refer to the PDF.

| Symbol | Lean name | Meaning |
|---|---|---|
| $\eta$ | `learningRate` | Step size |
| $N,K$ | `sampleCount`, `epochCount` | Independent training rows and passes over the same rows |
| $D,\xi$ | `featureRadius`, `labelNoise` | Bound on feature norm and additive label noise |
| $C$ in K.1 | `proposedConstant` | Candidate positive lower-bound constant |

### 1. Lemmas 4.1 and J.4 at dimension one

Take $d=n=1$, moment order two, a standard normal $Z$ and $A=1-\eta Z^2$. The variance is $2\eta^2$. In the [page 6](https://arxiv.org/pdf/2511.13421v2#page=6) and [page 60](https://arxiv.org/pdf/2511.13421v2#page=60) bounds the factor $\log 1$ makes the right side zero for every finite $D$. This tests the Gaussian lemma on its face. A nondegenerate Gaussian cannot also satisfy a deterministic feature-norm bound. For a separate, bounded design uniform on $\lbrace 0,1\rbrace$, the variance is $\eta^2/4$. The calculations are `gaussianFluctuationExceedsPrintedBound` and `boundedFluctuationIsPositive`.

### 2. Lemma G.2 and its dimension restriction

The [page 23](https://arxiv.org/pdf/2511.13421v2#page=23) side condition divides by $\sqrt{\log d}$. At $d=1$ the original fraction is undefined. If a multiplicative reformulation is used to extend the claim to that dimension, the proposed error must vanish. With equiprobable 0/1 features, independent unit-variance sign noise, one pass, two samples and step $1/2$, the variance gap is exactly $1/512$. `varianceGapForEverySampleCount` gives a strictly positive gap for $N\geq2$ at positive step. This only rules out the dimension-one extension.

### 3. Lemma G.3(2) at the endpoint of the step interval

With the same 0/1 design, true weight one, initial weight zero, one pass and $\eta=1$, the true and surrogate biases are $2^{-N}/4$ and $4^{-N}/4$. Their difference is not $O(Ne^{-N})$ as the [page 24 error formula](https://arxiv.org/pdf/2511.13421v2#page=24) would require at that fixed step. `endpointGapViolatesExponentialEstimate` proves the asymptotic separation. The step lies outside G.1's shrinking range.

### 4. Lemma G.9 and the derivative of the surrogate

On [page 39](https://arxiv.org/pdf/2511.13421v2#page=39) the derivative contains $\lambda_d^2$, yet the following definition of $\rho$ uses $\lambda_d$. Take $\lambda_d=2$, squared signal one, $\operatorname{tr}(H)\sigma^2=4$ and $T=10$. The slope at the printed candidate $\log(20)/40$ is $-1$. `printedOptimumHasNonzeroSlope` rules out exact stationarity for that surrogate. It does not alone give a different asymptotic order.

### 5. Theorems 4.1 and 4.2 with zero label noise

The [noise model](https://arxiv.org/pdf/2511.13421v2#page=3) and [theorems on pages 4–5](https://arxiv.org/pdf/2511.13421v2#page=4) do not explicitly exclude zero variance in the assumptions cited there. Assume zero noise and use the bounded 0/1 design above. With step one, a single nonzero feature identifies the true weight. The all-zero sample has probability $2^{-N}$, so the optimal risk is $2^{-N}/4$ at every positive epoch count. Effective reuse is one even for $K=2=o(\log N)$. `twoNoiselessEpochsViolateBothEquivalents` covers both asymptotic equivalences in this case. It does not cover strictly positive noise.

### 6. Theorem K.1 and uniformity across designs

[Page 65](https://arxiv.org/pdf/2511.13421v2#page=65) introduces a constant in a lower bound proportional to $\sigma^2 d\kappa_H/N$. In a compact continuous family with unit noise variance and $\kappa_H=d$, a harmonic schedule fixed for each design before varying $N$ gives $NR_N\leq3(2d-1)$ eventually. The ratio to $d^2$ can be arbitrarily small. `noDistributionIndependentRateConstant` excludes a single positive constant common to every design and dimension. A design-dependent constant and a worst-case lower bound have different quantifiers.

### 7. Lemma K.4, equation (40)

For one row $x=1$, true and fitted coefficient one, initial coefficient zero, and zero label noise, the empirical minimum eigenvalue is one. The initial gradient has norm one. The [page 69](https://arxiv.org/pdf/2511.13421v2#page=69) radius yields $1/\sqrt2$. `initialGradientExceedsPrintedRadius` also allows $|\xi|\leq1/100$ for the scalar row. The displayed square-root factor is the issue. This witness in Lean is deterministic. A continuous-design extension follows separately by taking zero noise and features in $[0.99,1]$, for which the gradient is at least $0.99^2$ and the printed bound at most $1/(\sqrt{2}\cdot 0.99)$.

### 8. Section 3 and the meaning of the iterate

On [page 3](https://arxiv.org/pdf/2511.13421v2#page=3), the update uses $\eta\xi_jx_j$ as its additive term. For the absolute parameter this term is $\eta y_jx_j$. Subtracting the true coefficient changes the additive term to $\eta\xi_jx_j$. `updateOfCenteredWeights` gives the exact identity using `currentWeights` and `trueWeights`. This is a distinction between the two recurrences.
