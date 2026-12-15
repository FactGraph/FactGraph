import SixGrid

/-!
The tests consist of the three corners and all marked parameters
on the three rotated copies of the bowed side.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h : ℕ} {e x : ℝ} {p : Pt}

def first (b h : ℕ) (p : Pt) :=
  p = tip ∨ ∃ (j : Fin b) (x : ℝ), sample h j x ∧ p = onBow (curve b h) x

def tests (b h : ℕ) (p : Pt) := first b h p ∨ first b h p.rot ∨ first b h p.rot.rot

theorem tests_rot (p : Pt) (q : tests b h p) : tests b h p.rot := by
  rcases q with t|t|t
  · exact .inr (.inr t)
  · exact .inl t
  exact .inr (.inl t)

theorem marked {j : Fin b} (q : sample h j x) : tests b h (onBow (curve b h) x) :=
  .inl (.inr ⟨j,x,q,rfl⟩)

theorem first_fin (b h : ℕ) : (setOf (first b h)).Finite := by
  have fin (j : Fin b) : (setOf (sample h j)).Finite :=
    (Set.finite_singleton (start j)).union
      ((Set.finite_singleton (stop j)).union (cluster h j).fin)
  have m := Set.finite_iUnion fun j : Fin b => (fin j).image (onBow (curve b h))
  apply ((Set.finite_singleton tip).union m).subset
  rintro p (rfl|⟨j,x,hx,rfl⟩)
  · exact .inl rfl
  exact .inr (Set.mem_iUnion.mpr ⟨j,x,hx,rfl⟩)

theorem tests_fin (b h : ℕ) : (setOf (tests b h)).Finite := by
  have f := first_fin b h
  apply (f.union ((f.image (fun p => p.rot.rot)).union (f.image Pt.rot))).subset
  rintro p (a|a|a)
  · exact .inl a
  · exact .inr (.inl ⟨_,a,rfl⟩)
  exact .inr (.inr ⟨_,a,rfl⟩)

theorem Shape.plain (pe : 0 < e) (unit : p.total = 1)
    (lo : 0 ≤ p.t) (hi : p.t ≤ 1) (pos : 0 ≤ p.c) (top : p.c < 1 ∨ p = tip.rot) :
    Shape e p :=
  ⟨unit,⟨lo,hi⟩,add_nonneg pos (mul_nonneg (mul_nonneg pe.le lo) (sub_nonneg.mpr hi)),top⟩

theorem shaped (c : Bend e) (lx : 0 < x) (ux : x < 1) :
    let w := onBow e x
    Shape e w ∧ Shape e w.rot ∧ Shape e w.rot.rot := by
  have q := on_bounds c.pos c.small lx ux
  have d : Shape e (onBow e x) := by
    refine ⟨on_unit _ _,?_,?_,.inl (q.2.2.2.2.1.trans zero_lt_one)⟩
    · rw [on_t]; exact ⟨lx.le,ux.le⟩
    rw [on_t]
    simp [onBow]
  let w := onBow e x
  change 0 < w.a ∧ w.a < 1 ∧ 0 < w.b ∧ w.b < 1 ∧ w.c < 0 ∧
    w.a-w.c < 1 ∧ w.b-w.c < 1 at q
  refine ⟨d,Shape.plain c.pos (w.total_rot.trans d.unit) ?_ ?_ q.1.le (.inl q.2.1),
    Shape.plain c.pos (w.rot.total_rot.trans (w.total_rot.trans d.unit))
      ?_ ?_ q.2.2.1.le (.inl q.2.2.2.1)⟩ <;> simp only [Pt.t,Pt.rot] <;> linarith

theorem first_shape (hb : 0 < b) (m : first b h p) :
    Shape (curve b h) p ∧ Shape (curve b h) p.rot ∧ Shape (curve b h) p.rot.rot := by
  have D := (curve_bound hb h).1
  rcases m with rfl|⟨j,x,hx,rfl⟩
  · refine ⟨Shape.plain D.pos ?_ ?_ ?_ ?_ (.inl ?_),
      Shape.plain D.pos ?_ ?_ ?_ ?_ (.inr rfl),Shape.plain D.pos ?_ ?_ ?_ ?_ (.inl ?_)⟩ <;>
        norm_num [tip,Pt.t,Pt.total,Pt.rot]
  exact shaped D (sample_bounds hx).1 (sample_bounds hx).2

theorem placed (hb : 0 < b) (h : ℕ) : Sites (curve b h) (tests b h) := by
  refine ⟨(curve_bound hb h).1,.inl (.inl rfl),tests_rot,tests_fin b h,?_⟩
  rintro p (t|t|t)
  · exact (first_shape hb t).1
  · exact (first_shape hb t).2.2
  exact (first_shape hb t).2.1

end Nested
