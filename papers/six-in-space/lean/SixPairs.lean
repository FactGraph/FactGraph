import SixParallel
import SixPanels

/-!
When C is nonpositive the cuts at A and B pay once for every
gap, and twice for any gap that needs the second payment.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h : ℕ} {l r e t : ℝ} {p : Pt}

theorem one_or_both (d : Bend e) (lo : 0 < l) (hi : r < 1) (gap : l+e < r)
    (unit : p.total = 1) (c : p.c ≤ 0) : edgeA e r < p.a ∨ edgeB e l < p.b := by
  have he := d.pos
  have sr := (sag_bounds he (by linarith : 0 < r) hi).2
  have sl := (sag_bounds he lo (by linarith : l < 1)).2
  unfold edgeA edgeB
  unfold Pt.total at unit
  by_contra! bad
  linarith

theorem both (d : Bend e) (lo : 0 < l) (hi : r < 1)
    (unit : p.total = 1) (c : p.c ≤ 0) (gap : l+e < r) (deep : 0 < height e p) :
    1 + crosses e p.t (height e p) l r ≤ towardA e p.a l r + towardB e p.b l r := by
  rw [towardA,towardB,← tick_pair (one_or_both d lo hi gap unit c)]
  apply Nat.add_le_add_left
  apply tick_le
  rintro ⟨a,z⟩
  have payment : e * height e p = p.c + sag e p.t := by
    rw [height,mul_div_cancel₀ _ d.pos.ne']
  have he := d.pos
  have inner := mul_pos he deep
  have t0 : 0 < p.t := by linarith
  have t1 : p.t < 1 := by linarith
  have sl := (slope_bounds he d.small lo (by linarith : l < 1) t0 t1).1
  have sr := (slope_bounds he d.small t0 t1 (by linarith : 0 < r) hi).2
  constructor
  · have inc := mul_lt_mul_of_pos_right sr (show 0 < r-p.t by linarith)
    have id : sag e r - sag e p.t = e*(1-p.t-r)*(r-p.t) := by unfold sag; ring
    rw [Pt.coordA unit,edgeA]
    linarith
  have inc := mul_lt_mul_of_pos_right sl (show 0 < p.t-l by linarith)
  have id : sag e p.t - sag e l = e*(1-l-p.t)*(p.t-l) := by unfold sag; ring
  rw [Pt.coordB unit,edgeB]
  linarith

theorem just_one (d : Bend e) (lo : 0 < l) (hi : r < 1) (gap : l+e < r)
    (lt : 0 < t) (ut : t < 1) (out : t ≤ l ∨ r ≤ t) :
    towardA e (edgeA e t) l r + towardB e (edgeB e t) l r = 1 := by
  have he := d.pos
  have x := decA he d.small lt ut (by linarith : 0 < r) hi
  have z : edgeB e l < edgeB e t ↔ l < t := by
    rw [← edge_rev,← edge_rev,decA he d.small (by linarith) (by linarith)
      (by linarith) (by linarith)]
    constructor <;> intro w <;> linarith
  unfold towardA towardB
  rw [x,z]
  rcases out with q|q
  · rw [yes (by linarith : t < r),no q.not_gt]
  rw [no q.not_gt,yes (by linarith : l < t)]

theorem block_depth (h : ℕ) (j : Fin b)
    (unit : p.total = 1) (c : p.c ≤ 0) (deep : 0 < height (curve b (h+1)) p) :
    2*2^(h+1) + weight (h+1) ≤
      localRow (h+1) j p + (atA (h+1) j p.a + atB (h+1) j p.b) := by
  let u := cluster (h+1) j
  let e := curve b (h+1)
  let z := crosses e p.t (height e p)
  have s := built (h+1) j
  have d := (curve_bound (Fin.pos j) (h+1)).1
  have bonus := s.bonus (t:=p.t) (interval j).1.le (interval j).2.le d.pos d.small deep
  have paid : u.spans (start j) (stop j) (fun x y => 1 + z x y) ≤
      u.spans (start j) (stop j) (fun x y => towardA e p.a x y + towardB e p.b x y) := by
    apply Tree.spans_le
    intro l r g
    obtain ⟨a,_,_,f,m⟩ := slot_bounds g
    exact both d a f unit c m deep
  rw [Tree.plus,Tree.plus,s.spans,mul_one] at paid
  rw [s.size] at bonus
  unfold localRow atA atB
  unfold u z e at paid
  omega

theorem at_sample (h : ℕ) (j : Fin b) {i : Fin b} (m : sample (h+1) i t) :
    let e := curve b (h+1)
    atA (h+1) j (edgeA e t) + atB (h+1) j (edgeB e t) = weight (h+1) := by
  dsimp only
  rw [atA,atB,← Tree.plus,← mul_one (weight _),← (built (h+1) j).spans]
  have d := (curve_bound (Fin.pos j) (h+1)).1
  apply Tree.spans_eq
  intro l r g
  obtain ⟨a,_,_,f,gap⟩ := slot_bounds g
  exact just_one d a f gap (sample_bounds m).1 (sample_bounds m).2 (no_inside j m g)

end Nested
