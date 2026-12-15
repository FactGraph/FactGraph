import InterviewRun

open MeasureTheory
open scoped ENNReal

namespace InterviewReader

variable {Ω : Type} {n : ℕ}

/-- A question lists the differences in amounts between the first and
second baskets. The interviewer can observe a tie. -/
noncomputable def one (w q : Fin n → ℝ) : Ordering :=
  if q ⬝ᵥ w = 0 then .eq else if 0 < q ⬝ᵥ w then .gt else .lt

/-- Compare by v first. Use w only if the v totals agree. -/
noncomputable def two (v w q : Fin n → ℝ) : Ordering :=
  match one v q with
  | .eq => one w q
  | b => b

lemma one_eq (w : Fin n → ℝ) : one w = Interview.finite w := by
  funext q
  rcases lt_trichotomy (q ⬝ᵥ w) 0 with h | h | h
  · simp [one, Interview.finite, Interview.sign, h, h.ne, h.not_gt]
  · simp [one, Interview.finite, Interview.sign, h]
  · simp [one, Interview.finite, Interview.sign, h, h.ne', h.not_gt]

lemma two_eq (v w : Fin n → ℝ) : two v w = Interview.lexical v w := by
  funext q
  unfold two Interview.lexical
  rw [← one_eq, ← one_eq]
  rcases lt_trichotomy (q ⬝ᵥ v) 0 with h | h | h
  · simp [one, h.ne, h.not_gt]
  · simp [one, h]
  · simp [one, h.ne', h]

/-- The first error is measured on the two-level rule. The second
must hold for every strictly positive single list. The last term allows
runs with no verdict on the two-level rule. -/
theorem cost [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (v w : Fin n → ℝ) (hv : ∀ i, 0 ≤ v i) (hw : ∀ i, 0 < w i)
    (ask : Ω → List Ordering → (Fin n → ℝ) ⊕ Bool) (α β δ : ℝ≥0∞)
    (miss : μ (verdict ask (two v w) false) ≤ α)
    (err : ∀ u : Fin n → ℝ, (∀ j, 0 < u j) → μ (verdict ask (one u) true) ≤ β)
    (unfinished : μ (verdict ask (two v w) false ∪ verdict ask (two v w) true)ᶜ ≤ δ) :
    1 ≤ α + β + δ := by
  simp only [verdict_eq, one_eq, two_eq] at miss err unfinished
  exact Interview.tradeoff μ v w hv hw ask α β δ miss err unfinished

end InterviewReader

-- Check the names, so the order in which Lean reports them doesn't matter.
run_cmd do
  for name in ← Lean.collectAxioms ``InterviewReader.cost do
    unless [``propext, ``Classical.choice, ``Quot.sound].contains name do
      throwError "The interview result depends on an extra axiom {name}"
