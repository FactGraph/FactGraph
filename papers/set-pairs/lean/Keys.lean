import Critical
import Shape

/-!
Each displayed contradiction is forced at the maximum. Other contradictions
are allowed. A short one cannot avoid one of the displayed b-sets unless
it is the entire corresponding edge.
-/

open Finset Growth Tolerance SmallCovers
open scoped Classical
noncomputable section
namespace Exchanges
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b d m : ℕ}

namespace Family

variable (P : Family α ι n b)

private def avoiding (C : Finset α) := univ.filter fun i => Disjoint (P.B i) C

private theorem avoid_count (std : P.Standard) (C : Finset α) :
    (P.avoiding C).card = (P.U \ C).card.choose b := by
  have eq : (P.avoiding C).image P.B = (P.U \ C).powersetCard b := by
    ext T
    rw [mem_image,mem_powersetCard]
    constructor
    · rintro ⟨i,hi,rfl⟩
      exact ⟨fun x hx => mem_sdiff.mpr ⟨P.inside i hx,
        disjoint_left.mp (mem_filter.mp hi).2 hx⟩, P.size i⟩
    · rintro ⟨sub,size⟩
      have inside : T ∈ univ.image P.B := by
        rw [std.short]
        exact mem_powersetCard.mpr ⟨sub.trans sdiff_subset,size⟩
      obtain ⟨i,hi,rfl⟩ := mem_image.mp inside
      exact ⟨i,mem_filter.mpr ⟨hi,disjoint_left.mpr (fun _ hx => (mem_sdiff.mp (sub hx)).2)⟩,rfl⟩
  rw [← card_image_of_injective _ P.unique, eq, card_powersetCard]

private theorem long_size (std : P.Standard) (i : ι) : (P.E i).card = n := by
  have h := card_sdiff_add_card_inter (P.E i) P.U
  rw [std.size, std.long, card_sdiff_of_subset (P.inside i), P.size, std.core_size] at h
  have le := card_le_card (P.inside i)
  rw [P.size,std.core_size] at le
  have hi := Nat.div_le_self (n+b) (b+1)
  unfold core at h le
  omega

/-- Only B i can hit every long side except E i using b points. -/
theorem one_key (std : P.Standard) (hb : 2 ≤ b) (large : 3*b ≤ core n b)
    (i : ι) {S : Finset α} (small : S.card ≤ b) (miss : Disjoint (P.E i) S)
    (hits : ∀ j, j ≠ i → ¬Disjoint (P.E j) S) : S = P.B i := by
  by_contra neq
  have no : ¬ P.B i ⊆ S := fun inc =>
    neq (eq_of_subset_of_card_le inc (small.trans (P.size i).ge)).symm
  obtain ⟨y,hy,ny⟩ := not_subset.mp no
  let A := (P.B i).erase y
  let J := univ.filter fun j => j ≠ i ∧ A ⊆ P.B j
  have big : (P.U \ P.B i).card ≤ J.card := by
    have sub : P.U \ P.B i ⊆ J.biUnion fun j => P.B j \ A := by
      intro z hz
      obtain ⟨uz,nz⟩ := mem_sdiff.mp hz
      have na : z ∉ A := fun h => nz (mem_of_mem_erase h)
      have ok : insert z A ∈ univ.image P.B := by
        rw [std.short]
        apply mem_powersetCard.mpr
        exact ⟨insert_subset uz ((erase_subset _ _).trans (P.inside i)), by
          rw [card_insert_of_notMem na, card_erase_add_one hy, P.size]⟩
      obtain ⟨j,hj,eq⟩ := mem_image.mp ok
      have mem : z ∈ P.B j := by rw [eq]; exact mem_insert_self _ _
      have ne : j ≠ i := fun h => nz (h ▸ mem)
      exact mem_biUnion.mpr ⟨j,mem_filter.mpr
        ⟨hj,ne,by rw [eq]; exact subset_insert _ _⟩,mem_sdiff.mpr ⟨mem,na⟩⟩
    refine (card_le_card sub).trans (card_biUnion_le.trans ?_)
    have each (j : ι) (hj : j ∈ J) : (P.B j \ A).card = 1 := by
      rw [card_sdiff_of_subset (mem_filter.mp hj).2.2,P.size,card_erase_of_mem hy,P.size]
      omega
    rw [sum_congr rfl each]
    simp
  rw [card_sdiff_of_subset (P.inside i),P.size,std.core_size] at big
  let f (j : ι) := (P.E j \ P.U) ∩ S
  have dis : (J : Set ι).PairwiseDisjoint f := by
    intro j _ l _ ne
    exact (std.private_parts j l ne).mono inter_subset_left inter_subset_left
  have nz (j : ι) (hj : j ∈ J) : 1 ≤ (f j).card := by
    obtain ⟨ne,mem⟩ := (mem_filter.mp hj).2
    obtain ⟨x,hx,hs⟩ := not_disjoint_iff.mp (hits _ ne)
    apply card_pos.mpr
    refine ⟨x,mem_inter.mpr ⟨mem_sdiff.mpr ⟨hx,?_⟩,hs⟩⟩
    intro hu
    have no : x ∈ P.U \ P.B j := by rw [← std.long]; exact mem_inter.mpr ⟨hx,hu⟩
    apply (mem_sdiff.mp no).2
    apply mem
    refine mem_erase.mpr ⟨fun h => ny (h ▸ hs), ?_⟩
    by_contra out
    have inc : x ∈ P.E i ∩ P.U := by rw [std.long]; exact mem_sdiff.mpr ⟨hu,out⟩
    exact disjoint_left.mp miss (mem_inter.mp inc).1 hs
  have sub : J.biUnion f ⊆ S := biUnion_subset.mpr (fun _ _ => inter_subset_right)
  have le := card_le_card sub
  rw [card_biUnion dis] at le
  have count : J.card ≤ ∑ j ∈ J, (f j).card := by simpa using sum_le_sum nz
  omega

