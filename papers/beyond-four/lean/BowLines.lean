import ChartCuts

/-!
Coordinates on one side of the triangle. A secant to the bowed edge
defines an affine cut. Its two endpoints can be interchanged.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def sag (e t : ℝ) := e * t * (1-t)
def edgeA (e t : ℝ) := 1 - t + sag e t / 2
def edgeB (e t : ℝ) := t + sag e t / 2
def onBow (e t : ℝ) : Pt := ⟨edgeA e t,edgeB e t,-sag e t⟩
def secant (e l r t : ℝ) := e * ((1-t)*(l*r)+t*((1-l)*(1-r)))
def level (j : Fin b) (n : ℕ) (l r : ℝ) (p : Pt) : ℝ :=
  p.c + secant (eps b n) (atBlock j l) (atBlock j r) p.t

variable {e u v t : ℝ} {p : Pt}

theorem on_unit (e t : ℝ) : (onBow e t).total = 1 := by
  simp only [Pt.total,onBow,edgeA,edgeB]
  ring

@[simp] theorem on_t (e t : ℝ) : (onBow e t).t = t := by
  simp only [Pt.t,onBow,edgeA,edgeB]
  ring

theorem sag_rev (e t : ℝ) : sag e (1-t) = sag e t := by unfold sag; ring
theorem edge_rev (e t : ℝ) : edgeA e (1-t) = edgeB e t := by
  unfold edgeA edgeB
  rw [sag_rev]
  ring
theorem bow_rev (e t : ℝ) : (onBow e t).rev = onBow e (1-t) := by
  ext <;> simp [Pt.rev,onBow,edgeA,edgeB,sag_rev]

theorem sag_bounds (he : 0 < e) (ht : 0 < t) (lt : t < 1) :
    0 < sag e t ∧ sag e t ≤ e := by
  unfold sag
  refine ⟨by have := sub_pos.mpr lt; positivity,?_⟩
  exact (mul_le_of_le_one_right (by positivity) (by linarith : 1-t ≤ 1)).trans
    (mul_le_of_le_one_right he.le lt.le)

theorem on_bounds (he : 0 < e) (le : e ≤ 1/10) (ht : 0 < t) (lt : t < 1) :
    let w := onBow e t
    0 < w.a ∧ w.a < 1 ∧ 0 < w.b ∧ w.b < 1 ∧ w.c < 0 ∧
    w.a - w.c < 1 ∧ w.b - w.c < 1 := by
  have low : 0 < sag e t := (sag_bounds he ht lt).1
  have u : sag e t ≤ 1/10 * t := by
    unfold sag
    exact (mul_le_of_le_one_right (by positivity) (by linarith : 1-t ≤ 1)).trans
      (mul_le_mul_of_nonneg_right le ht.le)
  have v : sag e t ≤ 1/10 * (1-t) :=
    mul_le_mul_of_nonneg_right ((mul_le_of_le_one_right he.le lt.le).trans le)
      (sub_nonneg.mpr lt.le)
  simp only [onBow,edgeA,edgeB]
  refine ⟨?_,?_,?_,?_,?_,?_,?_⟩ <;> linarith

theorem secant_pos (he : 0 < e) (hu : 0 < u) (lu : u < 1)
    (hv : 0 < v) (lv : v < 1) (ht : 0 ≤ t) (lt : t ≤ 1) :
    0 < secant e u v t := by
  have au := sub_pos.mpr lu
  have av := sub_pos.mpr lv
  have at' := sub_nonneg.mpr lt
  unfold secant
  rcases ht.eq_or_lt with h|h
  · subst t
    norm_num
    positivity
  positivity

theorem secant_diff (e u v t : ℝ) :
    secant e u v t - sag e t = e*(t-u)*(t-v) := by
  unfold secant sag
  ring

theorem level_flat (j : Fin b) (n : ℕ) (l r : ℝ) : Flat (level j n l r) := by
  let u := atBlock j l
  let v := atBlock j r
  have L : Flat (fun p => (1-p.t)*(u*v)) := by
    simpa only [mul_comm] using Flat.scale (u*v) ((Flat.const 1).sub Flat.t)
  have R : Flat (fun p => p.t*((1-u)*(1-v))) := by
    simpa only [mul_comm] using Flat.scale ((1-u)*(1-v)) Flat.t
  exact Flat.c.add (Flat.scale _ (L.add R))

theorem level_rev (j : Fin b) (n : ℕ) (l r : ℝ) (p : Pt) :
    level j.rev n (4-r) (4-l) p.rev = level j n l r p := by
  unfold level
  rw [reflect_t,reflect_t,Pt.rev_t]
  simp only [Pt.rev,secant]
  ring

theorem on_level (j : Fin b) (n : ℕ) (l r t : ℝ) :
    level j n l r (onBow (eps b n) t) =
      eps b n*(t-atBlock j l)*(t-atBlock j r) := by
  unfold level
  rw [on_t]
  exact (neg_add_eq_sub _ _).trans (secant_diff _ _ _ _)

theorem secant_slope (e u v s t : ℝ) :
    secant e u v t - secant e u v s = e*(1-u-v)*(t-s) := by
  unfold secant
  ring

theorem slope_bounds (he : 0 < e) (le : e ≤ 1/10)
    (hu : 0 < u) (lu : u < 1) (hv : 0 < v) (lv : v < 1) :
    -1 < e*(1-u-v) ∧ e*(1-u-v) < 1 := by
  constructor <;> nlinarith

theorem gainB (hp : p.total = 1) (he : 0 < e) (le : e ≤ 1/10)
    (hu : 0 < u) (lu : u < 1) (hv : 0 < v) (lv : v < 1)
    (cap : p.c + secant e u v p.t ≤ 0) (gt : u < p.t) : edgeB e u < p.b := by
  have start : secant e u v u = sag e u :=
    sub_eq_zero.mp (by rw [secant_diff]; ring)
  have slope := mul_lt_mul_of_pos_right (slope_bounds he le hu lu hv lv).1 (sub_pos.mpr gt)
  rw [Pt.coordB hp]
  unfold edgeB
  linarith [secant_slope e u v u p.t]

theorem gainA (hp : p.total = 1) (he : 0 < e) (le : e ≤ 1/10)
    (hu : 0 < u) (lu : u < 1) (hv : 0 < v) (lv : v < 1)
    (cap : p.c + secant e u v p.t ≤ 0) (lt : p.t < v) : edgeA e v < p.a := by
  have start : secant e u v v = sag e v :=
    sub_eq_zero.mp (by rw [secant_diff]; ring)
  have slope := mul_lt_mul_of_pos_right (slope_bounds he le hu lu hv lv).2 (sub_pos.mpr lt)
  rw [Pt.coordA hp]
  unfold edgeA
  linarith [secant_slope e u v p.t v]

end Bow
