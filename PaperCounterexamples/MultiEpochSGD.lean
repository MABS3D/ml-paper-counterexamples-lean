import Formal.MultiEpochFluctuation
import Formal.MultiEpochBoundedOnePass
import Formal.MultiEpochBiasEdge
import Formal.MultiEpochNoiseless
import Formal.MultiEpochHarmonicExample
import Formal.MultiEpochSublevel
import Formal.MultiEpochInfluence

/-! # Larger Datasets Can Be Repeated More

The Gaussian and bounded-feature calculations below are separate models.
The G.2 example addresses a proposed extension to dimension one. In the
literal statement a side condition already divides by the square root of log d. -/
namespace PaperCounterexamples.MultiEpochSGD

open Recurrent Recurrent.MultiEpoch Real Filter Asymptotics MeasureTheory ProbabilityTheory
open scoped Asymptotics Topology

noncomputable section

/-- In one dimension the sample update matrix is multiplication by a scalar. -/
def updateMultiplier (learningRate featureValue : ℝ) : ℝ :=
  1 - learningRate * featureValue^2

def gaussianUpdateVariance (learningRate : ℝ) : ℝ :=
  ∫ featureValue : ℝ, ‖updateMultiplier learningRate featureValue -
    (∫ otherFeature : ℝ, updateMultiplier learningRate otherFeature ∂gaussianReal 0 1)‖^2
    ∂gaussianReal 0 1

/-- Lemmas 4.1 and J.4 at d=n=1 and moment order two. The printed log(1)
makes the right side zero. Var(Z²)=2 for a standard normal Z. -/
theorem gaussianFluctuationExceedsPrintedBound (learningRate boundConstant featureRadius : ℝ)
    (nonzeroStep : learningRate ≠ 0) :
    (√(boundConstant * 8 * exp 1 * featureRadius^4 * log 1 * learningRate^2 * 1 * 2))^2 <
      gaussianUpdateVariance learningRate := by
  have varianceValue : gaussianUpdateVariance learningRate = 2 * learningRate^2 :=
    gaussian_fluctuation learningRate
  rw [varianceValue]
  simp
  positivity

/-- With bounded features 0 and 1, the update multiplier takes two values
half a step apart from their mean. Its variance is positive as well. -/
theorem boundedFluctuationIsPositive (learningRate : ℝ) (nonzeroStep : learningRate ≠ 0) :
    let meanUpdate := (1 + (1 - learningRate)) / 2
    ((1 - meanUpdate)^2 + (1 - learningRate - meanUpdate)^2) / 2 = learningRate^2/4 ∧
      0 < learningRate^2/4 := by
  constructor
  · ring
  · positivity

/-- G.2. Two independent 0/1 features, unit label-noise variance and one pass.
A single positive gap suffices for the two-row identity. The next theorem
also gives a gap for every sample count at least two. -/
theorem twoRowVarianceGap :
    trueOneVar (1/2) 2 - proxyOneVar (1/2) 2 = 1/512 := by
  rw [true_variance_sum]
  norm_num [proxyOneVar, rawMultiplier, meanMultiplier, Finset.sum_range_succ]

theorem varianceGapForEverySampleCount {learningRate : ℝ} (positiveStep : 0 < learningRate)
    {sampleCount : ℕ} (atLeastTwoSamples : 2 ≤ sampleCount) :
    proxyOneVar learningRate sampleCount < trueOneVar learningRate sampleCount :=
  bounded_strict_gap positiveStep atLeastTwoSamples

/-- G.3(2). At step one the exact bias and the proxy are proportional to
(1/2)^N and (1/4)^N. Their difference violates a fixed-endpoint extension
of the error estimate. G.1 uses a shrinking range of steps. -/
theorem endpointGapViolatesExponentialEstimate :
    (∀ sampleCount, bernBiasGap sampleCount =
      (1/4 : ℝ) * (1/2 : ℝ)^sampleCount * (1 - (1/2 : ℝ)^sampleCount)) ∧
    ¬ ((fun sampleCount : ℕ => bernBiasGap sampleCount) =O[atTop]
      fun sampleCount => (sampleCount : ℝ) * exp (-(sampleCount : ℝ))) :=
  ⟨bern_bias_gap_value, bern_bias_not_G3⟩

