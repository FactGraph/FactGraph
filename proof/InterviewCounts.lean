import InterviewRun

open MeasureTheory
open scoped ENNReal

namespace InterviewReader

/- Each question gives the difference in the numbers of H and L between
the two baskets. Any pair of integers can occur. -/

def side (x : ℤ) : Ordering :=
  if x = 0 then .eq else if 0 < x then .gt else .lt

def absolute (q : ℤ × ℤ) : Ordering :=
  if q.1 = 0 then side q.2 else side q.1

def weighted (t : ℕ) (q : ℤ × ℤ) : Ordering :=
  side (((t : ℤ) + 1) * q.1 + q.2)

/-- Once the weight of H exceeds the difference in L counts, the
interviewer gets the same reply. Ties stay visible on both rules. -/
lemma agreement (q : ℤ × ℤ) : ∃ N, ∀ t ≥ N, weighted t q = absolute q := by
  obtain ⟨x, y⟩ := q
  refine ⟨y.natAbs, fun t ht => ?_⟩
  simp only [weighted, absolute]
  have ht' : (0 : ℤ) ≤ t + 1 := by omega
  rcases lt_trichotomy x 0 with hx | hx | hx
  · have h := mul_le_mul_of_nonneg_left (show x ≤ -1 by omega) ht'
    have hlt : ((t : ℤ) + 1) * x + y < 0 := by omega
    simp [side, hx.ne, hx.not_gt, hlt.ne, hlt.not_gt]
  · simp [hx]
  · have h := mul_le_mul_of_nonneg_left (show 1 ≤ x by omega) ht'
    have hgt : 0 < ((t : ℤ) + 1) * x + y := by omega
    simp [side, hx.ne', hx, hgt, hgt.ne']

/-- A bound on false positives for all positive whole-number weights
also bounds true positives. We do not need a promise to finish. -/
theorem detection {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (ask : Ω → List Ordering → (ℤ × ℤ) ⊕ Bool) (β : ℝ≥0∞)
    (err : ∀ t, μ (verdict ask (weighted t) true) ≤ β) :
    μ (verdict ask absolute true) ≤ β := by
  simp only [verdict_eq] at err ⊢
  exact Interview.power μ ask absolute weighted agreement β err

end InterviewReader

-- Check the names, so the order in which Lean reports them doesn't matter.
run_cmd do
  for name in ← Lean.collectAxioms ``InterviewReader.detection do
    unless [``propext, ``Classical.choice, ``Quot.sound].contains name do
      throwError "The interview result depends on an extra axiom {name}"
