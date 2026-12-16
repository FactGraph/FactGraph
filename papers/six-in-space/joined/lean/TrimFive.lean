import TrimBound
import BatchThreshold

/-!
At level thirteen, the preceding group's batches cover long
distances. Coming from above deals with the last part of each gap.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Trim
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b d K u : ℕ}

theorem rate (b : ℕ) :
    depth b 13 = 77824*b+147456 ∧
    score b 13 + 4096*72 = 5*(77824*b+147456) + 4096*b := by
  have e := balance (by decide : 0 < 13) b
  rw [cost_eq (by decide)]
  norm_num [cost,H,Joined.loss] at e ⊢
  omega

set_option maxRecDepth 8192 in
theorem costs : ∀ i : Fin 48, loss 13 i ≤ 429 ∧
    3*89*loss 13 i + 3665 ≤ 69632 + 4*(264*(i.val-1)) := by
  decide

theorem from_above (big : 89 ≤ b) (sz : K + d = 77824*b+147456) (few : d ≤ 12308) :
    5*K+3665 ≤ needed (K-1) := by
  let u := (d+263)/264
  have small : u ≤ 47 := by unfold u; omega
  have cap : d ≤ 3*(b-1)*u := by
    have g := Nat.mul_le_mul_right u (show 264 ≤ 3*(b-1) by omega)
    unfold u at *
    omega
  have bd : 264*(u-1) ≤ d := by unfold u; omega
  have q : loss 13 u ≤ 429 ∧ 3*89*loss 13 u + 3665 ≤ 69632 + 4*(264*(u-1)) :=
    costs ⟨u,by omega⟩
  have g := Nat.mul_le_mul_left (3*(b-89)) q.1
  rw [mul_assoc] at g
  have high := (rate b).2
  have low := trim_bound (by omega : 2 ≤ b) (by decide : 0 < 13)
    (show u ≤ 2^13 by omega) cap (sz.trans (rate b).1.symm) (by omega)
  have eq : 3*b*loss 13 u = 3*89*loss 13 u + 3*((b-89)*loss 13 u) := by
    rw [← mul_assoc 3 (b-89),← add_mul,← mul_add,Nat.add_sub_of_le big]
  rw [eq] at low
  omega

theorem from_below (big : 89 ≤ b) (sz : K+d = 77824*b+147456)
    (pd : 12308 < d) (cap : d ≤ 77824) :
    5*K < needed (K-1) := by
  have h := Batch.thirteen (K:=K) (b:=b-1) (r:=77824-d) (by omega) (by omega)
  have close : 77824-d ≤ Batch.gain 8193 (77824-d)+20 := by unfold Batch.gain; omega
  omega

theorem beyond (bound : 6995968 ≤ K) : 5*K < needed (K-1) := by
  let b := (K-147456)/77824+1
  let d := 77824-(K-147456)%77824
  have big : 89 ≤ b := by unfold b; omega
  have sz : K+d = 77824*b+147456 := by unfold b d; omega
  rcases le_or_gt d 12308 with few|many
  · have := from_above big sz few
    omega
  exact from_below big sz many (by unfold d; omega)

theorem last_shortfall :
    Batch.top 7307263 11+19 = 5*7307263 ∧
    5*7307263 + 3665 ≤ needed (7307263-1) :=
  ⟨Batch.last_gap.1, from_above (b:=92) (d:=1) (by decide) (by decide) (by decide)⟩

end Joined.Trim
