import Mathlib.Data.Real.Archimedean
import Mathlib.MeasureTheory.Measure.Typeclasses.Probability
import Mathlib.Data.Matrix.Mul
import Mathlib.Tactic.Linarith

/-!
# What a finite interview can distinguish

One random seed fixes every choice of the interviewer. It maps the history
of replies, most recent first, to a new comparison or a verdict. There is
no bound on question size or interview length. Some interviews may run forever.
-/

open MeasureTheory
open scoped ENNReal

namespace Interview

variable {Q A Ω : Type}

/-- A finite record ending in a verdict. True means absolute priority. -/
inductive Ends (policy : List A → Q ⊕ Bool) (answer : Q → A) (out : Bool) :
    List A → Prop
  | stop {log} (done : policy log = .inr out) : Ends policy answer out log
  | ask {log q} (next : policy log = .inl q)
      (rest : Ends policy answer out (answer q :: log)) : Ends policy answer out log

/-- Only finitely many replies on this seed have to agree. -/
lemma Ends.eventually {policy : List A → Q ⊕ Bool} {answer : Q → A}
    {out : Bool} {log : List A} (h : Ends policy answer out log)
    (near : ℕ → Q → A) (agree : ∀ q, ∃ N, ∀ t ≥ N, near t q = answer q) :
    ∃ N, ∀ t ≥ N, Ends policy (near t) out log := by
  induction h with
  | stop h => exact ⟨0, fun _ _ => .stop h⟩
  | @ask log q next _ ih =>
    obtain ⟨m, hm⟩ := agree q
    obtain ⟨n, hn⟩ := ih
    refine ⟨max m n, fun t ht => .ask next ?_⟩
    rw [hm t (le_of_max_le_left ht)]
    exact hn t (le_of_max_le_right ht)

variable [MeasurableSpace Ω] (μ : Measure Ω)
    (policy : Ω → List A → Q ⊕ Bool)

def calls (answer : Q → A) (out : Bool) : Set Ω :=
  {ω | Ends (policy ω) answer out []}

/-- Probability of a priority verdict under the limiting answers cannot
exceed a uniform upper bound on that verdict under the alternatives. -/
theorem power (answer : Q → A) (near : ℕ → Q → A)
    (agree : ∀ q, ∃ N, ∀ t ≥ N, near t q = answer q) (β : ℝ≥0∞)
    (h : ∀ t, μ (calls policy (near t) true) ≤ β) :
    μ (calls policy answer true) ≤ β := by
  let S (n : ℕ) : Set Ω := {ω | ∀ t ≥ n, ω ∈ calls policy (near t) true}
  have hm : Monotone S := fun _ _ h _ hw t ht => hw t (h.trans ht)
  have hs : calls policy answer true ⊆ ⋃ n, S n := by
    intro ω hω
    obtain ⟨n, hn⟩ := Ends.eventually hω near agree
    exact Set.mem_iUnion.mpr ⟨n, hn⟩
  refine le_trans (measure_mono hs) ?_
  rw [hm.measure_iUnion]
  exact iSup_le fun n => le_trans (measure_mono (fun _ hw => hw n le_rfl)) (h n)

theorem errors [IsProbabilityMeasure μ] (answer : Q → A) (near : ℕ → Q → A)
    (agree : ∀ q, ∃ N, ∀ t ≥ N, near t q = answer q) (α β δ : ℝ≥0∞)
    (falseNegative : μ (calls policy answer false) ≤ α)
    (falsePositive : ∀ t, μ (calls policy (near t) true) ≤ β)
    (noResult : μ (calls policy answer false ∪ calls policy answer true)ᶜ ≤ δ) :
    1 ≤ α + β + δ := by
  have hp := power μ policy answer near agree β falsePositive
  let U := calls policy answer false ∪ calls policy answer true
  calc
    1 = μ (U ∪ Uᶜ) := by simp
    _ ≤ μ U + μ Uᶜ := measure_union_le U Uᶜ
    _ ≤ _ := add_le_add ((measure_union_le _ _).trans
        (add_le_add falseNegative hp)) noResult

/-- A question is the difference of two baskets. The real coefficients
even allow fractional amounts. Each reply reports the sign, including ties. -/
noncomputable def sign (x : ℝ) : Ordering :=
  if x < 0 then .lt else if 0 < x then .gt else .eq

lemma eventually_positive (a b : ℝ) (ha : 0 < a) :
    ∃ N : ℕ, ∀ t ≥ N, 0 < b + (t : ℝ) * a := by
  obtain ⟨N, hn⟩ := exists_nat_gt (-b / a)
  refine ⟨N, fun t ht => ?_⟩
  have e := (div_lt_iff₀ ha).mp (hn.trans_le (Nat.cast_le.mpr ht))
  linarith

variable {n : ℕ}

noncomputable def finite (w q : Fin n → ℝ) : Ordering := sign (q ⬝ᵥ w)

noncomputable def lexical (v w q : Fin n → ℝ) : Ordering :=
  if q ⬝ᵥ v = 0 then finite w q else finite v q

/-- Agreement for each question separately. The threshold depends on q. -/
theorem approximate (v w q : Fin n → ℝ) :
    ∃ N : ℕ, ∀ t ≥ N, finite (w + (t : ℝ) • v) q = lexical v w q := by
  simp only [finite, lexical, dotProduct_add, dotProduct_smul, smul_eq_mul]
  rcases lt_trichotomy 0 (q ⬝ᵥ v) with h | h | h
  · obtain ⟨N, hn⟩ := eventually_positive _ (q ⬝ᵥ w) h
    exact ⟨N, fun t ht => by simp [sign, h.ne', h, h.not_gt, hn t ht, (hn t ht).not_gt]⟩
  · exact ⟨0, fun _ _ => by simp [← h]⟩
  · obtain ⟨N, hn⟩ := eventually_positive _ (-(q ⬝ᵥ w)) (neg_pos.mpr h)
    refine ⟨N, fun t ht => ?_⟩
    have he : q ⬝ᵥ w + (t : ℝ) * (q ⬝ᵥ v) < 0 := by linarith [hn t ht]
    simp [sign, h, h.ne, he]

/-- If the procedure rarely calls any positive finite list absolute, it
rarely calls the corresponding two-level rule absolute. -/
theorem tradeoff [IsProbabilityMeasure μ] (v w : Fin n → ℝ)
    (hv : ∀ i, 0 ≤ v i) (hw : ∀ i, 0 < w i)
    (ask : Ω → List Ordering → (Fin n → ℝ) ⊕ Bool)
    (α β δ : ℝ≥0∞)
    (miss : μ (calls ask (lexical v w) false) ≤ α)
    (err : ∀ u : Fin n → ℝ, (∀ j, 0 < u j) → μ (calls ask (finite u) true) ≤ β)
    (unfinished : μ (calls ask (lexical v w) false ∪ calls ask (lexical v w) true)ᶜ ≤ δ) :
    1 ≤ α + β + δ := by
  apply errors μ ask _ (fun t => finite (w + (t : ℝ) • v)) (approximate v w)
    α β δ miss _ unfinished
  exact fun t => err _ fun j =>
    add_pos_of_pos_of_nonneg (hw j) (mul_nonneg (Nat.cast_nonneg t) (hv j))

end Interview
