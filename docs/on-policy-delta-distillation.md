# On-Policy Delta Distillation

[Heo et al., arXiv v1](https://arxiv.org/abs/2607.15161v1) · [Lean proof](../PaperCounterexamples/DeltaDistillation.lean) · [Prior work](prior-work.md#on-policy-delta-distillation)

## Equations (1)–(3), local scores and trajectory probabilities

[Page 3](https://arxiv.org/pdf/2607.15161v1#page=3) uses distinct symbols for a KL loss and a token-local update. For a fixed prefix, the local update has an ordinary conditional-KL interpretation. The following tree tests the stronger interpretation that it differentiates the KL of the full response distribution.

At the root, the student visits branch A with probability $p$, the teacher with probability $1/2$. At A their next-token Bernoulli probabilities are $1/2$ and $1/4$. At B they agree. Hold both conditional laws fixed as $p$ varies. Then

```math
D_{\mathrm{sequence}}(p)=D_{\mathrm{KL}}(\operatorname{Bern}(p)\Vert\operatorname{Bern}(1/2))+p D_A,\qquad D_A=\tfrac12\log(4/3).
```

At $p=1/2$ the root credits vanish. The second-token score with respect to $p$ also vanishes. The trajectory derivative still contains $D_A\gt 0$, because changing $p$ changes how often branch A is visited.

| Quantity | Lean name |
|---|---|
| $p$ | `branchProbability` |
| $D_A$ | `branchDivergence` |
| Full KL as a function of $p$ | `trajectoryDivergence` |
| Equation (3) at $p=1/2$ | `localScoreAtMatch` |

`localScoreMissesBranchFrequency` proves the exact value and both sides of the comparison. The general mismatch was documented before OPD² by [Fu et al.](https://arxiv.org/html/2603.25562v2). This example illustrates that known distinction. It does not test the delta reward introduced later in the paper.
