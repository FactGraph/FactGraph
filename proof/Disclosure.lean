/-!
After Cuts.lean. A bit in a position says a delegation would let one
draft pass. A question asks how many such drafts have a given property.
The property is also a bit mask. No restrictions on possible positions
are taken from the rules used to generate the original answers.
-/
namespace Disclosure

structure Survey where
  drafts : Nat
  questions : List Nat

abbrev Weights := List (Nat × Int)

def column (s : Survey) (j : Nat) : Nat := s.questions[j]?.getD 0

def answer (items : List Nat) (col p : Nat) : Nat :=
  items.countP (col &&& p).testBit

def Same (s : Survey) (asked : List Nat) (p q : Nat) : Prop :=
  ∀ j ∈ asked, answer (List.range s.drafts) (column s j) p =
               answer (List.range s.drafts) (column s j) q

def Fixed (s : Survey) (asked : List Nat) (p i : Nat) : Prop :=
  ∀ q, Same s asked p q → p.testBit i = q.testBit i

open scoped Classical in
noncomputable def disclosed (s : Survey) (asked : List Nat) (p : Nat) : Nat :=
  (List.range s.drafts).countP fun i => decide (Fixed s asked p i)

def keys (w : Weights) : List Nat := w.map Prod.fst

def score (s : Survey) (w : Weights) (i : Nat) : Int :=
  (w.map fun e => if (column s e.1).testBit i then e.2 else 0).sum

private def value (s : Survey) (items : List Nat) (w : Weights) (p : Nat) : Int :=
  (items.map fun i => if p.testBit i then score s w i else 0).sum

private theorem add (s : Survey) (items : List Nat) (j : Nat) (a : Int) (w : Weights) (p : Nat) :
    value s items ((j, a) :: w) p = value s items w p + a * answer items (column s j) p := by
  induction items with
  | nil => simp [value, answer]
  | cons i l ih =>
    unfold value answer at *
    cases hp : p.testBit i <;> cases hc : (column s j).testBit i <;>
      simp only [List.map_cons, List.sum_cons, score, List.countP_cons, Nat.testBit_and, hp, hc,
                 Bool.and_true, Bool.and_false, Bool.false_eq_true, if_true, if_false,
                 Int.natCast_add, Int.mul_add, Int.ofNat_zero, Int.ofNat_one,
                 Int.mul_one, Int.mul_zero] at * <;> omega

private theorem equal_value (s : Survey) (w : Weights) (p q : Nat)
    (h : Same s (keys w) p q) :
    value s (List.range s.drafts) w p = value s (List.range s.drafts) w q := by
  induction w with
  | nil => simp [value, score]
  | cons e w ih =>
    have head := h e.1 (by simp [keys])
    have tail : Same s (keys w) p q := fun j hj => h j (by simp [keys] at *; exact .inr hj)
    rw [add, add, head, ih tail]

def aligned (s : Survey) (p : Nat) (w : Weights) : Bool :=
  (List.range s.drafts).all fun i =>
    if p.testBit i then decide (0 ≤ score s w i) else decide (score s w i ≤ 0)

private theorem maximum (s : Survey) (items : List Nat) (w : Weights) (p q : Nat)
    (good : ∀ i ∈ items, if p.testBit i then 0 ≤ score s w i else score s w i ≤ 0) :
    value s items w q ≤ value s items w p ∧
    (value s items w p = value s items w q →
       ∀ i ∈ items, score s w i ≠ 0 → p.testBit i = q.testBit i) := by
  induction items with
  | nil => simp [value]
  | cons i l ih =>
    have gi := good i (by simp)
    have tail := ih (fun j hj => good j (by simp [hj]))
    unfold value at *
    simp only [List.map_cons, List.sum_cons, List.mem_cons] at *
    have le := tail.1
    constructor
    · split <;> split <;> split at gi <;> first | contradiction | omega
    · intro eq j hj hne
      rcases hj with rfl | h
      · cases hp : p.testBit j <;> cases hq : q.testBit j <;>
          simp only [hp, hq, Bool.false_eq_true, if_false, if_true] at eq gi <;>
          first | rfl | omega
      · refine tail.2 ?_ j h hne
        split at eq <;> split at eq <;> split at gi <;> first | contradiction | omega

