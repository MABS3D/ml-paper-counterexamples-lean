import Formal.DCAV3Counterexample
import Formal.DCAAppendixA
import Formal.DCAParity
import Formal.DCAMoment
import Formal.DCARisk

/-! # DeepCrossAttention, Theorem 4.1(v) and Appendix B

Paper coordinates start at one. Lean's `inputVector 0` is the paper's first
coordinate. Static biases are independent between sources. The final query
is shared, so the two ReLU coefficients must come from the same covector. -/
namespace PaperCounterexamples.DeepCrossAttention

open Recurrent Recurrent.DCA
open MeasureTheory ProbabilityTheory

noncomputable section

/-- The advertised family permits a rank-one map from the second coordinate
to the first, together with a gate on the original input. -/
def witnessOutput (inputVector : V3.V) : V3.V :=
  inputVector 1 • V3.e₁ + max (inputVector 0) 0 • inputVector

/-- The diagonal term is zero. The outer product below has rank at most one. -/
theorem witnessInAdvertisedFamily : witnessOutput ∈ V3.statedFamily := by
  change V3.target ∈ V3.statedFamily
  exact V3.target_mem_stated

/-- Test the factorized layer on the line through the second basis vector.
The first coordinate on a positive ray is at most quadratic. Once the final
query is forced, its ReLU readout cannot equal the identity along the line. -/
private theorem factoredLayerMissesWitness
    (firstBias inputSkipBias hiddenSourceBias outputDirection : V3.V)
    (firstQuery inputFunctional finalQuery : V3.Cov) :
    ¬ ∀ inputVector, V3.output inputSkipBias hiddenSourceBias outputDirection finalQuery
      (V3.first firstBias firstQuery inputFunctional) inputVector = witnessOutput inputVector := by
  intro agreesEverywhere
  have queryReadsFirstCoordinate := V3.gate_forced inputSkipBias hiddenSourceBias
    outputDirection finalQuery _ agreesEverywhere
  let hiddenCoordinate (rayPosition : ℝ) :=
    V3.first firstBias firstQuery inputFunctional (rayPosition • V3.e₂) * outputDirection 0
  have requiredIdentity (rayPosition : ℝ) :
      hiddenSourceBias 0 * hiddenCoordinate rayPosition +
        max (hiddenCoordinate rayPosition) 0 * hiddenCoordinate rayPosition = rayPosition := by
    have firstCoordinate := congrFun (agreesEverywhere (rayPosition • V3.e₂)) 0
    simp only [V3.output, witnessOutput, queryReadsFirstCoordinate, V3.diag_at,
      Pi.add_apply, Pi.smul_apply, smul_eq_mul, V3.e₂_zero, V3.e₂_one, V3.e₁_zero,
      mul_zero, add_zero, zero_add, mul_one] at firstCoordinate
    dsimp [hiddenCoordinate]
    linear_combination firstCoordinate
  -- Homogeneity of ReLU on the nonnegative ray gives the two coefficients.
  apply V3.ray_obstruction (hiddenSourceBias 0)
    (inputFunctional (V3.diag firstBias V3.e₂) * outputDirection 0)
    (max (firstQuery V3.e₂) 0 * inputFunctional V3.e₂ * outputDirection 0)
    hiddenCoordinate requiredIdentity
  intro rayPosition nonnegativePosition
  simp only [hiddenCoordinate, V3.first, map_add, map_smul, smul_eq_mul]
  rw [show max (rayPosition * firstQuery V3.e₂) 0 =
      rayPosition * max (firstQuery V3.e₂) 0 by
    rw [mul_max_of_nonneg _ _ nonnegativePosition, mul_zero]]
  ring

