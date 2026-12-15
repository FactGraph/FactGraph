import SixDeck
import SixInside

/-!
Use the two corner families along just one side when a coordinate
is nonpositive. Otherwise all three local counts are full.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h : ℕ} {p : Pt}

theorem unroll (b h : ℕ) (p : Pt) :
    deck b h p = panels b h p + panels b h p.rot + panels b h p.rot.rot +
      (shared b h p.a + shared b h p.b + shared b h p.c) +
      weight h * (tick (0 < p.a) + tick (0 < p.b) + tick (0 < p.c)) +
      weight h * (tick (p = tip) + tick (p.rot = tip) + tick (p.rot.rot = tip)) := by
  unfold deck sideSum
  rw [show p.rot.a = p.b by rfl,show p.rot.rot.a = p.c by rfl]
  ring

theorem outer (hb : 0 < b) (h : ℕ) (r : Away (tests b (h+1)) p) (c : p.c ≤ 0) :
    depthK b (h+1) ≤ deck b (h+1) p := by
  have s := placed hb (h+1)
  have g := s.clear r
  have t := s.clear (r.rot s.next)
  have u := s.clear ((r.rot s.next).rot s.next)
  have a : p.a < 1 := t.2.2
  have d : p.b < 1 := u.2.2
  have unit := r.unit
  unfold Pt.total at unit
  have x : 0 < p.a := by linarith
  have z : 0 < p.b := by linarith
  have bound := side_depth b h r.unit c g.1
  rw [unroll,count_goal,high_side _ _ t.2.1 x,high_side _ _ u.2.1 z,
    yes x,yes z,no c.not_gt,mul_comm (weight _) (1+1+0)]
  omega

theorem inner (hb : 0 < b) (h : ℕ) (r : Away (tests b (h+1)) p)
    (x : 0 < p.a) (z : 0 < p.b) (c : 0 < p.c) :
    depthK b (h+1) ≤ deck b (h+1) p := by
  have s := placed hb (h+1)
  have g := s.clear r
  have t := s.clear (r.rot s.next)
  have u := s.clear ((r.rot s.next).rot s.next)
  have bound := central b h r.unit t.2.2.le u.2.2.le g.2.2.le
  rw [unroll,count_goal,high_side _ _ g.2.1 c,high_side _ _ t.2.1 x,
    high_side _ _ u.2.1 z,yes x,yes z,yes c,mul_comm (weight _) (1+1+1)]
  omega

theorem coverage (hb : 0 < b) (h : ℕ) (p : Pt) (r : Away (tests b (h+1)) p) :
    depthK b (h+1) ≤ deck b (h+1) p := by
  rcases le_or_gt p.c 0 with c|c
  · exact outer hb h r c
  rcases le_or_gt p.a 0 with x|x
  · rw [← deck_turn]
    exact outer hb h (r.rot tests_rot) x
  rcases le_or_gt p.b 0 with z|z
  · rw [← deck_turn,← deck_turn]
    exact outer hb h ((r.rot tests_rot).rot tests_rot) z
  exact inner hb h r x z c

end Nested
