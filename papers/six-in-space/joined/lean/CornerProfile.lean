import CornerTail

/-!
Record how often the four largest surviving levels occur.
The smaller levels earn at most nine per unit of mass.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Gap

theorem profile {L : ℕ} (top : L ≤ 14) (t : List ℕ) (sm : ∀ i ∈ t, i < L) :
    ∃ x y z w : ℕ,
      (w=0 ∨ L=14) ∧
      1024*x + 2048*y + 4096*z + 8192*w ≤ units t ∧
      reward t ≤ 9*units t + 1024*x + 4096*y + 12288*z + 32768*w ∧
      26624*y + 57344*z + 122880*w ≤ large 11 t ∧
      57344*z + 122880*w ≤ large 12 t ∧
      122880*w ≤ large 13 t := by
  induction t with
  | nil => exact ⟨0,0,0,0,by simp [units,reward,large]⟩
  | cons i t ih =>
    rw [List.forall_mem_cons] at sm
    obtain ⟨x,y,z,w,hw,hu,hr,h11,h12,h13⟩ := ih sm.2
    cases i with
    | zero => exact ⟨x,y,z,w,hw,hu,hr,h11,h12,h13⟩
    | succ i =>
      by_cases a : i+1 ≤ 9
      · have bound := Nat.mul_le_mul_right (2^(i+1)) a
        refine ⟨x,y,z,w,hw,?_⟩
        simp only [units,reward,large]
        omega
      have alt : i=9 ∨ i=10 ∨ i=11 ∨ i=12 := by omega
      rcases alt with rfl|rfl|rfl|rfl
      · refine ⟨x+1,y,z,w,hw,?_⟩
        norm_num [large,units,reward]
        omega
      · refine ⟨x,y+1,z,w,hw,?_⟩
        norm_num [large,units,reward]
        omega
      · refine ⟨x,y,z+1,w,hw,?_⟩
        norm_num [large,units,reward]
        omega
      · refine ⟨x,y,z,w+1,Or.inr (by omega),?_⟩
        norm_num [large,units,reward]
        omega

end Gap

end Joined.Corner
