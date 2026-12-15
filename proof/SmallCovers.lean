import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Perm
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
A finite bound on the ground set needed to retain transversal number at least b+1.
We count orders directly, following the permutation proof of Bollobás's inequality.
-/

open Finset

noncomputable section
namespace SmallCovers

variable {α : Type} [Fintype α] [DecidableEq α]

abbrev Order (α : Type) [Fintype α] := α ≃ Fin (Fintype.card α)

def early (R B : Finset α) (o : Order α) : Prop :=
  ∀ x ∈ B, ∀ y ∈ R, y ∉ B → o x < o y

theorem first (R : Finset α) (o : Order α) (b : ℕ) (le : b ≤ R.card) :
    ∃ S ∈ R.powersetCard b, early R S o := by
  induction b generalizing R with
  | zero => exact ⟨∅, mem_powersetCard.mpr ⟨empty_subset _, rfl⟩, by simp [early]⟩
  | succ b ih =>
    obtain ⟨a, ha, least⟩ := exists_min_image R o (card_pos.mp (by omega))
    obtain ⟨S, hs, before⟩ := ih (R.erase a) (by rw [card_erase_of_mem ha]; omega)
    obtain ⟨sub, size⟩ := mem_powersetCard.mp hs
    have no : a ∉ S := fun h => notMem_erase _ _ (sub h)
    refine ⟨insert a S, mem_powersetCard.mpr
      ⟨insert_subset ha (sub.trans (erase_subset _ _)), by rw [card_insert_of_notMem no, size]⟩, ?_⟩
    intro x hx y hy hn
    have ne : y ≠ a := fun h => hn (mem_insert.mpr (Or.inl h))
    rcases mem_insert.mp hx with rfl | hx
    · exact lt_of_le_of_ne (least _ hy) (fun h => ne (o.injective h.symm))
    · exact before x hx y (mem_erase.mpr ⟨ne,hy⟩) (fun h => hn (mem_insert_of_mem h))

