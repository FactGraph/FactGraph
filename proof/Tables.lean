import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
Which triples could be entries in a seven-place table of common logarithms?
The results here are statements about numbers. The reader supplies the
printed digits, the rounding convention and any limit on the errors.
-/

namespace Tables

open Real Finset

/-- One unit is the last displayed decimal place. -/
noncomputable def units (x : ℝ) : ℝ := 10000000 * log x / log 10

private theorem ten : 2.30258 < log 10 ∧ log 10 < 2.30259 := by
  have est := Real.abs_log_sub_add_sum_range_le (show |(1:ℝ) / 5| < 1 by norm_num) 8
  rw [abs_of_pos (show 0 < (1:ℝ) / 5 by norm_num),
      show (1:ℝ) - 1 / 5 = 4 / 5 by norm_num] at est
  simp only [sum_range_succ, sum_range_zero] at est
  have eq : log (4 / 5) + log 10 = 3 * log 2 := by
    rw [← log_mul (by norm_num) (by norm_num), show 4 / 5 * (10:ℝ) = 2^3 by norm_num, log_pow]
    norm_num
  obtain ⟨low, high⟩ := abs_le.mp est
  norm_num at low high
  constructor <;> linarith [log_two_gt_d9, log_two_lt_d9]

/-- The exact second difference is between -1 and 0 for these spacings. -/
theorem curvature {n h : ℝ} (n0 : 10000 ≤ n) (h0 : 0 < h) (h4 : h ≤ 4) :
    -1 < units (n-h) + units (n+h) - 2 * units n ∧
    units (n-h) + units (n+h) - 2 * units n < 0 := by
  have np : 0 < n := by linarith
  have a : 0 < n-h := by linarith
  have b : 0 < n+h := by linarith
  have prod := mul_pos a b
  have den : 0 < n^2 := pow_pos np 2
  have tenpos : 0 < log 10 := by linarith [ten.1]
  let r := (n-h)*(n+h) / n^2
  have rp : 0 < r := div_pos prod den
  have r1 : r < 1 := (div_lt_one den).mpr (by nlinarith [sq_pos_of_pos h0])
  have identity : units (n-h) + units (n+h) - 2 * units n =
      10000000 * log r / log 10 := by
    dsimp [units, r]
    rw [log_div prod.ne' den.ne', log_mul a.ne' b.ne', log_pow]
    push_cast
    ring
  rw [identity]
  refine ⟨(lt_div_iff₀ tenpos).mpr ?_, div_neg_of_neg_of_pos
    (mul_neg_of_pos_of_neg (by norm_num) (log_neg rp r1)) tenpos⟩
  have est := one_sub_inv_le_log_of_pos rp
  have small : r⁻¹ < 1 + 2/10000000 := by
    dsimp [r]
    rw [inv_div]
    apply (div_lt_iff₀ prod).mpr
    nlinarith [sq_nonneg (n-10000),
      mul_nonneg (sub_nonneg.mpr h4) (show 0 ≤ 4+h by linarith)]
  linarith [ten.1]

def Rounded (x y : ℝ) : Prop := y - 1 / 2 ≤ x ∧ x ≤ y + 1 / 2

theorem triple {n h : ℝ} (n0 : 10000 ≤ n) (h0 : 0 < h) (h4 : h ≤ 4)
    {a b c : ℤ} (ha : Rounded (units (n-h)) a) (hb : Rounded (units n) b)
    (hc : Rounded (units (n+h)) c) :
    -2 ≤ a+c-2*b ∧ a+c-2*b ≤ 1 := by
  have bound := curvature n0 h0 h4
  unfold Rounded at ha hb hc
  have lo : (-3:ℝ) < ↑(a+c-2*b) := by push_cast; linarith
  have hi : (↑(a+c-2*b):ℝ) < 2 := by push_cast; linarith
  have p : (-3:ℤ) < a+c-2*b := by exact_mod_cast lo
  have q : a+c-2*b < (2:ℤ) := by exact_mod_cast hi
  omega

/-- Two terms of the series for -log(1-r) suffice for these small gaps.
The factor of ten million converts to the units printed in the book. -/
private theorem estimate {a b l u : ℝ} (r : ℝ) (ha : 0 < a) (hb : 0 < b)
    (hr : 0 < r) (hr1 : r < 1) (id : 1-r = a/b) (hl : 0 < l) (hu : 0 < u)
    (lb : l * 2.30259 < 10000000 * (r + r^2/2 - r^3/(1-r)))
    (ub : 10000000 * (r + r^2/2 + r^3/(1-r)) < u * 2.30258) :
    l < units b - units a ∧ units b - units a < u := by
  have est := Real.abs_log_sub_add_sum_range_le
    (show |r| < 1 by rw [abs_of_pos hr]; exact hr1) 2
  rw [abs_of_pos hr, id, log_div ha.ne' hb.ne', ← id] at est
  simp only [sum_range_succ, sum_range_zero] at est
  norm_num at est
  obtain ⟨low, high⟩ := abs_le.mp est
  have tenpos : 0 < log 10 := by linarith [ten.1]
  unfold units
  rw [← sub_div]
  constructor
  · apply (lt_div_iff₀ tenpos).mpr
    linarith [mul_lt_mul_of_pos_left ten.2 hl]
  · apply (div_lt_iff₀ tenpos).mpr
    linarith [mul_lt_mul_of_pos_left ten.1 hu]

