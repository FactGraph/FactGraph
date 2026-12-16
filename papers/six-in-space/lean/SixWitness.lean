import SixBalance

/-!
The crossing is in the hull. No marked A coordinate lies between
the two endpoints, including those on the other two bows.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {b h : ℕ} {j : Fin b} {p q t y r : ℝ}

theorem sample_rev (r : ℝ) (m : sample h j r) : sample h j.rev (1-r) := by
  rw [sample,turn_cluster,(turn_block j).2.1,(turn_block j).2.2,Tree.site,Tree.has_rev]
  rcases m with rfl|rfl|m
  · exact .inr (.inl rfl)
  · exact .inl rfl
  exact .inr (.inr m)

namespace Inside

theorem mem (w : Inside h j p q t y) :
    (place (curve b h) t y).vec ∈ hull (tests b h) :=
  place_mem (w.cross.left.trans w.cross.low) w.cross.high w.cross.first
    (marked (j:=j) (.inl rfl)) (marked w.ends.2)

theorem other (w : Inside h j p q t y) :
    (place (curve b h) t y).vec ∈ hull (tests b h) :=
  place_mem w.cross.low (w.cross.high.trans w.cross.right) w.cross.second
    (marked w.ends.1) (marked (j:=j) (.inr (.inl rfl)))

theorem mark_gap (w : Inside h j p q t y) {i : Fin b} (m : sample h i r) :
    edgeA (curve b h) r ≤ edgeA (curve b h) q ∨
    edgeA (curve b h) p ≤ edgeA (curve b h) r := by
  have d := (curve_bound (Fin.pos j) h).1
  obtain ⟨a,c⟩ := sample_bounds m
  obtain ⟨u,v⟩ := sample_bounds w.ends.1
  obtain ⟨f,k⟩ := sample_bounds w.ends.2
  rcases no_inside j m (.inl w.gap) with side|side
  · right
    exact le_of_not_gt fun z => side.not_gt ((decA d.pos d.small u v a c).mp z)
  left
  exact le_of_not_gt fun z => side.not_gt ((decA d.pos d.small a c f k).mp z)

theorem clear (w : Inside h j p q t y) {m : Pt} (hit : tests b h m) :
    m.a ≤ edgeA (curve b h) q ∨ edgeA (curve b h) p ≤ m.a := by
  have e := (curve_bound (Fin.pos j) h).1
  have lo := (on_bounds e.pos e.small (sample_bounds w.ends.2).1
    (sample_bounds w.ends.2).2).1
  have hi := (on_bounds e.pos e.small (sample_bounds w.ends.1).1
    (sample_bounds w.ends.1).2).2.1
  rcases hit with g|g|g
  · rcases g with rfl|⟨i,r,hr,rfl⟩
    · exact .inr hi.le
    exact w.mark_gap hr
  · change m.rot.c ≤ _ ∨ _ ≤ m.rot.c
    rcases g with z|⟨i,r,hr,z⟩
    · rw [z]
      exact .inl lo.le
    rw [z]
    have c := (on_bounds e.pos e.small (sample_bounds hr).1 (sample_bounds hr).2).2.2.2.2.1
    exact .inl (c.trans lo).le
  change m.rot.rot.b ≤ _ ∨ _ ≤ m.rot.rot.b
  rcases g with z|⟨i,r,hr,z⟩
  · rw [z]
    exact .inl lo.le
  rw [z]
  have m := w.mark_gap (sample_rev _ hr)
  rw [edge_rev] at m
  exact m

theorem away_cross (w : Inside h j p q t y) :
    Away (tests b h) (place (curve b h) t y) := by
  apply away (placed (Fin.pos j) h).unit w.mem
  exact fun hm => Or.elim (w.clear hm) w.coords.1.not_ge w.coords.2.1.not_ge

theorem stays (w : Inside h j p q t y) {m : Pt} (hit : tests b h m) :
    edgeA (curve b h) q < m.a ↔ (place (curve b h) t y).a < m.a := by
  have v := w.coords
  exact ⟨fun d => v.2.1.trans_le ((w.clear hit).resolve_left d.not_ge), v.1.trans⟩

theorem exact_side (w : Inside (h+1) j p q t y) :
    let X := place (curve b (h+1)) t y
    panels b (h+1) X + (shared b (h+1) X.a + shared b (h+1) X.b) =
    b*(2*2^(h+1))+b*weight (h+1) := by
  dsimp only
  have m := Finset.sum_congr (rfl : (univ : Finset (Fin b)) = univ) (fun i _ => w.row i)
  rw [from_B _ _ (place _ t y).b]
  simpa only [panels,shared,Finset.sum_add_distrib,Finset.sum_const,card_univ,
    Fintype.card_fin,smul_eq_mul,mul_add] using m

theorem at_cross (w : Inside (h+1) j p q t y) :
    deck b (h+1) (place (curve b (h+1)) t y) = depthK b (h+1) := by
  let X := place (curve b (h+1)) t y
  have s := placed (Fin.pos j) (h+1)
  have R := w.away_cross
  have right := s.clear (R.rot s.next)
  have far := s.clear ((R.rot s.next).rot s.next)
  have a : X.a < 1 := right.2.2
  have d : X.b < 1 := far.2.2
  have c : X.c < 0 := w.coords.2.2.2.2
  have unit : X.a + X.b + X.c = 1 := R.unit
  have x : 0 < X.a := by linarith
  have z : 0 < X.b := by linarith
  have first : X ≠ tip := fun e => a.ne (congrArg Pt.a e)
  have second : X.rot ≠ tip := fun e => d.ne (congrArg Pt.a e)
  have last : X.rot.rot ≠ tip := fun e => x.ne' (congrArg Pt.b e)
  have row : panels b (h+1) X + (shared b (h+1) X.a + shared b (h+1) X.b) =
    b*(2*2^(h+1))+b*weight (h+1) := w.exact_side
  change deck b (h+1) X = _
  rw [unroll,count_goal,high_side _ _ right.2.1 x,high_side _ _ far.2.1 z,
    shared_zero _ _ c.le,yes x,yes z,no c.le.not_gt,no first,no second,no last,
    mul_comm (weight _) (1+1+0)]
  omega

end Inside
end Nested
