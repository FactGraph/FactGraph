import Omission

/-!
The cost of omissions is bounded independently of ambient dimension.
A second use of the exchange estimate then rules out all omissions.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
variable {I α ι : Type} [Fintype I] [Fintype α] [DecidableEq α] [Fintype ι] {b d f r : ℕ}
  {v w : α → V I} {g y : V I} {A Z Y : Finset α}
  {P : Family α ι (Fintype.card I) b}

variable {J : Finset α}

def limit (b d : ℕ) := d * bound (d+2*(b-1)) (b-1)

/-- On the slice where row a is positive, discard it before counting
the remaining hits. Keep its index so that all the other labels agree. -/
def dropRow (v : α → V I) (a i : α) : V I := if i = a then 0 else v i

theorem after_drop (v : α → V I) (a : α) (y : V I) :
    positive (dropRow v a) y = (positive v y).erase a := by
  ext j
  by_cases same : j = a
  · simp [positive,dropRow,same,Hemisphere.flip (0 : V I) y]
  · simp [positive,dropRow,same]

theorem Selected.detect (s : Selected v w g Y P) (clean : P.clean A Y ∅)
    (hy : y ∈ boundary v g (Y \ (A \ J))) (ne : y ≠ 0) :
    ∃ a ∈ J, a ∈ A ∧ 0 < row (v a) y := by
  have on : y ∈ boundary v g Y :=
    ⟨hy.1,fun l hl => hy.2 l fun h => hl (mem_sdiff.mp h).1⟩
  obtain ⟨a,ha,yes⟩ := (s.signs on ne clean).1
  refine ⟨a,?_,ha,yes⟩
  by_contra out
  exact yes.ne' (hy.2 a fun mem => (mem_sdiff.mp mem).2 (mem_sdiff.mpr ⟨ha,out⟩))

theorem Selected.rank (s : Selected v w g Y P) (clean : P.clean A Y ∅) (J : Finset α) :
    Module.finrank ℝ (boundary v g (Y \ (A \ J))) ≤ J.card := by
  let W := boundary v g (Y \ (A \ J))
  let F : W →ₗ[ℝ] (↥J → ℝ) := LinearMap.pi fun j : ↥J => (row (v j.val)).comp W.subtype
  have inj : Function.Injective F := by
    intro x z eq
    apply Subtype.ext
    by_contra diff
    have ne : (x : V I) - (z : V I) ≠ 0 := sub_ne_zero.mpr diff
    obtain ⟨a,ha,_,yes⟩ := s.detect clean (W.sub_mem x.property z.property) ne
    have same : row (v a) x = row (v a) z := congrFun eq ⟨a,ha⟩
    rw [map_sub,same,sub_self] at yes
    exact lt_irrefl _ yes
  simpa using LinearMap.finrank_le_finrank_of_injective inj

theorem Selected.bounded (s : Selected v w g Y P) (hb : 2 ≤ b) (pre : P.present A Z)
    (large : r < A.card) (few : (Z ∪ P.busy Y r).card ≤ d) (dr : d ≤ r) :
    (omitted P).card ≤ limit b d := by
  let J := Z ∪ P.busy Y r
  let W := boundary v g (Y \ (A \ J))
  have clean := Selected.valid hb pre large (few.trans dr)
  have rank := (s.rank clean J).trans few
  have live (a : α) (y : V I) (h : row (-v a) y < 0) : a ∈ positive v y := by
    rw [Hemisphere.flip,map_neg,Hemisphere.flip] at h
    exact mem_filter.mpr ⟨mem_univ _,by simpa using h⟩
  have full (a : α) (y : W) (h : row (-v a) y < 0) :
      b-1+1 ≤ (positive (dropRow v a) y).card := by
    rw [after_drop,card_erase_of_mem (live a y h)]
    have ne : (y : V I) ≠ 0 := by
      intro eq
      simp [eq] at h
    have := s.tests.span y ne
    omega
  have compress := fun i => bound_in (dropRow v i) (-v i) W rank (full i)
  let U := fun i => Classical.choose (compress i)
  have data := fun i => Classical.choose_spec (compress i)
  have sub : omitted P ⊆ J.biUnion U := by
    intro l hl
    have hy : w l ∈ W := s.confined hb pre large (few.trans dr) hl
    obtain ⟨a,ha,inA,yes⟩ := s.detect clean hy (s.at_omission hl).2.1
    have eq : row (-v a) (w l) < 0 := by
      rw [Hemisphere.flip,map_neg,Hemisphere.flip]
      simpa using yes
    have distinct : l ≠ a := by
      rintro rfl
      obtain ⟨i,_,same,_⟩ := clean
      rw [←same] at inA
      apply (mem_sdiff.mp hl).2
      apply mem_union_left
      rcases mem_union.mp inA with left | right
      · exact (mem_inter.mp left).2
      · exact P.inside i right
    refine mem_biUnion.mpr ⟨a,ha,(data a).2 ⟨w l,hy⟩ eq ?_ ?_⟩
    · rw [after_drop,card_erase_of_mem (live a _ eq)]
      have := s.tests.few l
      omega
    · rw [after_drop]
      exact mem_erase.mpr ⟨distinct,mem_filter.mpr ⟨mem_univ _,s.tests.hit l⟩⟩
  calc
    _ ≤ (J.biUnion U).card := card_le_card sub
    _ ≤ ∑ j ∈ J, (U j).card := card_biUnion_le
    _ ≤ ∑ _ ∈ J, bound (d+2*(b-1)) (b-1) := sum_le_sum fun i _ => (data i).1
    _ ≤ _ := by
      rw [sum_const,smul_eq_mul]
      exact Nat.mul_le_mul_right _ few

