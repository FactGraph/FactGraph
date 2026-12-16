import CornerGaps

/-!
Keep the original groups. Their estimates work with any smaller
positive bend, even after adding marks near zero and one.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h : ℕ} {T : Params} {e t : ℝ}

theorem thinner {a z w : ℝ} {u : Tree} (m : e ≤ w) (s : Good w h a z u) :
    Good e h a z u := by
  have room {f g l r : ℝ} (p : Room w f g l r) : Room e f g l r := by
    obtain ⟨q,u,x,y,z,k,j,i⟩ := p
    exact ⟨q,u,x,y,z,k,j,by linarith⟩
  induction s with
  | leaf v => exact .leaf (room v)
  | fork v _ _ i j => exact .fork (room v) i j

theorem mark_range (hb : 0 < b) (m : mark b h t) : west b ≤ t ∧ t ≤ east b := by
  rcases m with rfl|rfl|⟨j,k⟩
  · exact ⟨le_rfl,(ends hb).2.1.le⟩
  · exact ⟨(ends hb).2.1.le,le_rfl⟩
  have g := (built h j).range k
  have w := (placed h j).space.order
  have y := outside_bounds h j
  unfold before after at *
  constructor <;> linarith

def limit (b h : ℕ) := curve b h / 4

theorem narrow (hb : 0 < b) (h : ℕ) : limit b h < west b := by
  have p := (curve_bound hb h).1.pos
  unfold limit west
  linarith [(curve_bound hb h).2]

theorem room_main (hb : 0 < b) (h : ℕ) : Space (mark b h) (limit b h) := by
  have a := (curve_bound hb h).1
  have fin : (setOf (mark b h)).Finite := by
    have x := Set.finite_iUnion fun j : Fin b => (cluster h j).fin
    apply ((x.insert (east b)).insert (west b)).subset
    rintro t (u|v|⟨i,m⟩)
    · exact .inl u
    · exact .inr (.inl v)
    exact .inr (.inr (Set.mem_iUnion.mpr ⟨i,m⟩))
  refine ⟨by unfold limit; linarith [a.pos],by unfold limit; linarith [a.small],
    ⟨fin, fun _ => mark_bounds hb⟩,?_⟩
  intro t m
  obtain ⟨l,r⟩ := mark_range hb m
  have u := narrow hb h
  unfold east at r
  exact ⟨u.trans_le l,by linarith⟩

theorem ok_main (hb : 0 < b) (pe : 0 < e) (le : e ≤ limit b (h+1))
    (add : Extends T (mark b (h+1)) (limit b (h+1))) :
    Slots T e (limit b (h+1)) (sharedN b (h+1)) (slot b (h+1)) (fees b (h+1)) := by
  have small : Bend e := ⟨pe, le.trans (room_main hb _).2.1⟩
  refine ⟨small,le,add.1,?_,fun g => fees_le hb g, fees_add _ _, fees_const _ _,
    reflect_fees e hb _,?_⟩
  · rintro l r ⟨j,g⟩
    obtain ⟨l0,_,_,r1,sep⟩ := slot_bounds g
    have w := (curve_bound hb (h+1)).1.pos
    refine ⟨l0,r1,by unfold limit; linarith,?_⟩
    intro t m
    have z := (built (h+1) j).slot g
    have out := cover (h+1) j
    have bounds := outside_bounds (h+1) j
    have a := narrow hb (h+1)
    unfold before after east at bounds
    rcases add.2.2 t m with u|x|x
    · obtain ⟨_,q⟩ := old hb u
      exact no_inside j q g
    · exact Or.inl (by linarith)
    exact Or.inr (by linarith)
  intro f pay
  have g := Pays.sum (n:=mass (h+1))
    (F:=fun j : Fin b => fun p => (cluster (h+1) j).gaps (f p)) univ
    (fun j _ => by
      rw [← mul_one (mass _),← (built _ j).gaps_const]
      exact Tree.pay_gaps (F:=f) fun l r w => pay l r ⟨j,.inl w⟩)
  have a := (pay _ _ (first_slot hb (h+1))).many (2^h)
  have d := (pay _ _ (last_slot hb (h+1))).many (2^h)
  have all := (g.add a).add d
  simp only [card_univ,Fintype.card_fin] at all
  convert all using 1
  unfold sharedN
  rw [pow_succ]
  omega

end Joined.Corner
