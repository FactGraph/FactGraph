import Interview
import Lean.Util.CollectAxioms

/-!
# What a reader wants to use

This evaluator takes a finite budget. A run that ends has a verdict
for some finite budget. Both applications use this description of a
verdict and check it against the inductive definition in Interview.
-/

open MeasureTheory
open scoped ENNReal

namespace InterviewReader

variable {Q A Ω : Type}

/-- One step either decides or asks a question and records the reply
at the front of the list. Exhausting the budget gives no verdict. -/
def run (ask : List A → Q ⊕ Bool) (reply : Q → A) : ℕ → List A → Option Bool
  | 0, _ => none
  | t + 1, log => match ask log with
    | .inr b => some b
    | .inl q => run ask reply t (reply q :: log)

/-- True reports absolute priority. A different budget may work on each seed. -/
def verdict (ask : Ω → List A → Q ⊕ Bool) (reply : Q → A) (b : Bool) : Set Ω :=
  {ω | ∃ t, run (ask ω) reply t [] = some b}

lemma finite_run (ask : List A → Q ⊕ Bool) (reply : Q → A) (b : Bool) (log : List A) :
    (∃ t, run ask reply t log = some b) ↔ Interview.Ends ask reply b log := by
  constructor
  · rintro ⟨t, ht⟩
    induction t generalizing log with
    | zero => simp [run] at ht
    | succ t ih =>
      rw [run] at ht
      cases e : ask log with
      | inl q =>
        rw [e] at ht
        exact .ask e (ih _ ht)
      | inr c =>
        rw [e] at ht
        have : c = b := Option.some.inj ht
        subst c
        exact .stop e
  · intro h
    induction h with
    | stop he => exact ⟨1, by simp [run, he]⟩
    | ask he _ ih =>
      obtain ⟨t, ht⟩ := ih
      exact ⟨t + 1, by simp [run, he, ht]⟩

lemma verdict_eq (ask : Ω → List A → Q ⊕ Bool) (reply : Q → A) (b : Bool) :
    verdict ask reply b = Interview.calls ask reply b := by
  ext ω
  exact finite_run (ask ω) reply b []

end InterviewReader
