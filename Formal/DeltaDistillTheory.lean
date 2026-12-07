import Formal.DeltaDistill
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
namespace Recurrent.DeltaDistill.Theory
noncomputable section
open scoped BigOperators
def scoreUpdate {n} (p r score : Vec n) := ∑ i, p i * r i * score i
theorem baseline_invariant {n} (p r s : Vec n) (hs : dot p s=0) :
    scoreUpdate p (centered p r) s = scoreUpdate p r s := by
  simp only [scoreUpdate,centered,mul_sub,sub_mul,Finset.sum_sub_distrib]
  have h : (∑ i, p i * dot p r * s i) = dot p r * dot p s := by
    conv_rhs => rhs; unfold dot
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [h,hs,mul_zero,sub_zero]

/-- Fixed-prefix negative reverse KL is the mean teacher-vs-student token reward. -/
theorem conditional_objective {n} (p t : Vec n) (hp : ∀ i, 0<p i) (ht : ∀ i, 0<t i) :
    -(∑ i, p i * Real.log (p i/t i)) = ∑ i, p i * (Real.log (t i)-Real.log (p i)) := by
  rw [← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro i _
  rw [Real.log_div (hp i).ne' (ht i).ne']
  ring

def bernRoot (branchProbability : ℝ) :=
  branchProbability*(Real.log branchProbability - Real.log (1/2)) + (1-branchProbability)*(Real.log (1-branchProbability)-Real.log (1/2))
def treeKL (branchDivergence branchProbability : ℝ) := bernRoot branchProbability + branchProbability*branchDivergence
set_option backward.isDefEq.respectTransparency false in
/-- Eq. 3 is a local score rule. A branch with conditional KL c, independent of p,
contributes p*c to the full trajectory KL. The root is matched at p = 1/2. -/
theorem tree_derivative (branchDivergence : ℝ) : HasDerivAt (treeKL branchDivergence) branchDivergence (1/2:ℝ) := by
  have branchDerivative := hasDerivAt_id (1/2:ℝ)
  have teacherLogDerivative := hasDerivAt_const (1/2:ℝ) (Real.log (1/2))
  have otherBranchDerivative : HasDerivAt (fun branchProbability : ℝ => 1-branchProbability) (-1) (1/2) := by
    convert (hasDerivAt_const (1/2:ℝ) (1:ℝ)).sub branchDerivative using 1 <;> first | rfl | norm_num
  have rootDivergenceDerivative := (branchDerivative.mul ((branchDerivative.log (by norm_num)).sub teacherLogDerivative)).add (otherBranchDerivative.mul ((otherBranchDerivative.log (by norm_num)).sub teacherLogDerivative))
  -- The matched root has derivative zero. Differentiating its branch frequency contributes the conditional KL.
  have trajectoryDerivative := rootDivergenceDerivative.add (branchDerivative.mul_const branchDivergence)
  convert trajectoryDerivative using 1 <;> first | rfl | norm_num [bernRoot,treeKL,Pi.sub_apply,id_eq]

def conditionalExample := (1/2:ℝ) * Real.log ((1/2)/(1/4)) + (1/2:ℝ)*Real.log ((1/2)/(3/4))
theorem conditionalExample_pos : 0<conditionalExample := by
  -- Combine the two Bernoulli log-ratios before using positivity of log(4/3).
  have closedForm : conditionalExample = (1/2:ℝ)*Real.log (4/3) := by
    unfold conditionalExample
    rw [← mul_add,← Real.log_mul (by norm_num) (by norm_num)]
    norm_num
  rw [closedForm]
  exact mul_pos (by norm_num) (Real.log_pos (by norm_num))
end
end Recurrent.DeltaDistill.Theory
