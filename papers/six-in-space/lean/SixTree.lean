import SixLedger

/-!
Nested intervals. The leaves are real parameters. At a fork the opposite
child supplies one outside neighbour for each of the two subtrees.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

inductive Tree
  | leaf (x : ℝ)
  | fork (u v : Tree)

namespace Tree
def lo : Tree → ℝ
  | .leaf x => x
  | .fork u _ => u.lo

def hi : Tree → ℝ
  | .leaf x => x
  | .fork _ v => v.hi

def has : Tree → ℝ → Prop
  | .leaf x, t => t = x
  | .fork u v, t => u.has t ∨ v.has t

def n : Tree → ℕ
  | .leaf _ => 1
  | .fork u v => u.n + v.n

def gaps : Tree → (ℝ → ℝ → ℕ) → ℕ
  | .leaf _, _ => 0
  | .fork u v, f => u.gaps f + v.gaps f + u.n * f u.hi v.lo

def rev : Tree → Tree
  | .leaf x => .leaf (1-x)
  | .fork u v => .fork v.rev u.rev

@[simp] theorem ends (u : Tree) : u.rev.lo = 1-u.hi ∧ u.rev.hi = 1-u.lo := by
  induction u with
  | leaf => exact ⟨rfl,rfl⟩
  | fork _ _ h k => exact ⟨k.1,h.2⟩

@[simp] theorem n_rev (u : Tree) : u.rev.n = u.n := by
  induction u <;> simp [rev,n, *,add_comm]

@[simp] theorem has_rev (u : Tree) (t : ℝ) : u.rev.has (1-t) ↔ u.has t := by
  induction u <;> simp [rev,has, *,or_comm]

theorem fin (u : Tree) : (setOf u.has).Finite := by
  induction u with
  | leaf x => exact Set.finite_singleton x
  | fork _ _ h k => exact h.union k

theorem pos (u : Tree) : 0 < u.n := by
  induction u <;> simp [n, *]

end Tree

def mass : ℕ → ℕ
  | 0 => 0
  | h+1 => 2*mass h + 2^h

theorem twice_mass (h : ℕ) : 2*mass h = h*2^h := by
  induction h with
  | zero => simp [mass]
  | succ h ih => rw [mass,pow_succ]; nlinarith

/-- The separation supplied by the two outside neighbours. -/
structure Room (e a b l r : ℝ) : Prop where
  le : l ≤ r
  pad : ∃ g : ℝ, 0 < g ∧ g ≤ 1 ∧ a + g ≤ l ∧ r + g ≤ b ∧
    100*(r-l) ≤ g^2 ∧ 100*e < g^2

inductive Good (e : ℝ) : ℕ → ℝ → ℝ → Tree → Prop
  | leaf {a b x} (space : Room e a b x x) : Good e 0 a b (.leaf x)
  | fork {h a b u v} (space : Room e a b u.lo v.hi)
    (left : Good e h a v.lo u) (right : Good e h u.hi b v) :
    Good e (h+1) a b (.fork u v)

variable {a b e l r t : ℝ} {h : ℕ} {u v : Tree}

theorem Room.order (s : Room e a b l r) : a < l ∧ l ≤ r ∧ r < b ∧
    e < l-a ∧ e < b-r := by
  obtain ⟨g,p,w,i,j,_,z⟩ := s.pad
  have sq := pow_le_of_le_one p.le w (show (2:ℕ) ≠ 0 by decide)
  exact ⟨by linarith,s.le,by linarith,by linarith,by linarith⟩

theorem Good.size (s : Good e h a b u) : u.n = 2^h := by
  induction s with
  | leaf => simp [Tree.n]
  | fork _ _ _ x y => rw [Tree.n,x,y,pow_succ]; omega

theorem Good.space (s : Good e h a b u) : Room e a b u.lo u.hi := by
  cases s with
  | leaf r => exact r
  | fork r => exact r

theorem Good.edges (s : Good e h a b u) : u.has u.lo ∧ u.has u.hi := by
  induction s with
  | leaf => exact ⟨rfl,rfl⟩
  | fork _ _ _ j k => exact ⟨Or.inl j.1, Or.inr k.2⟩

theorem Good.range (s : Good e h a b u) (p : u.has t) : u.lo ≤ t ∧ t ≤ u.hi := by
  induction s with
  | leaf => change t = _ at p; exact ⟨p.ge,p.le⟩
  | fork _ x y j k =>
    rw [Tree.has] at p
    rw [Tree.lo,Tree.hi]
    have sep := y.space.order.1
    rcases p with p|p
    · exact ⟨(j p).1,(j p).2.trans (sep.le.trans y.space.le)⟩
    exact ⟨x.space.le.trans (sep.le.trans (k p).1),(k p).2⟩

theorem Good.gaps_const (s : Good e h a b u) (c : ℕ) :
    u.gaps (fun _ _ => c) = mass h * c := by
  induction s with
  | leaf => simp [Tree.gaps,mass]
  | fork _ x _ j k => rw [Tree.gaps,j,k,x.size,mass]; ring

theorem Good.reflect (s : Good e h a b u) (f : ℝ → ℝ → ℕ) :
    u.rev.gaps f = u.gaps (fun x y => f (1-y) (1-x)) := by
  induction s with
  | leaf => rfl
  | fork _ x y j k =>
    rw [Tree.rev,Tree.gaps,Tree.gaps,k,j,Tree.n_rev,y.size,x.size,
      (Tree.ends _).1,(Tree.ends _).2,add_comm (Tree.gaps _ _) (Tree.gaps _ _)]

end Nested
