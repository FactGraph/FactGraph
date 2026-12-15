import SixBonus

/-!
Every point off the listed tests is strictly above all three bows,
even if it lies on the boundary of their convex hull.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


def height (e : ℝ) (p : Pt) := (p.c + sag e p.t) / e
def line (e u v : ℝ) (p : Pt) := p.c + secant e u v p.t
def tip : Pt := ⟨1,0,0⟩

structure Bend (e : ℝ) : Prop where
  pos : 0 < e
  small : e ≤ 1/10

structure Shape (e : ℝ) (p : Pt) : Prop where
  unit : p.total = 1
  span : 0 ≤ p.t ∧ p.t ≤ 1
  slack : 0 ≤ p.c + sag e p.t
  top : p.c < 1 ∨ p = tip.rot

structure Sites (e : ℝ) (S : Region) : Prop where
  bend : Bend e
  head : S tip
  next : ∀ p, S p → S p.rot
  fin : (setOf S).Finite
  form : ∀ p, S p → Shape e p

variable {p : Pt} {e t u v : ℝ} {S : Region}

@[simp] theorem low_site (e t) : height e (onBow e t) = 0 := by
  rw [height,on_t]
  simp [onBow]

theorem site_iff (he : 0 < e) (unit : p.total = 1) :
    (p.t = t ∧ height e p = 0) ↔ p = onBow e t := by
  refine ⟨fun h => ?_,by rintro rfl; simp⟩
  have z : p.c + sag e p.t = 0 := (div_eq_zero_iff.mp h.2).resolve_right he.ne'
  rw [← h.1]
  ext <;> simp only [onBow,edgeA,edgeB] <;> linarith [Pt.coordA unit,Pt.coordB unit]

theorem line_flat (e u v : ℝ) : Flat (line e u v) := by
  have L : Flat (fun p => (1-p.t)*(u*v)) := by
    simpa only [mul_comm] using Flat.scale (u*v) ((Flat.const 1).sub Flat.t)
  have R : Flat (fun p => p.t*((1-u)*(1-v))) := by
    simpa only [mul_comm] using Flat.scale ((1-u)*(1-v)) Flat.t
  exact Flat.c.add (Flat.scale _ (L.add R))

theorem above_line (he : 0 < e) :
    (p.t-u)*(v-p.t) < height e p ↔ 0 < line e u v p := by
  rw [height,lt_div_iff₀ he,line]
  constructor <;> intro h <;> linarith [secant_diff e u v p.t]

theorem below_line (he : 0 < e) :
    height e p < (p.t-u)*(v-p.t) ↔ line e u v p < 0 := by
  rw [height,div_lt_iff₀ he,line]
  constructor <;> intro h <;> linarith [secant_diff e u v p.t]

theorem touch (e t : ℝ) (p : Pt) :
    line e t t p = p.c + sag e p.t + e * (p.t-t)^2 := by
  unfold line
  linarith [secant_diff e t t p.t]

theorem Shape.lower (he : 0 < e) (h : Shape e p) (x : ℝ) : 0 ≤ line e x x p := by
  rw [touch]
  exact add_nonneg h.slack (mul_nonneg he.le (sq_nonneg _))

theorem Shape.contact (he : 0 < e) (h : Shape e p) (z : line e t t p = 0) :
    p = onBow e t := by
  rw [touch] at z
  have eq : p.t = t := by
    by_contra ne
    have k := mul_pos he (sq_pos_of_ne_zero (sub_ne_zero.mpr ne))
    linarith [h.slack]
  apply (site_iff he h.unit).mp
  rw [← eq] at z ⊢
  simp at z
  exact ⟨rfl,by simp [height,z]⟩

theorem Sites.unit (s : Sites e S) : ∀ p, S p → p.total = 1 :=
  fun p hp => (s.form p hp).unit

theorem Sites.single (s : Sites e S) (x : ℝ) (mark : S (onBow e x)) :
    Pays S 1 (fun p => atSite x p.t (height e p)) := by
  have z : line e x x (onBow e x) = 0 := by rw [touch,on_t]; simp [onBow]
  have hit : Exposes S (onBow e x) := by
    refine ⟨_,line_flat e x x,z,fun p hp ne => ?_⟩
    have g := s.form p hp
    exact lt_of_le_of_ne (g.lower s.bend.pos x) fun d => ne (g.contact s.bend.pos d.symm)
  apply (Pays.single s.fin mark hit).chart s.unit
  intro p u
  simp only [atSite,site_iff s.bend.pos u]

theorem Sites.tip_single (s : Sites e S) :
    Pays S 1 (fun p => tick (p = tip)) := by
  have eq : onBow e 0 = tip := by ext <;> norm_num [tip,onBow,edgeA,edgeB,sag]
  apply (s.single 0 (eq.symm ▸ s.head)).chart s.unit
  intro p u
  simp only [atSite,site_iff s.bend.pos u,eq]

theorem Sites.clear (s : Sites e S) (r : Away S p) :
    0 < height e p ∧ (0 ≤ p.t ∧ p.t ≤ 1) ∧ p.c < 1 := by
  have t := r.weak _ Flat.t (fun x hx => (s.form x hx).span.1)
  have u := r.weak _ ((Flat.const 1).sub Flat.t)
    (fun x hx => sub_nonneg.mpr (s.form x hx).span.2)
  have top := r.single _ ((Flat.const 1).sub Flat.c)
    (fun x hx => sub_nonneg.mpr ((s.form x hx).top.elim le_of_lt (fun d => by rw [d]; exact le_rfl)))
    (by
      intro x hx xx y hy yy
      have a := (s.form x hx).top.resolve_left (by linarith)
      have c := (s.form y hy).top.resolve_left (by linarith)
      exact a.trans c.symm)
  refine ⟨?_,⟨t,sub_nonneg.mp u⟩,sub_pos.mp top⟩
  have k := r.single _ (line_flat e p.t p.t) (fun x hx => (s.form x hx).lower s.bend.pos _)
    (fun x hx xx y hy yy => ((s.form x hx).contact s.bend.pos xx).trans
      ((s.form y hy).contact s.bend.pos yy).symm)
  apply div_pos _ s.bend.pos
  simpa [touch] using k

end Nested
