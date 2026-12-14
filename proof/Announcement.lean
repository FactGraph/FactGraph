import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
A sender knows the state and must choose one supported offer. The
observer wants to know a binary fact. Compare the probabilities of any
event (set of announcements) conditional on the two values of the fact.

We work in units of 1 / scale on each side. Thus row i has its weight
times the total weight on the other side. An alternative policy may
divide this mass in any real proportions over that row's offers.

This checks an upper and a lower bound on the largest absolute change.
It needs no assumptions about the algorithm that found the policy.
-/
namespace Announcement
open Finset

structure Model where
  n : ℕ
  m : ℕ
  holds : ℕ → Bool
  weight : ℕ → ℕ
  allowed : ℕ → ℕ → Bool

abbrev Event := ℕ → Bool
abbrev Rule := ℕ → ℕ → ℝ
abbrev Tickets := ℕ → ℕ → ℕ

def total (s : Model) (b : Bool) : ℕ :=
  ∑ i ∈ range s.n, if s.holds i = b then s.weight i else 0

def mass (s : Model) (i : ℕ) : ℕ := s.weight i * total s (!s.holds i)

def Legal (s : Model) (r : Rule) : Prop :=
  ∀ i ∈ range s.n, (∑ j ∈ range s.m, r i j) = (mass s i : ℝ) ∧
    ∀ j ∈ range s.m, 0 ≤ r i j ∧ (s.allowed i j = false → r i j = 0)

def chance (s : Model) (r : Rule) (b : Bool) (e : Event) : ℝ :=
  ∑ i ∈ range s.n, if s.holds i = b then ∑ j ∈ range s.m, if e j then r i j else 0 else 0

def chosen (t : Tickets) : Rule := fun i j => (t i j : ℝ)

def column (s : Model) (t : Tickets) (b : Bool) (j : ℕ) : ℕ :=
  ∑ i ∈ range s.n, if s.holds i = b then t i j else 0

private theorem if_sum (p : Prop) [Decidable p] (n : ℕ) (f : ℕ → ℝ) :
    (if p then ∑ i ∈ range n, f i else 0) = ∑ i ∈ range n, if p then f i else 0 := by
  rw [sum_ite_irrel, sum_const_zero]

private theorem columns (s : Model) (t : Tickets) (b : Bool) (e : Event) :
    chance s (chosen t) b e =
    ∑ j ∈ range s.m, if e j then (column s t b j : ℝ) else 0 := by
  simp only [chance, chosen, column, Nat.cast_sum, Nat.cast_ite, Nat.cast_zero]
  simp_rw [if_sum]
  rw [sum_comm]
  refine sum_congr rfl fun j _ => sum_congr rfl fun i _ => ?_
  split_ifs <;> rfl

def excess (s : Model) (t : Tickets) (b : Bool) : ℕ :=
  ∑ j ∈ range s.m, (column s t b j - column s t (!b) j)

theorem upper (s : Model) (t : Tickets) (b : Bool) (e : Event) :
    chance s (chosen t) b e - chance s (chosen t) (!b) e ≤ (excess s t b : ℝ) := by
  rw [columns, columns, ← sum_sub_distrib, excess, Nat.cast_sum]
  refine sum_le_sum fun j _ => ?_
  by_cases h : e j
  · simp only [h, if_true]
    rw [sub_le_iff_le_add, ← Nat.cast_add, Nat.cast_le]
    omega
  · simp [h]

def inside (s : Model) (i : ℕ) (e : Event) : Bool :=
  (List.range s.m).all fun j => !s.allowed i j || e j

def touches (s : Model) (i : ℕ) (e : Event) : Bool :=
  (List.range s.m).any fun j => s.allowed i j && e j

def forced (s : Model) (e : Event) : ℕ :=
  ∑ i ∈ range s.n, if s.holds i && inside s i e then mass s i else 0

def possible (s : Model) (e : Event) : ℕ :=
  ∑ i ∈ range s.n, if !s.holds i && touches s i e then mass s i else 0

