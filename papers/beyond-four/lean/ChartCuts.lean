import GeometricGaps

/-!
A point is written in three barycentric coordinates. A cut need only
agree with a linear functional on the plane where their sum is one.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

@[ext] structure Pt where
  a : ℝ
  b : ℝ
  c : ℝ

namespace Pt
def total (p : Pt) := p.a + p.b + p.c
def rot (p : Pt) : Pt := ⟨p.b,p.c,p.a⟩
def rev (p : Pt) : Pt := ⟨p.b,p.a,p.c⟩
def t (p : Pt) := (1 + p.b - p.a) / 2
def vec (p : Pt) : Space 3 := ![p.a,p.b,p.c]
def read (v : Space 3) : Pt := ⟨v 0,v 1,v 2⟩

@[simp] theorem total_rot (p : Pt) : p.rot.total = p.total := by
  unfold total rot
  dsimp
  ring
@[simp] theorem total_rev (p : Pt) : p.rev.total = p.total := by
  unfold total rev
  dsimp
  ring
@[simp] theorem turn (p : Pt) : p.rot.rot.rot = p := rfl
@[simp] theorem twice (p : Pt) : p.rev.rev = p := rfl
@[simp] theorem rev_t (p : Pt) : p.rev.t = 1 - p.t := by
  unfold t rev
  dsimp
  ring
@[simp] theorem read_vec (p : Pt) : read p.vec = p := rfl
@[simp] theorem vec_read (v : Space 3) : (read v).vec = v := by
  ext i
  fin_cases i <;> rfl
theorem coordA {p : Pt} (unit : p.total = 1) : p.a = 1 - p.t - p.c/2 := by
  unfold total at unit
  unfold t
  linarith
theorem coordB {p : Pt} (unit : p.total = 1) : p.b = p.t - p.c/2 := by
  unfold total at unit
  unfold t
  linarith

theorem eval (p u : Pt) : row p.vec u.vec = p.a * u.a + p.b * u.b + p.c * u.c := by
  change (∑ i, p.vec i * u.vec i) = _
  simp [Fin.sum_univ_succ,vec,add_assoc]
end Pt

def tick (P : Prop) : ℕ := if P then 1 else 0

@[simp] theorem yes {P : Prop} (h : P) : tick P = 1 := if_pos h
@[simp] theorem no {P : Prop} (h : ¬P) : tick P = 0 := if_neg h
theorem tick_le {P Q : Prop} (h : P → Q) : tick P ≤ tick Q := by
  by_cases p : P
  · rw [yes p,yes (h p)]
  rw [no p]
  omega
theorem tick_max (P) : tick P ≤ 1 := by unfold tick; split <;> omega
theorem tick_pair {P Q} (h : P ∨ Q) : 1 + tick (P ∧ Q) = tick P + tick Q := by
  unfold tick
  split_ifs <;> first | rfl | tauto
theorem tick_compl (P) : tick P + tick (¬P) = 1 := by
  by_cases p : P <;> simp [tick,p]

/-- Any formula agreeing on this chart suffices. -/
def Flat (f : Pt → ℝ) := ∃ u : Pt, ∀ p : Pt, p.total = 1 →
  f p = p.a * u.a + p.b * u.b + p.c * u.c
def Cut (F : Pt → Prop) := ∃ f, Flat f ∧ ∀ p : Pt, p.total = 1 → (F p ↔ 0 < f p)

namespace Flat
variable {f g : Pt → ℝ}
theorem a : Flat (fun p => p.a) := by
  exact ⟨⟨1,0,0⟩,fun p _ => by simp⟩
theorem second : Flat (fun p => p.b) := by
  exact ⟨⟨0,1,0⟩,fun p _ => by simp⟩
theorem c : Flat (fun p => p.c) := by
  exact ⟨⟨0,0,1⟩,fun p _ => by simp⟩
theorem const (x : ℝ) : Flat (fun _ => x) := by
  refine ⟨⟨x,x,x⟩,fun p h => ?_⟩
  unfold Pt.total at h
  dsimp
  linear_combination -x * h
theorem sub (hf : Flat f) (hg : Flat g) : Flat (fun p => f p - g p) := by
  obtain ⟨u,hu⟩ := hf
  obtain ⟨v,hv⟩ := hg
  refine ⟨⟨u.a-v.a,u.b-v.b,u.c-v.c⟩,fun p h => ?_⟩
  dsimp
  rw [hu p h,hv p h]
  ring
theorem add (hf : Flat f) (hg : Flat g) : Flat (fun p => f p + g p) := by
  obtain ⟨u,hu⟩ := hf
  obtain ⟨v,hv⟩ := hg
  refine ⟨⟨u.a+v.a,u.b+v.b,u.c+v.c⟩,fun p h => ?_⟩
  dsimp
  rw [hu p h,hv p h]
  ring
theorem scale (x : ℝ) (hf : Flat f) : Flat (fun p => x * f p) := by
  obtain ⟨u,hu⟩ := hf
  refine ⟨⟨x*u.a,x*u.b,x*u.c⟩,fun p h => ?_⟩
  dsimp
  rw [hu p h]
  ring
theorem div (hf : Flat f) (x : ℝ) : Flat (fun p => f p / x) := by
  simpa only [div_eq_mul_inv,mul_comm] using scale x⁻¹ hf
theorem t : Flat Pt.t := (((const 1).add second).sub a).div 2
theorem cut (hf : Flat f) (hg : Flat g) : Cut (fun p => f p < g p) :=
  ⟨_,hg.sub hf,fun _ _ => sub_pos.symm⟩
theorem rot (hf : Flat f) : Flat (fun p => f p.rot) := by
  obtain ⟨u,hu⟩ := hf
  refine ⟨u.rot.rot,fun p h => ?_⟩
  dsimp only
  rw [hu p.rot (p.total_rot.trans h)]
  simp only [Pt.rot]
  ring
end Flat

theorem Cut.rot {F} (hF : Cut F) : Cut (fun p => F p.rot) := by
  obtain ⟨f,h,g⟩ := hF
  exact ⟨_,h.rot,fun p hp => g _ (p.total_rot.trans hp)⟩

end Bow
