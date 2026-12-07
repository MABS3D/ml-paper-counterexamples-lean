# Two questions about the assumptions

Two details in the papers affect how far the results in this repository reach. We would welcome a reference to an erratum or a reading that resolves either question.

## DeepCrossAttention

**Which gate is meant in the fifth claim of Theorem 4.1?** In the [equation on page 4](https://arxiv.org/pdf/2502.06785v2#page=4), the static bias is added after ReLU. [Figure 3 on page 3](https://arxiv.org/pdf/2502.06785v2#page=3) shows normalization on the scoring path and bias addition before ReLU. With one source of value 1, a zero query and bias −1, the equation gives −1 and the figure gives 0.

The [one-layer counterexample](../NOTE.md) follows the equation. We have [checked that choice in Lean](page-4-gate-audit.md). Whether a model following the diagram can realize the same function remains open here.

## Anytime Pretraining

**Which spectral cutoff and which dependence on the covariance are intended in Theorem 1?** The [theorem on page 7](https://arxiv.org/pdf/2602.03702v2#page=7) uses the window length $N$ in the denominator of its cutoff. The [bias and variance arguments on pages 23–24](https://arxiv.org/pdf/2602.03702v2#page=23) use the window start $s$ in that position. The choices agree when $s=N$.

In our [example](anytime-pretraining.md) we set $N=32s$. The ratio of the actual excess risk to the printed bound before its constant grows without limit. Both the covariance and the signal vary with $N$. An estimate whose constant can depend on one fixed covariance is a different claim and remains open here.

If you know of an additional hypothesis or an existing correction, the equation, page number or reference would help us update the relevant note.