theorem Selected.final_step (s : Selected v w g Y P) (hb : 2 ≤ b) (pre : P.present A Z)
    (valid : P.clean A Y ∅) {l : α} (lost : l ∈ omitted P)
    (room : b + (Z.card + b*(P.flawed (positive v (w l))).card) < A.card) : False := by
  obtain ⟨_,ne,on,i,z⟩ := s.at_omission lost
  obtain ⟨⟨a,ha,plus⟩,neg⟩ := s.signs on ne valid
  have exact' := P.finish hb pre room
  have le := P.missing hb exact' i (mem_sdiff.mpr ⟨ha,fun h => plus.ne' (z a h)⟩)
    (notMem_empty a)
  have few := positive_size z le neg
  obtain ⟨x,hx,minus⟩ := neg
  have no : x ∉ A.filter fun u => 0 < row (v u) (w l) :=
    fun h => minus.asymm (mem_filter.mp h).2
  obtain ⟨j,sub,out,same,ok⟩ := P.freely pre room (filter_subset _ A) few no
  have miss : ∀ u ∈ P.E j, row (v u) (w l) ≤ 0 := by
    intro u hu
    by_contra! pos
    by_cases inU : u ∈ P.U
    · have ha' : u ∈ A := by rw [←same]; exact mem_union_left _ (mem_inter.mpr ⟨hu,inU⟩)
      exact disjoint_left.mp (P.apart j) hu (sub (mem_filter.mpr ⟨ha',pos⟩))
    exact disjoint_left.mp (P.intact ok).2.2 (mem_sdiff.mpr ⟨hu,inU⟩)
      (mem_filter.mpr ⟨mem_univ _,pos⟩)
  exact minus.ne ((s.edge j).vanish on.1 miss x (selected_in same hx out))

open Family

/-- Conditions used in the two passes through the missing exchanges. -/
structure Room (n b r f : ℕ) : Prop where
  cutoff_met : cutoff b ≤ n
  abundant : 2*n*(b+1) + (n+b)*(2*r.choose b + f*r) < Growth.lower n b
  cost : (L b+2)*(2*n*(b+1)) ≤ f*r
  spare : errors b f + 2*b ≤ r
  last : b + (errors b f + b*((L b+1)*limit b (errors b f) + (b+1))) ≤ r

theorem Selected.retains (s : Selected v w g Y P) (hb : 2 ≤ b)
    (room : Room (Fintype.card I) b r f)
    (large : Growth.lower (Fintype.card I) b ≤ Fintype.card α) :
    P.points = univ := by
  let n := Fintype.card I
  let h := (omitted P).card
  have balance : P.points.card + h = Fintype.card α := by
    unfold h omitted
    rw [add_comm,card_sdiff_add_card_eq_card (subset_univ _),card_univ]
  have lo : Growth.lower n b ≤ P.points.card + h := large.trans balance.ge
  have losses : h ≤ Y.card := card_le_card (fun _ hx => (s.at_omission hx).1)
  have small := losses.trans s.normal.small
  have few : (P.flawed Y).card ≤ f*r := by
    refine (P.few hb room.cutoff_met lo Y).trans (le_trans ?_ room.cost)
    refine (Nat.add_le_add (Nat.mul_le_mul_left _ small) s.normal.small).trans ?_
    exact le_of_eq (by ring)
  have crude : P.points.card ≤ (n+b) * Fintype.card ι := by
    have hU : P.U.card ≤ ∑ _ : ι, b := by
      apply card_biUnion_le.trans
      exact sum_le_sum fun i _ => (P.size i).le
    have hE : (univ.biUnion P.E).card ≤ ∑ _ : ι, n := by
      apply card_biUnion_le.trans
      exact sum_le_sum fun i _ => P.small i
    apply ((card_union_le _ _).trans (Nat.add_le_add hU hE)).trans
    simp only [sum_const,card_univ,smul_eq_mul]
    exact le_of_eq (by ring)
  have many : 2*r.choose b + f*r < Fintype.card ι := by
    by_contra! no
    have total := crude.trans (Nat.mul_le_mul_left _ no)
    exact (not_le_of_gt room.abundant) (lo.trans (by rw [add_comm]; exact Nat.add_le_add small total))
  obtain ⟨A,Z,big,cost,pre⟩ := P.recover hb few many room.spare
  have le := (Nat.le_add_right _ _).trans room.spare
  have improved := s.bounded hb pre big cost le
  have cz := (card_le_card (show Z ⊆ Z ∪ P.busy Y r from subset_union_left)).trans cost
  have fit := Selected.valid hb pre big (cost.trans le)
  apply eq_univ_of_forall
  intro l
  by_contra no
  have lost : l ∈ omitted P := mem_sdiff.mpr ⟨mem_univ _, no⟩
  have last := (P.few hb room.cutoff_met lo (positive v (w l))).trans
    (Nat.add_le_add (Nat.mul_le_mul_left _ improved) (s.tests.few l))
  have ready := (Nat.add_le_add_left (Nat.add_le_add cz (Nat.mul_le_mul_left b last)) b)
  exact s.final_step hb pre fit lost ((ready.trans room.last).trans_lt big)

end Chart
end Exchanges
