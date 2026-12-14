/-!
Read after Announcement.lean. An observer guesses that the fact holds on hearing an offer in an
event. The reward for a true positive is a. A false positive costs b.
At prior odds a to b, dividing this score by (a+b) * scale and adding
b/(a+b) gives the probability of a correct guess.

The proof covers all nonnegative real a and b. It checks a finite
comparison of ticket counts and makes no assumption about the flow.
-/
namespace Odds
open Announcement Finset

def score (s : Model) (r : Rule) (a b : ℝ) (e : Event) : ℝ :=
  a * chance s r true e - b * chance s r false e

def Preferred (s : Model) (t : Tickets) (a b : ℝ) (j : ℕ) : Prop :=
  b * column s t false j < a * column s t true j

noncomputable def test (s : Model) (t : Tickets) (a b : ℝ) : Event := by
  classical
  exact fun j => decide (Preferred s t a b j)

def Best (s : Model) (t : Tickets) : Prop :=
  Legal s (chosen t) ∧ ∀ a b : ℝ, 0 ≤ a → 0 ≤ b →
    ∃ e : Event, ∀ r, Legal s r → ∀ f, score s (chosen t) a b f ≤ score s r a b e

theorem best_guess (s : Model) (t : Tickets) (a b : ℝ) (f : Event) :
    score s (chosen t) a b f ≤ score s (chosen t) a b (test s t a b) := by
  classical
  simp only [score, columns, mul_sum, ← sum_sub_distrib]
  apply sum_le_sum
  intro j _
  by_cases yes : Preferred s t a b j
  · simp only [test, decide_eq_true_eq, yes, if_true]
    unfold Preferred at yes
    cases f j <;> simp
    linarith
  · simp only [test, decide_eq_true_eq, yes, if_false]
    unfold Preferred at yes
    cases f j <;> simp
    linarith

/-- If two opposite rows can send a common message, the true row
never uses a higher likelihood ratio than the false row. We compare
by cross products. A message used on one side only is allowed. -/
def ordered (s : Model) (t : Tickets) : Bool :=
  (List.range s.n).all fun i => !s.holds i ||
    (List.range s.n).all fun k => s.holds k ||
      !((List.range s.m).any fun d => s.allowed i d && s.allowed k d) ||
      (List.range s.m).all fun j => t i j == 0 ||
        (List.range s.m).all fun l => t k l == 0 ||
          decide (column s t true j * column s t false l ≤
                  column s t true l * column s t false j)

