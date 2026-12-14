/-!
A fixed reply may be compatible with several profiles. The acceptable
payments in each form an inclusive interval of ticks on a common grid.
We can find the smallest common payment by taking the largest lower end.

The example at the end uses half credits as ticks. Changing the set of
possible replies or the participation rule changes the result.
-/
namespace Agreement

structure Band where
  lo : Nat
  hi : Nat

def price : List Band → Nat
  | [] => 0
  | b :: bs => max b.lo (price bs)

private theorem lower (bs : List Band) : ∀ b ∈ bs, b.lo ≤ price bs := by
  induction bs with
  | nil => simp
  | cons a bs ih =>
    intro b h
    rcases List.mem_cons.mp h with rfl | h
    · exact Nat.le_max_left _ _
    · exact Nat.le_trans (ih b h) (Nat.le_max_right _ _)

private theorem upper (bs : List Band) (x : Nat) (h : ∀ b ∈ bs, b.lo ≤ x) :
    price bs ≤ x := by
  induction bs with
  | nil => exact Nat.zero_le _
  | cons a bs ih =>
    exact Nat.max_le.mpr ⟨h a (by simp), ih (fun b hb => h b (by simp [hb]))⟩

/-- All pairs, including a band with itself. The proof constructs a price. -/
theorem intervals (bs : List Band) :
    (∃ x : Nat, ∀ b ∈ bs, b.lo ≤ x ∧ x ≤ b.hi) ↔
    (∀ a ∈ bs, ∀ b ∈ bs, a.lo ≤ b.hi) := by
  constructor
  · rintro ⟨x, ok⟩ a ha b hb
    exact Nat.le_trans (ok a ha).1 (ok b hb).2
  · intro pairs
    exact ⟨price bs, fun b hb => ⟨lower bs b hb, upper bs b.hi (fun a ha => pairs a ha b hb)⟩⟩

/-- With three unordered offers, profile i vetoes just offer i.
Every pair can agree, but the group cannot. -/
theorem three_offers :
    (∀ i j : Fin 3, ∃ x : Fin 3, x ≠ i ∧ x ≠ j) ∧
    ¬ (∃ x : Fin 3, ∀ i : Fin 3, x ≠ i) := by decide

/-- South and the middle can give S. The middle and North can give N. -/
inductive Profile where | south | middle | north
inductive Signal where | s | n

def possible : Profile → Signal → Prop
  | .south, .n | .north, .s => False
  | _, _ => True

/-- If the answer to a fixed question about the profile can always be
recovered from the meter, it must be constant on all three profiles.
There is no restriction to yes or no questions. -/
theorem fixed_question {α : Type} (answer : Profile → α) (read : Signal → α)
    (right : ∀ p r, possible p r → read r = answer p) :
    ∀ p, answer p = answer .middle := by
  intro p
  cases p with
  | south => exact (right .south .s trivial).symm.trans (right .middle .s trivial)
  | middle => rfl
  | north => exact (right .north .n trivial).symm.trans (right .middle .n trivial)

/-- A town needs a gain of at least m ticks. North pays x of the 24 ticks.
South covers the rest. The last argument adds a fee to the bill. -/
def accept (north south m x : Nat) (fee : Nat := 0) : Prop :=
  x ≤ 24 + fee ∧ x + m ≤ north ∧ 24 + fee - x + m ≤ south

def meter (m s n : Nat) (fee : Nat := 0) : Prop :=
  (accept 10 22 m s fee ∧ accept 16 16 m s fee) ∧
  (accept 16 16 m n fee ∧ accept 22 10 m n fee)

/-- Explicitly tie the arithmetic to the relation used by fixed_question. -/
def outcome : Profile → Nat × Nat
  | .south => (10, 22)
  | .middle => (16, 16)
  | .north => (22, 10)

theorem meter_meaning (m fee : Nat) (pay : Signal → Nat) :
    meter m (pay .s) (pay .n) fee ↔
    ∀ p r, possible p r → accept (outcome p).1 (outcome p).2 m (pay r) fee := by
  constructor
  · intro h p r hr
    cases p <;> cases r <;> simp [possible] at hr
    · exact h.1.1
    · exact h.1.2
    · exact h.2.1
    · exact h.2.2
  · intro h
    exact ⟨⟨h .south .s trivial, h .middle .s trivial⟩,
      ⟨h .middle .n trivial, h .north .n trivial⟩⟩

/-- In a sensitivity check the towns must pay an extra fee out of their
own budgets. A complete payment rule exists exactly under this bound. -/
theorem fee_limit (fee m : Nat) :
    (∃ s n, meter m s n fee) ↔ fee + 2 * m ≤ 2 := by
  constructor
  · rintro ⟨s, n, h⟩
    unfold meter accept at h
    omega
  · intro h
    refine ⟨8 + fee + m, 14 + fee + m, ?_⟩
    unfold meter accept
    omega

/-- The possible payments on each reply, allowing either gain condition. -/
theorem rules (m s n : Nat) :
    meter m s n ↔
    (8 + m ≤ s ∧ s + m ≤ 10) ∧ (14 + m ≤ n ∧ n + m ≤ 16) := by
  unfold meter accept
  omega

/-- No fixed share works. This also covers a blank possible in all profiles. -/
theorem fixed (m x : Nat) : ¬ meter m x x := by
  rw [rules]
  omega

theorem strictly_better (s n : Nat) :
    meter 1 s n ↔ s = 9 ∧ n = 15 := by
  rw [rules]
  omega

theorem whole_credits (s n : Nat) : ¬ meter 1 (2*s) (2*n) := by
  rw [strictly_better]
  omega

/-- Any larger minimum would exceed the one credit shared by the two
constraints. Gain is measured in ticks of half a credit. -/
theorem guarantee (m s n : Nat) (h : meter m s n) : m ≤ 1 := by
  rw [rules] at h
  omega

/-- Equal shares work exactly in the middle profile for either rule.
That profile can give both replies. -/
theorem equal_split (m : Nat) (h : m ≤ 1) :
    ¬ accept 10 22 m 12 ∧ accept 16 16 m 12 ∧ ¬ accept 22 10 m 12 := by
  unfold accept
  omega

end Agreement

#print axioms Agreement.intervals
#print axioms Agreement.three_offers
#print axioms Agreement.fixed_question
#print axioms Agreement.meter_meaning
#print axioms Agreement.fee_limit
#print axioms Agreement.rules
#print axioms Agreement.fixed
#print axioms Agreement.strictly_better
#print axioms Agreement.whole_credits
#print axioms Agreement.guarantee
#print axioms Agreement.equal_split
