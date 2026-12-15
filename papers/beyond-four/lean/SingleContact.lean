import TestOrbits

/-!
A supporting line with at most one test on the line is strict away
from the tests. These assertions are invariant under cyclic rotation.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def axis : Pt := ⟨1,1,1⟩
theorem chart (w : Space 3) : row axis.vec w = (Pt.read w).total := by
  conv => lhs; rhs; rw [← Pt.vec_read w]
  rw [Pt.eval]
  simp [axis,Pt.total]

def inHull (b n : ℕ) (w : Space 3) :=
  w ∈ convexHull ℝ (Set.range fun v : Tests b n => (trial v).vec)

theorem trial_listed (v : Tests b n) : listed b n (trial v) := ⟨v,rfl⟩

variable {w : Space 3} {p : Pt}

theorem inHull.unit (h : inHull b n w) : (Pt.read w).total = 1 := by
  rw [← chart]
  apply le_antisymm
  · refine convexHull_min ?_ (convex_halfSpace_le (row axis.vec).isLinear 1) h
    rintro _ ⟨v,rfl⟩
    exact (chart _).le.trans (trial_listed v).unit.le
  refine convexHull_min ?_ (convex_halfSpace_ge (row axis.vec).isLinear 1) h
  rintro _ ⟨v,rfl⟩
  exact (trial_listed v).unit.ge.trans (chart (trial v).vec).ge

theorem Flat.linear {f} (hf : Flat f) :
    ∃ g : Space 3, ∀ z : Space 3, (Pt.read z).total = 1 → f (Pt.read z) = row g z := by
  obtain ⟨u,hu⟩ := hf
  refine ⟨u.vec,fun z h => ?_⟩
  rw [hu _ h,← Pt.eval,Hemisphere.flip,Pt.vec_read]

theorem positive_plus_one (g : Space 3) (Z : Set (Space 3))
    (singleton : ∀ x ∈ Z, ∀ y ∈ Z, x = y)
    (zero : ∀ x ∈ Z, row g x = 0) :
    Convex ℝ {x | 0 < row g x ∨ x ∈ Z} := by
  intro x hx y hy a c ha hc sum
  rcases ha.eq_or_lt with rfl|ha
  · simp only [zero_add] at sum
    simpa [sum] using hy
  rcases hc.eq_or_lt with rfl|hc
  · simp only [add_zero] at sum
    simpa [sum] using hx
  change 0 < row g (a • x + c • y) ∨ a • x + c • y ∈ Z
  rcases hx with hx|hx <;> rcases hy with hy|hy
  · left; rw [map_add,map_smul,map_smul,smul_eq_mul,smul_eq_mul]; positivity
  · left; rw [map_add,map_smul,map_smul,zero y hy,smul_zero,add_zero,smul_eq_mul]
    exact mul_pos ha hx
  · left; rw [map_add,map_smul,map_smul,zero x hx,smul_zero,zero_add,smul_eq_mul]
    exact mul_pos hc hy
  right
  rw [singleton x hx y hy,← add_smul,sum,one_smul]
  exact hy

structure InteriorTest (b n : ℕ) (p : Pt) : Prop where
  unit : p.total = 1
  weak : ∀ f, Flat f → (∀ x, listed b n x → 0 ≤ f x) → 0 ≤ f p
  single : ∀ f, Flat f → (∀ x, listed b n x → 0 ≤ f x) →
    (∀ x, listed b n x → f x = 0 → ∀ y, listed b n y → f y = 0 → x = y) → 0 < f p

theorem inHull.away (h : inHull b n w) (off : ¬listed b n (Pt.read w)) :
    InteriorTest b n (Pt.read w) := by
  refine ⟨h.unit,?_,?_⟩
  · intro f hf test
    obtain ⟨g,hg⟩ := hf.linear
    rw [hg _ h.unit]
    refine convexHull_min ?_ (convex_halfSpace_ge (row g).isLinear 0) h
    rintro _ ⟨v,rfl⟩
    rw [Set.mem_setOf,← hg (trial v).vec (trial_listed v).unit]
    exact test _ (trial_listed v)
  intro f hf test one
  obtain ⟨g,hg⟩ := hf.linear
  let Z := {z | listed b n (Pt.read z) ∧ row g z = 0}
  have uniq : ∀ x ∈ Z, ∀ y ∈ Z, x = y := by
    intro x hx y hy
    have a := one _ hx.1 ((hg _ hx.1.unit).trans hx.2) _ hy.1 ((hg _ hy.1.unit).trans hy.2)
    simpa only [Pt.vec_read] using congrArg Pt.vec a
  have ok : Set.range (fun v : Tests b n => (trial v).vec) ⊆ {x | 0 < row g x ∨ x ∈ Z} := by
    rintro _ ⟨v,rfl⟩
    have z := trial_listed v
    have l : 0 ≤ row g (trial v).vec := (test _ z).trans_eq (hg (trial v).vec z.unit)
    exact l.eq_or_lt.elim (fun e => Or.inr ⟨z,e.symm⟩) Or.inl
  rw [hg _ h.unit]
  exact (convexHull_min ok (positive_plus_one g Z uniq fun _ hz => hz.2) h).resolve_right
    (fun z => off z.1)

theorem InteriorTest.turn (h : InteriorTest b n p) : InteriorTest b n p.rot := by
  refine ⟨p.total_rot.trans h.unit,?_,?_⟩
  · intro f hf hit
    exact h.weak _ hf.rot (fun _ hx => hit _ hx.next)
  intro f hf hit one
  exact h.single _ hf.rot (fun _ hx => hit _ hx.next)
    (fun _ hx a _ hy d => Pt.rot_inj (one _ hx.next a _ hy.next d))

end Bow
