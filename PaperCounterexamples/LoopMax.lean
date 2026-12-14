import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! A binary suffix position after a successful extension gate, with fresh
independent verification draws. Each law gives the probability of token A.
The other token has the complementary probability. -/
namespace PaperCounterexamples.LoopMax

def accept (p q : ℚ) := min 1 (p / q)
def residualA (p q : ℚ) :=
  max (p-q) 0 / (max (p-q) 0 + max ((1-p)-(1-q)) 0)

/-- Subprobability masses a and b arriving at the final verifier. If p = q
and both entries have positive support, rejection has zero mass. -/
def verify (a b p q : ℚ) :=
  let x := a * accept p q
  let y := b * accept (1-p) (1-q)
  x + (a+b-x-y)*residualA p q

def suffix (q s p keptLaw : ℚ) :=
  let a := q * accept s q
  let b := (1-q) * accept (1-s) (1-q)
  let c := (1-a-b) * residualA s q
  verify a b p keptLaw + verify c (1-a-b-c) p s

theorem suffixMass :
    (3/4:ℚ)*accept (1/2) (3/4) = 1/2 ∧
    (1/4:ℚ)*accept (1/2) (1/4) = 1/4 ∧ residualA (1/2) (3/4) = 0 := by
  norm_num [accept, residualA, min_def, max_def]

/-- Choosing the final law by the origin of the token changes the marginal. -/
theorem byOrigin : suffix (3/4) (1/2) (1/2) (3/4) = 1/3 := by
  norm_num [suffix, verify, accept, residualA, min_def, max_def]

theorem discrepancy : suffix (3/4) (1/2) (1/2) (3/4) ≠ 1/2 := by
  rw [byOrigin]
  norm_num

/-- The released code assigns s to both paths through the suffix. -/
theorem commonLaw : suffix (3/4) (1/2) (1/2) (1/2) = 1/2 := by
  norm_num [suffix, verify, accept, residualA, min_def, max_def]

theorem addMass (a b c d p q : ℚ) :
    verify a b p q + verify c d p q = verify (a+c) (b+d) p q := by
  unfold verify
  ring

end PaperCounterexamples.LoopMax