theorem fixes (s : Survey) (p : Nat) (w : Weights) (a : aligned s p w)
    (asked : List Nat) (sub : ∀ j ∈ keys w, j ∈ asked)
    (i : Nat) (hi : i < s.drafts) (nz : score s w i ≠ 0) : Fixed s asked p i := by
  intro q h
  have ok := List.all_eq_true.mp a
  refine (maximum s (List.range s.drafts) w p q ?_).2
    (equal_value s w p q fun j hj => h j (sub j hj)) i (List.mem_range.mpr hi) nz
  intro j hj
  have := ok j hj
  split at this <;> simp_all

def weightCount (s : Survey) (w : Weights) : Nat :=
  (List.range s.drafts).countP fun i => score s w i != 0

theorem exposure (s : Survey) (p : Nat) (w : Weights) (a : aligned s p w)
    (asked : List Nat) (sub : ∀ j ∈ keys w, j ∈ asked) :
    weightCount s w ≤ disclosed s asked p := by
  classical
  apply List.countP_mono_left
  intro i hi nz
  exact decide_eq_true (fixes s p w a asked sub i (List.mem_range.mp hi) (by simpa using nz))

/-- The other delegations hold their lists fixed. At least one draft
must still pass even if this delegation changes every unforced answer. -/
def meets (s : Survey) (p rest : Nat) : Bool :=
  (List.range s.drafts).any fun i => p.testBit i && rest.testBit i

def Enough (s : Survey) (asked : List Nat) (p rest : Nat) : Prop :=
  ∀ q, Same s asked p q → meets s q rest

def differing (s : Survey) (p q : Nat) : List Nat :=
  (List.range s.questions.length).filter fun j =>
    answer (List.range s.drafts) (column s j) p != answer (List.range s.drafts) (column s j) q

