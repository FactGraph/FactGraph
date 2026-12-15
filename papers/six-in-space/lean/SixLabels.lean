import SixLocal

/-!
At a label its two upper tests both miss. The two singletons there
replace them. At either end use n singleton cuts. Every test has
exactly the target coverage.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b e l r t y : ℝ} {h : ℕ} {u v : Tree}

theorem Good.beside (s : Good e h a b u) (ta : A ≤ t) (tb : t ≤ B) (Aa : A ≤ a) (bB : b ≤ B)
    (out : t ≤ a ∨ b ≤ t) : u.count A B a b t 0 = u.n := by
  induction s with
  | @leaf a b x z =>
    have h := z.order
    rw [Tree.count,Tree.n,over,over,atSite]
    rcases out with d|d
    · have ht : t < x := d.trans_lt h.1
      rw [no (mul_nonneg (sub_nonneg.mpr ta) (sub_nonneg.mpr ht.le)).not_gt,
        yes (mul_neg_of_neg_of_pos (sub_neg.mpr ht) (sub_pos.mpr (lt_of_lt_of_le ht
          (by linarith)))),no fun h => ht.ne h.1]
    have ht : x < t := h.2.2.1.trans_le d
    rw [yes (mul_neg_of_pos_of_neg (sub_pos.mpr (by linarith : A < t)) (sub_neg.mpr ht)),
      no (mul_nonneg (sub_nonneg.mpr ht.le) (sub_nonneg.mpr tb)).not_gt,no fun h => ht.ne' h.1]
  | @fork h a b u v _ x z i j =>
    have q := x.space.order
    have w := z.space.order
    have k : ¬ (0:ℝ) < (t-a)*(b-t) := by
      rcases out with d|d
      · exact (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr d) (by linarith)).not_gt
      exact (mul_nonpos_of_nonneg_of_nonpos (by linarith) (sub_nonpos.mpr d)).not_gt
    rw [Tree.count,Tree.n,under,no k,mul_zero,add_zero]
    exact congrArg₂ _ (i Aa (by linarith) (by rcases out with d|d; exact .inl d; right; linarith))
      (j (by linarith) bB (by rcases out with d|d; left; linarith; exact .inr d))

theorem Good.at_label (s : Good e h a b u) (left : A ≤ a) (right : b ≤ B)
    (pt : u.has t) : u.count A B a b t 0 = 2*u.n := by
  induction s with
  | @leaf _ _ x _ =>
    change t=x at pt
    subst t
    norm_num [Tree.count,Tree.n,over,atSite,tick]
  | @fork h a b u v space x z i j =>
    obtain ⟨al,_,rb,_⟩ := space.order
    have l := x.space.order
    have r := z.space.order
    have eq := x.size.trans z.size.symm
    have hit : a < t ∧ t < b := by
      rcases pt with d|d
      · have m := x.range d
        constructor <;> linarith
      have m := z.range d
      constructor <;> linarith
    rw [Tree.count,Tree.n,under,yes (mul_pos (sub_pos.mpr hit.1) (sub_pos.mpr hit.2)),mul_one]
    rcases pt with d|d
    · rw [i left (by linarith) d,z.beside (left.trans hit.1.le) (hit.2.le.trans right)
        (by linarith) right (.inl (x.range d).2)]
      omega
    rw [j (by linarith) right d,x.beside (left.trans hit.1.le) (hit.2.le.trans right)
      left (by linarith) (.inr (z.range d).1)]
    omega

theorem Good.all_over (s : Good e h a b u) (left : A ≤ a) (right : b ≤ B)
    (noMark : ∀ x, u.has x → ¬(t=x ∧ y=0))
    (high : ∀ i j : ℝ, A ≤ i → i < j → j ≤ B → (t-i)*(j-t) < y) :
    u.count A B a b t y = 2*u.n := by
  induction s with
  | @leaf a b x z =>
    have q := z.order
    rw [Tree.count,Tree.n,over,over,atSite,no (noMark x rfl),
      yes (high A x le_rfl (by linarith) (by linarith)),
      yes (high x B (by linarith) (by linarith) le_rfl)]
  | @fork h a b u v space x z i j =>
    have l := x.space.order
    have r := z.space.order
    rw [Tree.count,Tree.n,under,no (high _ _ left (by linarith) right).not_gt,
      i left (by linarith) (fun w hw => noMark w (.inl hw)),
      j (by linarith) right (fun w hw => noMark w (.inr hw))]
    omega

def Tree.panel (u : Tree) (a b t y : ℝ) : ℕ :=
  u.count a b a b t y + u.n * atSite a t y + u.n * atSite b t y

def Tree.site (u : Tree) (a b t : ℝ) := t=a ∨ t=b ∨ u.has t

theorem Good.exact_site (s : Good e h a b u) (pt : u.site a b t) :
    u.panel a b t 0 = 2*u.n := by
  obtain ⟨al,lr,rb,_⟩ := s.space.order
  have lt : a < b := by linarith
  unfold Tree.panel atSite
  rcases pt with rfl|rfl|pt
  · rw [s.beside le_rfl lt.le le_rfl le_rfl (.inl le_rfl),yes ⟨rfl,rfl⟩,no fun e => lt.ne e.1]
    omega
  · rw [s.beside lt.le le_rfl le_rfl le_rfl (.inr le_rfl),no fun e => lt.ne' e.1,yes ⟨rfl,rfl⟩]
    omega
  have m := s.range pt
  rw [s.at_label le_rfl le_rfl pt,no fun e => (show t ≠ a by linarith) e.1,
    no fun e => (show t ≠ b by linarith) e.1]
  omega

theorem Good.outside (s : Good e h a b u) (out : t < a ∨ b < t)
    (pos : 0 ≤ y) : u.panel a b t y = 2*u.n := by
  have ord := s.space.order
  have l : t ≠ a ∧ t ≠ b := by rcases out with d|d <;> constructor <;> linarith
  unfold Tree.panel atSite
  rw [no fun d => l.1 d.1,no fun d => l.2 d.1,mul_zero,add_zero,add_zero]
  apply s.all_over le_rfl le_rfl
  · intro x hx e
    have g := s.range hx
    rcases out with d|d <;> linarith [e.1]
  intro i j ij jk kl
  apply lt_of_lt_of_le _ pos
  rcases out with d|d
  · exact mul_neg_of_neg_of_pos (by linarith) (by linarith)
  exact mul_neg_of_pos_of_neg (by linarith) (by linarith)

end Nested