/-- Tighter bounds to test questions about marks on other rows. -/
theorem fine22 : 1722.979 < units 52943 - units 52922 ∧
    units 52943 - units 52922 < 1722.988 := by
  apply estimate (21/52943) <;> norm_num

theorem fine31 : 984.476 < units 52943 - units 52931 ∧
    units 52943 - units 52931 < 984.481 := by
  apply estimate (12/52943) <;> norm_num

theorem fine42 : 82.031 < units 52943 - units 52942 ∧
    units 52943 - units 52942 < 82.032 := by
  apply estimate (1/52943) <;> norm_num

theorem fine44 : 82.029 < units 52944 - units 52943 ∧
    units 52944 - units 52943 < 82.03 := by
  apply estimate (1/52944) <;> norm_num

-- The graph uses the original wider bounds.
theorem from22 : 1722.97 < units 52943 - units 52922 ∧
    units 52943 - units 52922 < 1722.99 := by
  constructor <;> linarith [fine22]

theorem from31 : 984.47 < units 52943 - units 52931 ∧
    units 52943 - units 52931 < 984.49 := by
  constructor <;> linarith [fine31]

theorem from42 : 82 < units 52943 - units 52942 ∧
    units 52943 - units 52942 < 82.04 := by
  constructor <;> linarith [fine42]

theorem to44 : 82 < units 52944 - units 52943 ∧
    units 52944 - units 52943 < 82.04 := by
  constructor <;> linarith [fine44]

/-- A correct reading of either of two other entries rules out 8086. -/
theorem digit_conflicts :
    (Rounded (units 52922) 47236362 → ¬ Rounded (units 52943) 47238086) ∧
    (Rounded (units 52944) 47238167 → ¬ Rounded (units 52943) 47238086) := by
  unfold Rounded
  constructor
  · intro a c
    linarith [from22.2]
  · intro d c
    linarith [to44.1]

/-- The dot says that the last digit was increased. -/
theorem dot_conflict (dot : units 52931 < 47237101) :
    ¬ Rounded (units 52943) 47238086 := by
  unfold Rounded
  intro c
  linarith [from31.2]

/-- Under a one-error limit at least one of the two upper bounds holds.
If the target is wrong, the left neighbour must be right. This statement
uses the digits alone. Its hypotheses express just those implications. -/
theorem repair
    (upper : Rounded (units 52922) 47236362 ∨ Rounded (units 52944) 47238167)
    (left : ¬ Rounded (units 52943) 47238086 → Rounded (units 52942) 47238003) :
    ¬ Rounded (units 52943) 47238086 ∧ Rounded (units 52943) 47238085 := by
  have bad : ¬ Rounded (units 52943) 47238086 :=
    upper.elim digit_conflicts.1 digit_conflicts.2
  refine ⟨bad, ?_⟩
  have good := left bad
  unfold Rounded at good upper ⊢
  constructor
  · linarith [from42.1]
  · rcases upper with a | d
    · linarith [from22.2]
    · linarith [to44.1]

/-- This conclusion uses an additional observation. An undotted value at
52942, if right, bounds the true value below by the printed integer. -/
theorem undotted (left : 47238003 ≤ units 52942) : 47238085 < units 52943 := by
  linarith [from42.1]

/-- Keep the true logarithmic gaps, but forget the absolute height of
the five entries. Here t is a possible height in this reduced problem.
Only 52931 has a specified mark in this predicate. -/
def fourReadings (t : ℝ) : Prop :=
    Rounded (t - (units 52943 - units 52922)) 47236362 ∧
    Rounded (t - (units 52943 - units 52931)) 47237101 ∧
    t - (units 52943 - units 52931) < 47237101 ∧
    Rounded (t - (units 52943 - units 52942)) 47238003 ∧
    Rounded (t + (units 52944 - units 52943)) 47238167

/-- Two shifts agree with the four observed endings, the dot at 52931,
and the corrected digits at 52943. They disagree on both other marks.
The first would use up one error on the missing dot at 52942. Reading
8086 at 52943 would use a second. Neither shift claims to compute the
actual logarithm. -/
theorem hidden :
    ∃ low high : ℝ,
      fourReadings low ∧ fourReadings high ∧
      Rounded low 47238085 ∧ Rounded high 47238085 ∧
      low < 47238085 ∧ 47238085 < high ∧
      low - (units 52943 - units 52942) < 47238003 ∧
      47238003 < high - (units 52943 - units 52942) ∧
      ¬ Rounded low 47238086 ∧ ¬ Rounded high 47238086 := by
  refine ⟨47238084.99, 47238085.25, ?_⟩
  unfold fourReadings Rounded
  have a := from22
  have b := from31
  have c := from42
  have d := to44
  constructor <;> repeat' first | constructor | (intro h; linarith) | linarith

#print axioms triple
#print axioms from22
#print axioms from31
#print axioms from42
#print axioms to44
#print axioms digit_conflicts
#print axioms dot_conflict
#print axioms repair
#print axioms undotted
#print axioms hidden

end Tables
