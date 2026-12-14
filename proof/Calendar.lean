import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
A, B and C are usable. Exactly two of A, B, C and D are free.
The six calendars have equal weight. In AB, BC and CA the team names
the first day with probability p, q and r respectively. In AD, BD
and CD it must name the first day. A set of public answers is described
by three Booleans. Each comparison below is for every such set.
-/
namespace Calendar

noncomputable def one (a : Bool) : ℝ := if a then 1 else 0
noncomputable def pick (p : ℝ) (a b : Bool) : ℝ :=
  (if a then p else 0) + (if b then 1 - p else 0)

/-- A is known free. Compare AD against an equal mixture of AB and CA. -/
def Free (p r t : ℝ) : Prop :=
  ∀ a b c, |one a - (pick p a b + pick r c a) / 2| ≤ t

/-- C is known busy. Compare AD and BD against AB. -/
def Busy (p t : ℝ) : Prop :=
  ∀ a b, |(one a + one b) / 2 - pick p a b| ≤ t

def Outside (p q r t : ℝ) : Prop :=
  ∀ a b c, |(one a + one b + one c) / 3 -
    (pick p a b + pick q b c + pick r c a) / 3| ≤ t

def AllSeven (p q r t : ℝ) : Prop :=
  Free p r t ∧ Free q p t ∧ Free r q t ∧
  Busy p t ∧ Busy q t ∧ Busy r t ∧ Outside p q r t

private theorem must (p r t : ℝ) (h : Free p r t) : (1 - p + r) / 2 ≤ t := by
  have hx := (abs_le.mp (h true false false)).2
  simp only [one, pick, if_true, Bool.false_eq_true, if_false] at hx
  linarith

theorem floor (p q r t : ℝ) (h : AllSeven p q r t) : 1/2 ≤ t := by
  obtain ⟨a,b,c,_⟩ := h
  linarith [must _ _ _ a, must _ _ _ b, must _ _ _ c]

theorem noSignal (p : ℝ) : Outside p p p 0 := by
  intro a b c
  cases a <;> cases b <;> cases c <;>
    simp only [one, pick, if_true, Bool.false_eq_true, if_false, abs_le] <;> constructor <;> linarith

theorem coin (p : ℝ) : Busy p 0 ↔ p = 1/2 := by
  constructor
  · intro h
    have both := abs_le.mp (h true false)
    simp only [one, pick, if_true, Bool.false_eq_true, if_false] at both
    linarith
  · rintro rfl a b
    cases a <;> cases b <;> norm_num [one, pick]

theorem best (p q r : ℝ) (lo : 0 ≤ p) (hi : p ≤ 1) :
    AllSeven p q r (1/2) ↔ p = q ∧ q = r := by
  constructor
  · rintro ⟨a,b,c,_⟩
    have ab := must _ _ _ a
    have bc := must _ _ _ b
    have ca := must _ _ _ c
    constructor <;> linarith
  · rintro ⟨e, f⟩
    subst r q
    have f : Free p p (1/2) := by
      intro a b c
      cases a <;> cases b <;> cases c <;>
        simp only [one, pick, if_true, Bool.false_eq_true, if_false, abs_le] <;> constructor <;> linarith
    have g : Busy p (1/2) := by
      intro a b
      cases a <;> cases b <;>
        simp only [one, pick, if_true, Bool.false_eq_true, if_false, abs_le] <;> constructor <;> linarith
    exact ⟨f, f, f, g, g, g, fun a b c => (noSignal p a b c).trans (by norm_num)⟩

end Calendar

#print axioms Calendar.floor
#print axioms Calendar.noSignal
#print axioms Calendar.coin
#print axioms Calendar.best
