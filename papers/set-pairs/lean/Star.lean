import Exchange

/-!
Most short sides form a complete system locally if there are few missing swaps.
-/

open Finset
open scoped Classical

noncomputable section
namespace Exchanges
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b : ℕ}

namespace Family

variable (P : Family α ι n b) {i j : ι} {u v w : α}

def star (u : α) : Finset ι := univ.filter fun i => u ∈ P.B i

theorem in_star : i ∈ P.star u ↔ u ∈ P.B i := by simp [star]

def bad (u : α) := (P.star u).filter fun i => P.gaps i ≠ ∅

def losses (u : α) := ∑ i ∈ P.star u, (P.gaps i).card

theorem bad_size (u : α) : (P.bad u).card ≤ P.losses u := by
  have sub : P.bad u ⊆ P.star u := filter_subset _ _
  calc
    _ = ∑ _ ∈ P.bad u, 1 := by simp
    _ ≤ ∑ i ∈ P.bad u, (P.gaps i).card := by
      apply sum_le_sum
      intro i hi
      exact card_pos.mpr (nonempty_iff_ne_empty.mpr (mem_filter.mp hi).2)
    _ ≤ _ := sum_le_sum_of_subset sub

theorem new_entry (full : P.gaps i = ∅) (hv : v ∈ P.B i)
    (hw : w ∈ P.S i) (no : w ∉ (P.B i).erase v) :
    ∃ j, P.B j = replaceOne (P.B i) v w := by
  by_cases h : w = v
  · subst w
    exact ⟨i, (insert_erase hv).symm⟩
  exact P.exchange (by simp [full]) hv hw fun hB => no (mem_erase.mpr ⟨h,hB⟩)

/-- A full side forces all its coordinates to occur at any neighbour. -/
theorem expand (full : P.gaps i = ∅) (hv : v ∈ P.B i)
    (h : (P.B i).erase v ⊆ P.B j) : P.S i ⊆ P.S j := by
  intro x hx
  by_cases inside : x ∈ P.B j
  · exact P.sub_B j inside
  obtain ⟨l, hl⟩ := P.new_entry full hv hx (fun he => inside (h he))
  have ne : j ≠ l := by
    intro eq
    exact inside (by rw [eq, hl]; exact mem_insert_self _ _)
  obtain ⟨y, hy, hs, no⟩ := P.cross ne
  rw [hl] at hy
  have eq := (mem_insert.mp hy).resolve_right (fun he => no (h he))
  exact eq ▸ hs

theorem same_space (full : P.gaps i = ∅) (hv : v ∈ P.B i)
    (hj : P.B j = replaceOne (P.B i) v w)
    (good : P.gaps j = ∅) : P.S j = P.S i := by
  have wj : w ∈ P.B j := by rw [hj]; exact mem_insert_self _ _
  apply Subset.antisymm
  · apply P.expand good wj
    intro x hx
    rw [hj] at hx
    obtain ⟨ne, inn⟩ := mem_erase.mp hx
    exact mem_of_mem_erase ((mem_insert.mp inn).resolve_left ne)
  · apply P.expand full hv
    rw [hj]
    exact subset_insert _ _

def threshold (b L : ℕ) := b * L + b + L

