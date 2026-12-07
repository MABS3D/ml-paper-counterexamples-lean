import Formal.DeltaDistillTheory

/-! # On-Policy Delta Distillation, equations (1)–(3)

Only the student's root probability varies. Branch A has a fixed conditional
KL. Its frequency therefore matters when differentiating the trajectory KL.
This illustrates the known token-local bias analyzed by Fu et al. (2026). -/
namespace PaperCounterexamples.DeltaDistillation

open Recurrent.DeltaDistill.Theory

noncomputable section

/-- Branch B matches the teacher. On A the student has next-token probability
1/2, while the teacher has 1/4. The conditional KL on A is strictly positive. -/
def branchDivergence : ℝ :=
  (1/2 : ℝ) * Real.log ((1/2) / (1/4)) + (1/2 : ℝ) * Real.log ((1/2) / (3/4))

/-- The root matches at p=1/2, and the conditional laws have no root parameter.
The two root scores are +2 and −2 and the root log-credits both vanish. -/
def localScoreAtMatch : ℝ :=
  (1/2 : ℝ) * (Real.log (1/2) - Real.log (1/2)) * 2 +
  (1/2 : ℝ) * (Real.log (1/2) - Real.log (1/2)) * (-2)

def trajectoryDivergence (branchProbability : ℝ) : ℝ :=
  bernRoot branchProbability + branchProbability * branchDivergence

/-- The chain rule adds a branch-frequency term to the full derivative. -/
theorem localScoreMissesBranchFrequency :
    localScoreAtMatch = 0 ∧
    HasDerivAt trajectoryDivergence branchDivergence (1/2 : ℝ) ∧
    branchDivergence = (1/2 : ℝ) * Real.log (4/3) ∧ 0 < branchDivergence := by
  refine ⟨by simp [localScoreAtMatch], ?_, ?_, conditionalExample_pos⟩
  · change HasDerivAt (treeKL branchDivergence) _ _
    exact tree_derivative branchDivergence
  · unfold branchDivergence
    rw [← mul_add, ← Real.log_mul (by norm_num) (by norm_num)]
    norm_num

end
end PaperCounterexamples.DeltaDistillation