omit [Fintype α] in
private theorem card_part {R A : Finset α} (h : A ⊆ R) :
    Fintype.card {x : ↥R // x.val ∈ A} = A.card := by
  let equiv : {x : ↥R // x.val ∈ A} ≃ ↥A :=
    ⟨fun x => ⟨x.val.val, x.property⟩, fun y => ⟨⟨y.val, h y.property⟩, y.property⟩,
      fun _ => rfl, fun _ => rfl⟩
  exact (Fintype.card_congr equiv).trans (Fintype.card_coe A)

omit [Fintype α] in
/-- A relabelling carrying one subset to another while preserving R. -/
private theorem relabel {R A B : Finset α} (ha : A ⊆ R) (hb : B ⊆ R)
    (he : A.card = B.card) : ∃ τ : Equiv.Perm α,
    ∀ x ∈ R, τ x ∈ R ∧ (τ x ∈ B ↔ x ∈ A) := by
  let p := fun x : ↥R => x.val ∈ A
  let q := fun x : ↥R => x.val ∈ B
  have h : Fintype.card (Subtype p) = Fintype.card (Subtype q) :=
    (card_part ha).trans (he.trans (card_part hb).symm)
  let inside := Fintype.equivOfCardEq h
  let outside : {x // ¬p x} ≃ {x // ¬q x} := Fintype.equivOfCardEq (by
    rw [Fintype.card_subtype_compl, Fintype.card_subtype_compl, h])
  let perm := Equiv.subtypeCongr inside outside
  let τ := Equiv.Perm.subtypeCongr perm (Equiv.refl {x // x ∉ R})
  refine ⟨τ, ?_⟩
  intro x hx
  let z : ↥R := ⟨x,hx⟩
  have eq : τ x = (perm z).val := Equiv.Perm.subtypeCongr.left_apply _ _ hx
  rw [eq]
  refine ⟨(perm z).property, ?_⟩
  change q (perm z) ↔ p z
  by_cases hz : p z
  · have hv : perm z = (inside ⟨z,hz⟩).val := by
      exact congrArg (fun v => (Equiv.sumCompl q) (Equiv.sumCongr inside outside v))
        (Equiv.sumCompl_symm_apply_of_pos hz)
    rw [hv]
    exact iff_of_true (inside ⟨z,hz⟩).property hz
  · have hv : perm z = (outside ⟨z,hz⟩).val := by
      exact congrArg (fun v => (Equiv.sumCompl q) (Equiv.sumCongr inside outside v))
        (Equiv.sumCompl_symm_apply_of_neg hz)
    rw [hv]
    exact iff_of_false (outside ⟨z,hz⟩).property hz

def orders (R B : Finset α) : Finset (Order α) := by
  classical
  exact univ.filter (early R B)

theorem order_mem (R B : Finset α) (o : Order α) : o ∈ orders R B ↔ early R B o := by
  classical
  simp [orders]

private theorem swap_bound {R A B : Finset α} (ha : A ⊆ R) (hb : B ⊆ R)
    (he : A.card = B.card) : (orders R A).card ≤ (orders R B).card := by
  obtain ⟨τ, ht⟩ := relabel hb ha he.symm
  refine card_le_card_of_injOn (fun o => τ.trans o) ?_ ?_
  · intro o ho
    apply (order_mem R B _).mpr
    intro x hx y hy hn
    apply (order_mem R A o).mp ho (τ x) ((ht x (hb hx)).2.mpr hx)
      (τ y) (ht y hy).1
    exact fun h => hn ((ht y hy).2.mp h)
  · intro a _ b _ eq
    apply Equiv.ext
    intro x
    obtain ⟨y,rfl⟩ := τ.surjective x
    exact congrArg (fun p : Order α => p y) eq

/-- In at least one in (|R| choose |B|) orders the members of B come first within R. -/
theorem order_bound {R B : Finset α} (hb : B ⊆ R) :
    Fintype.card (Order α) ≤ R.card.choose B.card * (orders R B).card := by
  classical
  let selections := R.powersetCard B.card
  have cover : univ ⊆ selections.biUnion (orders R) := by
    intro o _
    obtain ⟨S, hs, good⟩ := first R o B.card (card_le_card hb)
    exact mem_biUnion.mpr ⟨S, hs, (order_mem R S o).mpr good⟩
  rw [← card_univ]
  refine (card_le_card cover).trans (card_biUnion_le.trans ?_)
  calc
    _ ≤ ∑ _ ∈ selections, (orders R B).card := by
      apply sum_le_sum
      intro A ha
      obtain ⟨sub, h⟩ := mem_powersetCard.mp ha
      exact swap_bound sub hb h
    _ = _ := by simp [selections, card_powersetCard]

/-- P_k(N), where b = k−1. -/
def bound (N b : ℕ) : ℕ := (range (N+1)).sup fun x => x * (N-x).choose b

theorem term {N b x : ℕ} (le : x ≤ N) : x * (N-x).choose b ≤ bound N b :=
  le_sup (f := fun x => x * (N-x).choose b) (mem_range.mpr (Nat.lt_succ_of_le le))


variable {ι : Type} [Fintype ι] {n b : ℕ}

private theorem order_cost {S B : Finset α} (small : S.card ≤ n) (hb : B.card = b)
    (U : Finset α) :
    Fintype.card (Order α) * ((S \ U).card + b) ≤
      (orders ((S ∩ U) ∪ B) B).card * bound (n+2*b) b := by
  let x := (S \ U).card
  let R := (S ∩ U) ∪ B
  have sum : x + (S ∩ U).card = S.card := card_sdiff_add_card_inter S U
  have union : R.card ≤ (S ∩ U).card + B.card := card_union_le _ _
  have price : R.card.choose b * (x+b) ≤ bound (n+2*b) b := by
    rw [Nat.mul_comm]
    refine (Nat.mul_le_mul_left _ (Nat.choose_le_choose b ?_)).trans (term (by omega))
    omega
  have ho := order_bound (show B ⊆ R from subset_union_right)
  rw [hb, Nat.mul_comm] at ho
  exact (Nat.mul_le_mul_right (x+b) ho).trans (by
    rw [Nat.mul_assoc]
    exact Nat.mul_le_mul_left _ price)

/-- For pairwise cross-intersecting pairs (Eᵢ, Bᵢ) with disjoint partners,
bound the union of the first sides. -/
theorem ground (E B : ι → Finset α)
    (small : ∀ i, (E i).card ≤ n) (right : ∀ i, (B i).card = b)
    (miss : ∀ i, Disjoint (E i) (B i))
    (meet : ∀ i j, i ≠ j → ¬ Disjoint (E i) (B j)) :
    (univ.biUnion E).card ≤ bound (n+2*b) b := by
  classical
  let U := univ.biUnion B
  let R := fun i => (E i ∩ U) ∪ B i
  let good := fun i => orders (R i) (B i)
  have cost : (univ.biUnion E).card ≤ ∑ i, ((E i \ U).card + b) := by
    have sub : univ.biUnion E ⊆ (univ.biUnion (fun i => E i \ U)) ∪ U := by
      intro a ha
      obtain ⟨i,_,hi⟩ := mem_biUnion.mp ha
      by_cases hu : a ∈ U
      · exact mem_union_right _ hu
      · exact mem_union_left _ (mem_biUnion.mpr
          ⟨i, mem_univ _, mem_sdiff.mpr ⟨hi,hu⟩⟩)
    rw [sum_add_distrib]
    have hU : U.card ≤ ∑ _i : ι, b := by
      refine card_biUnion_le.trans ?_
      exact sum_le_sum fun i _ => (right i).le
    exact (card_le_card sub).trans ((card_union_le _ _).trans
      (Nat.add_le_add card_biUnion_le hU))
  have cross (i j : ι) (hne : i ≠ j) :
      ∃ x ∈ B j, x ∈ R i ∧ x ∉ B i := by
    obtain ⟨x, he, hb⟩ := not_disjoint_iff.mp (meet i j hne)
    have hu : x ∈ U := mem_biUnion.mpr ⟨j, mem_univ _, hb⟩
    exact ⟨x,hb,mem_union_left _ (mem_inter.mpr ⟨he,hu⟩),disjoint_left.mp (miss i) he⟩
  have dis : (↑(univ : Finset ι) : Set ι).PairwiseDisjoint good := by
    intro i _ j _ ne
    obtain ⟨x,xj,xi,noI⟩ := cross i j ne
    obtain ⟨y,yi,yj,noJ⟩ := cross j i ne.symm
    apply disjoint_left.mpr
    intro o hoi hoj
    have before := (order_mem (R i) (B i) o).mp hoi y yi x xi noI
    have after := (order_mem (R j) (B j) o).mp hoj x xj y yj noJ
    exact (not_lt_of_ge before.le) after
  have all : (∑ i, (good i).card) ≤ Fintype.card (Order α) := by
    rw [← card_biUnion dis]
    exact card_le_univ _
  have pos : 0 < Fintype.card (Order α) :=
    Fintype.card_pos_iff.mpr ⟨Fintype.equivFin α⟩
  refine cost.trans (Nat.le_of_mul_le_mul_left ?_ pos)
  rw [Finset.mul_sum]
  refine le_trans ?_ (Nat.mul_le_mul_right _ all)
  rw [Finset.sum_mul]
  exact sum_le_sum fun i _ => order_cost (small i) (right i) U

/-- Deleting any b indices leaves at least one intact edge. -/
def robust (b : ℕ) (F : Finset (Finset α)) : Prop :=
  ∀ S : Finset α, S.card ≤ b → ∃ e ∈ F, Disjoint e S

/-- A small subfamily retains tolerance to any b deletions. -/
theorem compress (F : Finset (Finset α)) (small : ∀ e ∈ F, e.card ≤ n)
    (nonempty : ∀ e ∈ F, e.Nonempty) (covers : robust b F) :
    ∃ U : Finset α, U.card ≤ bound (n+2*b) b ∧
      ∀ S : Finset α, S.card ≤ b → ∃ e ∈ F, e ⊆ U ∧ Disjoint e S := by
  classical
  let choices := F.powerset.filter (robust b)
  have start : F ∈ choices := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _), covers⟩
  obtain ⟨G, good, least⟩ := exists_min_image choices card ⟨F, start⟩
  have sub := mem_powerset.mp (mem_filter.mp good).1
  have saved : robust b G := (mem_filter.mp good).2
  let E := fun e : ↥G => e.val
  have cert (i : ↥G) : ∃ B : Finset α, B.card = b ∧ Disjoint (E i) B ∧
      ∀ j : ↥G, j ≠ i → ¬ Disjoint (E j) B := by
    have lost : ¬robust b (G.erase i.val) := by
      intro h
      have he : G.erase i.val ∈ choices := mem_filter.mpr
        ⟨mem_powerset.mpr ((erase_subset _ _).trans sub), h⟩
      exact (not_le_of_gt (card_erase_lt_of_mem i.property)) (least _ he)
    unfold robust at lost
    push Not at lost
    obtain ⟨B, le, hits⟩ := lost
    have only (S : Finset α) (hb : B ⊆ S) (hs : S.card ≤ b) : Disjoint (E i) S := by
      obtain ⟨e, he, dis⟩ := saved S hs
      by_cases eq : e = i.val
      · rw [eq] at dis
        exact dis
      exact (hits e (mem_erase.mpr ⟨eq, he⟩) (Disjoint.mono_right hb dis)).elim
    have size : B.card = b := by
      by_contra hn
      obtain ⟨x,hx⟩ := nonempty _ (sub i.property)
      have grow : (insert x B).card ≤ b := (card_insert_le _ _).trans (by omega)
      exact disjoint_left.mp (only _ (subset_insert _ _) grow) hx (mem_insert_self _ _)
    exact ⟨B, size, only B (Subset.refl _) le, fun j hn =>
      hits j.val (mem_erase.mpr ⟨fun he => hn (Subtype.ext he), j.property⟩)⟩
  let B := fun i => Classical.choose (cert i)
  have hB := fun i => Classical.choose_spec (cert i)
  refine ⟨univ.biUnion E, ground E B (fun i => small _ (sub i.property))
    (fun i => (hB i).1) (fun i => (hB i).2.1) (fun i j ne => (hB j).2.2 i ne), ?_⟩
  intro S le
  obtain ⟨e, he, dis⟩ := saved S le
  exact ⟨e, sub he, fun x hx => mem_biUnion.mpr ⟨⟨e,he⟩, mem_univ _, hx⟩, dis⟩

end SmallCovers
