import SingleContact

/-!
The tangent to each bowed side touches at most one test. The same
line exposes that vertex and certifies strict clearance elsewhere.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def tangent (b n : ℕ) (a : ℝ) (p : Pt) :=
  p.c + secant (eps b n) a a p.t

theorem tangent_flat (b n : ℕ) (a : ℝ) : Flat (tangent b n a) := by
  have L : Flat (fun p => (1-p.t)*(a*a)) := by
    simpa only [mul_comm] using Flat.scale (a*a) ((Flat.const 1).sub Flat.t)
  have R : Flat (fun p => p.t*((1-a)*(1-a))) := by
    simpa only [mul_comm] using Flat.scale ((1-a)*(1-a)) Flat.t
  exact Flat.c.add (Flat.scale _ (L.add R))

theorem tangent_eq (b n : ℕ) (a : ℝ) (p : Pt) :
    tangent b n a p = p.c + sag (eps b n) p.t + eps b n * (p.t-a)^2 := by
  unfold tangent
  linarith [secant_diff (eps b n) a a p.t]

variable {p : Pt} {x : ℝ}

theorem listed.lower (hb : 0 < b) (x : ℝ) (h : listed b n p) : 0 ≤ tangent b n x p := by
  rw [tangent_eq]
  exact add_nonneg h.slack (mul_nonneg (eps_bounds hb n).1.le (sq_nonneg _))

theorem listed.contact (hb : 0 < b) (h : listed b n p) (z : tangent b n x p = 0) :
    p = onBow (eps b n) x := by
  rw [tangent_eq] at z
  have e : p.t = x := by
    by_contra ne
    have k := mul_pos (eps_bounds hb n).1 (sq_pos_of_ne_zero (sub_ne_zero.mpr ne))
    linarith [h.slack]
  rw [← e] at z ⊢
  simp at z
  ext <;> simp only [onBow,edgeA,edgeB] <;> linarith [Pt.coordA h.unit,Pt.coordB h.unit]

theorem InteriorTest.side (hb : 0 < b) (h : InteriorTest b n p) : safe b n p := by
  have t := h.weak _ Flat.t (fun _ ht => ht.range.1)
  have u := h.weak _ ((Flat.const 1).sub Flat.t) (fun _ ht => sub_nonneg.mpr ht.range.2)
  have top := h.single _ ((Flat.const 1).sub Flat.c)
    (fun _ ht => sub_nonneg.mpr (ht.top.elim le_of_lt (fun e => by rw [e]; exact le_rfl))) (by
      intro x hx xx y hy yy
      have a := hx.top.resolve_left (by linarith)
      have c := hy.top.resolve_left (by linarith)
      exact a.trans c.symm)
  refine ⟨sub_pos.mp top,t,sub_nonneg.mp u,?_⟩
  have k := h.single _ (tangent_flat b n p.t) (fun _ ht => ht.lower hb _)
    (fun _ hx xx _ hy yy => (hx.contact hb xx).trans (hy.contact hb yy).symm)
  simpa [tangent_eq,clearOf] using k

theorem InteriorTest.inside (hb : 0 < b) (h : InteriorTest b n p) : Bow.inside b n p :=
  ⟨h.unit,h.side hb,h.turn.side hb,h.turn.turn.side hb⟩

def exposed (b n : ℕ) (p : Pt) :=
  ∃ f, Flat f ∧ f p = 0 ∧ ∀ q, listed b n q → q ≠ p → 0 < f q

theorem exposed.next (h : exposed b n p) : exposed b n p.rot := by
  obtain ⟨f,hf,hp,H⟩ := h
  refine ⟨_,hf.rot.rot,hp,fun q hq hne => H _ hq.next.next ?_⟩
  exact fun e => hne (congrArg Pt.rot e)

theorem exposed_seed (hb : 0 < b) (v : Side b n) : exposed b n (seed v) := by
  suffices ∀ x, exposed b n (onBow (eps b n) x) by
    cases v with
    | none => simpa [seed,onBow,edgeA,edgeB,sag,apex] using this 0
    | some v => exact this (param v)
  intro x
  refine ⟨_,tangent_flat b n x,?_,fun q hq ne => ?_⟩
  · rw [tangent_eq,on_t]
    simp [onBow]
  exact (hq.lower hb x).lt_of_ne fun e => ne (hq.contact hb e.symm)

theorem exposed_trial (hb : 0 < b) (v : Tests b n) : exposed b n (trial v) := by
  rcases v with ⟨i,u⟩
  have t := exposed_seed hb u
  fin_cases i
  · exact t
  · exact t.next
  exact t.next.next

end Bow