/-- Avoid all short sides with a gap through u, and also all missing
replacements at i. A spare coordinate lets us stay in the full sides. -/
theorem fresh {L : ℕ} (hi : u ∈ P.B i) (few : P.losses u ≤ L)
    (big : threshold b L < (P.S i).card) :
    ∃ w ∈ P.S i, w ∉ P.B i ∧ (∀ j ∈ P.bad u, w ∉ P.B j) ∧
        ∀ v, (v,w) ∉ P.gaps i := by
  let F := (P.bad u).biUnion P.B
  have cost : F.card ≤ b * L := by
    apply card_biUnion_le.trans
    simp only [P.size, sum_const, smul_eq_mul]
    rw [mul_comm]
    exact Nat.mul_le_mul_left _ ((P.bad_size u).trans few)
  have gaps : (P.gaps i).card ≤ L :=
    le_trans (single_le_sum (f := fun j => (P.gaps j).card)
      (fun _ _ => Nat.zero_le _) (P.in_star.mpr hi)) few
  have total : ((F ∪ P.B i) ∪ (P.gaps i).image Prod.snd).card ≤ threshold b L :=
    (card_union_le _ _).trans (Nat.add_le_add
      ((card_union_le _ _).trans (Nat.add_le_add cost (P.size i).le))
      (card_image_le.trans gaps))
  obtain ⟨w, hw, avoid⟩ := exists_mem_notMem_of_card_lt_card (lt_of_le_of_lt total big)
  simp only [mem_union, mem_biUnion, mem_image, not_or, F] at avoid
  refine ⟨w, hw, avoid.1.2, ?_, ?_⟩
  · exact fun j hj h => avoid.1.1 ⟨j,hj,h⟩
  · exact fun v h => avoid.2 ⟨(v,w),h,rfl⟩

theorem first_full {L : ℕ} (hb : 2 ≤ b) (hu : u ∈ P.U)
    (few : P.losses u ≤ L)
    (big : ∀ i ∈ P.star u, threshold b L < (P.S i).card) :
    ∃ i, u ∈ P.B i ∧ P.gaps i = ∅ := by
  obtain ⟨i,_,hi⟩ := mem_biUnion.mp hu
  obtain ⟨w, hw, no, clean, ok⟩ := P.fresh hi few (big i (P.in_star.mpr hi))
  obtain ⟨v,hv,ne⟩ := exists_mem_notMem_of_card_lt_card
    (show ({u} : Finset α).card < (P.B i).card by rw [card_singleton,P.size]; omega)
  obtain ⟨j,hj⟩ := P.exchange (ok v) hv hw no
  have uj : u ∈ P.B j := by
    rw [hj]
    exact mem_insert_of_mem (mem_erase.mpr ⟨Ne.symm (mt mem_singleton.mpr ne), hi⟩)
  have wj : w ∈ P.B j := by rw [hj]; exact mem_insert_self _ _
  exact ⟨j,uj,by
    by_contra h
    exact clean j (mem_filter.mpr ⟨P.in_star.mpr uj,h⟩) wj⟩

