import Formal.AnytimeProjectionRisk
import Formal.AnytimeRiskLower
namespace Recurrent.Anytime.Gaussian
noncomputable section
open Real MeasureTheory ProbabilityTheory Filter Finset
open scoped InnerProductSpace BigOperators NNReal ENNReal Topology
def unitNoise : Noise (gaussianReal 0 1) where
  sqInt:=memLp_id_gaussianReal' _ (by simp)
  centered:=by simp
  variance:=1
  second:=Recurrent.MultiEpoch.gaussian_second

def rankTwoSignal (eigenvalue : ℝ) (coordinate : ℕ) := if coordinate=0 then (Real.sqrt eigenvalue)⁻¹ else 0
/-- Actual online SGD on R² with X ~ N(0,x I₂) and independent standard normal label noise.
N varies together with the covariance to test a uniform, finite-horizon constant. -/
theorem rank_two_gaussian_counterexample (boundConstant : ℝ) :
    ∀ᶠ windowStart : ℕ in atTop, let windowLength:=32*windowStart
      let eigenvalue:=2*cutScale windowLength
      headTest eigenvalue (1/2) (1/4) windowLength ∧ (1/2:ℝ)*(2*eigenvalue) ≤ 1/2 ∧
        boundConstant/(windowLength:ℝ) < projectionRisk (twoLam eigenvalue) (rankTwoSignal eigenvalue) (powerRate (1/2) (1/4)) (gaussianReal 0 1) 1 windowStart windowLength 2 := by
  filter_upwards [rank_two_lower boundConstant,eventually_gt_atTop 0] with windowStart lowerBoundFacts positiveStart
  -- Keep the ratio of window lengths fixed while changing the covariance with the horizon.
  let windowLength:=32*windowStart
  let eigenvalue:=2*cutScale windowLength
  let spectrum:=twoLam eigenvalue
  let signal:=rankTwoSignal eigenvalue
  let initialMoments:=firstMoment eigenvalue
  let rateSchedule:=powerRate (1/2) (1/4)
  have longWindow:1<windowLength:=by dsimp [windowLength];omega
  have longWindowReal:(1:ℝ)<windowLength:=by exact_mod_cast longWindow
  have positiveEigenvalue:0<eigenvalue:=by dsimp only [eigenvalue,cutScale];exact mul_pos (by norm_num) (div_pos (log_pos longWindowReal) (rpow_pos_of_pos (by linarith) _))
  have nonnegativeSpectrum (coordinate):0 ≤ spectrum coordinate:=by dsimp [spectrum,twoLam];split_ifs <;> positivity
  have nonnegativeMoment (coordinate):0 ≤ initialMoments coordinate:=by dsimp [initialMoments,firstMoment];split_ifs <;> positivity
  have squaredSignal : (fun coordinate=>signal coordinate^2)=initialMoments:=by
    funext coordinate;by_cases coordinateCase:coordinate=0 <;> simp [signal,initialMoments,rankTwoSignal,firstMoment,coordinateCase,inv_pow,sq_sqrt positiveEigenvalue.le]
  -- Only two coordinates are present, so truncation leaves the spectrum, moments and energy unchanged.
  have spectrumTruncation:trunc 2 spectrum=spectrum:=by funext coordinate;by_cases coordinateCase:coordinate<2 <;> simp [trunc,coordinateCase,spectrum,twoLam]
  have momentTruncation:trunc 2 initialMoments=initialMoments:=by
    funext coordinate;by_cases coordinateCase:coordinate<2
    · simp [trunc,coordinateCase]
    · simp [trunc,coordinateCase,initialMoments,firstMoment,show coordinate≠0 by omega]
  have energyTruncation:trunc 2 (fun coordinate=>spectrum coordinate*initialMoments coordinate)=fun coordinate=>spectrum coordinate*initialMoments coordinate:=by
    funext coordinate;by_cases coordinateCase:coordinate<2 <;> simp [trunc,coordinateCase,spectrum,twoLam]
  have summableSpectrum:Summable spectrum := spectrumTruncation ▸ trunc_summable spectrum 2
  have summableEnergy:Summable (fun coordinate=>spectrum coordinate*initialMoments coordinate) := energyTruncation ▸ trunc_summable (fun coordinate=>spectrum coordinate*initialMoments coordinate) 2
  have traceBound:(1/2:ℝ)*(∑' coordinate,spectrum coordinate) ≤ 1/2:=lowerBoundFacts.2.1
  have energyIsOne:energyInf spectrum initialMoments=1:=lowerBoundFacts.2.2.1
  have summableSignalEnergy : Summable (fun coordinate=>spectrum coordinate*(signal coordinate)^2) := by change Summable (fun coordinate=>spectrum coordinate*((fun coordinateIndex=>signal coordinateIndex^2) coordinate));rw [squaredSignal];exact summableEnergy
  -- Identify the infinite-coordinate formula with the actual two-dimensional Gaussian SGD risk.
  have riskIdentity:=projection_risk_eq spectrum signal unitNoise (by norm_num : (0:ℝ)<1/2) (by norm_num : (0:ℝ)<1/4) (by norm_num) nonnegativeSpectrum summableSpectrum summableSignalEnergy traceBound (by rw [squaredSignal];exact energyIsOne.le) positiveStart longWindow 2
  rw [spectrumTruncation,squaredSignal,momentTruncation] at riskIdentity
  let coordinateRisk:=fun coordinate=>crossRisk (decay (spectrum coordinate) rateSchedule) (fun timeStep=>stepsInf spectrum initialMoments rateSchedule 1 timeStep coordinate) (spectrum coordinate) windowStart windowLength
  have summableRisk:Summable coordinateRisk := (unequal_countable spectrum initialMoments (by norm_num : (0:ℝ)<1/2) (by norm_num : (0:ℝ)<1/4) (by norm_num) (by norm_num) nonnegativeSpectrum nonnegativeMoment summableSpectrum summableEnergy traceBound energyIsOne.le positiveStart longWindow).1
  have nonnegativeRisk (coordinate):0 ≤ coordinateRisk coordinate := (coordinate_envelopes spectrum initialMoments (by norm_num : (0:ℝ)<1/2) (by norm_num : (0:ℝ)<1/4) (by norm_num) (by norm_num) nonnegativeSpectrum nonnegativeMoment summableSpectrum summableEnergy traceBound energyIsOne.le positiveStart (show 0<windowLength by omega) coordinate).1
  -- All coordinate risks are nonnegative. One coordinate already exceeds the proposed rate.
  have firstRiskBelowTotal:coordinateRisk 0 ≤ ∑' coordinate,coordinateRisk coordinate:=by simpa using summableRisk.sum_le_tsum ({0}:Finset ℕ) (fun coordinateIndex _=>nonnegativeRisk coordinateIndex)
  have totalTrace:(∑' coordinate,spectrum coordinate)=2*eigenvalue:=by
    rw [tsum_eq_sum (s:=range 2) (fun coordinate nonnegativeMoment=>by dsimp [spectrum,twoLam];rw [if_neg (by simpa using nonnegativeMoment)])]
    simp [Finset.sum_range_succ,spectrum,twoLam];ring
  rw [totalTrace] at traceBound
  exact ⟨lowerBoundFacts.1,traceBound,(lowerBoundFacts.2.2.2.trans_le firstRiskBelowTotal).trans_eq riskIdentity.symm⟩
end
end Recurrent.Anytime.Gaussian
