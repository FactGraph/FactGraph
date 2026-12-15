import Retention
import Mathlib.Data.Nat.Choose.Bounds
import Mathlib.Data.Nat.Sqrt

/-!
A sufficient threshold, with deliberately loose constants. Only the
existence of a uniform threshold for each b matters here.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
open Family Growth
variable {n b r f : ℕ}

def padding (b : ℕ) := 2^(b+1)*scale b
def divisor (b : ℕ) := Nat.sqrt (7*padding b) + 1
def rate (b : ℕ) := (L b+2)*(2*(2*divisor b)*(b+1))
def floorSize (b : ℕ) :=
  let f := rate b
  let e := errors b f
  2*(b+1) + f + e + 2*b + (b + (e + b*((L b+1)*limit b e + (b+1))))

def sphereCutoff (b : ℕ) := cutoff b + divisor b * floorSize b

private theorem volume (hb : 2 ≤ b) (hn : cutoff b ≤ n) (tall : 2*(b+1) ≤ n) :
    n^(b+1) ≤ padding b * lower n b := by
  have peak := (parameters (show 1 ≤ b by omega) (initial hn)).2.2.2
  have nonzero : 1 ≤ b^b := Nat.one_le_pow _ _ (by omega)
  calc
    _ ≤ (2*(n-(b+1)))^(b+1) := Nat.pow_le_pow_left (by omega) _
    _ = 2^(b+1)*(n-(b+1))^(b+1) := mul_pow _ _ _
    _ ≤ 2^(b+1)*(scale b * lower n b) :=
      Nat.mul_le_mul_left _ ((Nat.le_mul_of_pos_left _ nonzero).trans peak)
    _ = _ := by unfold padding; rw [mul_assoc]

private theorem abundant (hb : 2 ≤ b) (hn : cutoff b ≤ n) (tall : 2*(b+1) ≤ r)
    (low : divisor b*r ≤ n) (small : f ≤ r) :
    2*n*(b+1) + (n+b)*(2*r.choose b + f*r) < lower n b := by
  have q : 1 ≤ divisor b := Nat.succ_pos _
  have rn : r ≤ n := (Nat.le_mul_of_pos_left _ q).trans low
  have rp : 0 < r := by omega
  have high := volume hb hn (tall.trans rn)
  have small' : r ≤ r^b := by simpa using Nat.pow_le_pow_right rp (show 1 ≤ b by omega)
  have low' : f*r ≤ r^b := by
    apply (Nat.mul_le_mul_right r small).trans
    rw [← sq]
    exact Nat.pow_le_pow_right rp hb
  have fraction : 7*(n*r^b) < lower n b := by
    by_contra! bad
    have one : 7*padding b < (divisor b)^b :=
      (Nat.lt_succ_sqrt' _).trans_le (Nat.pow_le_pow_right q hb)
    have strict : padding b*(7*(n*r^b)) < n^(b+1) := by
      calc
        _ = n*((7*padding b)*r^b) := by ring
        _ < n*((divisor b)^b*r^b) := Nat.mul_lt_mul_of_pos_left
          (Nat.mul_lt_mul_of_pos_right one (pow_pos rp _)) (by omega)
        _ ≤ n^(b+1) := by
          rw [← mul_pow,pow_succ']
          exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_left low _)
    exact (not_le_of_gt strict) (high.trans (Nat.mul_le_mul_left _ bad))
  apply lt_of_le_of_lt _ fraction
  calc
    _ ≤ n*r^b + (2*n)*(3*r^b) := by
      have := Nat.choose_le_pow r b
      apply Nat.add_le_add
      · rw [show 2*n*(b+1) = n*(2*(b+1)) by ring]
        exact Nat.mul_le_mul_left _ (tall.trans small')
      exact Nat.mul_le_mul (by omega) (by omega)
    _ = _ := by ring

theorem eventual (hb : 2 ≤ b) (hn : sphereCutoff b ≤ n) :
    Room n b (n / divisor b) (rate b) := by
  unfold sphereCutoff at hn
  let q := divisor b
  let r := n / q
  have pos : 0 < q := Nat.succ_pos _
  have low : q*r ≤ n := Nat.mul_div_le n q
  have hr : floorSize b ≤ r := (Nat.le_div_iff_mul_le pos).mpr (by
    rw [mul_comm]; exact (Nat.le_add_left _ _).trans hn)
  have rem : n % q + q*r = n := Nat.mod_add_div n q
  have upper : n ≤ 2*q*r := by
    have large : 1 ≤ r := by unfold floorSize at hr; dsimp only at hr; omega
    have := Nat.le_mul_of_pos_right q large
    have := Nat.mod_lt n pos
    rw [mul_assoc]
    omega
  have base : cutoff b ≤ n := (Nat.le_add_right _ _).trans hn
  change Room n b r (rate b)
  unfold floorSize at hr
  dsimp only at hr
  refine ⟨base,abundant hb base (by omega) low (by omega),?_,by omega,by omega⟩
  calc
    _ ≤ (L b+2)*(2*(2*q*r)*(b+1)) := by gcongr
    _ = rate b*r := by unfold rate q; ring

private theorem count_two (m : ℕ) :
    lower m 2 = core m 2 + (m+2)/3 * ((core m 2)*((core m 2)-1)/2) := by
  rw [lower, floor_max, Nat.choose_two_right]
  rfl

private theorem size_two : divisor 2 = 55 := by
  have lo : 54 ≤ Nat.sqrt (7*padding 2) := Nat.le_sqrt.mpr (by decide)
  have hi : Nat.sqrt (7*padding 2) < 55 := Nat.sqrt_lt.mpr (by decide)
  unfold divisor
  omega

/-- Evaluate the numerical examples without enumerating the whole range
in the definition of `bound`. The two cutoffs answer different questions. -/
theorem count_example : lower 40000 2 = 4741274118520 :=
  (count_two 40000).trans (by decide)

private theorem direct (b : ℕ) (hb : 1 ≤ b) :
    sphereCutoff b =
      let q := divisor b
      let f := (L b+2)*(2*(2*q)*(b+1))
      let e := errors b f
      let x := (e+2*(b-1))/b
      let h := e * (x * ((e+2*(b-1)-x).choose (b-1)))
      cutoff b + q * (2*(b+1) + f + e + 2*b + (b + (e + b*((L b+1)*h + (b+1))))) := by
  unfold sphereCutoff floorSize rate limit
  dsimp only
  rw [floor_max, Nat.sub_add_cancel hb]

theorem strict_example : sphereCutoff 2 = 9255182096249861932675384390 := by
  refine (direct 2 (by decide)).trans ?_
  simp only [size_two, show 2 - 1 = (1 : ℕ) by decide, Nat.choose_one_right]
  decide

end Chart
end Exchanges