/-- G.9. The derivative in the paper contains the square of the smallest
eigenvalue. With eigenvalue 2 the printed candidate log(20)/40 has slope −1. -/
theorem printedOptimumHasNonzeroSlope :
    HasDerivAt (proxy 1 40 1) (-1) (log 20 / 40) := by
  have slopeAtCandidate := proxy_deriv 1 40 1 (log 20 / 40)
  convert slopeAtCandidate using 1
  rw [show -(40 : ℝ) * (log 20 / 40) = -log 20 by ring, exp_neg, exp_log (by norm_num)]
  norm_num

/-- Theorems 4.1–4.2 with zero label noise. Only an all-zero dataset leaves
error at the optimal step. Its probability is independent of the number of
passes over the same examples. -/
theorem noiselessRiskAndReuse {epochCount sampleCount : ℕ}
    (atLeastOneEpoch : epochCount ≠ 0) (nonemptyDataset : sampleCount ≠ 0) :
    noiselessOpt epochCount sampleCount = (1/4 : ℝ) * (1/2 : ℝ)^sampleCount ∧
    effectiveReuse noiselessOpt epochCount sampleCount
      (noiseless_feasible atLeastOneEpoch sampleCount) = 1 :=
  ⟨noiseless_at_one atLeastOneEpoch sampleCount, noiseless_reuse atLeastOneEpoch nonemptyDataset⟩

/-- Fixing K=2 places the counterexample in the small-epoch asymptotic regime. -/
theorem twoNoiselessEpochsViolateBothEquivalents :
    (¬ ((fun sampleCount : ℕ => noiselessOpt 2 sampleCount) ~[atTop]
        fun sampleCount => lowRisk 0 (1/2) (1/2) (2 * sampleCount))) ∧
    (¬ ((fun sampleCount : ℕ => effectiveReuse noiselessOpt 2 sampleCount
      (noiseless_feasible (by decide) sampleCount)) ~[atTop] fun _ => (2 : ℝ))) :=
  ⟨noise_free_false_low_risk, noise_free_false_low_reuse⟩

/-- Theorem K.1. Dimension and condition number coincide in this compact,
continuous design. The harmonic schedule is chosen before the horizon.
This only rules out one positive constant shared by all designs and dimensions. -/
theorem noDistributionIndependentRateConstant (proposedConstant : ℝ)
    (positiveConstant : 0 < proposedConstant) :
    ∃ dimensionMinusOne : ℕ, 0 < dimensionMinusOne ∧ ∀ᶠ sampleCount : ℕ in atTop,
      (sampleCount : ℝ) * (harmonicExample dimensionMinusOne).finalRisk 0
        (FreshDesign.harmonic (slowEig dimensionMinusOne) (1 / slowEig dimensionMinusOne))
        sampleCount < proposedConstant * (dimensionMinusOne + 1 : ℝ) * (dimensionMinusOne + 1 : ℝ) :=
  no_uniform_polynomial_lower proposedConstant positiveConstant

/-- K.4, equation (40). Feature 1, true coefficient 1, initial weight 0.
The training label is 1+noise. The initial gradient is already too large. -/
theorem initialGradientExceedsPrintedRadius {labelNoise : ℝ} (smallNoise : |labelNoise| ≤ 1/100) :
    (1 : ℝ) * |labelNoise| + 1^2 * (|(1 + labelNoise) - 1| +
      √(1^2 / (2*1)) * |1 + labelNoise|) < |0 - (1 + labelNoise)| :=
  printed_K4 smallNoise

/-- Section 3. A step on the parameter uses the observed label. Subtract
the true coefficient first and the same affine step uses the label noise. -/
theorem updateOfCenteredWeights {dimension : ℕ}
    (features currentWeights trueWeights : Vec dimension) (labelNoise learningRate : ℝ) :
    act (sampleStep features (features ⬝ᵥ trueWeights + labelNoise) learningRate)
      currentWeights - trueWeights =
    act (sampleStep features labelNoise learningRate) (currentWeights - trueWeights) :=
  centered_sample_step features currentWeights trueWeights labelNoise learningRate

end
end PaperCounterexamples.MultiEpochSGD