/-- If C avoids a core b-set it must contain that entire private block.
With n slots there is room to avoid just one such b-set. -/
theorem forced_edge (std : P.Standard) (hb : 2 ≤ b) (plenty : 2 ≤ (n+b)/(b+1))
    (C : Finset α) (small : C.card ≤ n)
    (priv : ∀ i, Disjoint (P.B i) C → P.E i \ P.U ⊆ C)
    (i : ι) (no : Disjoint (P.B i) C) : C = P.E i := by
  let J := P.avoiding C
  let f (j : ι) := P.E j \ P.U
  have dis : (J : Set ι).PairwiseDisjoint f :=
    fun j _ l _ h => std.private_parts j l h
  have sub : J.biUnion f ⊆ C \ P.U := by
    intro u hu
    obtain ⟨j,hj,mem⟩ := mem_biUnion.mp hu
    exact mem_sdiff.mpr ⟨priv _ (mem_filter.mp hj).2 mem, (mem_sdiff.mp mem).2⟩
  let D := P.U \ C
  have le : D.card.choose b * ((n+b)/(b+1)) ≤ (C \ P.U).card := by
    have h := card_le_card sub
    rw [card_biUnion dis] at h
    simpa only [f, std.size, sum_const, smul_eq_mul, J, P.avoid_count std] using h
  have inD : P.B i ⊆ D :=
    fun _ h => mem_sdiff.mpr ⟨P.inside _ h,disjoint_left.mp no h⟩
  have hi : b ≤ D.card := by simpa only [P.size] using card_le_card inD
  have eq : P.B i = D := by
    apply eq_of_subset_of_card_le inD
    rw [P.size]
    by_contra! larger
    have price := (Nat.mul_le_mul_right ((n+b)/(b+1))
      (choose_more (show 1 ≤ b by omega) hi)).trans le
    have bad : D.card-b+(n+b)/(b+1) < (D.card+1-b) * ((n+b)/(b+1)) := by
      rw [show D.card+1-b = D.card-b+1 by omega,add_mul,one_mul]
      exact Nat.add_lt_add_right (by nlinarith [show 0 < D.card-b by omega]) _
    have count : D.card + (C ∩ P.U).card = P.U.card := by
      rw [inter_comm]; exact card_sdiff_add_card_inter _ _
    have all := card_sdiff_add_card_inter C P.U
    rw [std.core_size,core] at count
    omega
  apply Eq.symm
  apply eq_of_subset_of_card_le _ (small.trans (P.long_size std i).ge)
  intro x hx
  by_cases hu : x ∈ P.U
  · by_contra out
    exact disjoint_left.mp (P.apart i) hx (eq.symm ▸ (show x ∈ D from mem_sdiff.mpr ⟨hu,out⟩))
  exact priv _ no (mem_sdiff.mpr ⟨hx,hu⟩)

end Family

private theorem space {n : ℕ} (hb : 2 ≤ b) (hn : (b+1)^2 ≤ n) :
    3*b ≤ core n b ∧ 2 ≤ (n+b)/(b+1) := by
  have hi := Nat.mul_div_le (n+b) (b+1)
  have lo := Nat.mod_add_div (n+b) (b+1)
  have rem := Nat.mod_lt (n+b) (by omega : 0 < b+1)
  unfold core
  constructor
  · have one : 3*((n+b)/(b+1)) ≤ n+b :=
      (Nat.mul_le_mul_right _ (show 3 ≤ b+1 by omega)).trans hi
    nlinarith [Nat.sub_add_cancel (Nat.div_le_self (n+b) (b+1))]
  · by_contra! no
    nlinarith

