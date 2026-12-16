import CornerReplace

/-!
Only three starting choices survive the bounds on total cost,
even if the final units earn four cuts each.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Gap

def start (L b : ℕ) := (L+6)*h L*b + 8*h L
def earned (L b : ℕ) := L*h L*b
def initial (L : ℕ) := (L+1)*h L

def Wins (L b : ℕ) (l : List ℕ) (r : ℕ) : Prop :=
  start L b + bill l + 2*debt (initial L) l + r ≤ 4800511 ∧
  2*4800511 < 3*(earned L b+reward l) + r

variable {L b r : ℕ} {t : List ℕ}

theorem between (hb : 2 ≤ b) (win : Wins L b t r) : 13 ≤ L ∧ L ≤ 17 := by
  obtain ⟨cost,gain⟩ := win
  have bt : bill t ≤ 4800511 := by omega
  constructor
  · by_contra! low
    have a : 3*earned L b ≤ 2*start L b := by
      unfold earned start
      have q := Nat.mul_le_mul_right b
        (Nat.mul_le_mul_right (h L) (show 3*L ≤ 2*(L+6) by omega))
      simp only [Nat.mul_assoc] at q ⊢
      omega
    have q := bounded_reward 17 t (small t bt)
    rw [split_bill] at cost
    omega
  · by_contra! big
    have m : 2^17 ≤ h L := Nat.pow_le_pow_right (by decide) (by omega)
    have a : 24 * 2^17 * 2 ≤ (L+6)*h L*b :=
      Nat.mul_le_mul (Nat.mul_le_mul (by omega) m) hb
    norm_num at a
    unfold start at cost
    omega

theorem fewer (lo : 13 ≤ L) (win : Wins L b t r) :
    ∃ (b' r' : ℕ) (u : List ℕ), b ≤ b' ∧ (∀ i ∈ u, i < L) ∧ Wins L b' u r' := by
  obtain ⟨cost,gain⟩ := win
  obtain ⟨a,s,u,hu,ec,er,ed⟩ :=
    replace L lo t (small t (by omega)) (initial L) (initial L) le_rfl le_rfl
  refine ⟨b+a,r+s,u,Nat.le_add_right _ _,hu,?_⟩
  unfold Wins start earned
  unfold start at cost
  unfold earned at gain
  rw [Nat.mul_add _ b,Nat.mul_add _ b]
  omega

theorem three (lo : 13 ≤ L) (hi : L ≤ 17)
    (sm : ∀ i ∈ t, i < L) (win : Wins L b t r) :
    (L=13 ∧ (b=58 ∨ b=59)) ∨ (L=14 ∧ b=26) := by
  obtain ⟨cost,gain⟩ := win
  have cap := bounded_reward (L-1) t (fun i a => Nat.le_sub_one_of_lt (sm i a))
  have low := minimum (initial L) t
  have total : start L b + 12*units t + 2*initial L + r ≤ 4800511 := by omega
  have raw : start L b + 14*units t + reward t + r ≤ 4800511 := by
    rw [split_bill] at cost
    omega
  clear cost low sm
  interval_cases L <;>
    norm_num [start,initial,earned,h] at cap gain total raw ⊢ <;> omega

end Gap

end Joined.Corner
