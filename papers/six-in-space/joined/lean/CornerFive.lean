import CornerDepth

/-!
A bound on the extra groups needed between two successive level-13
examples. Only the final two divisions need separate cases.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {j r c d K b : ℕ}

def Certificate (j c : ℕ) :=
  ∀ r : ℕ, 3*j*r ≤ 3*(j+14)*bonus j r+c

theorem advance (h : Certificate j c)
    (step : (j+15)*c + 42*((j+15)*2^(j+1)-1) ≤ (j+14)*d + (j+13)) :
    Certificate (j+1) d := by
  intro r
  rw [bonus_step]
  let a := (j+15)*2^(j+1)
  let t := r/a
  let s := r%a
  have p : 0 < a := by unfold a; positivity
  have eq : t*a+s=r := Nat.div_add_mod' _ _
  have cut : s ≤ (j+15)*2^(j+1)-1 := Nat.le_sub_one_of_lt (Nat.mod_lt _ p)
  have low : 3*(j+1)*s ≤ 3*(j+1+14)*bonus j s + d := by
    by_contra! bad
    have mul := Nat.mul_le_mul_left (j+14) (Nat.succ_le_of_lt bad)
    have use := Nat.mul_le_mul_left (j+15) (h s)
    nlinarith only [mul,use,step,cut]
  change 3*(j+1)*r ≤ 3*(j+1+14)*(t*((j+1)*2^(j+1)) + bonus j s)+d
  rw [← eq]
  unfold a
  nlinarith only [low]

theorem nine : Certificate 9 47167 := by
  have a : Certificate 0 0 := by intro r; simp
  have b := advance (d:=87) a (by decide)
  have c := advance (d:=269) b (by decide)
  have d := advance (d:=640) c (by decide)
  have e := advance (d:=1386) d (by decide)
  have f := advance (d:=2879) e (by decide)
  have g := advance (d:=5857) f (by decide)
  have i := advance (d:=11792) g (by decide)
  have k := advance (d:=23615) i (by decide)
  exact advance k (by decide)

theorem remainder (h : r < 77824) : 2*r ≤ 3*bonus 12 r + 57397 := by
  have u := bonus_step 11 r
  have v := bonus_step 10 r
  have w := bonus_step 9 (r % 51200)
  have y := nine ((r % 51200) % 24576)
  have z := advance (d:=94093) nine (by decide) r
  norm_num at u v w y z
  rcases lt_or_ge r 51200 with l|l
  · rw [Nat.mod_eq_of_lt (show r < 106496 by omega)] at u
    rw [Nat.mod_eq_of_lt l] at v
    omega
  rw [Nat.mod_eq_of_lt (show r < 106496 by omega)] at u
  rcases lt_or_ge (r%51200) 24576 with t|t <;> omega

theorem cost_thirteen (b : ℕ) : startCost 12 b = 77824*b+245736 := by
  rw [startCost,cost,show H (12+1) = 4096 by decide,show bump 12 = 98280 by decide]
  ring

theorem mass_thirteen : mass (12+1) = 53248 := by decide

theorem thirteen (hb : 2 ≤ b) (sz : K = 77824*b + 245736 + r) :
    3*K+3*(53248*b+90114+bonus 12 r) ≤ needed (K-1) := by
  have sz' : K = startCost 12 b+r := by rw [cost_thirteen,sz]
  have a := priced hb (by omega : 0 < K) sz'
  rw [mass_thirteen,show credit 12 = 90114 by decide,
    Nat.mul_comm b 53248] at a
  exact a

theorem full : 5*4448232+54 ≤ needed (4448232-1) := by
  have a := thirteen (b:=54) (r:=0) (K:=4448232) (by decide) (by decide)
  omega

theorem omit_eight : 5*4442112+1536 ≤ needed (4442112-1) := by
  have a := general (K:=4442112) (b:=54) (m:=8) (j:=12) (r:=0)
    (by decide) (by decide) (by decide) (by decide) (.inr rfl)
  rw [show mass (12+1) = 53248 by decide,show credit 12 = 90114 by decide,
    show credit 8 = 3586 by decide,bonus_empty] at a
  omega

theorem permanent (lo : 5537768 ≤ K) : 5*K < needed (K-1) := by
  let b := (K-245736)/77824
  let r := (K-245736)%77824
  have e := thirteen (b:=b) (r:=r) (K:=K) (by unfold b; omega) (by unfold r b; omega)
  have m := remainder (r:=r) (by unfold r; omega)
  unfold b r at e
  unfold r at m
  omega

end Joined.Corner
