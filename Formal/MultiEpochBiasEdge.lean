import Formal.MultiEpochNoiseless
import Mathlib.Analysis.Complex.ExponentialBounds
namespace Recurrent.MultiEpoch
noncomputable section
open Real Filter Asymptotics
open scoped Asymptotics Topology

/-- This bias is independent of the label-noise variance. The feature is an IID zero
or one and eta=1 is an endpoint of the allowed interval. -/
def bernBiasGap (n : ℕ) := noiselessOpt 1 n-biasEach (1/2) (-1) 1 1 n

theorem bern_bias_gap_value (n : ℕ) :
    bernBiasGap n=(1/4:ℝ)*(1/2:ℝ)^n*(1-(1/2:ℝ)^n) := by
  rw [bernBiasGap,noiseless_at_one one_ne_zero];unfold biasEach
  norm_num only [one_mul,one_sub_div,one_pow,neg_one_sq]
  have e : (1:ℝ)-1/2=1/2:=by norm_num
  have num : 2*1*n=n+n:=by omega
  rw [num,pow_add];ring

/-- The printed K=1 estimate G.3 cannot cover the full globally admissible eta interval.
This refutes extrapolation to fixed eta=1, not the shrinking-step regime in G.1. -/
theorem bern_bias_not_G3 : ¬ ((fun sampleCount : ℕ=>bernBiasGap sampleCount) =O[atTop]
    fun sampleCount=>(sampleCount:ℝ)*exp (-(sampleCount:ℝ))) := by
  -- At step one the all-zero dataset is the only source of bias.
  let allZeroProbability:=fun sampleCount : ℕ=>(1/2:ℝ)^sampleCount
  have lower : allZeroProbability =O[atTop] (fun sampleCount=>bernBiasGap sampleCount) := by
    refine isBigO_iff.mpr ⟨8,(eventually_ge_atTop 1).mono (fun sampleCount nonemptySample=>?_)⟩
    have probabilityAtMostHalf : allZeroProbability sampleCount ≤ 1/2:=by
      simpa only [pow_one] using pow_le_pow_of_le_one (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num : (1/2:ℝ) ≤ 1) nonemptySample
    have nonnegativeProbability:0 ≤ allZeroProbability sampleCount:=by dsimp [allZeroProbability];positivity
    have nonnegativeGap:0 ≤ bernBiasGap sampleCount:=by rw [bern_bias_gap_value];change 0 ≤ (1/4:ℝ)*allZeroProbability sampleCount*(1-allZeroProbability sampleCount);exact mul_nonneg (mul_nonneg (by norm_num) nonnegativeProbability) (by linarith only [probabilityAtMostHalf])
    rw [Real.norm_eq_abs,abs_of_nonneg nonnegativeProbability,Real.norm_eq_abs,abs_of_nonneg nonnegativeGap,bern_bias_gap_value]
    change allZeroProbability sampleCount ≤ 8*((1/4:ℝ)*allZeroProbability sampleCount*(1-allZeroProbability sampleCount))
    nlinarith only [mul_nonneg nonnegativeProbability (sub_nonneg.mpr probabilityAtMostHalf)]
  have fasterExponential: ‖exp (-1)‖<(1/2:ℝ):=by
    rw [Real.norm_eq_abs,abs_of_pos (exp_pos _),exp_neg,←one_div]
    exact one_div_lt_one_div_of_lt (by norm_num) exp_one_gt_two
  have powerComparison := isLittleO_pow_const_mul_const_pow_const_pow_of_norm_lt 1 fasterExponential
  have exponentialIdentity (sampleCount : ℕ) : (exp (-1))^sampleCount=exp (-(sampleCount:ℝ)) := by rw [←exp_nat_mul];congr 1;ring
  -- The proposed polynomial times exponential decays faster than the all-zero probability.
  have fasterDecay : (fun sampleCount : ℕ=>(sampleCount:ℝ)*exp (-(sampleCount:ℝ))) =o[atTop] allZeroProbability := by simpa only [pow_one,exponentialIdentity] using powerComparison
  intro claimedBound
  exact (lower.trans claimedBound).not_isLittleO (Eventually.frequently (Eventually.of_forall (fun sampleCount=>show allZeroProbability sampleCount≠0 by dsimp [allZeroProbability];positivity))) fasterDecay
end
end Recurrent.MultiEpoch
