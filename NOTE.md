# A rank-one counterexample to the fifth inclusion in Theorem 4.1 of DeepCrossAttention

Research note · 7 December 2026

[Heddes et al., ICML 2025](https://proceedings.mlr.press/v267/heddes25a.html) describe a class of functions that a gated residual network, GRN-v3, should represent exactly. The fifth item of [Theorem 4.1, p. 5](https://arxiv.org/pdf/2502.06785v2#page=5) claims a containment. In dimension three a single linear layer of rank at most one already gives a counterexample under the [shared-query gate of §3, p. 4](https://arxiv.org/pdf/2502.06785v2#page=4).

**Which gate is at issue?** A [second transcription and Lean proof](docs/page-4-gate-audit.md) establishes that the gate used here equals the displayed equation on page 4 for every input and parameter choice. The order of operations in Figure 3 on page 3 differs. For a unit source, a zero query and bias $-1$, the equation gives $-1$ and the diagram gives $0$. The claim below concerns the equation. The expressivity of the gate drawn in Figure 3 remains open here.

## The witness

Write $\sigma(s)=\max(s,0)$ and let $e_1,e_2,e_3$ be the standard coordinate vectors. Set $D=0$, $M=e_1e_2^\top$ and $w=e_1$ in the theorem's displayed family. The matrix has rank one, and the resulting function is

```math
f(x)=x_2e_1+\sigma(x_1)x.
```

The claim would require one admissible network to agree with $f$ for **every** $x\in\mathbb R^3$. The [Lean proof](PaperCounterexamples/DeepCrossAttention.lean) quantifies over every admissible choice of network weights.

## Why the layer cannot realize the witness

Write the candidate layer matrix as $vu^\top$, allowing $v=0$ for the zero matrix. The diagonal matrix $B$ weights the input in the first read. In the final read the independent diagonal matrices $S$ and $C$ weight the input and the hidden source. Let $a,q$ denote the first and final queries. The hidden source and output are

```math
h(x)=vu^\top\bigl(Bx+\sigma(a^\top x)x\bigr),
```

```math
F(x)=Sx+\sigma(q^\top x)x+Ch(x)+\sigma(q^\top h(x))h(x).
```

The same final query $q$ acts on $x$ and $h(x)$. Its two ReLU coefficients can differ.

1. **Equality forces the final query.** The vectors $v$ and $Cv$ span at most a plane. Choose a nonzero linear functional $L$ that vanishes on both. Suppose $F=f$. Apply $L$ to the equality at $x$ and $2x$, then subtract twice the first equality from the second. The linear terms cancel, giving $(\sigma(q^\top x)-\sigma(x_1))L(x)=0$. Wherever $L(x)\ne0$, evaluating also at $-x$ shows $q^\top x=x_1$. By continuity this holds everywhere, so $q=e_1$.
2. **Restrict to the second coordinate axis.** At $x=te_2$, the first coordinate of the target is $t$. Write $z(t)$ for the first coordinate of $h(te_2)$ and $c=C_{11}$. The first output coordinate must satisfy $c z(t)+\sigma(z(t))z(t)=t$ for every real $t$. On the positive ray the formula for $h$ gives $z(t)=A t+B' t^2$ for some scalars $A,B'$.
3. **Compare polynomial coefficients.** If $c\le0$, the function $z\mapsto cz+\sigma(z)z$ is bounded below, so it cannot produce every negative $t$. Consequently $c\gt 0$, and for $t\gt 0$ the identity forces $z(t)\gt 0$. Now $cz(t)+z(t)^2=t$ on the whole positive ray. Its fourth-degree coefficient forces $B'=0$, then its quadratic coefficient forces $A=0$. The linear coefficient can no longer equal one.

Thus even non-strict containment fails. The formal declarations are `witnessInAdvertisedFamily`, `noRankOneLayerRepresentsWitness` and `advertisedInclusionFails`. The [supporting lemmas](Formal/DCAV3Counterexample.lean) include the gate argument and the scalar contradiction.

## Scope and prior work

The result concerns exact representation by the specified one-layer GRN-v3 class. It does not settle approximation error, the first four items of Theorem 4.1, or the performance of trained Transformers.

Our [search completed on 7 December 2026](docs/prior-work.md#deepcrossattention) located no earlier public report of this particular failed containment. We make no priority claim. A [public machine-generated review from August 2026](https://pith.science/paper/2502.06785) had already identified a separate arithmetic error in Lemma B.1, equation B.6. That correction has its own attribution in the [companion note](docs/deep-cross-attention.md#lemma-b1-equation-b6).

## Reproduce the result

With [elan](https://github.com/leanprover/elan) installed, run the following at the repository root. The toolchain and dependency revisions are pinned.

```sh
lake exe cache get
lake --wfail build Formal PaperCounterexamples
lake env lean tools/CheckPage4.lean
```

The [repository guide](README.md) lists the full proof audit, executable examples, PDF evidence and the companion analyses of the other five papers. The [verification record](docs/verification.md) describes the checks performed.
