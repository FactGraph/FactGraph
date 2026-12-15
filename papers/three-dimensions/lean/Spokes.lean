import SetCore

/-!
Project the witness directions from one selected direction P. After a
positive rescaling the other witnesses satisfy B = 1 and P satisfies
B = 0. A second coordinate orders the rays from P in this chart.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}

abbrev Vec := Fin 3 → ℝ
abbrev Form := Vec →ₗ[ℝ] ℝ

def hits (f : Fin n → Form) (p : Vec) := univ.filter fun i => 0 ≤ f i p

@[simp] theorem mem_hits (f : Fin n → Form) (p : Vec) (i : Fin n) :
    i ∈ hits f p ↔ 0 ≤ f i p := by simp [hits]

theorem scale_hits (f : Fin n → Form) {a : ℝ} (pos : 0 < a) (p : Vec) :
    hits f (a • p) = hits f p := by
  ext i
  simp [mul_nonneg_iff_of_pos_left pos]

theorem between (f : Fin n → Form) (p q : Vec) {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    hits f (a • p + b • q) ⊆ hits f p ∪ hits f q := by
  intro i hi
  rw [mem_union,mem_hits,mem_hits]
  by_contra! bad
  rw [mem_hits,map_add,map_smul,map_smul,smul_eq_mul,smul_eq_mul] at hi
  exact (add_neg (mul_neg_of_pos_of_neg ha bad.1)
    (mul_neg_of_pos_of_neg hb bad.2)).not_ge hi

private theorem apart {p : Vec} {B : Form} (pn : p ≠ 0) (bn : B ≠ 0) (bp : B p = 0) :
    ∃ r q : Fin 3, p r ≠ 0 ∧ r ≠ q ∧ B (Pi.single q 1) ≠ 0 := by
  obtain ⟨r,hr⟩ : ∃ r, p r ≠ 0 := by
    by_contra! no
    exact pn (funext no)
  by_contra! no
  have apply (v : Vec) : B v = v r * B (Pi.single r 1) := by
    have decomp : v = ∑ i : Fin 3, v i • (Pi.single i (1 : ℝ) : Vec) := by
      ext j
      simp [sum_apply, Pi.single_apply]
    conv => lhs; rw [decomp, map_sum]
    rw [sum_eq_single r]
    · rw [map_smul,smul_eq_mul]
    · intro i _ h
      rw [map_smul,no r i hr (Ne.symm h),smul_zero]
    simp
  have z : B (Pi.single r 1) = 0 :=
    (mul_eq_zero.mp ((apply p).symm.trans bp)).resolve_left hr
  exact bn (LinearMap.ext fun v => by rw [apply,z,mul_zero]; rfl)

/-- If B and X agree at two vectors their difference is along P. -/
theorem axis {p : Vec} {B : Form} (pn : p ≠ 0) (bn : B ≠ 0) (bp : B p = 0) :
    ∃ X : Form, ∀ v : Vec, B v = 0 → X v = 0 → ∃ c : ℝ, v = c • p := by
  obtain ⟨r,q,hr,rq,hq⟩ := apart pn bn bp
  obtain ⟨l,hl⟩ : ∃ l : Fin 3, l ≠ r ∧ l ≠ q := by
    exact (by decide : ∀ r q : Fin 3, ∃ l : Fin 3, l ≠ r ∧ l ≠ q) r q
  let X : Form := LinearMap.proj l - (p l / p r) • LinearMap.proj r
  refine ⟨X, fun v bv xv => ?_⟩
  let c := v r / p r
  let u := v - c • p
  have ur : u r = 0 := by
    change v r - c * p r = 0
    rw [show c * p r = v r from div_mul_cancel₀ _ hr, sub_self]
  have ul : u l = 0 := by
    change v l - (p l / p r) * v r = 0 at xv
    change v l - (v r / p r) * p l = 0
    rw [show v r / p r * p l = p l / p r * v r by ring,xv]
  have same : u = u q • (Pi.single q 1 : Vec) := by
    ext j
    by_cases eq : j = q
    · simp [eq]
    have jrl : j = r ∨ j = l := by omega
    rw [Pi.smul_apply,Pi.single_eq_of_ne eq,smul_zero]
    rcases jrl with rfl | rfl <;> assumption
  have bu : B u = 0 := by simp [u,bv,bp]
  rw [same,map_smul,smul_eq_mul] at bu
  have uq := (mul_eq_zero.mp bu).resolve_right hq
  refine ⟨c,sub_eq_zero.mp ?_⟩
  change u = 0
  exact same.trans (by rw [uq,zero_smul])

end ThreeD
