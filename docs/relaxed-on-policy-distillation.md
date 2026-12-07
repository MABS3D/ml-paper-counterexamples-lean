# REOPOLD

[Ko et al., arXiv v2](https://arxiv.org/abs/2603.11137v2) · [Lean proof](../PaperCounterexamples/Reopold.lean) · [Prior work](prior-work.md#reopold)

## Appendix B.1, equations (15) and (16)

Take one rollout. The first token stops the sequence with probability $p$. Otherwise a deterministic second token ends it. The teacher and sampling policy each stop with probability $1/2$. The [denominator on page 18](https://arxiv.org/pdf/2603.11137v2#page=18) weights the second outcome by one half. With a single rollout, the batch token count is its random length.

| Quantity | Lean name |
|---|---|
| Student probability $p$ of stopping immediately | `stopProbability` |
| Two frozen log-ratio credits | `stopCredit` and `continueCredit` |
| Literal and frozen objectives | `lengthNormalizedObjective` and `frozenCreditObjective` |

At the reference probability both credits vanish, so the derivative of the frozen objective is zero. Differentiating the literal expression instead gives

```math
J(p)=p\log\frac{1/2}{p}+\frac{1-p}{2}\log\frac{1/2}{1-p},\qquad J'(1/2)=-1/2.
```

`gradientsDisagreeAtMatchedPolicy` proves both derivatives at the same point. The identity at a fixed prefix, and an algorithm explicitly defined to freeze its credit, are separate matters. The example only tests the identification of the two gradients for the random-length objective.