/-- Walk between short sides through u and w, swapping one point at a time. -/
theorem through (T : Finset α) (size : T.card = b) (inS : T ⊆ P.S i) (hu : u ∈ T)
    (hw : w ∈ T) (avoid : ∀ j ∈ P.bad u, w ∉ P.B j)
    (hi : u ∈ P.B i) (full : P.gaps i = ∅) :
    ∃ j, P.B j = T ∧ P.S j = P.S i ∧ P.gaps j = ∅ := by
  let J := univ.filter fun j =>
    u ∈ P.B j ∧ P.S j = P.S i ∧ P.gaps j = ∅
  have init : i ∈ J := mem_filter.mpr ⟨mem_univ _, hi, rfl, full⟩
  obtain ⟨j, hj, least⟩ := exists_min_image J (fun j => (P.B j \ T).card) ⟨i,init⟩
  obtain ⟨uj, eq, ok⟩ := (mem_filter.mp hj).2
  refine ⟨j,?_,eq,ok⟩
  by_contra ne
  have not_le : ¬ P.B j ⊆ T := fun sub => ne (eq_of_subset_of_card_le sub (by rw [size,P.size]))
  obtain ⟨v,hv,no⟩ := not_subset.mp not_le
  have add : ∃ x ∈ T, x ∉ P.B j ∧ (x = w ∨ w ∈ P.B j) := by
    by_cases h : w ∈ P.B j
    · have nsub : ¬ T ⊆ P.B j :=
        fun sub => ne (eq_of_subset_of_card_le sub (by rw [size,P.size])).symm
      obtain ⟨x,hx,nx⟩ := not_subset.mp nsub
      exact ⟨x,hx,nx,Or.inr h⟩
    exact ⟨w,hw,h,Or.inl rfl⟩
  obtain ⟨x,hx,nx,win⟩ := add
  have xs : x ∈ P.S j := eq.symm ▸ inS hx
  obtain ⟨l, hl⟩ := P.exchange (by simp [ok]) hv xs nx
  have ul : u ∈ P.B l := by
    rw [hl]
    exact mem_insert_of_mem (mem_erase.mpr ⟨fun h => no (h ▸ hu), uj⟩)
  have wl : w ∈ P.B l := by
    rw [hl]
    rcases win with rfl | h
    · exact mem_insert_self _ _
    · exact mem_insert_of_mem (mem_erase.mpr ⟨fun e => no (e ▸ hw), h⟩)
  have good : P.gaps l = ∅ := by
    by_contra fail
    exact avoid l (mem_filter.mpr ⟨P.in_star.mpr ul,fail⟩) wl
  have mem : l ∈ J := mem_filter.mpr ⟨mem_univ _, ul, (P.same_space ok hv hl good).trans eq, good⟩
  have step : P.B l \ T ⊆ (P.B j \ T).erase v := by
    intro y hy
    rw [hl] at hy
    obtain ⟨h, noT⟩ := mem_sdiff.mp hy
    obtain ⟨n, z⟩ := mem_erase.mp ((mem_insert.mp h).resolve_left (fun e => noT (e ▸ hx)))
    exact mem_erase.mpr ⟨n,mem_sdiff.mpr ⟨z,noT⟩⟩
  exact (not_lt_of_ge (least _ mem)) ((card_le_card step).trans_lt
    (card_erase_lt_of_mem (mem_sdiff.mpr ⟨hv,no⟩)))

/-- The full sides in this star supply all b-sets through u within S i.
A final step can land on a side with missing exchanges. -/
theorem contains (T : Finset α) (size : T.card = b) (inS : T ⊆ P.S i) (hu : u ∈ T)
    (hw : w ∈ P.S i) (avoid : ∀ j ∈ P.bad u, w ∉ P.B j)
    (hi : u ∈ P.B i) (full : P.gaps i = ∅) (hb : 2 ≤ b) :
    ∃ j, P.B j = T ∧ (P.gaps j = ∅ → P.S j = P.S i) := by
  by_cases h : w ∈ T
  · obtain ⟨j,hj,eq,_⟩ := P.through T size inS hu h avoid hi full
    exact ⟨j,hj,fun _ => eq⟩
  obtain ⟨v,hv,ne⟩ := exists_mem_notMem_of_card_lt_card
    (show ({u} : Finset α).card < T.card by rw [card_singleton,size]; omega)
  have vu : v ≠ u := mt mem_singleton.mpr ne
  let T' := insert w (T.erase v)
  have notin : w ∉ T.erase v := fun he => h (mem_of_mem_erase he)
  have sc : T'.card = b := by
    rw [show T' = insert w (T.erase v) from rfl, card_insert_of_notMem notin,
      card_erase_add_one hv, size]
  have sub : T' ⊆ P.S i := insert_subset hw ((erase_subset _ _).trans inS)
  have u' : u ∈ T' := mem_insert_of_mem (mem_erase.mpr ⟨vu.symm,hu⟩)
  have w' : w ∈ T' := mem_insert_self _ _
  obtain ⟨j,hj,eq,good⟩ := P.through T' sc sub u' w' avoid hi full
  have wj : w ∈ P.B j := hj.symm ▸ w'
  have ve : v ∈ P.S j := eq.symm ▸ inS hv
  have er : (P.B j).erase w = T.erase v := by rw [hj]; exact erase_insert notin
  obtain ⟨l,hl⟩ := P.new_entry good wj ve (by rw [er]; simp)
  refine ⟨l,?_,fun ok => (P.same_space good wj hl ok).trans eq⟩
  rw [hl,replaceOne,er,insert_erase hv]

end Family
end Exchanges
