import Ledger

/-!
One point incident with few flaws is enough to recover almost every
short side on a large set. No estimate on the diameter of an exchange
graph is needed.
-/

open Finset SmallCovers
open scoped Classical
noncomputable section
namespace Exchanges
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b h r f : ℕ}
namespace Family
variable (P : Family α ι n b)


variable {Y A Z : Finset α}

def faultsAt (Y : Finset α) (u : α) :=
  (P.flawed Y).filter fun i => u ∈ P.B i

def burden (Y : Finset α) (u : α) := (P.faultsAt Y u).biUnion P.B

theorem burden_le (Y : Finset α) (u : α) :
    (P.burden Y u).card ≤ b*(P.faultsAt Y u).card := by
  apply card_biUnion_le.trans
  simp [P.size, mul_comm b]

theorem fault_degrees (Y J : Finset α) :
    ∑ u ∈ J, (P.faultsAt Y u).card ≤ b*(P.flawed Y).card := by
  calc
    _ = ∑ u ∈ J, ∑ i ∈ P.flawed Y, if u ∈ P.B i then 1 else 0 := by
      simp [faultsAt]
    _ ≤ ∑ _ ∈ P.flawed Y, b := by
      rw [sum_comm]
      apply sum_le_sum
      intro i _
      rw [← sum_filter, sum_const, smul_eq_mul, mul_one]
      apply le_trans _ (P.size i).le
      exact card_le_card fun _ h => (mem_filter.mp h).2
    _ = _ := by simp [mul_comm b]

/-- There are few points where even the union of incident bad sides
could prevent a single free extension. -/
def busy [Fintype α] (Y : Finset α) (r : ℕ) :=
  univ.filter fun u => r < b + (P.burden Y u).card

theorem busy_le [Fintype α] (few : (P.flawed Y).card ≤ f*r) (room : 2*b ≤ r)
    (hr : 0 < r) : (P.busy Y r).card ≤ 2*b*b*f := by
  have total := (P.fault_degrees Y (P.busy Y r)).trans (Nat.mul_le_mul_left _ few)
  apply Nat.le_of_mul_le_mul_right _ hr
  calc
    _ = ∑ _ ∈ P.busy Y r, r := by simp
    _ ≤ ∑ u ∈ P.busy Y r, 2*b*(P.faultsAt Y u).card := by
      apply sum_le_sum
      intro u hu
      have := (mem_filter.mp hu).2
      have := P.burden_le Y u
      rw [mul_assoc]
      omega
    _ ≤ _ := by
      rw [← mul_sum]
      refine (Nat.mul_le_mul_left _ total).trans ?_
      exact le_of_eq (by ring)

theorem subsets_le (I : Finset ι) (T : Finset α) (sub : ∀ i ∈ I, P.B i ⊆ T) :
    I.card ≤ T.card.choose b := by
  rw [← card_powersetCard, ← card_image_of_injective I P.unique]
  apply card_le_card
  intro s h
  obtain ⟨i,hi,rfl⟩ := mem_image.mp h
  exact mem_powersetCard.mpr ⟨sub _ hi, P.size i⟩

