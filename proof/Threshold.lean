import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

/-!
When does knowing which side of a threshold contains the answer
already determine the whole answer?

W is a set of possible worlds (use a subtype for a constrained model).
The readout can be a vector or any type. The hypothesis on mixing says
that two worlds with identical readings remain indistinguishable after
each is mixed with the same third world in the same proportions. Only
the target needs an explicit formula. This holds for exact affine
readings and an affine target on a convex feasible set.

The statement compares *all pairs* with equal readings. It makes no
claim about the precision or cost of a real observation.
-/

namespace Threshold

theorem interior {W R : Type*} (target : W → ℝ) (readout : W → R)
    (c : ℝ) (lo : ∃ w, target w < c) (hi : ∃ w, c < target w)
    (mix : ∀ x y z : W, readout x = readout y → ∀ r : ℝ, 0 < r → r ≤ 1 →
       ∃ u v, readout u = readout v ∧
        target u = target z + r * (target x - target z) ∧
        target v = target z + r * (target y - target z)) :
    (∀ x y, readout x = readout y → (target x ≤ c ↔ target y ≤ c)) ↔
    (∀ x y, readout x = readout y → target x = target y) := by
  constructor
  · intro decides
    have impossible : ∀ x y, readout x = readout y → target x < target y → False := by
      intro x y same lt
      -- Move x onto the threshold, retaining a positive weight on x.
      have pivot : ∃ z : W, ∃ r : ℝ, 0 < r ∧ r ≤ 1 ∧
          target z + r * (target x - target z) = c := by
        rcases le_or_gt (target x) c with left | right
        · obtain ⟨z, hz⟩ := hi
          have pos : 0 < target z - target x := by linarith
          refine ⟨z, (target z - c) / (target z - target x),
            div_pos (by linarith) pos, (div_le_iff₀ pos).mpr (by linarith), ?_⟩
          have mul := div_mul_cancel₀ (target z - c) pos.ne'
          linarith
        · obtain ⟨z, hz⟩ := lo
          have pos : 0 < target x - target z := by linarith
          refine ⟨z, (c - target z) / (target x - target z),
            div_pos (by linarith) pos, (div_le_iff₀ pos).mpr (by linarith), ?_⟩
          rw [div_mul_cancel₀ _ pos.ne']
          linarith
      obtain ⟨z, r, hr, hr1, cut⟩ := pivot
      obtain ⟨u, v, eq, hu, hv⟩ := mix x y z same r hr hr1
      have next := (decides u v eq).mp (le_of_eq (hu.trans cut))
      have gap := mul_pos hr (sub_pos.mpr lt)
      linarith
    intro x y same
    exact le_antisymm (le_of_not_gt (impossible y x same.symm))
      (le_of_not_gt (impossible x y same))
  · intro determines x y eq
    rw [determines x y eq]

#print axioms interior
end Threshold
