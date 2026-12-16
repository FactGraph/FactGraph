import SixIntersection

/-!
Compare the two corner coordinates at a crossing with every threshold.
The extra hits at the crossing are exactly the weight of its gap.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {e a z p q t y l r : ℝ} {b h : ℕ} {j : Fin b} {u : Tree}

theorem Good.slot_ends (s : Good e h a z u) (f : u.slot a z l r) :
    u.site a z l ∧ u.site a z r := by
  rcases f with g|⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · exact ⟨.inr (.inr (s.gap_ends g).1),.inr (.inr (s.gap_ends g).2)⟩
  · exact ⟨.inl rfl,.inr (.inr s.edges.1)⟩
  exact ⟨.inr (.inr s.edges.2),.inr (.inl rfl)⟩

structure Inside (h : ℕ) (j : Fin b) (p q t y : ℝ) : Prop where
  gap : (cluster h j).gap p q
  cross : Cross (start j) (stop j) p q t y

namespace Inside

theorem ends (w : Inside h j p q t y) : sample h j p ∧ sample h j q :=
  (built h j).slot_ends (.inl w.gap)

theorem coords (w : Inside h j p q t y) :
    let e := curve b h
    let X := place e t y
    edgeA e q < X.a ∧ X.a < edgeA e p ∧
    edgeB e p < X.b ∧ X.b < edgeB e q ∧ X.c < 0 :=
  w.cross.coordinates (curve_bound (Fin.pos j) h).1 (interval j).1 (interval j).2

theorem order (w : Inside h j p q t y) {i : Fin b} (m : sample h i r) :
    let e := curve b h
    let X := place e t y
    (edgeA e r < X.a ↔ t < r) ∧ (edgeB e r < X.b ↔ r < t) := by
  obtain ⟨x,z,g,h',_⟩ := w.coords
  have d := (curve_bound (Fin.pos j) h).1
  obtain ⟨a,c⟩ := sample_bounds m
  obtain ⟨u,v⟩ := sample_bounds w.ends.1
  obtain ⟨f,k⟩ := sample_bounds w.ends.2
  have L := w.cross.low
  have H := w.cross.high
  rcases no_inside j m (.inl w.gap) with side|side
  · have az : edgeA (curve b h) p ≤ edgeA (curve b h) r := by
      rcases side.eq_or_lt with rfl|lt
      · exact le_rfl
      exact ((decA d.pos d.small a c u v).mpr lt).le
    have bz : edgeB (curve b h) r ≤ edgeB (curve b h) p := by
      rcases side.eq_or_lt with rfl|lt
      · exact le_rfl
      exact (incB d a lt v).le
    exact ⟨iff_of_false (z.trans_le az).not_gt (side.trans_lt L).not_gt,
      iff_of_true (bz.trans_lt g) (side.trans_lt L)⟩
  have az : edgeA (curve b h) r ≤ edgeA (curve b h) q := by
    rcases side.eq_or_lt with rfl|lt
    · exact le_rfl
    exact ((decA d.pos d.small f k a c).mpr lt).le
  have bz : edgeB (curve b h) q ≤ edgeB (curve b h) r := by
    rcases side.eq_or_lt with rfl|lt
    · exact le_rfl
    exact (incB d f lt c).le
  exact ⟨iff_of_true (az.trans_lt x) (H.trans_le side),
    iff_of_false (h'.trans_le bz).not_gt (H.trans_le side).not_gt⟩

theorem paid (w : Inside (h+1) j p q t y) (i : Fin b) :
    let X := place (curve b (h+1)) t y
    atA (h+1) i X.a + atB (h+1) i X.b =
      weight (h+1) + (cluster (h+1) i).spans (start i) (stop i) (straddles t) := by
  dsimp only
  rw [atA,atB,← Tree.plus,← mul_one (weight _),← (built (h+1) i).spans,← Tree.plus]
  apply Tree.spans_eq
  intro l r f
  obtain ⟨lm,rm⟩ := (built (h+1) i).slot_ends f
  have d := (curve_bound (Fin.pos j) (h+1)).1
  obtain ⟨x,_,_,z,g⟩ := slot_bounds f
  have o := one_or_both d x z g (place_unit _ _ _) w.coords.2.2.2.2.le
  rw [towardA,towardB,← tick_pair o,(w.order rm).1,(w.order lm).2,straddles,and_comm]

theorem row (w : Inside (h+1) j p q t y) (i : Fin b) :
    let X := place (curve b (h+1)) t y
    localRow (h+1) i X + (atA (h+1) i X.a + atB (h+1) i X.b) =
      2*2^(h+1) + weight (h+1) := by
  dsimp only
  have s := built (h+1) i
  rw [w.paid i,localRow,place_t,place_height (curve_bound (Fin.pos j) (h+1)).1.pos,← s.size]
  by_cases e : i = j
  · subst i
    have f := s.panel_cross w.cross w.gap
    omega
  have lr : t < start i ∨ stop i < t := by
    rcases lt_or_gt_of_ne e with a|a
    · exact .inr ((ordered a).trans (w.cross.left.trans w.cross.low))
    exact .inl ((w.cross.high.trans w.cross.right).trans (ordered a))
  have eq : (cluster (h+1) i).spans (start i) (stop i) (straddles t) =
      (cluster (h+1) i).spans (start i) (stop i) (fun _ _ => 0) := by
    apply Tree.spans_eq
    intro l r f
    obtain ⟨x,z,_⟩ := s.slot f
    rcases lr with q|q
    · exact no (fun hit : l < t ∧ t < r => (q.le.trans x).not_gt hit.1)
    exact no (fun hit : l < t ∧ t < r => (z.trans q.le).not_gt hit.2)
  rw [s.outside lr w.cross.pos.le,eq,s.spans]
  omega

end Inside
end Nested
