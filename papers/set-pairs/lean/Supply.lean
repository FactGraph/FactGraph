import Anchor

/-!
Large supports contain many full edges. A single exceptional set of bounded size
suffices to describe the possible obstruction.
-/

open Finset SmallCovers
open scoped Classical
noncomputable section
namespace Exchanges
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b h r f : ℕ}
namespace Family
variable (P : Family α ι n b)


variable {A Z T Y : Finset α}

/-- Index extensions avoiding one point. -/
theorem extend_avoiding {F : Finset α} {x : α} (sub : T ⊆ A) (no : x ∉ T)
    (room : b + F.card < A.card) (small : T.card < b) :
    ∃ B : Finset α, B.card = b ∧ B ⊆ A ∧ x ∉ B ∧ T ⊆ B ∧ ∃ z ∈ B, z ∉ F := by
  have lo : A.card - 1 ≤ (A.erase x).card := by
    by_cases hx : x ∈ A
    · exact (card_erase_of_mem hx).ge
    rw [erase_eq_of_notMem hx]
    exact Nat.sub_le _ _
  obtain ⟨B,sB,BA,size⟩ := exists_subsuperset_card_eq
    (show T ⊆ A.erase x from fun u h => mem_erase.mpr ⟨fun e => no (e ▸ h),sub h⟩)
    (show T.card ≤ b-1 by omega) (by omega)
  have size' := card_union_le B F
  obtain ⟨z,hz,nz⟩ := exists_mem_notMem_of_card_lt_card
    (show (B ∪ F).card < (A.erase x).card by omega)
  have sb : insert z B ⊆ A.erase x := insert_subset hz BA
  simp only [mem_union,not_or] at nz
  exact ⟨insert z B, by rw [card_insert_of_notMem nz.1]; omega,
    sb.trans (erase_subset _ _), fun h => (mem_erase.mp (sb h)).1 rfl,
    sB.trans (subset_insert _ _), z, mem_insert_self _ _,nz.2⟩

