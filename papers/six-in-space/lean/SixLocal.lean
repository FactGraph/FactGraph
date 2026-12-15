import SixTree

/-!
The local calculation in a block. Its ends are A and B. For each
subtree a and b are the two neighbours outside its interval.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

def atSite (x t y : ℝ) := tick (t = x ∧ y = 0)
def over (a b t y : ℝ) := tick ((t-a)*(b-t) < y)
def under (a b t y : ℝ) := tick (y < (t-a)*(b-t))
def crosses (e t y x z : ℝ) := tick (x+e*y < t ∧ t+e*y < z)

def Tree.count (A B : ℝ) : Tree → ℝ → ℝ → ℝ → ℝ → ℕ
  | .leaf x, _, _, t, y =>
    over A x t y + over x B t y + 2 * atSite x t y
  | .fork u v, a, b, t, y =>
    u.count A B a v.lo t y + v.count A B u.hi b t y + u.n * under a b t y

variable {A B a b e l r t y : ℝ} {h : ℕ} {u v : Tree}

theorem Good.base (s : Good e h a b u) (ly : 0 < y) (ta : A ≤ t) (tb : t ≤ B) :
    u.n ≤ u.count A B a b t y := by
  induction s with
  | @leaf _ _ x _ =>
    rw [Tree.n,Tree.count]
    rcases le_total t x with ht|ht
    · have H : over x B t y = 1 := yes ((mul_nonpos_of_nonpos_of_nonneg
        (sub_nonpos.mpr ht) (sub_nonneg.mpr tb)).trans_lt ly)
      omega
    have H : over A x t y = 1 := yes ((mul_nonpos_of_nonneg_of_nonpos
      (sub_nonneg.mpr ta) (sub_nonpos.mpr ht)).trans_lt ly)
    omega
  | fork _ _ _ i j => rw [Tree.count,Tree.n]; omega

theorem Good.double (s : Good e h a b u)
    (full : ∀ x, u.has x → (t-A)*(x-t) < y ∧ (t-x)*(B-t) < y) :
    2*u.n ≤ u.count A B a b t y := by
  induction s with
  | @leaf _ _ x _ =>
    have H := full x rfl
    rw [Tree.count,Tree.n,over,over,yes H.1,yes H.2]
    omega
  | fork _ _ _ i j =>
    have hi := i fun x hx => full x (.inl hx)
    have hj := j fun x hx => full x (.inr hx)
    rw [Tree.count,Tree.n]
    omega

theorem Good.miss (s : Good e h a b u)
    (ta : A ≤ t) (tb : t ≤ B) (la : 0 ≤ A) (ub : B ≤ 1)
    (left : u.lo-e ≤ t) (right : t ≤ u.hi+e) (low : (t-a)*(b-t) ≤ y) :
    2*u.n ≤ u.count A B a b t y := by
  obtain ⟨g,p,w,i,j,nar,sm⟩ := s.space.pad
  have eg : e < g/4 := by nlinarith
  have deep : g^2/2 < y := by
    have prod := mul_le_mul (show 3*g/4 ≤ t-a by linarith)
      (show 3*g/4 ≤ b-t by linarith) (by positivity) (by linarith)
    nlinarith
  apply s.double
  intro x hx
  obtain ⟨lx,ux⟩ := s.range hx
  have small : x-t < y ∧ t-x < y := ⟨by linarith,by linarith⟩
  have pos : 0 < y := lt_trans (by positivity) deep
  constructor
  · nlinarith [mul_nonneg (show 0 ≤ 1-(t-A) by linarith) (show 0 ≤ y by linarith),
      mul_nonneg (sub_nonneg.mpr ta) (show 0 ≤ y-(x-t) by linarith)]
  nlinarith [mul_nonneg (show 0 ≤ 1-(B-t) by linarith) (show 0 ≤ y by linarith),
    mul_nonneg (sub_nonneg.mpr tb) (show 0 ≤ y-(t-x) by linarith)]

/-- A point that could fail one payment can be treated as lying in
the neighbouring interval. This includes equality in that payment. -/
theorem Good.near (s : Good e h a b u)
    (ta : A ≤ t) (tb : t ≤ B) (la : 0 ≤ A) (ub : B ≤ 1)
    (pe : 0 < e) (se : e ≤ 1/10) (ly : 0 < y) (uy : y ≤ 1)
    (left : u.lo ≤ t+e*y) (right : t ≤ u.hi+e*y) :
    2*u.n ≤ u.count A B a b t y + u.gaps (crosses e t y) := by
  induction s with
  | @leaf a b x _ =>
    change x ≤ _ at left
    change _ ≤ x + _ at right
    have p := mul_pos (show 0 < 1-e by linarith) ly
    have one : (t-A)*(x-t) < y := by
      nlinarith [mul_le_mul_of_nonneg_left (show x-t ≤ e*y by linarith)
        (sub_nonneg.mpr ta),mul_le_mul_of_nonneg_right
        (show t-A ≤ 1 by linarith) (mul_pos pe ly).le]
    have two : (t-x)*(B-t) < y := by
      nlinarith [mul_le_mul_of_nonneg_right (show t-x ≤ e*y by linarith)
        (sub_nonneg.mpr tb),mul_le_mul_of_nonneg_left
        (show B-t ≤ 1 by linarith) (mul_pos pe ly).le]
    rw [Tree.count,Tree.n,over,over,yes one,yes two]
    omega
  | @fork h a b u v space first second i j =>
    rcases lt_or_ge y ((t-a)*(b-t)) with H|H
    · rw [Tree.count,under,yes H,mul_one,Tree.gaps,Tree.n]
      have l := first.base ly ta tb
      have r := second.base ly ta tb
      have eq := first.size.trans second.size.symm
      rcases le_or_gt t (u.hi+e*y) with h1|h1
      · have hh := i left h1
        omega
      rcases le_or_gt v.lo (t+e*y) with h2|h2
      · have hh := j h2 right
        omega
      rw [crosses,yes (And.intro h1 h2),mul_one]
      omega
    have e1 : e*y ≤ e := mul_le_of_le_one_right pe.le uy
    exact (Good.fork space first second).miss ta tb la ub
      (by linarith) (by linarith) H |>.trans (Nat.le_add_right _ _)

end Nested
