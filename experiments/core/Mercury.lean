import Std

/- A finite example, in thousandths. These numbers are assumptions.
   This checks the stated example, independently of the browser code. -/
namespace Mercury

inductive Model | known | planet
inductive Reading | excess | noDetection

def likelihood : Model → Reading → Nat
  | .known, .excess => 1
  | .known, .noDetection => 990
  | .planet, .excess => 990
  | .planet, .noDetection => 10

def weight (m : Model) := likelihood m .excess * likelihood m .noDetection

-- Equal priors. The planet has ten times the unnormalized posterior mass.
theorem planet_wins : weight .planet = 10 * weight .known := by decide

theorem no_joint_fit (m : Model) :
    likelihood m .excess < 50 ∨ likelihood m .noDetection < 50 := by
  cases m <;> decide

-- Dropping either observation removes this conflict.
theorem each_alone_fits (r : Reading) : ∃ m, 50 ≤ likelihood m r := by
  cases r with
  | excess => exact ⟨.planet, by decide⟩
  | noDetection => exact ⟨.known, by decide⟩

-- A search that succeeds at most 95% of the time leaves the planet
-- compatible with BOTH readings under the 5% rule.
theorem sensitivity (d : Nat) :
    (50 ≤ likelihood .planet .excess ∧ 50 ≤ 1000 - d) ↔ d ≤ 950 := by
  have h : 50 ≤ likelihood .planet .excess := by decide
  omega

-- With positive weights and a common positive likelihood, the odds
-- are unchanged. State this by cross multiplication to avoid rounding.
theorem same_likelihood (a b l : Nat) (ha : 0 < a) (hb : 0 < b) (hl : 0 < l) :
    0 < a * l ∧ 0 < b * l ∧ (a * l) * b = (b * l) * a := by
  exact ⟨Nat.mul_pos ha hl, Nat.mul_pos hb hl, by ac_rfl⟩

end Mercury