/-- An inclusion-minimal family of extremal size. Each key B_i has a
unique contradiction of at most d+1 constraints avoiding it. -/
structure Certificate (F : Fin m → Set (Space d)) (P : Family (Fin m) ι (d+1) b) : Prop where
  form : P.Standard
  empty : ∀ i, ¬(⋂ j ∈ P.E i, F j).Nonempty
  intact : ∀ S : Finset (Fin m), S.card ≤ b → ∃ i, Disjoint (P.E i) S
  forced : ∀ i (C : Finset (Fin m)), C.card ≤ d+1 → ¬(⋂ j ∈ C, F j).Nonempty →
    Disjoint (P.B i) C → C = P.E i

theorem certificate {F : Fin m → Set (Space d)}
    (hb : 2 ≤ b) (hd : cutoff b ≤ d+1) (largest : lower (d+1) b ≤ m)
    (cv : ∀ j, Convex ℝ (F j)) (minimal : critical b F univ) :
    ∃ (G : Finset (Finset (Fin m))) (P : Family (Fin m) ↥G (d+1) b),
      Certificate F P := by
  obtain ⟨G,empty,edge,covers⟩ := select_edges cv minimal
  obtain ⟨P,same⟩ := edge.pairs
  have sub : univ ⊆ P.points := by
    intro v hv
    rw [← covers] at hv
    obtain ⟨e,he,mem⟩ := mem_biUnion.mp hv
    refine mem_union_right _ (mem_biUnion.mpr ⟨⟨e,he⟩,mem_univ _,?_⟩)
    rwa [same]
  have cap : m ≤ P.points.card := by simpa using card_le_card sub
  have std := P.extremal hb hd (largest.trans cap)
  have contradictory (i : ↥G) : ¬(⋂ j ∈ P.E i, F j).Nonempty := by
    rw [same]; exact empty _ i.property
  have intact (S : Finset (Fin m)) (le : S.card ≤ b) : ∃ i, Disjoint (P.E i) S := by
    obtain ⟨e,he,dis⟩ := edge.intact S le
    exact ⟨⟨e,he⟩,by rwa [same]⟩
  refine ⟨G,P,std,contradictory,intact,?_⟩
  obtain ⟨room,large⟩ := space hb (initial hd)
  intro i C short bad avoids
  refine P.forced_edge std hb large C short ?_ i avoids
  intro j hj x hx
  by_contra out
  have lost := minimal.2 _ (erase_ssubset (mem_univ x))
  unfold obstruction at lost
  push Not at lost
  obtain ⟨z,hz⟩ := lost
  let S := misses F (univ.erase x) z
  have le : S.card ≤ b := Nat.le_of_lt_succ hz
  have touch (T : Finset (Fin m)) (no : x ∉ T) (emptyT : ¬(⋂ a ∈ T, F a).Nonempty)
      (dis : Disjoint T S) : False := by
    apply emptyT
    refine ⟨z, Set.mem_iInter₂.mpr ?_⟩
    intro a ha
    by_contra missA
    exact disjoint_left.mp dis ha (miss.mpr
      ⟨mem_erase.mpr ⟨fun e => no (e ▸ ha),mem_univ _⟩,missA⟩)
  have hits (l : ↥G) (ne : l ≠ j) : ¬ Disjoint (P.E l) S := by
    apply touch _ _ (contradictory l)
    intro mem
    exact disjoint_left.mp (std.private_parts j l ne.symm) hx
      (mem_sdiff.mpr ⟨mem,(mem_sdiff.mp hx).2⟩)
  obtain ⟨l,dis⟩ := intact S le
  have eq : l = j := Classical.byContradiction fun ne => hits l ne dis
  subst l
  have key := P.one_key std hb room j le dis hits
  exact touch C out bad (by rw [key]; exact hj.symm)

/-- Every list of small contradictions retaining b exceptions contains
the entire displayed list. This does not exclude additional contradictions. -/
theorem Certificate.needed {F : Fin m → Set (Space d)} {P : Family (Fin m) ι (d+1) b}
    (c : Certificate F P) {L : Finset (Finset (Fin m))}
    (small : ∀ C ∈ L, C.card ≤ d+1) (bad : ∀ C ∈ L, ¬(⋂ j ∈ C, F j).Nonempty)
    (enough : robust b L) (i : ι) : P.E i ∈ L := by
  obtain ⟨C,hC,dis⟩ := enough (P.B i) (P.size i).le
  exact c.forced i C (small _ hC) (bad _ hC) dis.symm ▸ hC

end Exchanges
