# A counterexample to one claim in DeepCrossAttention

What can a single layer of the gated network in *DeepCrossAttention* compute? The fifth part of [Theorem 4.1](https://arxiv.org/pdf/2502.06785v2#page=5) says that the network can reproduce every function in a particular family exactly. Here is one member of that family you can work out by hand.

Take three numbers $x=(x_1,x_2,x_3)$. Start with $(x_2,0,0)$. If $x_1$ is positive, add $x_1$ times the whole input. For example, $(2,3,1)$ gives $(3,0,0)+2(2,3,1)=(7,6,2)$.

The theorem includes this function even when GRN-v3 has just one linear layer of rank at most one. That rank condition means the outputs of the linear step all lie on one line. **No choice of weights makes the network agree with the function on every input.** The [short note](NOTE.md) walks through the proof. It leaves open how closely a trained network can approximate the function.

**Which version of the gate did we check?** The gate controls how much of each earlier output passes forward. In the [equation on page 4](https://arxiv.org/pdf/2502.06785v2#page=4), it sets negative scores to zero (ReLU), then adds a bias. [Figure 3 on page 3](https://arxiv.org/pdf/2502.06785v2#page=3) shows a normalization step and adds the bias *before* ReLU. With a single source of value 1, a zero query and a bias of −1, the equation gives −1 and the figure gives 0. We used Lean, a proof checker, to [verify that our gate matches the equation exactly](docs/page-4-gate-audit.md). Whether the gate in the figure can represent the same function is a separate question.

## What else is here?

The [other DeepCrossAttention examples](docs/deep-cross-attention.md) include a quick check of equation B.6. In one dimension its right-hand side gives $1$, but the Gaussian moment on the left is $3/2$. A [public review](https://pith.science/paper/2502.06785) had already spotted that arithmetic error.

We also looked at six other papers. Each link leads to a short explanation, the relevant page in the paper and the corresponding Lean proof.

- [Anytime Pretraining](docs/anytime-pretraining.md). The theorem and its proof use different cutoffs. We give a family of examples where the prediction error divided by the stated bound grows without limit.
- [REOPOLD](docs/relaxed-on-policy-distillation.md). An answer can end after one token or two. In this example, differentiating the written objective gives a slope of $-1/2$. Holding the credit for each answer fixed gives zero.
- [Larger Datasets Can Be Repeated More](docs/multi-epoch-sgd.md). One check needs just one training example. The first gradient has size $1$, above the bound of $1/\sqrt{2}$ given by the formula in Lemma K.4.
- [CompleteP](docs/completep.md). Try equation (10) with a starting value of 1 and a factor of 2 at each update. After one update the recurrence gives 2. The printed formula still gives 1.
- [On-Policy Delta Distillation](docs/on-policy-delta-distillation.md). Changing how often a model visits a branch can change the loss for whole responses even when the token-level update is zero. [Fu et al.](https://arxiv.org/html/2603.25562v2) described the general effect earlier.

- [LoopMax](docs/loopmax.md). After the extension threshold, classifying a token by its original sampler can give a probability of $1/3$ instead of $1/2$. The released code handles both suffix paths with the same law.

Some examples concern a theorem. Others concern a line in a proof or what happens at the edge of its assumptions. The [prior-work notes](docs/prior-work.md) credit the earlier reports we found. For the remaining observations we don't know who noticed them first.

We have also written down [two questions about the assumptions](docs/open-questions.md), one for DeepCrossAttention and one for Anytime Pretraining. We welcome clarifications and references to existing corrections.

## Running the checks

You can read the notes without installing anything. To check the proofs yourself, install Lean through [elan](https://github.com/leanprover/elan) and run these commands from the repository root. The project selects Lean 4.32.2 automatically. The first run downloads dependencies and needs an internet connection. No GPU is needed.

```sh
lake exe cache get
lake --wfail build Formal PaperCounterexamples
lake env lean tools/CheckPage4.lean
```

The last command checks the six results behind the comparison with page 4. The [GitHub Actions workflow](.github/workflows/lean.yml) runs these checks on pushes and pull requests. You can [see the latest runs](https://github.com/MABS3D/ml-paper-counterexamples-lean/actions/workflows/lean.yml) or read the [verification record](docs/verification.md) for what each check establishes.

<details>
<summary>Run the remaining Lean and Python checks</summary>

The [proofs for each paper](PaperCounterexamples/) use the lemmas in [Formal](Formal/). With Python 3.11 or newer, you can also compare the formal statements with the versions we checked and run seven small examples.

```sh
lake env lean tools/Audit.lean
lake env lean tools/StatementTypes.lean > statement-types.jsonl
python tools/check_statements.py statement-types.jsonl
python -m unittest discover -s tests -v
```

</details>

<details>
<summary>Compare the original PDF pages</summary>

The [source list](evidence/page-regions.json) identifies the paper versions and the passages we inspected. Download the six arXiv PDFs into one directory and name each file with its versioned arXiv ID, for example `2502.06785v2.pdf`. Add the ICML copy of *DeepCrossAttention* as `heddes25a.pdf`. With Poppler (`pdftoppm`) and Pillow installed, run the commands below, replacing `path/to/pdfs` with that directory.

```sh
python tools/verify_evidence.py --pdf-dir path/to/pdfs --render --icml --export-dir evidence/rendered
python tools/verify_gate_pages.py --pdf-dir path/to/pdfs
```

</details>

## License

The [MIT License](LICENSE) covers the original notes, proofs and code in this repository. The cited papers and third-party dependencies retain their own licenses.
