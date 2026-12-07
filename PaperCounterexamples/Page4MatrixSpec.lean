import Mathlib.Data.Matrix.Mul
import Mathlib.Data.Real.Basic

/-! Independent matrix transcription of Heddes et al., ICML 2025, PDF p. 4.
Rows index features and columns index sources. This module imports no project
definitions. It describes the displayed equation. Figure 3 is addressed in
the accompanying audit. -/

namespace PaperCounterexamples.Page4Spec

noncomputable section

/-- Multiply the shared query row by the source matrix. Apply ReLU to the
resulting row, broadcast it across features, and add the static bias matrix.
The Hadamard product is written entry by entry. Right multiplication by an
all-ones vector then sums the columns. -/
def matrixRead {featureCount sourceCount : ℕ}
    (sourceMatrix staticBias : Matrix (Fin featureCount) (Fin sourceCount) ℝ)
    (query : Fin featureCount → ℝ) : Fin featureCount → ℝ :=
  let scoreRow := Matrix.vecMul query sourceMatrix
  let broadcast : Matrix (Fin featureCount) (Fin sourceCount) ℝ :=
    Matrix.vecMulVec (fun _ => (1 : ℝ)) (fun source => max (scoreRow source) 0)
  let weights := staticBias + broadcast
  let weighted : Matrix (Fin featureCount) (Fin sourceCount) ℝ :=
    fun feature source => sourceMatrix feature source * weights feature source
  Matrix.mulVec weighted (fun _ => 1)

/-- Specialize the source stack on PDF p. 3 to one linear sublayer. At the
first read only the input is available. The final stack places the new
linear output first and the input second. Each read has its own query. -/
def oneLayer {featureCount : ℕ}
    (linearLayer : Matrix (Fin featureCount) (Fin featureCount) ℝ)
    (firstBias inputBias hiddenBias firstQuery finalQuery input : Fin featureCount → ℝ) :
    Fin featureCount → ℝ :=
  let firstStack : Matrix (Fin featureCount) (Fin 1) ℝ := fun feature _ => input feature
  let firstStatic : Matrix (Fin featureCount) (Fin 1) ℝ := fun feature _ => firstBias feature
  let hidden := Matrix.mulVec linearLayer (matrixRead firstStack firstStatic firstQuery)
  let finalStack : Matrix (Fin featureCount) (Fin 2) ℝ := fun feature source =>
    if source.val = 0 then hidden feature else input feature
  let finalStatic : Matrix (Fin featureCount) (Fin 2) ℝ := fun feature source =>
    if source.val = 0 then hiddenBias feature else inputBias feature
  matrixRead finalStack finalStatic finalQuery

end
end PaperCounterexamples.Page4Spec