/-- Section 3 performs two literal reads, one before the linear layer and one
after it. Factor any candidate matrix, including the zero matrix, so the ray
argument ranges over every admissible set of trainable weights. -/
theorem noRankOneLayerRepresentsWitness
    (layerMatrix : Sq 3) (rankBound : layerMatrix.rank ≤ 1)
    (firstBias inputSkipBias hiddenSourceBias firstQuery finalQuery : V3.V) :
    ¬ ∀ inputVector, V3.literal layerMatrix firstBias inputSkipBias hiddenSourceBias
      firstQuery finalQuery inputVector = witnessOutput inputVector := by
  obtain ⟨outputDirection, inputFunctional, factorization⟩ := V3.factor_one rankBound
  intro agreesEverywhere
  apply factoredLayerMissesWitness firstBias inputSkipBias hiddenSourceBias
    outputDirection (V3.cov firstQuery) inputFunctional (V3.cov finalQuery)
  intro inputVector
  rw [← V3.literal_eq outputDirection inputFunctional factorization]
  exact agreesEverywhere inputVector

/-- The displayed superset sign requires even this particular witness to be realizable. -/
theorem advertisedInclusionFails : ¬ V3.statedFamily ⊆ V3.literalClass := by
  intro advertisedInclusion
  obtain ⟨layerMatrix, firstBias, inputSkipBias, hiddenSourceBias, firstQuery,
    finalQuery, rankBound, agreesEverywhere⟩ := advertisedInclusion witnessInAdvertisedFamily
  exact noRankOneLayerRepresentsWitness layerMatrix rankBound firstBias inputSkipBias
    hiddenSourceBias firstQuery finalQuery agreesEverywhere

/-- In B.6 take dimension one and weight one. Gaussian reflection leaves half
of the fourth moment, giving 3/2. The printed coefficient gives 1. Pith's
public review dated 8 August 2026 already identifies this arithmetic error. -/
theorem printedMomentFailsInDimensionOne :
    (∫ sample : ℝ, (max sample 0)^2 * sample^2 ∂gaussianReal 0 1) ≠ (1+1)/2 := by
  rw [one_dimensional_moment]
  norm_num

/-- The library indexes its Euclidean space by one less than its dimension.
Thus dimensionMinusOne + 3 in the coefficient means dimension + 2. -/
theorem correctedGaussianMoment {dimensionMinusOne : ℕ} (weightVector : GE dimensionMinusOne) :
    reluGaussianMoment weightVector = ‖weightVector‖^2 * (((dimensionMinusOne : ℝ) + 3) / 2) :=
  corrected_B6 weightVector

/-- A.1 attempts to invert the scalar pivot for first columns e₁ and −e₁.
The residual factorization has a separate proof that also handles singular matrices. -/
theorem firstResidualPivotIsZero :
    (1 : Sq 1) + (!![-1,0,0] : Matrix (Fin 1) (Fin 3) ℝ) *
      (!![1;0;0] : Matrix (Fin 3) (Fin 1) ℝ) = 0 :=
  appendix_A1_zero_pivot

/-- In B.9 the radius is nonnegative. For a nonpositive linear score the
optimal radius is exactly zero. A negative identity residual gives such a score. -/
theorem nonpositiveScorePutsOptimumAtZero
    (baselineError quadraticScale linearScore : ℝ)
    (positiveScale : 0 < quadraticScale) (nonpositiveScore : linearScore ≤ 0) :
    bestRadius quadraticScale linearScore = 0 ∧
    ∀ candidateRadius : ℝ, 0 ≤ candidateRadius →
      rayRisk baselineError quadraticScale linearScore 0 ≤
        rayRisk baselineError quadraticScale linearScore candidateRadius := by
  have optimumAtZero : bestRadius quadraticScale linearScore = 0 := by
    simp [bestRadius, max_eq_right nonpositiveScore]
  refine ⟨optimumAtZero, ?_⟩
  intro candidateRadius admissibleRadius
  rw [← optimumAtZero, rayRisk_at_best positiveScale]
  exact rayRisk_minimal positiveScale admissibleRadius baselineError linearScore

end
end PaperCounterexamples.DeepCrossAttention
