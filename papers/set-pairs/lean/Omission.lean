import Selection

/-!
What happens to the tight witness for a missing row? One edge is
entirely zero there. Every clean edge sees both signs on its support.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
variable {I α ι : Type} [Fintype I] [Fintype α] [DecidableEq α] [Fintype ι] {b d f r : ℕ}
  {v w : α → V I} {g y : V I} {A Z Y : Finset α}
  {P : Family α ι (Fintype.card I) b}

structure Selected (v w : α → V I) (g : V I) (Y : Finset α)
    (P : Family α ι (Fintype.card I) b) : Prop where
  tests : Tests v w b
  normal : Normal v w b g Y
  edge : ∀ i, Edge v g (P.E i)
  keep : ∀ S : Finset α, S.card ≤ b → ∃ i, Disjoint (P.E i) S

def omitted (P : Family α ι (Fintype.card I) b) := univ \ P.points

def boundary (v : α → V I) (g : V I) (Y : Finset α) : Submodule ℝ (V I) where
  carrier := {y | row g y = 0 ∧ ∀ l ∉ Y, row (v l) y = 0}
  zero_mem' := by simp
  add_mem' := by
    rintro a c ⟨ea,za⟩ ⟨ec,zc⟩
    exact ⟨by rw [map_add,ea,ec,add_zero],fun i hi => by rw [map_add,za i hi,zc i hi,add_zero]⟩
  smul_mem' := by
    rintro c a ⟨ea,za⟩
    exact ⟨by rw [map_smul,ea,smul_zero], fun i hi => by rw [map_smul,za i hi,smul_zero]⟩

def blank (v : α → V I) (y : V I) (E : Finset α) := ∀ l ∈ E, row (v l) y = 0

theorem Selected.at_omission (s : Selected v w g Y P) {l : α} (h : l ∈ omitted P) :
    l ∈ Y ∧ w l ≠ 0 ∧ w l ∈ boundary v g Y ∧ ∃ i, blank v (w l) (P.E i) := by
  have hit := s.tests.hit l
  have ne : w l ≠ 0 := by
    intro eq
    simp [eq] at hit
  have live : l ∈ positive v (w l) := mem_filter.mpr ⟨mem_univ _,hit⟩
  have le : ((positive v (w l)).erase l).card ≤ b := by
    rw [card_erase_of_mem live]
    have := s.tests.few l
    omega
  obtain ⟨i,away⟩ := s.keep _ le
  have miss : ∀ j ∈ P.E i, row (v j) (w l) ≤ 0 := by
    intro j hj
    have jl : j ≠ l := by
      rintro rfl
      exact (mem_sdiff.mp h).2 (mem_union_right _ (mem_biUnion.mpr ⟨i,mem_univ _,hj⟩))
    exact le_of_not_gt fun x => disjoint_left.mp away hj
      (mem_erase.mpr ⟨jl,mem_filter.mpr ⟨mem_univ _,x⟩⟩)
  have atZero : row g (w l) = 0 := by
    refine le_antisymm (s.normal.closed l) (le_of_not_gt ?_)
    intro lt
    obtain ⟨j,hj,yes⟩ := (s.edge i).cover _ lt
    exact (not_lt_of_ge (miss j hj)) yes
  have zero := s.normal.zero l atZero
  exact ⟨Classical.byContradiction fun no => hit.ne' (zero l no),ne,⟨atZero,zero⟩,i,(s.edge i).vanish atZero miss⟩

omit [Fintype α] in
theorem selected_in {i : ι} (eq : P.S i = A) {x : α} (hx : x ∈ A) (off : x ∉ P.B i) :
    x ∈ P.E i := by
  rw [←eq] at hx
  exact (mem_inter.mp ((mem_union.mp hx).resolve_right off)).1

theorem Selected.sign (s : Selected v w g Y P) (on : y ∈ boundary v g Y)
    (ne : y ≠ 0) {i : ι} (same : P.S i = A) (ok : i ∉ P.flawed Y) :
    ∃ a ∈ A, 0 < row (v a) y ∧ a ∉ P.B i := by
  obtain ⟨_,full,away⟩ := P.intact ok
  obtain ⟨a,ha,yes⟩ := (s.edge i).sees full on.1 ne
  have inU : a ∈ P.U := by
    by_contra no
    have out := disjoint_left.mp away (mem_sdiff.mpr ⟨ha,no⟩)
    exact yes.ne' (on.2 a out)
  refine ⟨a,?_,yes,disjoint_left.mp (P.apart i) ha⟩
  rw [←same]
  exact mem_union_left _ (mem_inter.mpr ⟨ha,inU⟩)

