import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Tactic.Linarith

/-!
Idealized identities for the two mechanisms in the explorer.
No claim about the Rust implementation, astrophysics or release values.
-/
open MeasureTheory

namespace Twin

/-- If an additive drift is allowed to be the exact difference between
two magnitude laws, even a joint likelihood with arbitrary covariance
cannot distinguish them. The same argument applies to any functional
of the family, including integration against a common prior. -/
theorem same_evidence {World Row : Type} (a b : World → Row → ℝ)
    (score : (World → Row → ℝ) → ℝ) :
    score (fun w i => b w i + (a w i - b w i)) = score a := by
  apply congrArg score
  funext w i
  abel

/-- Flat geometry. Write E = H/H₀. If E(u)/(1+u) never exceeds
E(z)/(1+z) along this sightline, the predicted D_M / D_H is at least
the coasting value. This condition follows for a nonaccelerating history.
A positive contrast against coasting therefore has the wrong direction
for rejecting all such histories via this lower bound. -/
theorem coasting_bound (z : ℝ) (hz : 0 ≤ z) (E : ℝ → ℝ)
    (positive : ∀ u ∈ Set.Icc 0 z, 0 < E u)
    (slow : ∀ u ∈ Set.Icc 0 z, E u / (1 + u) ≤ E z / (1 + z))
    (h1 : IntervalIntegrable (fun u => (1 + z) / (1 + u)) volume 0 z)
    (h2 : IntervalIntegrable (fun u => E z / E u) volume 0 z) :
    (∫ u in (0 : ℝ)..z, (1 + z) / (1 + u)) ≤ ∫ u in (0 : ℝ)..z, E z / E u := by
  apply intervalIntegral.integral_mono_on hz h1 h2
  intro u hu
  have pu : 0 < 1 + u := by linarith [hu.1]
  have pz : 0 < 1 + z := by linarith
  rw [div_le_div_iff₀ pu (positive u hu)]
  rw [mul_comm (1 + z)]
  exact (div_le_div_iff₀ pu pz).mp (slow u hu)

#print axioms same_evidence
#print axioms coasting_bound
end Twin
