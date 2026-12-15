import SixLabels

/-!
An end gap needs at most half the number of labels. At the
two outer endpoints an equality on a payment is safe.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {A B a b e l r t y : ℝ} {h : ℕ} {u v : Tree}

def Tree.spans (u : Tree) (a b : ℝ) (f : ℝ → ℝ → ℕ) :=
  u.gaps f + u.n/2 * f a u.lo + u.n/2 * f u.hi b

theorem Good.above (s : Good e h a b u) (ypos : 0 < y)
    (high : ∀ i j : ℝ, a ≤ i → i < j → j ≤ b → (t-i)*(j-t) < y) :
    u.panel a b t y = 2*u.n := by
  unfold Tree.panel atSite
  rw [no fun d => ypos.ne' d.2,no fun d => ypos.ne' d.2,mul_zero,add_zero,add_zero]
  exact s.all_over le_rfl le_rfl (fun _ _ d => ypos.ne' d.2) high

theorem Good.half (s : Good e (h+1) a b u) (ly : 0 < y)
    (ta : a ≤ t) (tb : t ≤ b) (low : y < (t-a)*(b-t)) :
    2*u.n ≤ u.panel a b t y + u.n/2 := by
  cases s with
  | @fork _ _ _ u v _ x z =>
    have q := x.base ly ta tb
    have w := z.base ly ta tb
    have eq := x.size.trans z.size.symm
    rw [Tree.panel,Tree.count,Tree.n,under,yes low,mul_one]
    omega

theorem Good.bonus (s : Good e (h+1) a b u) (la : 0 ≤ a) (ub : b ≤ 1)
    (pe : 0 < e) (se : e ≤ 1/10) (ly : 0 < y) :
    2*u.n ≤ u.panel a b t y + u.spans a b (crosses e t y) := by
  rcases lt_or_ge t a with p|ta
  · rw [s.outside (.inl p) ly.le]; omega
  rcases lt_or_ge b t with p|tb
  · rw [s.outside (.inr p) ly.le]; omega
  rcases lt_or_ge y ((t-a)*(b-t)) with low|high
  · have levy := mul_lt_of_lt_one_left ly (show e < 1 by linarith)
    have tl : y < t-a := low.trans_le
      (mul_le_of_le_one_right (sub_nonneg.mpr ta) (by linarith))
    have tr : y < b-t := low.trans_le
      (mul_le_of_le_one_left (sub_nonneg.mpr tb) (by linarith))
    have half := s.half ly ta tb low
    rw [Tree.spans]
    rcases lt_or_ge (t+e*y) u.lo with l|l
    · have H : crosses e t y a u.lo = 1 := yes ⟨by linarith,l⟩
      rw [H,mul_one]; omega
    rcases lt_or_ge (u.hi+e*y) t with r|r
    · have H : crosses e t y u.hi b = 1 := yes ⟨r,by linarith⟩
      rw [H,mul_one]; omega
    have full := s.near ta tb la ub pe se ly (by linarith) l r
    rw [Tree.panel]
    omega
  rw [Tree.panel]
  refine le_trans (s.double (A:=a) (B:=b) (t:=t) (y:=y) ?_) (by omega)
  intro x hx
  have ord := s.space.order
  have span := s.range hx
  constructor
  · rcases ta.eq_or_lt with eq|lt
    · simpa [← eq] using ly
    exact lt_of_lt_of_le
      (mul_lt_mul_of_pos_left (show x-t < b-t by linarith) (sub_pos.mpr lt)) high
  rcases tb.eq_or_lt with eq|lt
  · simpa [eq] using ly
  exact lt_of_lt_of_le
    (mul_lt_mul_of_pos_right (show t-x < t-a by linarith) (sub_pos.mpr lt)) high

end Nested