theorem anchor [Fintype α] (few : (P.flawed Y).card ≤ f*r)
    (many : 2*r.choose b + f*r < Fintype.card ι) :
    ∃ i ∉ P.flawed Y, r < (P.S i).card ∧
      ∃ u ∈ P.B i, (P.faultsAt Y u).card ≤ b*f := by
  let J := univ.filter fun u => b*f < (P.faultsAt Y u).card
  have card : J.card ≤ r := by
    by_cases e : J.Nonempty
    · have gt : J.card * (b*f) < b*(f*r) := by
        rw [← smul_eq_mul, ← sum_const]
        exact (sum_lt_sum_of_nonempty e (fun _ h => (mem_filter.mp h).2)).trans_le
          ((P.fault_degrees Y J).trans (Nat.mul_le_mul_left _ few))
      rw [mul_comm J.card, ← mul_assoc] at gt
      exact (lt_of_mul_lt_mul_left' gt).le
    simp [not_nonempty_iff_eq_empty.mp e]
  let F := univ.filter fun i => P.B i ⊆ J
  have ff : F.card ≤ r.choose b :=
    (P.subsets_le F J fun _ h => (mem_filter.mp h).2).trans (Nat.choose_le_choose _ card)
  let G := univ.filter fun i => (P.S i).card ≤ r
  have gg : G.card ≤ r.choose b := P.small_supports r
  have tot := card_union_le (G ∪ F) (P.flawed Y)
  have tot' := card_union_le G F
  obtain ⟨i,_,ok⟩ := exists_mem_notMem_of_card_lt_card
    (show (G ∪ F ∪ P.flawed Y).card < (univ : Finset ι).card by rw [card_univ]; omega)
  simp only [mem_union,G,F,mem_filter,mem_univ,true_and,not_or,not_le] at ok
  obtain ⟨u,hu,nu⟩ := not_subset.mp ok.1.2
  exact ⟨i,ok.2,ok.1.1,u,hu,le_of_not_gt fun h => nu (mem_filter.mpr ⟨mem_univ _,h⟩)⟩

/-- Every b-set using at least one point outside Z occurs.
If it has no gaps, its support is exactly A. -/
def present (A Z : Finset α) : Prop := ∀ T : Finset α, T.card = b → T ⊆ A →
  (∃ y ∈ T, y ∉ Z) → ∃ j, P.B j = T ∧ (P.gaps j = ∅ → P.S j = A)

theorem almost_all (hb : 2 ≤ b) {i : ι} {u : α} (hi : i ∉ P.flawed Y)
    (hu : u ∈ P.B i) (room : (P.burden Y u).card < (P.S i).card) :
    P.present (P.S i) (P.burden Y u) := by
  obtain ⟨w,hw,out⟩ := exists_mem_notMem_of_card_lt_card room
  have clean : ∀ j ∈ P.bad u, w ∉ P.B j := by
    intro j hj m
    obtain ⟨ju,jg⟩ := mem_filter.mp hj
    exact out (mem_biUnion.mpr ⟨j,mem_filter.mpr
      ⟨mem_filter.mpr ⟨mem_univ _, Or.inl jg⟩, P.in_star.mp ju⟩,m⟩)
  rintro T size sub ⟨y,hy,outY⟩
  by_cases inside : u ∈ T
  · exact P.contains T size sub inside hw clean hu (P.intact hi).1 hb
  obtain ⟨v,hv,ne⟩ := exists_mem_notMem_of_card_lt_card
    (show ({y} : Finset α).card < T.card by rw [card_singleton,size]; omega)
  have vy : v ≠ y := mt mem_singleton.mpr ne
  let T' := insert u (T.erase v)
  have no : u ∉ T.erase v := fun h => inside (mem_of_mem_erase h)
  have size' : T'.card = b := by
    rw [show T' = insert u (T.erase v) from rfl, card_insert_of_notMem no,
      card_erase_add_one hv, size]
  have sub' : T' ⊆ P.S i := insert_subset (P.sub_B i hu) ((erase_subset _ _).trans sub)
  obtain ⟨j,hj,same⟩ := P.contains T' size' sub' (mem_insert_self _ _)
    hw clean hu (P.intact hi).1 hb
  have uj : u ∈ P.B j := by rw [hj]; exact mem_insert_self _ _
  have yj : y ∈ P.B j := by rw [hj]; exact mem_insert_of_mem (mem_erase.mpr ⟨vy.symm,hy⟩)
  have good : P.gaps j = ∅ :=
    (P.intact (show j ∉ P.flawed Y from fun bad =>
      outY (mem_biUnion.mpr ⟨j,mem_filter.mpr ⟨bad,uj⟩,yj⟩))).1
  have vs : v ∈ P.S j := (same good).symm ▸ sub hv
  have er : (P.B j).erase u = T.erase v := by rw [hj]; exact erase_insert no
  obtain ⟨l,hl⟩ := P.new_entry good uj vs (by rw [er]; simp)
  refine ⟨l,?_,fun ok => (P.same_space good uj hl ok).trans (same good)⟩
  rw [hl,replaceOne,er,insert_erase hv]

end Family
end Exchanges
