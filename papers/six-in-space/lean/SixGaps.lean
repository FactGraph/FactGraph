import SixBonus

/-!
The two end gaps and all internal gaps. Weight each internal gap
by the number of leaves in one of the two halves it separates.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {A B a b e l r t y : ℝ} {h : ℕ} {u v : Tree}

def Tree.gap : Tree → ℝ → ℝ → Prop
  | .leaf _, _, _ => False
  | .fork u v, x, z => u.gap x z ∨ v.gap x z ∨ (x = u.hi ∧ z = v.lo)

def Tree.slot (u : Tree) (a b x z : ℝ) :=
  u.gap x z ∨ (x = a ∧ z = u.lo) ∨ (x = u.hi ∧ z = b)

theorem Good.gap (s : Good e h a b u) (q : u.gap l r) :
    u.lo ≤ l ∧ r ≤ u.hi ∧ l + e < r ∧ ∀ x, u.has x → x ≤ l ∨ r ≤ x := by
  induction s with
  | leaf => contradiction
  | @fork h a b u v _ x z i j =>
    have ux := x.space.order
    have vz := z.space.order
    simp only [Tree.lo,Tree.hi,Tree.has]
    rcases q with q|q|⟨rfl,rfl⟩
    · obtain ⟨low,high,wide,empty⟩ := i q
      refine ⟨low,by linarith,wide,?_⟩
      rintro t (w|w)
      · exact empty t w
      exact Or.inr (by linarith [(z.range w).1])
    · obtain ⟨low,high,wide,empty⟩ := j q
      refine ⟨by linarith,high,wide,?_⟩
      rintro t (w|w)
      · exact Or.inl (by linarith [(x.range w).2])
      exact empty t w
    exact ⟨ux.2.1,vz.2.1,by linarith,fun t ht =>
      ht.imp (fun w => (x.range w).2) (fun w => (z.range w).1)⟩

theorem Good.slot (s : Good e h a b u) (q : u.slot a b l r) :
    a ≤ l ∧ r ≤ b ∧ l + e < r ∧ ∀ x, u.site a b x → x ≤ l ∨ r ≤ x := by
  have o := s.space.order
  rcases q with q|⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · obtain ⟨lo,hi,wide,empty⟩ := s.gap q
    refine ⟨by linarith,by linarith,wide,?_⟩
    rintro x (rfl|rfl|hx)
    · left; linarith
    · right; linarith
    exact empty x hx
  · refine ⟨le_rfl,by linarith,by linarith,?_⟩
    rintro x (rfl|rfl|hx)
    · exact .inl le_rfl
    · right; linarith
    exact Or.inr (s.range hx).1
  refine ⟨by linarith,le_rfl,by linarith,?_⟩
  rintro x (rfl|rfl|hx)
  · left; linarith
  · exact .inr le_rfl
  exact Or.inl (s.range hx).2

variable {f g : ℝ → ℝ → ℕ}

theorem Tree.gaps_le (k : ∀ x z, u.gap x z → f x z ≤ g x z) : u.gaps f ≤ u.gaps g := by
  induction u with
  | leaf => exact le_rfl
  | fork u v i j =>
    exact Nat.add_le_add (Nat.add_le_add (i fun x z h => k x z (.inl h))
      (j fun x z h => k x z (.inr (.inl h))))
        (Nat.mul_le_mul_left _ (k _ _ (.inr (.inr ⟨rfl,rfl⟩))))

theorem Tree.spans_le (k : ∀ x z, u.slot a b x z → f x z ≤ g x z) :
    u.spans a b f ≤ u.spans a b g :=
  Nat.add_le_add (Nat.add_le_add (Tree.gaps_le fun x z h => k x z (.inl h))
    (Nat.mul_le_mul_left _ (k _ _ (.inr (.inl ⟨rfl,rfl⟩)))))
    (Nat.mul_le_mul_left _ (k _ _ (.inr (.inr ⟨rfl,rfl⟩))))

theorem Tree.spans_eq (k : ∀ x z, u.slot a b x z → f x z = g x z) :
    u.spans a b f = u.spans a b g :=
  le_antisymm (Tree.spans_le fun x z h => (k x z h).le) (Tree.spans_le fun x z h => (k x z h).ge)

theorem Tree.plus (u : Tree) (a b : ℝ) (f g : ℝ → ℝ → ℕ) :
    u.spans a b (fun x z => f x z + g x z) = u.spans a b f + u.spans a b g := by
  have eq : u.gaps (fun x z => f x z + g x z) = u.gaps f + u.gaps g := by
    induction u with
    | leaf => rfl
    | fork _ _ i j => simp only [Tree.gaps,i,j]; ring
  simp only [Tree.spans,eq]
  ring

def weight (h : ℕ) := mass h + 2^h

theorem Good.spans (s : Good e (h+1) a b u) (k : ℕ) :
    u.spans a b (fun _ _ => k) = weight (h+1)*k := by
  rw [Tree.spans,s.gaps_const,s.size,weight,pow_succ,Nat.mul_div_cancel _ (by decide : 0 < 2)]
  ring

theorem Good.reverse (s : Good e h a b u) (f : ℝ → ℝ → ℕ) :
    u.rev.spans (1-b) (1-a) f = u.spans a b (fun x y => f (1-y) (1-x)) := by
  rw [Tree.spans,Tree.spans,s.reflect,Tree.n_rev,(Tree.ends _).1,(Tree.ends _).2]
  omega

end Nested
