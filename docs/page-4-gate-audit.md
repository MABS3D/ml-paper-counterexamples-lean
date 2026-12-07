# Does the Lean gate equal the equation on page 4?

**Yes.** For every real source matrix, bias matrix and query vector, the displayed GRN-v3 equation in §3.1 of [Heddes et al., ICML 2025, p. 4](https://raw.githubusercontent.com/mlresearch/v267/main/assets/heddes25a/heddes25a.pdf#page=4) equals the project's `grn3`. Both reads used in the one-layer counterexample have also been checked. The [diagram on p. 3](https://raw.githubusercontent.com/mlresearch/v267/main/assets/heddes25a/heddes25a.pdf#page=3) gives a different output for a one-dimensional example below.

## From the printed matrix equation to one coordinate

Take $G,b\in\mathbb R^{d\times t}$ and $w\in\mathbb R^d$. Column $s$ of $G$ is source $s$. With the all-ones vectors sized explicitly, the equation is

```math
\bar w=\mathbf 1_d\,\operatorname{ReLU}(w^\top G),\qquad g=(G\odot(b+\bar w))\mathbf 1_t.
```

The final output in the next line uses precisely this operation at $t=T+1$. For feature $k$ this yields

```math
g_k=\sum_{s=1}^t G_{ks}\left(b_{ks}+\max\left(0,\sum_{i=1}^{d}w_iG_{is}\right)\right).
```

A single query $w$ scores all the source columns in one read. Each source gets its own scalar ReLU coefficient, which is broadcast across features. The static bias $b_{ks}$ can vary independently with feature and source. The prose below the equation specifies entrywise ReLU and gives a zero initialization for the trainable query. The equality holds for all real queries, including zero.

The [matrix transcription](../PaperCounterexamples/Page4MatrixSpec.lean) imports only Mathlib. It represents the row product, the outer product with $\mathbf1_d$, the static bias, the entrywise product and the final right multiplication by $\mathbf1_t$. The [existing gate](../Formal/DCA.lean) stores a history as a vector of sources, so paper entry $G_{ks}$ is Lean entry `G s k`. The bridge `bySource` makes that change of indexing explicit. At each summand the Lean gate writes the two real factors in reverse order.

## Does the counterexample use this same gate?

The convention on [p. 3](https://arxiv.org/pdf/2502.06785v2#page=3) gives $f_0(g_0(x))=x$ and orders columns newest first. For one linear sublayer $L$, the first read therefore sees $G_1=[x]$. Its output goes through $L$. The final read sees $G_2=[L g_1(x),x]$ and pairs the two sources with the hidden-source and input biases, respectively. The two reads have independent queries. In the final read the same query scores both columns.

The [Lean comparison](../PaperCounterexamples/Page4GateAudit.lean) proves the following statements.

| Declaration | What it establishes |
|---|---|
| `matrixRead_component` | Expands the independent matrix transcription into the coordinate sum above. |
| `matrixRead_eq_grn3` | The two gates agree for every $d,t,G,b,w$. |
| `oneLayer_eq_literal` | In dimension three the two complete reads agree with [the layer used in the proof](../Formal/DCAV3Counterexample.lean), for every layer matrix, all five parameter vectors and every input. |
| `page4CannotRealizeWitness` | With the rank bound $\operatorname{rank}(L)\le1$, the printed matrix model cannot realize the witness $x_2e_1+\operatorname{ReLU}(x_1)x$ on all inputs. |
| `rectangularExample` | Evaluates a $2\times3$ stack with three different scores $(3,-1,0)$ and gives the output $(3,9)$. |
| `figure3OrderCanChangeOutput` | Certifies the scalar separation below for any real value returned by the normalization on the scoring path. |

## Why Figure 3 matters

The arrows in Figure 3 send the scores through normalization, multiplication by $w$, addition of $b$, and then ReLU. The raw source stack also feeds the weighted sum directly. The page-4 equation adds $b$ **after** ReLU and has no normalization in the score.

Take $d=t=1$, $G=[1]$, $w=0$, $b=[-1]$. The printed equation gives $1(-1+\max(0,0))=-1$. Following the figure gives $1\max(0,0\cdot n-1)=0$ for every finite normalized source value $n$. This example isolates the order of the bias and ReLU, independently of the choice of normalization.

The [fifth inclusion on p. 5](https://arxiv.org/pdf/2502.06785v2#page=5) thus fails for GRN-v3 as defined by the displayed equation. This comparison leaves open the expressivity of the gate drawn in Figure 3. It makes no claim about which convention the authors intended, which their training code uses, or how the full DCA decoder performs.

## Reproduce the comparison

We inspected the rendered ICML proceedings pages and compared five regions on pp. 3–5 against [arXiv v2](https://arxiv.org/pdf/2502.06785v2). The [five RGB digests](../evidence/gate-pages.json) agree across the two editions. No OCR output was used to decide the order of operations. The independent step is a second transcription followed by kernel-checked equalities. This record does not represent an external peer review.

From the repository root with the pinned dependencies available, run

```sh
lake --wfail build Formal PaperCounterexamples
lake env lean tools/CheckPage4.lean
```

The second command checks the six declarations above and rejects any transitive axiom outside Lean's standard foundations. The [build and axiom check results](../evidence/gate-checks.txt) record the actual output. To reproduce the visual check, put `heddes25a.pdf` and `2502.06785v2.pdf` in one directory and run the following with Poppler and Pillow installed.

```sh
python tools/verify_gate_pages.py --pdf-dir path/to/pdfs
```