private theorem compare (s : Model) (t : Tickets) (cert : ordered s t)
    (i k d j l : ℕ) (hi : i ∈ range s.n) (hk : k ∈ range s.n)
    (pos : s.holds i = true) (neg : s.holds k = false)
    (hd : d ∈ range s.m) (di : s.allowed i d) (dk : s.allowed k d)
    (hj : j ∈ range s.m) (hl : l ∈ range s.m) (tj : 0 < t i j) (tl : 0 < t k l) :
    column s t true j * column s t false l ≤ column s t true l * column s t false j := by
  simp only [ordered, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true',
    beq_iff_eq, decide_eq_true_eq] at cert
  rcases cert i (mem_range.mp hi) with no | row
  · simp [pos] at no
  rcases row k (mem_range.mp hk) with (yes | none) | pair
  · simp [neg] at yes
  · have both : (List.range s.m).any (fun z => s.allowed i z && s.allowed k z) = true :=
      List.any_eq_true.mpr ⟨d, List.mem_range.mpr (mem_range.mp hd), by simp [di, dk]⟩
    rw [both] at none
    contradiction
  exact ((pair j (mem_range.mp hj)).resolve_left tj.ne' l (mem_range.mp hl)).resolve_left tl.ne'

private theorem monotone (x y z w a b : ℝ) (ha : 0 ≤ a) (hw : 0 < w)
    (order : x * w ≤ z * y) (pref : b * y < a * x) (hy : 0 ≤ y) : b * w < a * z := by
  have step : b * w * y < a * z * y := calc
    _ = b * y * w := by rw [mul_right_comm]
    _ < a * x * w := mul_lt_mul_of_pos_right pref hw
    _ ≤ a * z * y := by simpa only [mul_assoc] using mul_le_mul_of_nonneg_left order ha
  exact lt_of_mul_lt_mul_right step hy

noncomputable def witness (s : Model) (t : Tickets) (a b : ℝ) : Event := by
  classical
  exact fun d => decide (∃ i ∈ range s.n, s.holds i = true ∧ s.allowed i d = true ∧
    ∃ j ∈ range s.m, 0 < t i j ∧ Preferred s t a b j)

private theorem pass (s : Model) (t : Tickets) (cert : ordered s t) (a b : ℝ) (ha : 0 ≤ a)
    (k l : ℕ) (hk : k ∈ range s.n) (neg : s.holds k = false)
    (touch : touches s k (witness s t a b))
    (hl : l ∈ range s.m) (tl : 0 < t k l) : test s t a b l = true := by
  classical
  simp only [touches, List.any_eq_true, List.mem_range, Bool.and_eq_true, witness,
    decide_eq_true_eq] at touch
  obtain ⟨d, hd, dk, i, hi, pos, di, j, hj, tj, win⟩ := touch
  have rank := compare s t cert i k d j l hi hk pos neg (mem_range.mpr hd) di dk hj hl tj tl
  have weight : 0 < column s t false l := by
    apply lt_of_lt_of_le _ (single_le_sum (f := fun x => if s.holds x = false then t x l else 0)
      (fun _ _ => Nat.zero_le _) hk)
    simpa [neg] using tl
  simp only [test, decide_eq_true_eq, Preferred]
  refine monotone _ _ _ _ a b ha (Nat.cast_pos.mpr weight) ?_ win (Nat.cast_nonneg _)
  exact_mod_cast rank

private theorem present (s : Model) (t : Tickets) (ok : Legal s (chosen t)) (a b : ℝ) :
    chance s (chosen t) true (test s t a b) ≤ (forced s (witness s t a b) : ℝ) := by
  classical
  simp only [chance, forced, Nat.cast_sum, Nat.cast_ite, Nat.cast_zero]
  apply sum_le_sum
  intro i hi
  cases side : s.holds i
  · simp
  simp only [Bool.true_and, if_true]
  split
  · rw [← (ok i hi).1]
    exact sum_le_sum fun j hj => by split <;> simp [((ok i hi).2 j hj).1]
  next outside =>
    apply le_of_eq
    apply sum_eq_zero
    intro j hj
    by_cases tj : t i j = 0
    · simp [chosen, tj]
    split
    next win =>
      simp only [test, decide_eq_true_eq] at win
      apply False.elim
      apply outside
      refine List.all_eq_true.mpr fun d _ => ?_
      rw [Bool.or_eq_true]
      cases di : s.allowed i d
      · exact Or.inl rfl
      right
      simp only [witness, decide_eq_true_eq]
      exact ⟨i, hi, side, di, j, hj, Nat.pos_of_ne_zero tj, win⟩
    · rfl

private theorem absent (s : Model) (t : Tickets) (ok : Legal s (chosen t))
    (cert : ordered s t) (a b : ℝ) (ha : 0 ≤ a) :
    (possible s (witness s t a b) : ℝ) ≤ chance s (chosen t) false (test s t a b) := by
  simp only [chance, possible, Nat.cast_sum, Nat.cast_ite, Nat.cast_zero]
  apply sum_le_sum
  intro k hk
  cases side : s.holds k
  · simp only [Bool.not_false, Bool.true_and, if_true]
    split
    next touch =>
      rw [← (ok k hk).1]
      apply le_of_eq
      apply sum_congr rfl
      intro l hl
      by_cases tl : t k l = 0
      · simp [chosen, tl]
      rw [if_pos (pass s t cert a b ha k l hk side touch hl (Nat.pos_of_ne_zero tl))]
    · exact sum_nonneg fun j hj => by split <;> simp [((ok k hk).2 j hj).1]
  · simp

/-- One lottery works for all odds. The competing lottery need not
use integers. It may even be chosen after learning the observer's odds. -/
theorem every_prior (s : Model) (t : Tickets) (ok : Legal s (chosen t))
    (cert : ordered s t) : Best s t := by
  refine ⟨ok, ?_⟩
  intro a b ha hb
  refine ⟨witness s t a b, ?_⟩
  intro r hr f
  apply (best_guess s t a b f).trans
  obtain ⟨lo, hi⟩ := lower s r hr (witness s t a b)
  exact sub_le_sub (mul_le_mul_of_nonneg_left ((present s t ok a b).trans lo) ha)
    (mul_le_mul_of_nonneg_left (hi.trans (absent s t ok cert a b ha)) hb)


/-- Payoff for guessing "true" precisely on e. The prior is p, and a
row on either side has its original relative weight within that side. -/
noncomputable def accuracy (s : Model) (r : Rule) (p : ℝ) (e : Event) (scale : ℕ) : ℝ :=
  p * prob s r true e scale + (1 - p) * (1 - prob s r false e scale)

private theorem accuracy_eq (s : Model) (r : Rule) (p : ℝ) (e : Event) (scale : ℕ) :
    accuracy s r p e scale = score s r p (1-p) e / scale + (1-p) := by
  simp only [accuracy, score, prob, sub_div, mul_div_assoc, mul_sub, mul_one]
  linarith

theorem accuracy_bound (s : Model) (t : Tickets) (w : Event) (gap scale : ℕ)
    (ok : Optimal s t w gap scale) (h : Best s t) (p : ℝ)
    (hp : 0 ≤ p) (hq : p ≤ 1) :
    (∀ r, Legal s r → ∀ side, prob s r side (fun _ => true) scale = 1) ∧
    ∃ e : Event, ∀ r, Legal s r → ∀ f,
      accuracy s (chosen t) p f scale ≤ accuracy s r p e scale := by
  obtain ⟨e, bound⟩ := h.2 p (1-p) hp (sub_nonneg.mpr hq)
  refine ⟨(normalized s t w gap scale ok).1, e, ?_⟩
  intro r hr f
  rw [accuracy_eq, accuracy_eq]
  exact add_le_add (div_le_div_of_nonneg_right (bound r hr f) (Nat.cast_nonneg _)) le_rfl

end Odds

#print axioms Odds.best_guess
#print axioms Odds.every_prior
#print axioms Odds.accuracy_bound
