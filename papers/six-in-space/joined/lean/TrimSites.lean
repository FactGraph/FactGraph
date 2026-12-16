import TrimLower
import JoinedProof

/-!
Keep the two ends and the corners. In every group keep the
middle ranks. The old depth proof still applies on the smaller hull.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Trim
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h u : ℕ} {t : ℝ} {p : Pt}

def middle (b h u : ℕ) (t : ℝ) :=
  t = west b ∨ t = east b ∨ ∃ (j : Fin b) (i : Fin (2^h)),
    u ≤ i.val ∧ u ≤ i.rev.val ∧ byRank h j i = t

def first (b h u : ℕ) (p : Pt) :=
  p = tip ∨ ∃ t, middle b h u t ∧ p = onBow (curve b h) t

def kept (b h u : ℕ) (p : Pt) :=
  first b h u p ∨ first b h u p.rot ∨ first b h u p.rot.rot

theorem retain (m : middle b h u t) : kept b h u (onBow (curve b h) t) :=
  .inl (.inr ⟨t,m,rfl⟩)

theorem old_mark (m : middle b h u t) : mark b h t := by
  rcases m with x|y|⟨j,i,_,_,rfl⟩
  · exact .inl x
  · exact .inr (.inl y)
  exact .inr (.inr ⟨j,byRank_mem h j i⟩)

theorem old_site (m : kept b h u p) : dots b h p := by
  have g (x : Pt) (a : first b h u x) : firstMark b h x := by
    rcases a with z|⟨t,q,rfl⟩
    · exact .inl z
    exact .inr ⟨t,old_mark q,rfl⟩
  exact m.imp (g _) (Or.imp (g _) (g _))

theorem shape (hb : 0 < b) (h u : ℕ) : Sites (curve b h) (kept b h u) := by
  have s := sites hb h
  refine ⟨s.bend,.inl (.inl rfl),?_,s.fin.subset (fun {_} x => old_site x),
    fun p x => s.form p (old_site x)⟩
  rintro p (x|x|x)
  · exact .inr (.inr x)
  · exact .inl x
  exact .inr (.inl x)

theorem old_away (m : Away (kept b h u) p) : Away (dots b h) p := by
  refine ⟨m.unit,?_,?_⟩
  · exact fun f v ok => m.weak f v (fun j a => ok j (old_site a))
  exact fun f v ok q => m.single f v (fun j a => ok j (old_site a))
    (fun j a w i d z => q j (old_site a) w i (old_site d) z)

theorem ranked (j : Fin b) (q : (cluster h j).has t) :
    ∃ i : Fin (2^h), byRank h j i = t := by
  let E := (cluster h j).labels.orderIsoOfFin ((built h j).card.trans (built h j).size)
  obtain ⟨i,r⟩ := E.surjective ⟨t,((cluster h j).mem_labels _).mpr q⟩
  exact ⟨i,congrArg Subtype.val r⟩

theorem missing (j : Fin b) (small : u ≤ 2^h) :
    lost (curve b h) (kept b h u) (cluster h j) ≤ 2*u := by
  let A := univ.image (fun i : Fin u => byRank h j (Fin.castLE small i))
  let B := univ.image (fun i : Fin u => byRank h j (Fin.castLE small i).rev)
  have a : A.card ≤ u := card_image_le.trans (by simp)
  have z : B.card ≤ u := card_image_le.trans (by simp)
  have k : (A ∪ B).card ≤ 2*u := (card_union_le _ _).trans (by omega)
  apply le_trans _ k
  apply card_le_card
  intro t mem
  obtain ⟨q,no⟩ := mem_filter.mp mem
  obtain ⟨i,rfl⟩ := ranked j (((cluster h j).mem_labels t).mp q)
  rw [mem_union]
  rcases lt_or_ge i.val u with l|l
  · exact .inl (mem_image.mpr ⟨⟨_,l⟩,mem_univ _,rfl⟩)
  rcases lt_or_ge i.rev.val u with r|r
  · apply Or.inr
    exact mem_image.mpr ⟨⟨_,r⟩,mem_univ _,congrArg (byRank h j) (Fin.rev_rev i)⟩
  exact False.elim (no (retain (.inr (.inr ⟨j,i,l,r,rfl⟩))))

def loss (h u : ℕ) := 4*u + penalty h (2*u)

theorem one_group (j : Fin b) (small : u ≤ 2^h) :
    Can (kept b h u) (2*2^h+mass h) (loss h u) 0
      (fun p => floorRow h j p.t (height (curve b h) p)) := by
  have a := lower (placed h j) (shape (Fin.pos j) h u)
  rw [(placed h j).size] at a
  apply a.weaken _ le_rfl
  have r := missing j small
  have := larger h r
  unfold loss
  omega

end Joined.Trim
