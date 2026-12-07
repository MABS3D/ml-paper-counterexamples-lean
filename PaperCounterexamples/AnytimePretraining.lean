import Formal.AnytimeGaussianCounterexample

/-! # Anytime Pretraining, Theorem 1 and Appendix A.1

The horizon N is the number of averaged iterates. The start s can differ
from N even under the assumption s = Θ(N). All windows below have N = 32s. -/
namespace PaperCounterexamples.AnytimePretraining

open Recurrent.Anytime Recurrent.Anytime.Gaussian Filter ProbabilityTheory

noncomputable section

def windowLengthFromStart (windowStart : ℕ) : ℕ := 32 * windowStart

/-- Both eigenvalues equal the printed cutoff at step multiplier 1/2 and
decay exponent 1/4. The design and its energy-normalized signal vary with N. -/
def covarianceEigenvalue (windowLength : ℕ) : ℝ := 2 * cutScale windowLength

/-- The four displayed terms reduce to one unit of head signal and two units
of head noise, divided by N. There is no tail energy in this witness. -/
def printedRiskBound (windowLength : ℕ) : ℝ := 3 / (windowLength : ℝ)

/-- Population excess risk of actual online SGD with independent unit Gaussian
label noise. The first coordinate carries the signal and the second carries none. -/
def gaussianExcessRisk (windowStart : ℕ) : ℝ :=
  let windowLength := windowLengthFromStart windowStart
  let eigenvalue := covarianceEigenvalue windowLength
  projectionRisk (twoLam eigenvalue) (rankTwoSignal eigenvalue)
    (powerRate (1/2) (1/4)) (gaussianReal 0 1) 1 windowStart windowLength 2

/-- A fixed constant cannot rescue the printed bound across this family.
The first two conjuncts verify the printed cutoff and the trace condition
for the same covariance used to evaluate the risk. -/
theorem noUniformMultipleOfPrintedBound (boundMultiplier : ℝ) :
    ∀ᶠ windowStart : ℕ in atTop,
      let windowLength := windowLengthFromStart windowStart
      let eigenvalue := covarianceEigenvalue windowLength
      headTest eigenvalue (1/2) (1/4) windowLength ∧
        (1/2 : ℝ) * (2 * eigenvalue) ≤ 1/2 ∧
        boundMultiplier * printedRiskBound windowLength < gaussianExcessRisk windowStart := by
  -- The Gaussian lower bound exceeds C/N for *every* C. Choose C = 3M
  -- because M multiplies all four printed terms, whose sum is 3/N.
  filter_upwards [rank_two_gaussian_counterexample (3 * boundMultiplier)] with
    windowStart gaussianBounds
  let windowLength := windowLengthFromStart windowStart
  have exceedsScaledBound : (3 * boundMultiplier) / (windowLength : ℝ) <
      gaussianExcessRisk windowStart := gaussianBounds.2.2
  refine ⟨gaussianBounds.1, gaussianBounds.2.1, ?_⟩
  calc
    boundMultiplier * printedRiskBound windowLength =
        (3 * boundMultiplier) / (windowLength : ℝ) := by unfold printedRiskBound; ring
    _ < gaussianExcessRisk windowStart := exceedsScaledBound

end
end PaperCounterexamples.AnytimePretraining
