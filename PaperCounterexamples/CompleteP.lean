import Formal.CompletePBackward
import Formal.CompletePWidth

/-! # CompleteP, Appendix C, equations (10) and (13)

The first result counts residual updates from layer zero. For the second,
pair each layer with its reflected index, which has the opposite weight. -/
namespace PaperCounterexamples.CompleteP

open Recurrent Recurrent.CompleteP

noncomputable section

/-- One step starting at positive energy already distinguishes exponents
zero and one whenever the residual variance contribution is positive. -/
theorem firstUpdateChangesEnergy (initialEnergy residualGain : ℝ)
    (positiveEnergy : 0 < initialEnergy) (positiveGain : 0 < residualGain) :
    (1 + residualGain) * initialEnergy ≠ (1 + residualGain)^0 * initialEnergy := by
  rw [pow_zero, one_mul]
  nlinarith [mul_pos positiveGain positiveEnergy]

/-- At each completed step, the recursion multiplies by the same variance factor. -/
theorem energyAfterUpdates {coordinateCount updateCount : ℕ}
    (validIndex : updateCount < coordinateCount) (initialScale residualScale : ℝ) :
    ‖Width.ideal (q := coordinateCount) (fun value => max value 0)
      initialScale residualScale updateCount‖^2 =
      initialScale^2 * (1 + residualScale^2/2)^updateCount :=
  Width.relu_closed validIndex initialScale residualScale

/-- For L layers, paper indices 1,…,L become Lean indices 0,…,L−1.
These weights advance by exactly 2/L. Their average against any constant
state is zero, contradicting a universal positive lower magnitude in (13). -/
theorem regularWeightsCanCancel (layerCount : ℕ) (constantState : ℝ) :
    (∀ earlier later : Fin layerCount, later.val = earlier.val + 1 →
      centeredWeight layerCount later - centeredWeight layerCount earlier = 2/(layerCount : ℝ)) ∧
    depthAvg (centeredWeight layerCount) (fun _ => constantState) = 0 := by
  refine ⟨fun _ _ adjacent => weight_change _ _ adjacent, ?_⟩
  have reversalPreservesSum :
      (∑ layerIndex : Fin layerCount, centeredWeight layerCount layerIndex.rev * constantState) =
      ∑ layerIndex : Fin layerCount, centeredWeight layerCount layerIndex * constantState :=
    Equiv.sum_comp Fin.revPerm (fun layerIndex : Fin layerCount =>
      centeredWeight layerCount layerIndex * constantState)
  simp_rw [weight_rev, neg_mul, Finset.sum_neg_distrib] at reversalPreservesSum
  have weightedSumIsZero :
      (∑ layerIndex : Fin layerCount, centeredWeight layerCount layerIndex * constantState) = 0 := by
    linarith
  simp [depthAvg, dot, weightedSumIsZero]

end
end PaperCounterexamples.CompleteP
