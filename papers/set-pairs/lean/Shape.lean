import Parameters

/-!
Equality in the ground set bound determines the entire set-pair system,
up to relabelling. A point outside the core belongs to exactly one long side.
-/

open Finset Growth
open scoped Classical
noncomputable section
namespace Exchanges.Family
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b : ℕ}

variable (P : Family α ι n b)

/-- With no missing exchanges, walk to any b-subset of this support. -/
private theorem reachable (full : ∀ j, P.gaps j = ∅) (i : ι) (T : Finset α)
    (size : T.card = b) (sub : T ⊆ P.S i) : ∃ j, P.B j = T ∧ P.S j = P.S i := by
  let J := univ.filter fun j => P.S j = P.S i
  obtain ⟨j, inJ, least⟩ := exists_min_image J (fun j => (P.B j \ T).card)
    ⟨i,mem_filter.mpr ⟨mem_univ _,rfl⟩⟩
  have eq := (mem_filter.mp inJ).2
  refine ⟨j,?_,eq⟩
  by_contra ne
  have left : ¬ P.B j ⊆ T := fun inc => ne (eq_of_subset_of_card_le inc (by rw [size,P.size]))
  have right : ¬ T ⊆ P.B j := fun inc => ne (eq_of_subset_of_card_le inc (by rw [size,P.size])).symm
  obtain ⟨v,hv,no⟩ := not_subset.mp left
  obtain ⟨w,hw,nw⟩ := not_subset.mp right
  have inside : w ∈ P.S j := eq.symm ▸ sub hw
  obtain ⟨l, hl⟩ := P.exchange (by simp [full]) hv inside nw
  have mem : l ∈ J :=
    mem_filter.mpr ⟨mem_univ _, (P.same_space (full j) hv hl (full l)).trans eq⟩
  have step : P.B l \ T ⊆ (P.B j \ T).erase v := by
    intro y hy
    rw [hl] at hy
    obtain ⟨h, noT⟩ := mem_sdiff.mp hy
    obtain ⟨n,z⟩ := mem_erase.mp ((mem_insert.mp h).resolve_left (fun e => noT (e ▸ hw)))
    exact mem_erase.mpr ⟨n,mem_sdiff.mpr ⟨z,noT⟩⟩
  exact (not_lt_of_ge (least _ mem)) ((card_le_card step).trans_lt
    (card_erase_lt_of_mem (mem_sdiff.mpr ⟨hv,no⟩)))

/-- An external short side would miss the long side opposite a completion
of its intersection with this support. -/
theorem shared_core (full : ∀ j, P.gaps j = ∅) (i : ι) : P.S i = P.U := by
  apply Subset.antisymm (union_subset inter_subset_right (P.inside i))
  intro x hx
  obtain ⟨j,_,hxj⟩ := mem_biUnion.mp hx
  have small : (P.B j ∩ P.S i).card ≤ b :=
    (card_le_card inter_subset_left).trans (P.size j).le
  obtain ⟨T,inc,sub,hT⟩ :=
    exists_subsuperset_card_eq inter_subset_right small (P.size_S i).1
  obtain ⟨l,hl,eq⟩ := P.reachable full i T hT sub
  by_cases same : l = j
  · exact sub (hl ▸ (show x ∈ P.B l by rwa [same]))
  obtain ⟨y,yj,ys,no⟩ := P.cross same
  rw [eq] at ys
  rw [hl] at no
  exact (no (inc (mem_inter.mpr ⟨yj,ys⟩))).elim

theorem all_sides (full : ∀ j, P.gaps j = ∅) (i : ι) :
    univ.image P.B = P.U.powersetCard b := by
  ext T
  simp only [mem_image, mem_univ, true_and, mem_powersetCard]
  constructor
  · rintro ⟨j,rfl⟩
    exact ⟨P.inside j,P.size j⟩
  · rintro ⟨sub,hT⟩
    obtain ⟨j,h,_⟩ := P.reachable full i T hT (by rwa [P.shared_core full i])
    exact ⟨j,h⟩