theorem Selected.signs (s : Selected v w g Y P) (on : y ∈ boundary v g Y)
    (ne : y ≠ 0) (valid : P.clean A Y ∅) :
    (∃ a ∈ A, 0 < row (v a) y) ∧ (∃ a ∈ A, row (v a) y < 0) := by
  obtain ⟨i,_,same,ok⟩ := valid
  obtain ⟨a,ha,plus,_⟩ := s.sign on ne same ok
  obtain ⟨c,hc,minus,_⟩ := s.sign ((boundary v g Y).neg_mem on)
    (neg_ne_zero.mpr ne) same ok
  exact ⟨⟨a,ha,plus⟩,c,hc,by simpa using minus⟩

omit [Fintype α] [Fintype ι] in
theorem positive_size {i : ι} (zero : blank v y (P.E i)) (le : (A \ P.E i).card ≤ b)
    (neg : ∃ a ∈ A, row (v a) y < 0) : (A.filter fun l => 0 < row (v l) y).card < b := by
  apply lt_of_lt_of_le _ le
  apply card_lt_card
  apply (ssubset_iff_of_subset ?_).mpr
  · obtain ⟨a,ha,lo⟩ := neg
    exact ⟨a,mem_sdiff.mpr ⟨ha,fun h => lo.ne (zero a h)⟩,
      fun h => lo.asymm (mem_filter.mp h).2⟩
  intro a h
  obtain ⟨ha,hi⟩ := mem_filter.mp h
  exact mem_sdiff.mpr ⟨ha,fun h => hi.ne' (zero a h)⟩

theorem Selected.valid (hb : 2 ≤ b) (pre : P.present A Z) (large : r < A.card)
    (few : (Z ∪ P.busy Y r).card ≤ r) : P.clean A Y ∅ := by
  obtain ⟨x,hx,nx⟩ := exists_mem_notMem_of_card_lt_card (few.trans_lt large)
  obtain ⟨i,_,same,ok⟩ := P.supply pre large (singleton_subset_iff.mpr hx)
    (by rw [card_singleton]; omega) (mem_singleton_self x) nx
  exact ⟨i,empty_subset _,same,ok⟩

theorem Selected.support (s : Selected v w g Y P) (hb : 2 ≤ b) (pre : P.present A Z)
    (large : r < A.card) (few : (Z ∪ P.busy Y r).card ≤ r)
    (on : y ∈ boundary v g Y) (ne : y ≠ 0) {i : ι} (z : blank v y (P.E i))
    {a : α} (ha : a ∈ A) (out : a ∉ Z ∪ P.busy Y r) : row (v a) y ≤ 0 := by
  by_contra! yes
  have le := P.missing hb pre i (mem_sdiff.mpr ⟨ha,fun h => yes.ne' (z a h)⟩)
    (fun h => out (mem_union_left _ h))
  have neg := (s.signs on ne (Selected.valid hb pre large few)).2
  obtain ⟨j,sub,same,ok⟩ := P.supply pre large (filter_subset _ A)
    (positive_size z le neg) (mem_filter.mpr ⟨ha,yes⟩) out
  obtain ⟨l,hl,hp,no⟩ := s.sign on ne same ok
  exact no (sub (mem_filter.mpr ⟨hl,hp⟩))

/-- All omitted witnesses lie in one subspace. -/
theorem Selected.confined (s : Selected v w g Y P) (hb : 2 ≤ b) (pre : P.present A Z)
    (large : r < A.card) (few : (Z ∪ P.busy Y r).card ≤ r)
    {l : α} (lost : l ∈ omitted P) :
    w l ∈ boundary v g (Y \ (A \ (Z ∪ P.busy Y r))) := by
  obtain ⟨_,ne,on,i,z⟩ := s.at_omission lost
  refine ⟨on.1,?_⟩
  intro a ha
  by_cases hy : a ∈ Y
  · obtain ⟨live,off⟩ := mem_sdiff.mp (Classical.byContradiction
      fun h => ha (mem_sdiff.mpr ⟨hy,h⟩))
    have nz : blank v (-w l) (P.E i) := fun m hm => by rw [map_neg,z m hm,neg_zero]
    have low := s.support hb pre large few ((boundary v g Y).neg_mem on)
      (neg_ne_zero.mpr ne) nz live off
    exact le_antisymm (s.support hb pre large few on ne z live off) (by simpa using low)
  exact on.2 a hy

end Chart
end Exchanges
