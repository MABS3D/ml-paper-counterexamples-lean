import Formal.ReopoldTheory

/-! # REOPOLD, Appendix B.1, equations (15) and (16)

The sampling policy and teacher stop on the first token with probability one
half. The student stop probability is the one parameter we differentiate.
The other branch has a deterministic second token with zero log-ratio. -/
namespace PaperCounterexamples.Reopold

noncomputable section

/-- Equation (16) gives the length-two outcome half the weight of the
length-one outcome. Importance weighting leaves the factors p and 1 − p. -/
def lengthNormalizedObjective (stopProbability : ℝ) : ℝ :=
  stopProbability * (Real.log (1/2) - Real.log stopProbability) +
    (1 - stopProbability) / 2 * (Real.log (1/2) - Real.log (1 - stopProbability))

/-- Differentiate only the importance weights in (15). The two fixed credits
come from the old teacher/student comparison. The length-two path contributes a half. -/
def frozenCreditObjective (stopCredit continueCredit stopProbability : ℝ) : ℝ :=
  stopProbability * stopCredit + (1 - stopProbability) / 2 * continueCredit

/-- Matching the teacher sets both credits to zero. The frozen objective is
then constant in the new probability, while the literal objective still
differentiates the log-ratios. This is a one-rollout, random-length example. -/
theorem gradientsDisagreeAtMatchedPolicy :
    HasDerivAt (frozenCreditObjective 0 0) 0 (1/2 : ℝ) ∧
    HasDerivAt lengthNormalizedObjective (-(1/2)) (1/2 : ℝ) := by
  constructor
  · have zeroObjective : frozenCreditObjective 0 0 = (fun _ : ℝ => 0) := by
      funext stopProbability
      simp [frozenCreditObjective]
    rw [zeroObjective]
    exact hasDerivAt_const _ _
  · change HasDerivAt Recurrent.Reopold.sequenceObjective _ _
    exact Recurrent.Reopold.variable_length_derivative

end
end PaperCounterexamples.Reopold
