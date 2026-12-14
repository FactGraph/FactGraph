/-!
Which written conditions suffice to exclude every draft? A field in Record
says a particular refusal is available as evidence. Missing evidence never
counts as permission. To infer that a surviving draft can pass without
a vote, we also need the four promises in the packet.
-/
namespace Packages

inductive Audit where | required | silent | banned
  deriving DecidableEq

inductive Deadline where | by30 | by60 | silent
  deriving DecidableEq

structure Draft where
  audit : Audit
  summary : Bool
  joint : Bool
  peer : Bool
  due : Deadline
  deriving DecidableEq

def empty : Draft := ⟨.silent, false, false, false, .silent⟩
def deal : Draft := ⟨.silent, true, true, true, .silent⟩

def onMenu (blank : Bool) (d : Draft) : Prop :=
  (d.joint → d.summary) ∧ (blank ∨ d ≠ empty)

-- The order follows the eight rows of the packet.
structure Record where
  peer : Prop
  late : Prop
  requireAudit : Prop
  early : Prop
  scrutiny : Prop
  ban : Prop
  note : Prop
  summary : Prop

def full : Record := ⟨True, True, True, True, True, True, True, True⟩

def veto (e : Record) (notes : Bool) (d : Draft) : Prop :=
  (e.peer ∧ d.peer ∧ ¬d.joint) ∨
  (e.late ∧ d.due = .by60) ∨
  (e.requireAudit ∧ d.audit = .required) ∨
  (e.early ∧ d.due = .by30) ∨
  (e.scrutiny ∧ d.audit ≠ .required ∧ ¬(d.summary ∧ d.peer)) ∨
  (e.ban ∧ d.audit = .banned) ∨
  (e.note ∧ d.joint ∧ ¬notes) ∨
  (e.summary ∧ d.summary ∧ ¬d.peer)

def stuck (e : Record) (notes blank : Bool) : Prop :=
  ∀ d, onMenu blank d → veto e notes d

/-- Whether or not the menu includes a blank text, just one nonempty
draft survives all eight tests, and only when notes are permitted. -/
theorem survivor (notes blank : Bool) (d : Draft) :
    (onMenu blank d ∧ ¬veto full notes d) ↔ (notes ∧ d = deal) := by
  rcases d with ⟨a, q, r, v, u⟩
  simp [onMenu, veto, full, empty, deal]
  grind [cases Audit, cases Deadline]

/-- A contradiction between four conditions, one from each delegation. -/
def four (e : Record) : Prop := e.peer ∧ e.requireAudit ∧ e.scrutiny ∧ e.note

/-- A second contradiction if the text must contain something.
Corva's condition (scrutiny) is the only one we do not use. -/
def seven (e : Record) : Prop :=
  e.peer ∧ e.late ∧ e.requireAudit ∧ e.early ∧ e.ban ∧ e.note ∧ e.summary

/-- This equivalence holds for *every* selection of the eight statements.
In particular, the two displayed ways are minimal and exhaustive when
both are available. The three shared conditions each have a draft that
only that condition rules out. -/
theorem explanations (e : Record) (notes blank : Bool) :
    stuck e notes blank ↔ (¬notes ∧ (four e ∨ (¬blank ∧ seven e))) := by
  constructor
  · intro h
    have key := h deal (by simp [onMenu, deal, empty])
    have peer := h ⟨.silent, true, false, true, .silent⟩ (by simp [onMenu, empty])
    have audit := h ⟨.required, false, false, false, .silent⟩ (by simp [onMenu, empty])
    simp [veto, deal] at key peer audit
    refine ⟨by simp [key.2], ?_⟩
    by_cases hc : e.scrutiny
    · exact Or.inl ⟨peer, audit, hc, key.1⟩
    -- Without Corva's condition the empty text escapes. Changing just
    -- one field at a time forces each of the four remaining statements.
    have hb : ¬blank := by
      intro b
      have rejected := h empty (by simp [onMenu, empty, b])
      simp [veto, empty, hc] at rejected
    have late := h {empty with due := .by60} (by simp [onMenu, empty])
    have early := h {empty with due := .by30} (by simp [onMenu, empty])
    have ban := h {empty with audit := .banned} (by simp [onMenu, empty])
    have summary := h {empty with summary := true} (by simp [onMenu, empty])
    simp [veto, empty, hc] at late early ban summary
    exact Or.inr ⟨hb, peer, late, audit, early, ban, key.1, summary⟩
  · rintro ⟨hn, reasons⟩ ⟨a, q, r, v, u⟩ allowed
    simp [onMenu, empty] at allowed
    simp [veto, hn]
    rcases reasons with h | ⟨hb, h⟩
    · unfold four at h
      grind
    · unfold seven at h
      grind [cases Audit, cases Deadline]

/-- Keep all four parties at the table. Which parties' sets of
refusals would be enough evidence? The chair's rules stay fixed. -/
def fromParties (arden breva corva dalen : Prop) : Record :=
  ⟨arden, arden, breva, breva, corva, dalen, dalen, dalen⟩

theorem parties (a b c d : Prop) (notes blank : Bool) :
    stuck (fromParties a b c d) notes blank ↔
      (¬notes ∧ a ∧ b ∧ d ∧ (c ∨ ¬blank)) := by
  rw [explanations]
  simp [four, seven, fromParties]
  grind

end Packages

#print axioms Packages.survivor
#print axioms Packages.explanations
#print axioms Packages.parties