/-- Off the exceptional set Z, a missing part of any edge has size at
most b. Two different b-sets in it would both have to be the same B i. -/
theorem missing (hb : 2 ≤ b) (pre : P.present A Z) (i : ι)
    {a : α} (ha : a ∈ A \ P.E i) (good : a ∉ Z) : (A \ P.E i).card ≤ b := by
  by_contra! big
  have one : ∀ V : Finset α, V.card = b → V ⊆ A \ P.E i → a ∈ V → P.B i = V := by
    intro V size sub hv
    obtain ⟨j,eq,_⟩ := pre V size (sub.trans sdiff_subset) ⟨a,hv,good⟩
    have h : i = j := by
      by_contra ne
      obtain ⟨u,hi,hj⟩ := not_disjoint_iff.mp (P.meet i j ne)
      rw [eq] at hj
      exact (mem_sdiff.mp (sub hj)).2 hi
    exact h.symm ▸ eq
  obtain ⟨V,av,sub,size⟩ := exists_subsuperset_card_eq (singleton_subset_iff.mpr ha)
    (show ({a} : Finset α).card ≤ b by rw [card_singleton]; omega) big.le
  obtain ⟨z,hz,nz⟩ := exists_mem_notMem_of_card_lt_card (size.trans_lt big)
  obtain ⟨V',av',sub',size'⟩ := exists_subsuperset_card_eq
    (show ({a,z} : Finset α) ⊆ A \ P.E i from insert_subset ha (singleton_subset_iff.mpr hz))
    (show ({a,z} : Finset α).card ≤ b by
      have := card_insert_le a ({z} : Finset α)
      rw [card_singleton] at this
      omega) big.le
  have h := one V size sub (singleton_subset_iff.mp av)
  have h' := one V' size' sub' (av' (mem_insert_self _ _))
  exact nz (by rw [← h,h']; apply av'; simp)

/-- An index with full support avoiding the specified set off U. -/
def clean (A Y T : Finset α) := ∃ i, T ⊆ P.B i ∧ P.S i = A ∧ i ∉ P.flawed Y

theorem supply [Fintype α] (pre : P.present A Z) (large : r < A.card)
    (sub : T ⊆ A) (small : T.card < b) {y : α} (good : y ∈ T)
    (out : y ∉ Z ∪ P.busy Y r) : P.clean A Y T := by
  have off : y ∉ P.busy Y r := fun h => out (mem_union_right _ h)
  have le : b + (P.burden Y y).card ≤ r :=
    le_of_not_gt fun h => off (mem_filter.mpr ⟨mem_univ _,h⟩)
  obtain ⟨x,_,nx⟩ := exists_mem_notMem_of_card_lt_card (show T.card < A.card by omega)
  obtain ⟨B,size,sB,_,st,z,hz,nz⟩ := extend_avoiding sub nx (lt_of_le_of_lt le large) small
  obtain ⟨i,eq,si⟩ := pre B size sB ⟨y,st good,fun h => out (mem_union_left _ h)⟩
  rw [← eq] at st hz
  have ok : i ∉ P.flawed Y :=
    fun bad => nz (mem_biUnion.mpr ⟨i,mem_filter.mpr ⟨bad,st good⟩,hz⟩)
  exact ⟨i,st,si (P.intact ok).1,ok⟩

/-- A bounded number of flaws lets us extend *any* small set, including
one confined to Z. We can simultaneously avoid a prescribed point. -/
theorem freely (pre : P.present A Z)
    (room : b + (Z.card + b*(P.flawed Y).card) < A.card)
    (sub : T ⊆ A) (small : T.card < b) {x : α} (out : x ∉ T) :
    ∃ i, T ⊆ P.B i ∧ x ∉ P.B i ∧ P.S i = A ∧ i ∉ P.flawed Y := by
  let F := (P.flawed Y).biUnion P.B
  have bound : F.card ≤ b*(P.flawed Y).card := by
    apply card_biUnion_le.trans
    simp [P.size,mul_comm b]
  have c := card_union_le Z F
  obtain ⟨B,size,sB,nx,st,z,hz,nz⟩ := extend_avoiding sub out
    (show b + (Z ∪ F).card < A.card by omega) small
  obtain ⟨i,eq,si⟩ := pre B size sB ⟨z,hz,fun h => nz (mem_union_left _ h)⟩
  rw [← eq] at st hz nx
  have ok : i ∉ P.flawed Y :=
    fun bad => nz (mem_union_right _ (mem_biUnion.mpr ⟨i,bad,hz⟩))
  exact ⟨i,st,nx,si (P.intact ok).1,ok⟩

/-- One last exchange supplies even the short sides entirely inside Z. -/
theorem finish (hb : 2 ≤ b) (pre : P.present A Z)
    (room : b + (Z.card + b*(P.flawed Y).card) < A.card) : P.present A ∅ := by
  intro V size sub _
  obtain ⟨x,hx⟩ := card_pos.mp (show 0 < V.card by omega)
  have lt := card_erase_lt_of_mem hx
  obtain ⟨i,vi,nx,si,ok⟩ := P.freely pre room ((erase_subset x V).trans sub)
    (by omega) (notMem_erase x V)
  have cmp : (V.erase x).card < (P.B i).card := by rw [P.size]; omega
  obtain ⟨z,hz,nz⟩ := exists_mem_notMem_of_card_lt_card cmp
  have eq : V.erase x = (P.B i).erase z := by
    apply eq_of_subset_of_card_le
    · intro y hy
      exact mem_erase.mpr ⟨fun e => nz (e ▸ hy),vi hy⟩
    rw [card_erase_of_mem hx,card_erase_of_mem hz,P.size,size]
  have full := (P.intact ok).1
  obtain ⟨j,hj⟩ := P.new_entry full hz (si.symm ▸ sub hx) (fun h => nx (mem_of_mem_erase h))
  refine ⟨j,?_,fun t => (P.same_space full hz hj t).trans si⟩
  rw [hj,replaceOne,←eq,insert_erase hx]

def errors (b f : ℕ) := b*(b*f) + 2*b*b*f

/-- Select a common support and a small exception set. -/
theorem recover [Fintype α] (hb : 2 ≤ b) (few : (P.flawed Y).card ≤ f*r)
    (many : 2*r.choose b + f*r < Fintype.card ι)
    (hr : errors b f + 2*b ≤ r) :
    ∃ A Z, r < A.card ∧ (Z ∪ P.busy Y r).card ≤ errors b f ∧ P.present A Z := by
  obtain ⟨i,ok,big,u,hu,deg⟩ := P.anchor few many
  have cost := (P.burden_le Y u).trans (Nat.mul_le_mul_left _ deg)
  have high := P.busy_le few (by omega) (by omega)
  have bound := (card_union_le _ _).trans (Nat.add_le_add cost high)
  refine ⟨P.S i,P.burden Y u,big,bound,P.almost_all hb ok hu ?_⟩
  unfold errors at hr
  omega

end Family
end Exchanges
