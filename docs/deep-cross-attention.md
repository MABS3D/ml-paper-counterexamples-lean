# DeepCrossAttention

[Heddes et al., arXiv v2](https://arxiv.org/abs/2502.06785v2) · [ICML proceedings](https://proceedings.mlr.press/v267/heddes25a.html) · [Lean proofs](../PaperCounterexamples/DeepCrossAttention.lean) · [Prior work](prior-work.md#deepcrossattention)

## Theorem 4.1, fifth inclusion

The [gate on page 4](https://arxiv.org/pdf/2502.06785v2#page=4) applies the same query to different source columns. The resulting coefficients can differ. The [inclusion on page 5](https://arxiv.org/pdf/2502.06785v2#page=5) claims that this architecture can represent every member of a particular function family.

The [independent comparison](page-4-gate-audit.md) proves exact equality between the displayed matrix formula and the Lean gate. Figure 3 on page 3 places the bias before ReLU. That order can change the output, so the counterexample below is specific to the equation on page 4.

Set dimension $d=3$, use one linear layer of rank at most one, and choose $D=0$, $M=e_1e_2^\top$, $w=e_1$. This gives the target

```math
f(x)=x_2e_1+\max(x_1,0)x.
```

`witnessInAdvertisedFamily` checks membership. In `noRankOneLayerRepresentsWitness` the layer and queries are universally quantified. A rank-one matrix sends every input onto one line. Equality with the target forces the final query, and reading the first coordinate along the line $x=t e_2$ yields a scalar identity that no admissible hidden source satisfies for every $t$. The contradiction rules out even non-strict containment. It says nothing about approximation error after training, and does not invalidate the first four class identities.

| Paper notation | Lean name | Meaning |
|---|---|---|
| $x$ | `inputVector` | Lean coordinates 0 and 1 are paper coordinates 1 and 2. |
| Candidate linear layer | `layerMatrix` | Its rank is at most one. |
| Last read | `finalQuery` | One query acts on both source columns. |
| $t$ | `rayPosition` | The scalar in the test input $t e_2$. |

## Lemma B.1, equation B.6

At $d=1$, $w=1$ the left side is half the fourth moment of a standard normal, or $3/2$. The [printed coefficient](https://arxiv.org/pdf/2502.06785v2#page=15) gives $1$. The [two contributions on page 16](https://arxiv.org/pdf/2502.06785v2#page=16) sum to $3/2+(d-1)/2=(d+2)/2$. The corrected moment is $\lVert w\rVert^2(d+2)/2$. In `correctedGaussianMoment`, `dimensionMinusOne` is the Euclidean-space index and `weightVector` is $w$. The Gaussian moment itself is classical.

The [Pith review of 8 August 2026](https://pith.science/paper/2502.06785) already points out this exact arithmetic error and gives the corrected coefficient. These proofs independently check the calculation.

## Appendix A.1 and equation B.9

* **A.1, singular pivot.** For first columns $e_1$ and $-e_1$, the scalar pivot is $1-1=0$. `firstResidualPivotIsZero` isolates the invalid [inverse on page 11](https://arxiv.org/pdf/2502.06785v2#page=11). A [separate factorization proof](../Formal/DCAResidualClass.lean) handles the residual-class conclusion.
* **B.9, boundary of the feasible set.** The [minimization on page 15](https://arxiv.org/pdf/2502.06785v2#page=15) restricts the radius to $\alpha\geq0$. For $B=-I$, $q=\operatorname{tr}B+\lambda_{\max}((B+B^\top)/2)\lt 0$. Then `linearScore` is nonpositive and `bestRadius` is zero. The reduction in loss uses $\max(q,0)^2$. This boundary issue is independent of the moment coefficient.
