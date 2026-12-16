import BatchWalk

/-!
The extra upper chord crosses the complete span of both groups.
The two extreme lower chords are the only ones that have to be
checked when all ordinary upper chords hit.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {P Q : Seq} {s : ℕ} {a d e l p q r t y : ℝ} {S : Region}

structure Span (e : ℝ) (l p q r : ℝ) (s : ℕ) (P Q : Seq) : Prop where
  left : Room e (P 0) q l p
  right : Room e p (Q s) q r
  order : Steps P Q s
  bounds : ∀ i ≤ s, 0 < P i ∧ P i < Q i ∧ Q i < 1
  first : q ≤ Q 0
  last : P s ≤ p

def hits (P Q : Seq) (s : ℕ) (l r t y : ℝ) :=
  zig P Q s t y + over l r t y

theorem Span.ends (v : Span e l p q r s P Q) : 0 < l ∧ l < r ∧ r < 1 :=
  ⟨(v.bounds 0 (Nat.zero_le _)).1.trans v.left.order.1,
    v.left.le.trans_lt (v.left.order.2.2.1.trans_le v.right.le),
    v.right.order.2.2.1.trans (v.bounds s le_rfl).2.2⟩

theorem widen {u v x z : ℝ} (a : u ≤ x) (b : z ≤ v) (c : x < z) (p : 0 < y)
    (miss : (t-u)*(v-t) ≤ y) : (t-x)*(z-t) ≤ y := by
  rcases le_or_gt t x with l|l
  · exact (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr l)
      (sub_nonneg.mpr (l.trans c.le))).trans p.le
  rcases le_or_gt z t with r|r
  · exact (mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr l.le)
      (sub_nonpos.mpr r)).trans p.le
  exact (mul_le_mul (by linarith) (by linarith) (sub_nonneg.mpr r.le)
    (sub_nonneg.mpr (a.trans l.le))).trans miss

theorem Span.away (v : Span e l p q r s P Q) (hy : 0 < y) :
    s+1 ≤ hits P Q s l r t y := by
  obtain ⟨x,z⟩ := between (t:=t) v.order hy
  unfold hits over
  unfold under at x z
  by_cases left : y < (t-P 0)*(Q 0-t)
  · rw [yes left] at x
    omega
  by_cases right : y < (t-P s)*(Q s-t)
  · rw [yes right] at z
    omega
  have lo : (t-P 0)*(q-t) ≤ y :=
    widen le_rfl v.first (by linarith [v.left.order]) hy (le_of_not_gt left)
  have hi : (t-p)*(Q s-t) ≤ y :=
    widen v.last le_rfl (by linarith [v.right.order]) hy (le_of_not_gt right)
  rw [yes (join_all v.left v.right lo hi)]
  omega

theorem Span.marked (v : Span e l p q r s P Q)
    (whereAt : t ≤ P 0 ∨ Q s ≤ t ∨ l ≤ t ∧ t ≤ r) :
    hits P Q s l r t 0 = s+1 := by
  have base := on_axis v.order (v.bounds s le_rfl).2.1 t
  have a := v.left.order
  have b := v.right.order
  unfold hits over
  rcases whereAt with w|w|⟨u,w⟩
  · rw [yes (mul_neg_of_neg_of_pos (by linarith : t-l < 0) (by linarith : 0 < r-t))]
    rw [no w.not_gt, no (show ¬ Q s ≤ t by linarith)] at base
    omega
  · rw [yes (mul_neg_of_pos_of_neg (by linarith : 0 < t-l) (by linarith : r-t < 0))]
    rw [yes w,yes (show P 0 < t by linarith)] at base
    omega
  rw [no (mul_nonneg (sub_nonneg.mpr u) (sub_nonneg.mpr w)).not_gt]
  rw [no (show ¬ Q s ≤ t by linarith),yes (show P 0 < t by linarith)] at base
  omega

theorem Span.above (v : Span e l p q r s P Q) {w : Pt} (pe : 0 < e)
    (ht : 0 ≤ w.t ∧ w.t ≤ 1) (c : 0 < w.c) :
    hits P Q s l r w.t (height e w) = s+1 := by
  have hy : 0 < height e w := div_pos (add_pos_of_pos_of_nonneg c (mul_nonneg (mul_nonneg pe.le ht.1)
      (sub_nonneg.mpr ht.2))) pe
  have good (u z : ℝ) (x : 0 < u) (k : u < z) (j : z < 1) :
      (w.t-u)*(z-w.t) < height e w := by
    rw [above_line pe,line]
    exact add_pos_of_pos_of_nonneg c
      (secant_pos pe x (by linarith) (by linarith) j ht.1 ht.2).le
  obtain ⟨x,k,j⟩ := v.ends
  rw [hits,high v.order v.bounds hy good,over,yes (good _ _ x k j)]

theorem Span.paid (v : Span e l p q r s P Q) (shape : Sites e S)
    (labels : ∀ i < s, S (onBow e (P (i+1))) ∧ S (onBow e (Q i)))
    (last : ∃ w, P s < w ∧ w < Q s ∧ S (onBow e w)) :
    Pays S (4*s+2) (fun w => hits P Q s l r w.t (height e w)) := by
  have paired := Pays.sum (S:=S) (n:=4)
    (F:=fun i w => pair (P i) (P (i+1)) (Q i) w.t (height e w))
    (range s) (by
      intro i hi
      have b := mem_range.mp hi
      obtain ⟨a,m,_⟩ := v.order i b
      obtain ⟨x,z⟩ := labels i b
      have h := shape.lower a m x
      have p := (v.bounds i b.le).1.trans a
      exact (((h.add (shape.upper p (p.trans m))).add (shape.single _ x)).add
        (shape.single _ z)))
  obtain ⟨w,x,z,m⟩ := last
  rw [show 4*s+2 = (range s).card*4+1+1 by rw [card_range]; omega]
  exact (paired.add (shape.lower x z m)).add (shape.upper v.ends.1
    (v.ends.1.trans v.ends.2.1))

end Joined.Batch