private theorem complete_tails (tight : P.capacity ≤ P.points.card) :
    (∀ i, (P.E i \ P.U).card = n+b-(P.S i).card) ∧
    ∀ i j, i ≠ j → Disjoint (P.E i \ P.U) (P.E j \ P.U) := by
  let f := fun i => P.E i \ P.U
  let T := univ.sigma f
  let g := fun w : Σ _ : ι, α => w.2
  have sub : P.points ⊆ P.U ∪ T.image g := by
    intro x hx
    by_cases hu : x ∈ P.U
    · exact mem_union_left _ hu
    obtain ⟨i,hi,he⟩ := mem_biUnion.mp ((mem_union.mp hx).resolve_left hu)
    exact mem_union_right _ (mem_image.mpr ⟨⟨i,x⟩,mem_sigma.mpr ⟨hi,mem_sdiff.mpr ⟨he,hu⟩⟩,rfl⟩)
  have le : ∀ i ∈ (univ : Finset ι), (f i).card ≤ n+b-(P.S i).card := by
    intro i _
    have out := P.outside i
    have small := P.small i
    unfold f
    omega
  have bound : (∑ i, (n+b-(P.S i).card)) ≤ (T.image g).card :=
    Nat.le_of_add_le_add_left (tight.trans ((card_le_card sub).trans (card_union_le _ _)))
  have inside : T.card ≤ ∑ i, (n+b-(P.S i).card) := by rw [card_sigma]; exact sum_le_sum le
  have eq : (T.image g).card = T.card := le_antisymm card_image_le (inside.trans bound)
  constructor
  · rw [eq,card_sigma] at bound
    exact fun i => (sum_eq_sum_iff_of_le le).mp (le_antisymm (sum_le_sum le) bound) i (mem_univ _)
  · intro i j ne
    apply disjoint_left.mpr
    intro x hi hj
    have ij : (⟨i,x⟩ : Σ _ : ι, α) = ⟨j,x⟩ := injOn_of_card_image_eq eq
      (mem_sigma.mpr ⟨mem_univ _,hi⟩) (mem_sigma.mpr ⟨mem_univ _,hj⟩) rfl
    exact ne (congrArg Sigma.fst ij)

/-- Tuza's construction expressed without choosing any names for the points. -/
structure Standard : Prop where
  core_size : P.U.card = core n b
  short : univ.image P.B = P.U.powersetCard b
  long : ∀ i, P.E i ∩ P.U = P.U \ P.B i
  size : ∀ i, (P.E i \ P.U).card = (n+b)/(b+1)
  private_parts : ∀ i j, i ≠ j → Disjoint (P.E i \ P.U) (P.E j \ P.U)

variable [Fintype α]

/-- Equality determines the core, all its short sides and disjoint private parts. -/
theorem extremal (hb : 2 ≤ b) (hn : cutoff b ≤ n) (top : lower n b ≤ P.points.card) :
    P.Standard := by
  have h := prepared hb hn
  have full := P.no_gaps h top
  have room := (parameters (show 1 ≤ b by omega) (initial hn)).1
  have used : P.capacity ≤ P.points.card :=
    (Nat.le_of_mul_le_mul_right
      ((Nat.le_add_right _ _).trans (P.deficit h)) h.positive).trans top
  have existsIndex : Nonempty ι := by
    by_contra! no
    have positive : 0 < lower n b := by unfold lower; omega
    have z : P.points.card = 0 := by simp [points, U]
    omega
  obtain ⟨i⟩ := existsIndex
  have short := P.all_sides full i
  have count : Fintype.card ι = P.U.card.choose b := by
    have t := congrArg Finset.card short
    rwa [card_image_of_injective _ P.unique,card_univ,card_powersetCard] at t
  have common := P.shared_core full
  have size : P.U.card = core n b := by
    have le := (P.size_S i).2
    rw [common] at le
    apply unique_peak hb (initial hn) le
    have l := top.trans P.counted
    simpa only [capacity,common,sum_const,card_univ,count,smul_eq_mul,mul_comm] using l
  obtain ⟨each,dis⟩ := P.complete_tails used
  refine ⟨size,short,?_,?_,dis⟩
  · intro j
    ext x
    have mem : x ∈ P.U ↔ x ∈ P.E j ∩ P.U ∨ x ∈ P.B j := by
      exact (show x ∈ P.U ↔ x ∈ P.S j by rw [common]).trans mem_union
    constructor
    · intro h
      exact mem_sdiff.mpr ⟨(mem_inter.mp h).2,disjoint_left.mp (P.apart j) (mem_inter.mp h).1⟩
    · intro h
      exact (mem.mp (mem_sdiff.mp h).1).resolve_right (mem_sdiff.mp h).2
  · intro j
    rw [each,common,size,core,Nat.sub_sub_self (Nat.div_le_self _ _)]

end Exchanges.Family
