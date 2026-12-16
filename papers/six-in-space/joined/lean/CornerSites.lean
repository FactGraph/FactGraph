import JoinedPadding

/-!
Use one common curvature chosen after the parameters. All the
isolating cuts are made on the final finite set of marks.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

abbrev Params := ℝ → Prop

structure Valid (T : Params) : Prop where
  fin : (setOf T).Finite
  bounds : ∀ t, T t → 0 < t ∧ t < 1

def seed (e : ℝ) (T : Params) (p : Pt) :=
  p = tip ∨ ∃ t, T t ∧ p = onBow e t

def cloud (e : ℝ) (T : Params) (p : Pt) :=
  seed e T p ∨ seed e T p.rot ∨ seed e T p.rot.rot

variable {T U : Params} {e t : ℝ} {p : Pt}

theorem member (m : T t) : cloud e T (onBow e t) :=
  .inl (.inr ⟨t,m,rfl⟩)

theorem frame (d : Bend e) (v : Valid T) : Sites e (cloud e T) := by
  have small : (setOf (seed e T)).Finite := by
    apply ((v.fin.image (onBow e)).insert tip).subset
    rintro x (rfl|⟨u,m,rfl⟩)
    · exact .inl rfl
    exact .inr ⟨u,m,rfl⟩
  have finite : (setOf (cloud e T)).Finite := by
    apply (small.union ((small.image (fun p => p.rot.rot)).union (small.image Pt.rot))).subset
    rintro x (a|a|a)
    · exact .inl a
    · exact .inr (.inl ⟨_,a,rfl⟩)
    exact .inr (.inr ⟨_,a,rfl⟩)
  refine ⟨d,.inl (.inl rfl),?_,finite,?_⟩
  · rintro x (m|m|m)
    · exact .inr (.inr m)
    · exact .inl m
    exact .inr (.inl m)
  have q (x) (m : seed e T x) : Shape e x ∧ Shape e x.rot ∧ Shape e x.rot.rot := by
    rcases m with rfl|⟨t,h,rfl⟩
    · refine ⟨Shape.plain d.pos ?_ ?_ ?_ ?_ (.inl ?_),
        Shape.plain d.pos ?_ ?_ ?_ ?_ (.inr rfl),Shape.plain d.pos ?_ ?_ ?_ ?_ (.inl ?_)⟩ <;>
        norm_num [tip,Pt.t,Pt.total,Pt.rot]
    exact shaped d (v.bounds _ h).1 (v.bounds _ h).2
  rintro x (m|m|m)
  · exact (q x m).1
  · exact (q _ m).2.2
  exact (q _ m).2.1

def inside (p : Pt) := 0 < p.a ∧ 0 < p.b ∧ 0 < p.c
def central (z : ℝ) (p : Pt) := z ≤ p.a ∧ z ≤ p.b ∧ z ≤ p.c

/-- A layer with a possible shortage D, confined to the central region. -/
structure Fit (S : Region) (k Z D : ℕ) (z : ℝ) (f : Tally) : Prop where
  pay : Pays S (3*k + 3*Z) f
  exactAt : ∀ p, S p → f p = k
  cover : ∀ p, Away S p → k ≤ f p + D
  near : ∀ p, Away S p → ¬central z p → k ≤ f p

/-- The promised coverage must still work after later groups are added.
Those marks can lie only outside the old interval. -/
def Space (T : Params) (z : ℝ) :=
  0 < z ∧ z ≤ 1/10 ∧ Valid T ∧ ∀ t, T t → z < t ∧ t < 1-z

def Extends (U T : Params) (z : ℝ) :=
  Valid U ∧ (∀ t, T t → U t) ∧ ∀ t, U t → T t ∨ t < z ∨ 1-z < t

def Possible (k Z D : ℕ) :=
  ∃ T z, Space T z ∧ ∀ e, 0 < e → e ≤ z → ∀ U, Extends U T z →
    ∃ f, Fit (cloud e U) k Z D z f

end Joined.Corner
