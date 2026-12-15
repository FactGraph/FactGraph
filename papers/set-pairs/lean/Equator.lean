import Subspaces

/-!
A minimal cover of an open hemisphere cannot see only one sign on its
equator. A full-size minimal cover sees both signs in each nonzero
equatorial direction.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
variable {I α : Type} [Fintype I] [DecidableEq α] {n b d : ℕ}

variable {v : α → V I} {g y : V I} {E : Finset α}

def region (g : V I) := {z | row g z < 0}

structure Edge (v : α → V I) (g : V I) (E : Finset α) : Prop where
  cover : covers v E (region g)
  least : ∀ T ⊆ E, covers v T (region g) → E ⊆ T

theorem Edge.vanish (edge : Edge v g E) (eq : row g y = 0)
    (miss : ∀ j ∈ E, row (v j) y ≤ 0) : ∀ j ∈ E, row (v j) y = 0 := by
  intro i hi
  refine le_antisymm (miss i hi) (le_of_not_gt ?_)
  intro neg
  apply notMem_erase i E
  apply edge.least _ (erase_subset _ _) _ hi
  intro z hz
  change row g z < 0 at hz
  let t := max 0 (-row (v i) z / row (v i) y)
  have pos : 0 ≤ t := le_max_left _ _
  have stop : row (v i) (z + t • y) ≤ 0 := by
    rw [map_add,map_smul,smul_eq_mul]
    have h := (div_le_iff_of_neg neg).mp (show -row (v i) z / row (v i) y ≤ t from
      le_max_right _ _)
    linarith
  have inG : z + t • y ∈ region g := by
    change row g (z + t • y) < 0
    simpa [map_add, map_smul,eq] using hz
  obtain ⟨j,hj,yes⟩ := edge.cover _ inG
  have ne : j ≠ i := fun h => (not_lt_of_ge stop) (h ▸ yes)
  rw [map_add,map_smul,smul_eq_mul] at yes
  exact ⟨j,mem_erase.mpr ⟨ne,hj⟩,by linarith [mul_nonpos_of_nonneg_of_nonpos pos (miss j hj)]⟩

theorem Edge.spans (edge : Edge v g E) (full : E.card = Fintype.card I)
    (eq : row g y = 0) (none : ∀ i ∈ E, row (v i) y = 0) : y = 0 := by
  by_contra ne
  obtain ⟨j,hj⟩ : ∃ j, y j ≠ 0 := by
    by_contra! h
    exact ne (funext h)
  let W := LinearMap.ker (LinearMap.proj j : V I →ₗ[ℝ] ℝ)
  have proper : W ≠ ⊤ := by
    intro h
    have m : y ∈ W := h.symm ▸ Submodule.mem_top
    exact hj (LinearMap.mem_ker.mp m)
  have rank := (Submodule.finrank_lt proper).trans_eq (Module.finrank_pi ℝ)
  let G := {x : W | row g x < 0}
  have cv : Convex ℝ G := convex_halfSpace_lt ((row g).comp W.subtype).isLinear 0
  obtain ⟨T,sub,small,good⟩ := reduce_in W cv
    (show inside W v E G from fun x hx => edge.cover x hx)
  have yes : covers v T (region g) := by
    intro z hz
    let t := z j / y j
    have mem : z - t • y ∈ W := by
      change z j - t * y j = 0
      rw [show t = z j / y j from rfl,div_mul_cancel₀ _ hj,sub_self]
    have keep : (⟨z - t • y,mem⟩ : W) ∈ G := by
      change row g (z - t • y) < 0
      change row g z < 0 at hz
      simpa [map_sub, map_smul, eq] using hz
    obtain ⟨i,hi,hit⟩ := good _ keep
    change 0 < row (v i) (z - t • y) at hit
    exact ⟨i,hi,by simpa [map_sub,map_smul,none i (sub hi)] using hit⟩
  exact (not_le_of_gt (small.trans_lt rank)) (full ▸ card_le_card (edge.least T sub yes))

theorem Edge.sees (edge : Edge v g E) (full : E.card = Fintype.card I)
    (eq : row g y = 0) (ne : y ≠ 0) : ∃ i ∈ E, 0 < row (v i) y := by
  by_contra! h
  exact ne (edge.spans full eq (edge.vanish eq h))

end Chart
end Exchanges
