# Prior work and public corrections

**Search completed on 7 December 2026.** Two findings have clear public precedents. One source identifies the exact arithmetic error in DeepCrossAttention B.6. Primary research describes the gradient mismatch illustrated in the OPD² note before OPD² appeared. This repository makes no priority claim for either. For the other observations, the search did not establish priority. A machine-checked proof verifies a statement about a model and cannot date its discovery.

## DeepCrossAttention

[ArXiv history, latest listed v2, 23 July 2025](https://arxiv.org/abs/2502.06785) · [ICML proceedings](https://proceedings.mlr.press/v267/heddes25a.html) · [Annotated proofs](deep-cross-attention.md)

| Passage | Result of the search | Appropriate attribution |
|---|---|---|
| Theorem 4.1(v), shared-query rank-one layer | No earlier public report of this failed containment or the three-dimensional witness was located. A [public Pith review](https://pith.science/paper/2502.06785) discusses the gap between the GRN analysis and the composed DCA architecture, and ambiguity about a rank notation. Neither objection supplies the missing witness. | Describe the exact counterexample and the architecture tested. Its discovery date relative to other work is unknown. |
| Lemma B.1, equation B.6 | **Explicit prior report.** Pith's [review dated 8 August 2026](https://pith.science/paper/2502.06785) identifies the same equation, the same two summands and the same correction from $(d+1)/2$ to $(d+2)/2$. Pith labels it a machine review without human verification. It is a dated public disclosure, independent of author or peer-review endorsement. The original paper's arithmetic and the Lean proof can be checked directly. | Credit that public report for the correction. Present the one-dimensional and multivariate Lean proofs as formal verification. The underlying moment also follows from [Isserlis's Gaussian product-moment formula (1918)](https://academic.oup.com/biomet/article-abstract/12/1-2/134/193428) and symmetry. |
| Equation A.1, singular pivot | No earlier report of this step with opposite columns was located. Singularity of this scalar pivot is elementary linear algebra. | Identify the gap in the displayed construction and supply the separate residual-class proof. The claim itself survives this objection. |
| Equation B.9, nonnegative radius | No prior correction of this specific display was located. The operation of projecting an unconstrained optimizer onto a half-line is standard, as in [Boyd and Vandenberghe, §8.1](https://web.stanford.edu/~boyd/cvxbook/bv_cvxbook.pdf#page=413). | Describe the missing positive part in this expression. The projection principle is established mathematics. |

## Anytime Pretraining

[ArXiv history, latest listed v2, 25 August 2026](https://arxiv.org/abs/2602.03702) · [Authors' research note](https://kempnerinstitute.harvard.edu/research/deeper-learning/anytime-pretraining-horizon-free-learning-rate-schedules-with-weight-averaging/) · [Annotated proof](anytime-pretraining.md)

**Theorem 1 and Appendix A.1.** No public correction of the change from $s^{1-\gamma}$ to $N^{1-\gamma}$ or matching rank-two counterexample was located. A close forward citation is [Zhao, Li and Gu (November 2026)](https://arxiv.org/html/2611.13383v1). They sharpen earlier **constant-step** tail-averaging bounds by tracking initialization and burn-in. The witness here concerns a decaying step, the cutoff used in this particular theorem, and a covariance that varies with the horizon. Earlier [Zou et al.](https://jmlr.org/papers/v24/21-1297.html) also studied constant-step tail averaging. Neither source establishes the same correction. The [authors' code tracker](https://github.com/alexandrumeterez/anytime-training/issues) returned no public issues or pull requests in the check.

## REOPOLD

[ArXiv history, latest listed v2, 27 October 2026](https://arxiv.org/abs/2603.11137) · [Equations (15)–(16)](https://arxiv.org/pdf/2603.11137v2#page=18) · [Annotated proof](relaxed-on-policy-distillation.md)

**Known mechanism, specific identity unlocated.** [Liu et al. (2025), §3.1](https://arxiv.org/html/2503.20783v2) identify response-length bias from dividing a GRPO trajectory contribution by its token count. [Ding et al. (July 2026)](https://arxiv.org/abs/2607.23364) analyze unbiasedness and length invariance with outcome rewards. Their theorems use a different objective. Neither is evidence that the REOPOLD authors' particular full-gradient/frozen-credit equality or the one-rollout values $0$ and $-1/2$ were previously reported. The component mechanisms of length weighting and score differentiation should be credited. Limit the claim to the written objective in v2.

## Multi-epoch SGD

[ArXiv history, latest listed v2, 13 March 2026](https://arxiv.org/abs/2511.13421) · [ICLR proceedings](https://proceedings.iclr.cc/paper_files/paper/2026/hash/eb3551aeb5390d742733f62d35a98bf6-Abstract-Conference.html) · [Annotated proofs](multi-epoch-sgd.md)

| Passage | What was and was not located |
|---|---|
| Lemmas 4.1 and J.4, $\log d$ | No public correction of these particular bounds at $d=1$ was located. Gaussian fourth moments and positive variance in one dimension are classical. The bounded 0/1 example is a separate model. |
| G.2, dimension restriction | No source was found reporting the $1/512$ two-row gap for this extension. The original displayed side condition is undefined at $d=1$. The witness supplies no counterexample on its defined domain. |
| G.3(2), endpoint | No earlier comparison of the two Bernoulli biases at fixed step one was located for this display. The step lies outside G.1's shrinking range. |
| G.9, stationary point | No earlier erratum for the missing power of $\lambda_d$ or the slope $-1$ was located. Differentiating the surrogate gives an exact arithmetic check. |
| Theorems 4.1–4.2, zero noise | No paper-specific earlier witness with $2^{-N}/4$ risk and effective reuse one was located. This observation depends on allowing zero label variance. |
| Theorem K.1, uniform constant | The cited [Ge et al. (2019), Theorem 1, p. 6](https://proceedings.neurips.cc/paper_files/paper/2019/file/2f4059ce1227f021edc5d9c6f0f17dc1-Paper.pdf#page=6) explicitly constructs a **class of hard instances**. It does not impose that lower bound on every design. This quantifier distinction predates Yan et al. No prior report of the particular continuous harmonic-schedule witness against a common constant was located. K.1 itself does not explicitly say the constant is universal. |
| K.4, equation (40) | No prior correction of the factor $1/\sqrt2$ in this equation was located. The numerical separation is between one and $1/\sqrt2$. |
| Section 3, centered iterate | Subtracting the true coefficient to obtain a recursion in the noise is standard least-squares algebra. The [authors' appendix](https://arxiv.org/pdf/2511.13421v2#page=65) already uses the centered quantity inside a gradient term. No external erratum for the line on page 3 was located. Present this as a notation clarification. |

One of the four archived ICLR reviews points to [Lin, Wu and Bartlett (2025)](https://arxiv.org/abs/2506.08415) for earlier data-reuse scaling laws. That is a precedent for the research question. The review does not give the zero-noise example or identify the appendix calculations above. Forward citations about [the value of repeated tokens](https://arxiv.org/html/2610.05591v1) and [late-time overfitting](https://arxiv.org/html/2611.03590v1) also cite the data-reuse theory. The citation passages checked do not give the specific corrections above.

## CompleteP

[ArXiv history, latest listed v4, 19 January 2026](https://arxiv.org/abs/2505.01618) · [NeurIPS proceedings](https://proceedings.neurips.cc/paper_files/paper/2025/hash/c917d8b9e01427f3184d80ade22f4d1f-Abstract-Conference.html) · [Annotated proofs](completep.md)

| Passage | Prior work and scope |
|---|---|
| Equation (10), exponent | The authors explicitly recorded a v4 correction to the AdamW epsilon in Table 1 to match equation (40). It concerns a different formula. No earlier public report of the indexing mismatch in equation (10) was located. The solution of a geometric recurrence is elementary. |
| Equation (13), signed layer weights | No earlier public report of the reflected signed-weight example for this equation was located. A signed sum can vanish for perfectly correlated states. This only rules out a universal lower magnitude under that interpretation. The point does not estimate behavior at a typical initialization. |

The [implementation's public issues and pull requests](https://github.com/EleutherAI/nanoGPT-mup/issues?q=is%3Aissue) did not identify either observation in the material checked. A [later study of correlated residual initialization](https://arxiv.org/html/2609.03589v1) discusses depth scaling and cites Dey et al. That discussion addresses a different question.

## On-Policy Delta Distillation

[ArXiv history, v1, 16 July 2026](https://arxiv.org/abs/2607.15161) · [Annotated proof](on-policy-delta-distillation.md)

**Established substantive precedent.** In [Fu et al., v2, 27 April 2026](https://arxiv.org/html/2603.25562v2), the authors explicitly identify the bias of a token-local update relative to the sequence reverse-KL gradient. Their observation predates OPD². [Gu et al., MiniLLM, ICLR 2024](https://proceedings.iclr.cc/paper_files/paper/2024/file/8ac015d409635f196f9e3e9dcfb9a94e-Paper-Conference.pdf) derive the immediate and future contributions to that gradient. [Czarnecki et al., AISTATS 2019](https://proceedings.mlr.press/v89/czarnecki19a.html) analyze the effect of differentiating a distillation objective under a student-dependent trajectory distribution in the broader policy-distillation setting.

Later, [Liu et al., September 2026](https://arxiv.org/abs/2609.16937) describe the token-local update as a temporal approximation, and [Strauss, Fowl and Razin, November 2026](https://arxiv.org/abs/2611.23397) analyze differences between sequence- and token-level objectives. [GR-OPD](https://arxiv.org/html/2610.23042v1) both cites Heo et al. for the delta signal and derives the future term for sequence KL. These are distinct from an author-issued erratum. No source was located claiming this exact four-leaf numerical illustration as a correction to OPD². Credit the general result and present the Lean example as an illustration.

## Search coverage and limits

* The six unversioned arXiv records above list the same revisions as the audited PDFs. Search terms included titles, equation numbers, mathematical descriptions, alternative paper titles, Lean, counterexample, correction, and erratum. The [query record](../evidence/literature-search.json) preserves the actual searches.
* We screened [forward-citation titles](../evidence/citing-titles.json) for all six works, following close papers to their primary text. [Semantic Scholar](https://api.semanticscholar.org/api-docs/graph) supplied five lists. [OpenAlex](https://docs.openalex.org/) supplied the multi-epoch list after rate limiting. These indexes can merge versions, miss citations, and omit discussions. The [coverage record](../evidence/search-coverage.json) gives the retrieved counts and sources. A citation count is not a count of full papers reviewed.
* The five linked live OpenReview forums required interactive verification. Published research archives nevertheless supplied **11 review texts** for three papers. We inspected the [three ICML reviews and recorded rebuttals for DeepCrossAttention](https://huggingface.co/datasets/MajorTimberWolf/ICML25-Dataset/tree/d20e94f9c7b222e8d2af09fae1477a609bfd1dd2), the [four NeurIPS reviews for CompleteP](https://huggingface.co/datasets/djroytburg/NeurIPS-2023-2025/tree/6ddf7468c69eb82995df5b8468fa367be438e3cf), and the [four ICLR reviews and meta-review for the multi-epoch paper](https://huggingface.co/datasets/anoyresearcher/prism_paper_data/tree/948751aeec7c8978cbebb4c6ae48fb6dc4a58af2). None identified the paper-specific mathematical discrepancies in these notes. Archive copies have their own collection dates and may omit later comments.
* Author records, proceedings, selected public trackers and public commentary were also checked. Full review and rebuttal coverage for all six papers was unavailable. Private correspondence and unindexed discussions were outside the search. The authors were not contacted directly. We have collected [two open questions](open-questions.md) about the interpretations used here.
* A negative result means that the search did not locate an explicit matching prior report. It does not justify claims about being first, about all subsequent literature, or about the outcome of an experimental model.
