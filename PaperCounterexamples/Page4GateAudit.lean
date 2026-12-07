import PaperCounterexamples.Page4MatrixSpec
import PaperCounterexamples.DeepCrossAttention

/-! Compare the independent matrix transcription with the definitions used by
the fifth-inclusion witness. The general gate identity has no dimension,
rank, sign or initialization hypotheses. -/

namespace PaperCounterexamples.Page4GateAudit

open Recurrent Recurrent.DCA PaperCounterexamples.Page4Spec
open scoped BigOperators

noncomputable section

/-- In the paper a source is a column. In the project a source is a vector
selected by the first argument of a history. No entries are reordered. -/
def bySource {featureCount sourceCount : ℕ}
    (featureBySource : Matrix (Fin featureCount) (Fin sourceCount) ℝ) :
    History sourceCount featureCount :=
  fun source feature => featureBySource feature source

/-- Expand the row-vector product, broadcast, Hadamard product and column
sum from the matrix specification into the paper's coordinates. -/
theorem matrixRead_component {featureCount sourceCount : ℕ}
    (sources bias : Matrix (Fin featureCount) (Fin sourceCount) ℝ)
    (query : Vec featureCount) (feature : Fin featureCount) :
    matrixRead sources bias query feature =
      ∑ source, sources feature source *
        (bias feature source + max (∑ inner, query inner * sources inner source) 0) := by
  classical
  change (∑ source, (sources feature source *
      (bias feature source + 1 * max (∑ inner, query inner * sources inner source) 0)) * 1) = _
  simp only [one_mul, mul_one]

/-- Exact equality for any feature dimension, number of sources and real
parameters. The two formulas only reverse the factors of a real product. -/
theorem matrixRead_eq_grn3 {featureCount sourceCount : ℕ}
    (sources bias : Matrix (Fin featureCount) (Fin sourceCount) ℝ)
    (query : Vec featureCount) :
    matrixRead sources bias query = grn3 (bySource bias) (bySource sources) query := by
  funext feature
  rw [matrixRead_component]
  apply Finset.sum_congr rfl
  intro source _
  exact mul_comm _ _

private theorem singleSourceHistory {featureCount : ℕ} (single : Vec featureCount) :
    bySource (fun feature (_ : Fin 1) => single feature) = ![single] := by
  funext source feature
  fin_cases source
  rfl

private theorem twoSourceHistory {featureCount : ℕ} (newest oldest : Vec featureCount) :
    bySource (fun feature (source : Fin 2) =>
      if source.val = 0 then newest feature else oldest feature) = ![newest, oldest] := by
  funext source feature
  fin_cases source <;> rfl

/-- The first call sees [input]. The final call sees [linear output, input]
and pairs them with [hidden bias, input bias]. Both calls use the page-4
gate. No restriction on the matrix or any of the five parameter vectors. -/
theorem oneLayer_eq_literal (linearLayer : Sq 3)
    (firstBias inputBias hiddenBias firstQuery finalQuery input : V3.V) :
    oneLayer linearLayer firstBias inputBias hiddenBias firstQuery finalQuery input =
      V3.literal linearLayer firstBias inputBias hiddenBias firstQuery finalQuery input := by
  simp only [oneLayer, V3.literal, matrixRead_eq_grn3, singleSourceHistory, twoSourceHistory]
  rfl

/-- Transfer the existing impossibility result to the independently written
matrix model. Its rank assumption enters here, after the gate comparison. -/
theorem page4CannotRealizeWitness (linearLayer : Sq 3) (rankBound : linearLayer.rank ≤ 1)
    (firstBias inputBias hiddenBias firstQuery finalQuery : V3.V) :
    ¬ ∀ input, oneLayer linearLayer firstBias inputBias hiddenBias firstQuery finalQuery input =
      DeepCrossAttention.witnessOutput input := by
  simpa only [oneLayer_eq_literal] using
    DeepCrossAttention.noRankOneLayerRepresentsWitness linearLayer rankBound
      firstBias inputBias hiddenBias firstQuery finalQuery

/-- Non-square example with unequal biases and one positive, one negative
and one zero preactivation. This also exposes a transposition or a single
global coefficient shared by all sources. -/
theorem rectangularExample :
    matrixRead (!![2,1,-1; 1,3,-2] : Matrix (Fin 2) (Fin 3) ℝ)
      (!![1,-2,3; 4,0,-1]) ![2,-1] = ![(3 : ℝ),9] := by
  funext feature
  fin_cases feature <;> norm_num [matrixRead_component, Fin.sum_univ_three, Fin.sum_univ_two]
  · change 6 + (-1 : ℝ) * (3 + max (2 * (-1) + -(-2)) 0) = 3
    norm_num
  · change 7 + (-2 : ℝ) * (-1 + max (2 * (-1) + -(-2)) 0) = 9
    norm_num

/-- Figure 3 shows addition of the static bias before ReLU on the score
path. For a unit source and a zero query, the choice of finite normalized
source cannot affect that path. The equation and that diagram give different
outputs at bias minus one. This does not model an implementation of Norm. -/
theorem figure3OrderCanChangeOutput (normalizedSource : ℝ) :
    matrixRead (fun (_ : Fin 1) (_ : Fin 1) => (1 : ℝ))
      (fun _ _ => -1) (fun _ => 0) 0 = -1 ∧
      (1 : ℝ) * max ((0 : ℝ) * normalizedSource + (-1)) 0 = 0 := by
  constructor
  · rw [matrixRead_component]
    norm_num [Fin.sum_univ_one]
  · norm_num

end
end PaperCounterexamples.Page4GateAudit
