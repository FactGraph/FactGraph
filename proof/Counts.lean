/-!
Which lists fit a table of exact counts?

A list is any yes or no function on numbered items. A row gives a set
of items and the number of yes answers among them. A tree tries both
answers at an item. A branch can end only by exceeding a row's count,
running out of places to reach it, or finding a listed solution.

The checker needn't trust the order of questions or how the tree was
built. The tests for this example use the drafts in 021-counts.
-/
namespace Counts

abbrev Row := List Nat × Nat

def Fits (rows : List Row) (p : Nat → Bool) : Prop :=
  ∀ r ∈ rows, r.1.countP p = r.2

inductive Tree where
  | split (item : Nat) (no yes : Tree)
  | impossible (row : Nat) (tooMany : Bool)
  | found (solution : Nat)

-- The two masks track the answers on this branch.
def Known (p : Nat → Bool) (yes no : Nat) : Prop :=
  ∀ i, (yes.testBit i → p i = true) ∧ (no.testBit i → p i = false)

def walk (n : Nat) (rows : List Row) (solutions : List Nat)
    (yes no : Nat) : Tree → Bool
  | .split i left right =>
    walk n rows solutions yes (no ||| 2^i) left &&
    walk n rows solutions (yes ||| 2^i) no right
  | .impossible j tooMany =>
    match rows[j]? with
    | none => false
    | some (items, k) =>
      if tooMany then decide (k < items.countP yes.testBit)
      else decide (items.countP (fun i => !no.testBit i) < k)
  | .found j =>
    match solutions[j]? with
    | none => false
    | some s => (List.range n).all fun i =>
      if s.testBit i then yes.testBit i else no.testBit i

def Listed (n : Nat) (solutions : List Nat) (p : Nat → Bool) : Prop :=
  ∃ s ∈ solutions, ∀ i < n, p i = s.testBit i

theorem complete (n : Nat) (rows : List Row) (solutions : List Nat)
    (p : Nat → Bool) (hp : Fits rows p) (t : Tree) (yes no : Nat)
    (hk : Known p yes no) (ok : walk n rows solutions yes no t = true) :
    Listed n solutions p := by
  induction t generalizing yes no with
  | split i left right ihl ihr =>
    rw [walk, Bool.and_eq_true] at ok
    cases h : p i
    · apply ihl _ _ _ ok.1
      intro j
      refine ⟨(hk j).1, ?_⟩
      simp only [Nat.testBit_or, Nat.testBit_two_pow, Bool.or_eq_true, decide_eq_true_eq]
      rintro (hy | rfl)
      · exact (hk j).2 hy
      · exact h
    · apply ihr _ _ _ ok.2
      intro j
      refine ⟨?_, (hk j).2⟩
      simp only [Nat.testBit_or, Nat.testBit_two_pow, Bool.or_eq_true, decide_eq_true_eq]
      rintro (hy | rfl)
      · exact (hk j).1 hy
      · exact h
  | impossible j tooMany =>
    rw [walk] at ok
    split at ok
    · contradiction
    next xs k h =>
      have he := hp (xs, k) (List.mem_of_getElem? h)
      change xs.countP p = k at he
      cases tooMany
      · have hl : xs.countP p ≤ xs.countP (fun i => !no.testBit i) := by
          refine List.countP_mono_left ?_
          intro i _ hi
          have := (hk i).2
          cases hn : no.testBit i
          · rfl
          · simp [hn, hi] at this
        simp only [Bool.false_eq_true, if_false, decide_eq_true_eq] at ok
        omega
      · have hl : xs.countP yes.testBit ≤ xs.countP p :=
          List.countP_mono_left fun i _ => (hk i).1
        simp only [if_true, decide_eq_true_eq] at ok
        omega
  | found j =>
    rw [walk] at ok
    split at ok
    · contradiction
    next s h =>
      refine ⟨s, List.mem_of_getElem? h, ?_⟩
      intro i hi
      have := List.all_eq_true.mp ok i (List.mem_range.mpr hi)
      cases hs : s.testBit i
      · exact (hk i).2 (by simpa [hs] using this)
      · exact (hk i).1 (by simpa [hs] using this)

def verify (n : Nat) (rows : List Row) (solutions : List Nat) (t : Tree) : Bool :=
  walk n rows solutions 0 0 t &&
  rows.all fun r => (r.1.all fun i => i < n) &&
    solutions.all fun s => r.1.countP s.testBit == r.2

theorem exact_lists (n : Nat) (rows : List Row) (solutions : List Nat) (t : Tree)
    (ok : verify n rows solutions t) (p : Nat → Bool) :
    Fits rows p ↔ Listed n solutions p := by
  simp only [verify, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq, beq_iff_eq] at ok
  constructor
  · intro hp
    exact complete n rows solutions p hp t 0 0 (by simp [Known]) ok.1
  · rintro ⟨s, hs, agree⟩ row hrow
    rw [← (ok.2 row hrow).2 s hs]
    exact List.countP_congr fun i hi => by rw [agree i ((ok.2 row hrow).1 i hi)]

end Counts

#print axioms Counts.complete
#print axioms Counts.exact_lists
