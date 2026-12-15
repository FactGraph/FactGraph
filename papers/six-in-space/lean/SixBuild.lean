import SixTree

/-!
Give the two child clusters centres at equal distances from their
parent. A second application of the squaring rule separates the
child clusters from one another.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

def shrink (g : ℝ) := g^2 / 1000

def make : ℕ → ℝ → ℝ → Tree
  | 0, c, _ => .leaf c
  | h+1, c, g => .fork (make h (c-shrink g) (shrink g))
      (make h (c+shrink g) (shrink g))

def radius : ℕ → ℝ → ℝ
  | 0, g => shrink g
  | h+1, g => radius h (shrink g)

variable {h : ℕ} {e c g a b : ℝ}

theorem smaller (p : 0 < g) (q : g ≤ 1) :
    0 < shrink g ∧ shrink g ≤ 1 ∧ 1000 * shrink g ≤ g := by
  have r := pow_le_of_le_one p.le q (show (2:ℕ) ≠ 0 by decide)
  exact ⟨by unfold shrink; positivity,by unfold shrink; linarith,by unfold shrink; linarith⟩

theorem radial (h : ℕ) (p : 0 < g) (q : g ≤ 1) :
    0 < radius h g ∧ radius h g ≤ shrink g := by
  induction h generalizing g with
  | zero => exact ⟨(smaller p q).1,le_rfl⟩
  | succ h ih =>
    obtain ⟨a,b,_⟩ := smaller p q
    obtain ⟨x,y⟩ := ih a b
    exact ⟨x,by rw [radius]; linarith [(smaller a b).2.2]⟩

theorem make_rev (h : ℕ) (c g : ℝ) : (make h c g).rev = make h (1-c) g := by
  induction h generalizing c g with
  | zero => rfl
  | succ h ih =>
    rw [make,Tree.rev,ih,ih,make,show 1-(c+shrink g) = 1-c-shrink g by ring,
      show 1-(c-shrink g) = 1-c+shrink g by ring]

theorem make_bounds (h : ℕ) (c : ℝ) (p : 0 < g) (q : g ≤ 1) :
    c - 2*shrink g ≤ (make h c g).lo ∧ (make h c g).lo ≤ (make h c g).hi ∧
    (make h c g).hi ≤ c + 2*shrink g := by
  induction h generalizing c g with
  | zero =>
    have hp := (smaller p q).1
    simp only [make,Tree.lo,Tree.hi]
    exact ⟨by linarith,le_rfl,by linarith⟩
  | succ h ih =>
    obtain ⟨a,b,_⟩ := smaller p q
    obtain ⟨l1,l2,l3⟩ := ih (c-shrink g) a b
    obtain ⟨r1,r2,r3⟩ := ih (c+shrink g) a b
    have t := (smaller a b).2.2
    simp only [make,Tree.lo,Tree.hi]
    exact ⟨by linarith,by linarith,by linarith⟩

theorem grow (h : ℕ) (p : 0 < g) (q : g ≤ 1) (tiny : e ≤ radius h g)
    (left : a + 3*g/2 ≤ c) (right : c + 3*g/2 ≤ b) :
    Good e h a b (make h c g) := by
  induction h generalizing c g a b with
  | zero =>
    rw [make]
    have k := tiny.trans (radial 0 p q).2
    unfold shrink at k
    exact .leaf ⟨le_rfl,g,p,q,by linarith,by linarith,by nlinarith,by nlinarith⟩
  | succ h ih =>
    obtain ⟨u,v,w⟩ := smaller p q
    have step := (smaller u v).2.2
    obtain ⟨l1,l2,l3⟩ := make_bounds h (c-shrink g) u v
    obtain ⟨r1,r2,r3⟩ := make_bounds h (c+shrink g) u v
    have small := tiny.trans (radial (h+1) p q).2
    rw [radius] at tiny
    rw [make]
    refine .fork ⟨by linarith,g,p,q,by linarith,by linarith,?_,?_⟩
      (ih u v tiny (by linarith) (by linarith))
      (ih u v tiny (by linarith) (by linarith))
    · have id : g^2 = 1000 * shrink g := by unfold shrink; ring
      linarith
    unfold shrink at small
    nlinarith

end Nested