private theorem hits (s : Survey) (p rest : Nat) (others : List Nat)
    (bad : ∀ q ∈ others, meets s q rest = false)
    (asked : List Nat) (h : Enough s asked p rest) :
    Cuts.Lost (others.map (differing s p)) (· ∈ asked) := by
  rintro ⟨r, hr, disjoint⟩
  obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hr
  suffices Same s asked p q from Bool.false_ne_true ((bad q hq).symm.trans (h q this))
  intro j hj
  by_cases hj' : j < s.questions.length
  · apply Classical.byContradiction
    intro neq
    exact disjoint j (List.mem_filter.mpr ⟨List.mem_range.mpr hj', by simpa using neq⟩) hj
  · simp [column, List.getElem?_eq_none (Nat.le_of_not_lt hj'), answer]

/-- To distinguish the original answers from every bad list, it is
necessary to ask every question in at least one row of weights. -/
def lowerCheck (s : Survey) (p rest : Nat) (others : List Nat) (ws : List Weights)
    (cost few any : Nat) : Bool :=
  (others.all fun q => !(meets s q rest)) &&
  Cuts.dual (List.range s.questions.length) (others.map (differing s p)) (ws.map keys) &&
  ws.all fun w =>
    aligned s p w && decide (keys w).Nodup && decide (cost ≤ (keys w).length) &&
    decide (any ≤ weightCount s w) &&
    decide (cost < (keys w).length ∨ few ≤ weightCount s w)

def Bound (s : Survey) (p rest cost few any : Nat) : Prop :=
  ∀ asked, Enough s asked p rest →
    cost ≤ asked.length ∧ any ≤ disclosed s asked p ∧
    (asked.length = cost → few ≤ disclosed s asked p)

theorem lower (s : Survey) (p rest : Nat) (others : List Nat) (ws : List Weights)
    (cost few any : Nat) (cert : lowerCheck s p rest others ws cost few any) :
    Bound s p rest cost few any := by
  intro asked h
  simp only [lowerCheck, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true',
             decide_eq_true_eq] at cert
  obtain ⟨⟨bad, dual⟩, scores⟩ := cert
  obtain ⟨r, hr, sub⟩ := (Cuts.dual_sound _ _ _ dual _).mpr (hits s p rest others bad asked h)
  obtain ⟨w, hw, rfl⟩ := List.mem_map.mp hr
  obtain ⟨⟨⟨⟨a, distinct⟩, _⟩, _⟩, _⟩ := scores w hw
  have size := Cuts.size_le _ _ distinct sub
  have exposed := exposure s p w a asked sub
  omega

structure Four (α : Type) where
  a : α
  b : α
  c : α
  d : α

abbrev Lists := Four Nat
abbrev Questions := Four (List Nat)

def cost (q : Questions) := q.a.length + q.b.length + q.c.length + q.d.length

noncomputable def count (s : Survey) (p : Lists) (q : Questions) : Nat :=
  disclosed s q.a p.a + disclosed s q.b p.b + disclosed s q.c p.c + disclosed s q.d p.d

def Matches (s : Survey) (p : Lists) (q : Questions) (r : Lists) : Prop :=
  Same s q.a p.a r.a ∧ Same s q.b p.b r.b ∧ Same s q.c p.c r.c ∧ Same s q.d p.d r.d

def AllPass (r : Lists) (i : Nat) : Prop :=
  r.a.testBit i ∧ r.b.testBit i ∧ r.c.testBit i ∧ r.d.testBit i

/-- There must be some common draft in each possible profile. The draft
may depend on the profile. The four lists may all change at once. -/
def Guarantees (s : Survey) (p : Lists) (q : Questions) : Prop :=
  ∀ r, Matches s p q r → ∃ i < s.drafts, AllPass r i

def Bounds (s : Survey) (p : Lists) : Prop :=
  ∀ q, Guarantees s p q →
    9 ≤ cost q ∧ 117 ≤ count s p q ∧
    (cost q = 9 → 132 ≤ count s p q) ∧ (cost q = 10 → 123 ≤ count s p q)

theorem combine (s : Survey) (p : Lists)
    (a : Bound s p.a (p.b &&& p.c &&& p.d) 2 30 24)
    (b : Bound s p.b (p.a &&& p.c &&& p.d) 2 30 30)
    (c : Bound s p.c (p.a &&& p.b &&& p.d) 3 36 36)
    (d : Bound s p.d (p.a &&& p.b &&& p.c) 2 36 27) : Bounds s p := by
  intro q h
  have refl (j : List Nat) (x : Nat) : Same s j x x := fun _ _ => rfl
  have ha := a q.a (by
    intro x hx
    obtain ⟨i, hi, yes⟩ := h ⟨x, p.b, p.c, p.d⟩ ⟨hx, refl _ _, refl _ _, refl _ _⟩
    exact List.any_eq_true.mpr ⟨i, List.mem_range.mpr hi, by
      simpa [AllPass, Nat.testBit_and, and_assoc] using yes⟩)
  have hb := b q.b (by
    intro x hx
    obtain ⟨i, hi, yes⟩ := h ⟨p.a, x, p.c, p.d⟩ ⟨refl _ _, hx, refl _ _, refl _ _⟩
    exact List.any_eq_true.mpr ⟨i, List.mem_range.mpr hi, by
      simpa [AllPass, Nat.testBit_and, and_assoc, and_left_comm, and_comm] using yes⟩)
  have hc := c q.c (by
    intro x hx
    obtain ⟨i, hi, yes⟩ := h ⟨p.a, p.b, x, p.d⟩ ⟨refl _ _, refl _ _, hx, refl _ _⟩
    exact List.any_eq_true.mpr ⟨i, List.mem_range.mpr hi, by
      simpa [AllPass, Nat.testBit_and, and_assoc, and_left_comm, and_comm] using yes⟩)
  have hd := d q.d (by
    intro x hx
    obtain ⟨i, hi, yes⟩ := h ⟨p.a, p.b, p.c, x⟩ ⟨refl _ _, refl _ _, refl _ _, hx⟩
    exact List.any_eq_true.mpr ⟨i, List.mem_range.mpr hi, by
      simpa [AllPass, Nat.testBit_and, and_assoc, and_left_comm, and_comm] using yes⟩)
  unfold cost count
  omega

/-- For an example selection, certify that it fixes a specified draft
and exactly n positions. Each zero must actually be free to change. -/
def exactCheck (s : Survey) (p i n : Nat) (w : Weights) (alts : List Nat) : Bool :=
  aligned s p w && decide (i < s.drafts) && p.testBit i && (score s w i != 0) &&
  (weightCount s w == n) &&
  (alts.all fun q => (keys w).all fun j =>
    answer (List.range s.drafts) (column s j) p == answer (List.range s.drafts) (column s j) q) &&
  (List.range s.drafts).all fun k =>
    score s w k != 0 || alts.any fun q => p.testBit k != q.testBit k

def Exact (s : Survey) (p i n : Nat) (asked : List Nat) : Prop :=
  i < s.drafts ∧ (∀ q, Same s asked p q → q.testBit i) ∧ disclosed s asked p = n

theorem exact_answers (s : Survey) (p i n : Nat) (w : Weights) (alts : List Nat)
    (cert : exactCheck s p i n w alts) : Exact s p i n (keys w) := by
  classical
  simp only [exactCheck, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, bne_iff_ne,
             decide_eq_true_eq, beq_iff_eq, List.any_eq_true] at cert
  obtain ⟨⟨⟨⟨⟨⟨good, lt⟩, yes⟩, nz⟩, size⟩, same⟩, flip⟩ := cert
  have lock := fixes s p w good (keys w) (fun _ h => h)
  refine ⟨lt, fun q h => (lock i lt nz q h).symm.trans yes, ?_⟩
  rw [← size]
  apply List.countP_congr
  intro k hk
  simp only [decide_eq_true_eq, bne_iff_ne]
  refine ⟨fun h => ?_, lock k (List.mem_range.mp hk)⟩
  rcases flip k hk with hne | ⟨q, hq, ne⟩
  · exact hne
  · exact False.elim (ne (h q (same q hq)))

def Example (s : Survey) (p : Lists) (q : Questions) (i k n : Nat) : Prop :=
  cost q = k ∧ count s p q = n ∧ Guarantees s p q ∧ ∀ r, Matches s p q r → AllPass r i

theorem example_of_exact (s : Survey) (p : Lists) (q : Questions) (i k na nb nc nd : Nat)
    (a : Exact s p.a i na q.a) (b : Exact s p.b i nb q.b)
    (c : Exact s p.c i nc q.c) (d : Exact s p.d i nd q.d)
    (kq : cost q = k) : Example s p q i k (na + nb + nc + nd) := by
  have pass : ∀ r, Matches s p q r → AllPass r i := fun r h =>
    ⟨a.2.1 r.a h.1, b.2.1 r.b h.2.1, c.2.1 r.c h.2.2.1, d.2.1 r.d h.2.2.2⟩
  exact ⟨kq, by rw [count, a.2.2, b.2.2, c.2.2, d.2.2], fun r h => ⟨i, a.1, pass r h⟩, pass⟩

end Disclosure

#print axioms Disclosure.fixes
#print axioms Disclosure.lower
#print axioms Disclosure.combine
#print axioms Disclosure.exact_answers
#print axioms Disclosure.example_of_exact