theorem lower (s : Model) (r : Rule) (h : Legal s r) (e : Event) :
    (forced s e : ℝ) ≤ chance s r true e ∧ chance s r false e ≤ (possible s e : ℝ) := by
  simp only [forced, possible, chance, Nat.cast_sum, Nat.cast_ite, Nat.cast_zero]
  constructor
  · refine sum_le_sum fun i hi => ?_
    obtain ⟨mass_eq, nonneg⟩ := h i hi
    by_cases side : s.holds i
    · simp only [side, Bool.true_and, if_true]
      split
      next contained =>
        rw [← mass_eq]
        apply le_of_eq
        refine sum_congr rfl fun j hj => ?_
        have := List.all_eq_true.mp contained j (List.mem_range.mpr (mem_range.mp hj))
        cases he : e j
        · simp [he] at this
          simp [(nonneg j hj).2 this]
        · simp
      · exact sum_nonneg fun j hj => by split <;> simp [(nonneg j hj).1]
    · simp [side]
  · refine sum_le_sum fun i hi => ?_
    obtain ⟨mass_eq, nonneg⟩ := h i hi
    cases side : s.holds i
    · simp only [Bool.not_false, Bool.true_and, if_true]
      split
      · rw [← mass_eq]
        exact sum_le_sum fun j hj => by split <;> simp [(nonneg j hj).1]
      next outside =>
        apply le_of_eq
        refine sum_eq_zero fun j hj => ?_
        split
        next included =>
          apply (nonneg j hj).2
          exact Bool.eq_false_iff.mpr fun ok =>
            outside (List.any_eq_true.mpr
              ⟨j, List.mem_range.mpr (mem_range.mp hj), by simp [ok, included]⟩)
        · rfl
    · simp

/-- Natural-number checks of the printed rule and the witness event. -/
def verify (s : Model) (t : Tickets) (e : Event) (gap scale : ℕ) : Bool :=
  decide (0 < scale) && (scale == total s true * total s false) &&
  ((List.range s.n).all fun i =>
    decide (0 < s.weight i) && ((∑ j ∈ range s.m, t i j) == mass s i) &&
    (List.range s.m).all fun j => s.allowed i j || t i j == 0) &&
  decide (excess s t true ≤ gap) && decide (excess s t false ≤ gap) &&
  (forced s e == possible s e + gap)

/-- Every alternative rule has at least this gap on the specified
event. No event has a larger gap under the supplied rule. -/
def Optimal (s : Model) (t : Tickets) (e : Event) (gap scale : ℕ) : Prop :=
  0 < scale ∧ scale = total s true * total s false ∧
  (∀ i ∈ range s.n, 0 < s.weight i) ∧ Legal s (chosen t) ∧
  (∀ f, |chance s (chosen t) true f - chance s (chosen t) false f| ≤ (gap : ℝ)) ∧
  ∀ r, Legal s r → (gap : ℝ) ≤ chance s r true e - chance s r false e

theorem optimal (s : Model) (t : Tickets) (e : Event) (gap scale : ℕ)
    (cert : verify s t e gap scale) : Optimal s t e gap scale := by
  simp only [verify, Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq,
             Bool.or_eq_true, beq_iff_eq] at cert
  obtain ⟨⟨⟨⟨⟨pos, size⟩, rows⟩, upperT⟩, upperF⟩, witness⟩ := cert
  refine ⟨pos, size, fun i hi => (rows i (mem_range.mp hi)).1.1, ?_, ?_, ?_⟩
  · intro i hi
    obtain ⟨⟨_, sum⟩, ok⟩ := rows i (mem_range.mp hi)
    refine ⟨?_, fun j hj => ⟨Nat.cast_nonneg _, ?_⟩⟩
    · rw [← sum, Nat.cast_sum]
      rfl
    · intro denied
      rcases ok j (mem_range.mp hj) with allow | zero
      · simp [denied] at allow
      · simp [chosen, zero]
  · intro f
    have ht := (upper s t true f).trans (Nat.cast_le.mpr upperT)
    have hf := (upper s t false f).trans (Nat.cast_le.mpr upperF)
    simp only [Bool.not_true, Bool.not_false] at ht hf
    exact abs_sub_le_iff.mpr ⟨ht, hf⟩
  · intro r hr
    obtain ⟨lo, hi⟩ := lower s r hr e
    rw [witness, Nat.cast_add] at lo
    linarith


theorem whole (s : Model) (r : Rule) (h : Legal s r) (b : Bool) :
    chance s r b (fun _ => true) = ((total s true * total s false : ℕ) : ℝ) := by
  have mul : total s true * total s false = total s b * total s (!b) := by
    cases b <;> simp [Nat.mul_comm]
  rw [mul, chance]
  have split : total s b * total s (!b) =
      ∑ i ∈ range s.n, (if s.holds i = b then s.weight i else 0) * total s (!b) := by
    rw [← sum_mul]
    rfl
  rw [split, Nat.cast_sum]
  refine sum_congr rfl fun i hi => ?_
  by_cases eq : s.holds i = b
  · simpa [eq, mass] using (h i hi).1
  · simp [eq]

