# Verification record

Verification was performed on 7 December 2026.

| Check | What was compared | Result |
|---|---|---|
| Lean proof checking | The package's local source modules and the annotated entry points, with Lean 4.32.2 and the nine dependency commits pinned in [the Lake manifest](../lake-manifest.json) | Both Lean library targets build. The [axiom audit](../tools/Audit.lean) checks local declarations and their transitive dependencies. Only `propext`, `Classical.choice` and `Quot.sound` were used. |
| Meaning of the English names | Elaborated expressions from the previously audited library and the English version | All 21 theorem statements from the original audit, one additional rank-one theorem, and the types and bodies of all six renamed definitions matched. |
| Printed formulas | 32 regions from six versioned arXiv PDFs, with seven additional comparisons against the ICML edition of DeepCrossAttention | All 32 RGB pixel hashes matched. Four of the seven ICML comparisons were identical. In the other three, differences were confined to the equation-number labels on the right. |
| Meaning of the DeepCrossAttention gate | A second matrix transcription of page 4 against the existing gate and the two reads used by the witness | Lean proves both equalities. Five targeted page regions match across the ICML and arXiv editions, including the diagram that differs from the equation. See the [gate audit](page-4-gate-audit.md). |

## Comparing Lean statements

[StatementTypes.lean](../tools/StatementTypes.lean) extracts kernel expressions. It erases bound display names and elaborator metadata while preserving binder kinds, de Bruijn indices, constants, universes and applications. It also exports the term bodies of the six definitions refactored alongside the proofs. The original and English exports were compared on the same toolchain. The [published reference digests](../evidence/declarations.json) let readers repeat that comparison without access to the original project.

The 134 modules in [Formal](../Formal/) are the local dependencies needed by these proofs and the residual-class result. The public entry points use descriptive English names. Conventional symbols and historical theorem identifiers remain in the supporting library so readers can trace the original mathematics. The original local build used cached, revision-checked Mathlib dependencies under Linux.

On 7 December 2026 we repeated the local build on Ubuntu 24.04 with the pinned compiler already installed, an empty project build directory and a fresh dependency cache. Lake fetched all nine dependency checkouts and 8,639 cache files from Mathlib. Both libraries built with warnings treated as errors, the six gate checks and the axiom audit passed, and all seven Python tests passed.

The [GitHub Actions workflow](../.github/workflows/lean.yml) starts with a fresh Ubuntu checkout. It downloads the pinned dependencies and Mathlib's compiled cache, builds both local libraries from source, checks the six gate results and runs the axiom audit and Python examples. It does not restore a previous build of this project. The [workflow runs](https://github.com/MABS3D/ml-paper-counterexamples-lean/actions/workflows/lean.yml) show the outcome for each commit.

[Seven independent Python checks](../tests/test_witnesses.py) exercise examples from all six papers. The two-row SGD test enumerates every possible dataset. The OPD² test computes the KL from four leaf probabilities and takes a finite difference. Numerical checks illustrate the examples. Universal and asymptotic claims are proved in Lean.

## Reproducing the PDF comparison

The [page manifest](../evidence/page-regions.json) records versioned URLs, PDF digests, physical page numbers, crop boxes and pixel digests. Source pages use one-based numbering and coordinates measured from the top left. The reference render used Poppler at 144 dpi. The RGB hash is independent of PNG compression. Different renderers or font settings can change pixels even if the mathematics on the page is unchanged. The `original_png_sha256` fields refer to the earlier audit's saved images. `--render` checks the RGB hashes against newly rendered pages.

Use the commands in the [README](../README.md) to reproduce the checks. The [prior-work report](prior-work.md) is a separate investigation. Neither Lean nor the PDF comparison proves novelty.
