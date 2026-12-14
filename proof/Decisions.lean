/-!
Read after Cuts.lean. Each offer has one list of states in which it fails
the test. Use absence of support for one test and explicit refutation for
the other. In either case a state left possible plays the role of a lost
file. A group that leaves us no choice hits every offer's list.

Each question lists the possible states for each of its reply labels.
Replies to separate questions may occur in any combination in a state.
If that assumption fails, give their joint replies as one question.
-/
namespace Decisions
open Cuts

abbrev Questions := List Family
abbrev Reply (qs : Questions) := Fin qs.length → List Nat

def Listed (qs : Questions) (r : Reply qs) : Prop :=
  ∀ k, r k ∈ qs.get k

def Fits (n : Nat) {qs : Questions} (r : Reply qs) (i : Nat) : Prop :=
  i < n ∧ ∀ k, i ∈ r k

/-- Every reply compatible with at least one state leaves an offer whose
failure list contains none of those states. The caller stops on other replies. -/
def CanChoose (n : Nat) (qs : Questions) (offers : Family) : Prop :=
  ∀ r : Reply qs, Listed qs r → (∃ i, Fits n r i) → Has (fun i => ¬ Fits n r i) offers

def shared (n : Nat) (qs : Questions) (group : List Nat) : Bool :=
  group.all (· < n) && qs.all fun labels => labels.any fun cell => group.all fun i => cell.contains i

theorem shared_iff (n : Nat) (qs : Questions) (group : List Nat) :
    shared n qs group ↔ ∃ r : Reply qs, Listed qs r ∧ ∀ i ∈ group, Fits n r i := by
  simp only [shared, List.all_eq_true, List.any_eq_true, List.contains_iff_mem, Bool.and_eq_true,
    decide_eq_true_eq]
  constructor
  · rintro ⟨bound, h⟩
    have choices (k : Fin qs.length) := h (qs.get k) (List.get_mem qs k)
    exact ⟨fun k => Classical.choose (choices k),
      fun k => (Classical.choose_spec (choices k)).1,
      fun i hi => ⟨bound i hi, fun k => (Classical.choose_spec (choices k)).2 i hi⟩⟩
  · rintro ⟨r, hr, hg⟩
    refine ⟨fun i hi => (hg i hi).1, ?_⟩
    intro labels h
    obtain ⟨k, rfl⟩ := List.mem_iff_get.mp h
    exact ⟨r k, hr k, fun i hi => (hg i hi).2 k⟩

/-- Check the two lists from Rust independently. A true bit means every
group on that list is separated by at least one question. -/
def separated (n : Nat) (qs : Questions) (groups : Family) : Bool :=
  groups.all fun group => !shared n qs group

theorem guarantee (n : Nat) (qs : Questions) (vars : List Nat) (offers groups : Family)
    (menu : offers ≠ []) (cert : verify vars offers groups) :
    CanChoose n qs offers ↔ separated n qs groups := by
  have complete := dual_sound vars offers groups (Bool.and_eq_true _ _ ▸ cert).1
  simp only [separated, List.all_eq_true, Bool.not_eq_true']
  constructor
  · intro choose group member
    apply Bool.eq_false_iff.mpr
    intro common
    obtain ⟨r, hr, together⟩ := (shared_iff n qs group).mp common
    have fail : Lost offers (Fits n r) := (complete _).mp ⟨group, member, together⟩
    have possible : ∃ i, Fits n r i := by
      apply Classical.byContradiction
      intro none
      obtain ⟨offer, ho⟩ := List.exists_mem_of_ne_nil offers menu
      exact fail ⟨offer, ho, fun i _ hi => none ⟨i, hi⟩⟩
    exact fail (choose r hr possible)
  · intro ok r hr _
    apply Classical.byContradiction
    intro fail
    obtain ⟨group, member, together⟩ := (complete (Fits n r)).mpr fail
    have common := (shared_iff n qs group).mpr ⟨r, hr, together⟩
    rw [ok group member] at common
    contradiction

/-- A correct report gives both the right overall answer and exactly
the inclusion-minimal groups of states that would defeat a choice. -/
def Correct (n : Nat) (qs : Questions) (offers groups : Family) (answer : Bool) : Prop :=
  (CanChoose n qs offers ↔ answer) ∧
  ∀ states : Nat → Prop,
    Minimal offers states ↔ ∃ g ∈ groups, ∀ i, states i ↔ i ∈ g

def check (n : Nat) (qs : Questions) (offers groups : Family) (answer : Bool) : Bool :=
  !offers.isEmpty && verify (List.range n) offers groups && (separated n qs groups == answer)

theorem sound (n : Nat) (qs : Questions) (offers groups : Family) (answer : Bool)
    (h : check n qs offers groups answer) : Correct n qs offers groups answer := by
  simp only [check, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨nonempty, cert⟩, outcome⟩ := h
  have menu : offers ≠ [] := by
    intro empty
    simp [empty] at nonempty
  exact ⟨outcome ▸ guarantee n qs (List.range n) offers groups menu cert,
    exact_cuts (List.range n) offers groups cert⟩

-- The two meters agree on which pairs can give a common reply.
-- The second allows all three states to give the same reply.
private def no : Family := [[1],[2],[0]]
private def meter : Questions := [[[0,1],[1,2],[0,2]]]
private def blank : Questions := [[[0],[1],[2],[0,1,2]]]
example : check 3 meter no [[0,1,2]] true := by decide
example : check 3 blank no [[0,1,2]] false := by decide
example : check 3 blank no [[0,1,2]] true = false := by decide
example : check 3 meter no [] true = false := by decide
example : check 3 meter no [[0,2]] true = false := by decide
example : check 3 [] [[0,1],[2]] [[0,2],[1,2]] false := by decide
example : check 3 [] [[0,1],[2]] [[0,2],[1,2],[0,1,2]] false = false := by decide

end Decisions

#print axioms Decisions.shared_iff
#print axioms Decisions.guarantee
#print axioms Decisions.sound