noncomputable def prob (s : Model) (r : Rule) (b : Bool) (e : Event) (scale : ℕ) : ℝ :=
  chance s r b e / scale

theorem normalized (s : Model) (t : Tickets) (e : Event) (gap scale : ℕ)
    (h : Optimal s t e gap scale) :
    (∀ r, Legal s r → ∀ b, prob s r b (fun _ => true) scale = 1) ∧
    (∀ f, |prob s (chosen t) true f scale - prob s (chosen t) false f scale| ≤ (gap : ℝ) / scale) ∧
    ∀ r, Legal s r → (gap : ℝ) / scale ≤ prob s r true e scale - prob s r false e scale := by
  obtain ⟨pos, size, _, _, upperBound, lowerBound⟩ := h
  have gt : (0 : ℝ) < scale := Nat.cast_pos.mpr pos
  refine ⟨?_, ?_, ?_⟩
  · intro r hr b
    rw [prob, whole s r hr, ← size]
    exact div_self gt.ne'
  · intro f
    rw [prob, prob, ← sub_div, abs_div, abs_of_pos gt]
    exact div_le_div_of_nonneg_right (upperBound f) gt.le
  · intro r hr
    rw [prob, prob, ← sub_div]
    exact div_le_div_of_nonneg_right (lowerBound r hr) gt.le


/-- State i has at least one option also open on the opposite side. -/
def partner (s : Model) (i : ℕ) : Bool :=
  (List.range s.n).any fun k => s.holds k != s.holds i &&
    (List.range s.m).any fun j => s.allowed i j && s.allowed k j

def Ambiguous (s : Model) (r : Rule) (i j : ℕ) : Prop :=
  ∃ k ∈ range s.n, s.holds k ≠ s.holds i ∧ 0 < r k j

/-- Without a partner, no legal rule can prevent disclosure on this row. -/
theorem necessary (s : Model) (r : Rule) (h : Legal s r) (i j : ℕ)
    (hi : i ∈ range s.n) (hj : j ∈ range s.m) (pos : 0 < r i j)
    (amb : Ambiguous s r i j) : partner s i = true := by
  obtain ⟨k, hk, diff, other⟩ := amb
  have allowed : ∀ x ∈ range s.n, 0 < r x j → s.allowed x j = true := by
    intro x hx gt
    exact Bool.eq_true_of_not_eq_false fun denied =>
      gt.ne' (((h x hx).2 j hj).2 denied)
  simp only [partner, List.any_eq_true, List.mem_range, Bool.and_eq_true, bne_iff_ne]
  exact ⟨k, mem_range.mp hk, diff, j, mem_range.mp hj,
    allowed i hi pos, allowed k hk other⟩

def shared (s : Model) (t : Tickets) : Bool :=
  (List.range s.n).all fun i => !partner s i ||
    (List.range s.m).all fun j => t i j == 0 ||
      (List.range s.n).any fun k => s.holds k != s.holds i && decide (0 < t k j)

def Protects (s : Model) (r : Rule) : Prop :=
  ∀ i ∈ range s.n, ∀ j ∈ range s.m, 0 < r i j → (Ambiguous s r i j ↔ partner s i = true)

/-- Every row on which disclosure can be avoided gets *only* ambiguous replies. -/
theorem protected_choice (s : Model) (t : Tickets) (h : Legal s (chosen t))
    (cert : shared s t) : Protects s (chosen t) := by
  simp only [shared, List.all_eq_true, List.any_eq_true, List.mem_range, Bool.or_eq_true,
    Bool.not_eq_true', Bool.and_eq_true, bne_iff_ne, beq_iff_eq, decide_eq_true_eq] at cert
  intro i hi j hj pos
  refine ⟨necessary s (chosen t) h i j hi hj pos, ?_⟩
  intro paired
  rcases cert i (mem_range.mp hi) with none | all
  · simp [paired] at none
  rcases all j (mem_range.mp hj) with zero | some
  · simp [chosen, zero] at pos
  obtain ⟨k, hk, diff, gt⟩ := some
  exact ⟨k, mem_range.mpr hk, diff, Nat.cast_pos.mpr gt⟩

end Announcement

#print axioms Announcement.upper
#print axioms Announcement.lower
#print axioms Announcement.optimal
#print axioms Announcement.whole
#print axioms Announcement.normalized
#print axioms Announcement.necessary
#print axioms Announcement.protected_choice
