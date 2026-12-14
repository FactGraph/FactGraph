import Tables
import Cuts

/-!
Seven readings on page 91. We bound four gaps and leave the
absolute height free. How many visible entries must be wrong to get a
different answer? The model holds the prefix, row numbers, rounding rule and
the meaning of the marks fixed. A wrong mark costs nothing extra
when the digits of the same entry are already wrong.
-/
namespace Page91

structure Readings where
  a : Bool  -- 52922 reads 6362
  b : Bool  -- 52931 reads 7101
  c : Bool  -- 52942 reads 8003
  d : Bool  -- 52943 reads 8086
  e : Bool  -- 52944 reads 8167
  dot : Bool   -- 52931 has a dot
  bare : Bool  -- 52942 has no dot

def bit (x : Bool) : Nat := if x then 1 else 0

def upper (s : Readings) : Nat := bit s.a + bit (s.b && s.dot) + bit s.e
def lower (s : Readings) : Nat := bit s.b + bit s.c + bit s.d
def mark (s : Readings) : Nat := bit (s.c && s.bare) + bit s.d

noncomputable section

open Tables Classical

/-- Allow *any* four gaps satisfying the original strict bounds.
These centres are what you get by moving each printed number to
52943. Rounding intervals move by the same amount. -/
structure Centres where
  at22 : ℝ
  at31 : ℝ
  at42 : ℝ
  at44 : ℝ
  bounds :
    8084.97 < at22 ∧ at22 < 8084.99 ∧
    8085.47 < at31 ∧ at31 < 8085.49 ∧
    8085 < at42 ∧ at42 < 8085.04 ∧
    8084.96 < at44 ∧ at44 < 8085

def actual : Centres where
  at22 := 6362 + (units 52943 - units 52922)
  at31 := 7101 + (units 52943 - units 52931)
  at42 := 8003 + (units 52943 - units 52942)
  at44 := 8167 - (units 52944 - units 52943)
  bounds := by
    have a := from22
    have b := from31
    have c := from42
    have d := to44
    repeat' first | constructor | linarith

variable (gap : Centres)

-- Pick witnesses inside the available margins, away from rounding ties.
def above := 8085.5 + (gap.at42 - 8085) / 2
def below := (max gap.at22 gap.at44 + 8085) / 2 - 0.5

private theorem room_high :
    8085.5 < above gap ∧ above gap < 8085.52 ∧ above gap < gap.at42 + 0.5 := by
  obtain ⟨_, _, _, _, e, f, _⟩ := gap.bounds
  unfold above
  constructor
  · linarith
  · constructor <;> linarith

private theorem room_low :
    8084.48 < below gap ∧ below gap < 8084.5 ∧
    gap.at22 - 0.5 < below gap ∧ gap.at44 - 0.5 < below gap := by
  obtain ⟨a, b, _, _, _, _, g, h⟩ := gap.bounds
  have le1 := le_max_left gap.at22 gap.at44
  have le2 := le_max_right gap.at22 gap.at44
  have lt : max gap.at22 gap.at44 < 8085 := max_lt (by linarith) h
  unfold below
  repeat' first | constructor | linarith

/-- Nearest, with ties up. An observed dot means strictly below the
printed number. An observed absence of a dot includes equality. -/
def reads (y x : ℝ) : Prop := x - 0.5 ≤ y ∧ y < x + 0.5

def cost (shown : Bool) (ok : Prop) : Nat := if ok then 0 else bit shown

def errors (s : Readings) (y : ℝ) : Nat :=
  cost s.a (reads y gap.at22) +
  cost s.b (reads y gap.at31 ∧ (s.dot → y < gap.at31)) +
  cost s.c (reads y gap.at42 ∧ (s.bare → gap.at42 ≤ y)) +
  cost s.d (reads y 8086) +
  cost s.e (reads y gap.at44)

/-- The readings admit a common height with at most one mistake. -/
theorem fits (s : Readings) : errors gap s 8085.25 = bit s.d := by
  obtain ⟨a, b, c, d, e, f, g, h⟩ := gap.bounds
  have ha : reads 8085.25 gap.at22 := by unfold reads; constructor <;> linarith
  have hb : reads 8085.25 gap.at31 ∧ (s.dot → 8085.25 < gap.at31) := by
    unfold reads; refine ⟨⟨?_, ?_⟩, fun _ => ?_⟩ <;> linarith
  have hc : reads 8085.25 gap.at42 ∧ (s.bare → gap.at42 ≤ 8085.25) := by
    unfold reads; refine ⟨⟨?_, ?_⟩, fun _ => ?_⟩ <;> linarith
  have hd : ¬ reads 8085.25 8086 := by unfold reads; norm_num
  have he : reads 8085.25 gap.at44 := by unfold reads; constructor <;> linarith
  unfold errors cost
  rw [if_pos hb, if_pos hc]
  simp [ha, hd, he]

theorem hits_upper (s : Readings) : errors gap s (above gap) = upper s := by
  obtain ⟨p,q,r⟩ := room_high gap
  obtain ⟨a, b, c, d, e, f, g, h⟩ := gap.bounds
  have ha : ¬ reads (above gap) gap.at22 := by intro r; unfold reads at r; linarith
  have hb : reads (above gap) gap.at31 := by unfold reads; constructor <;> linarith
  have below : ¬ (above gap) < gap.at31 := by linarith
  have hc : reads (above gap) gap.at42 ∧ (s.bare → gap.at42 ≤ (above gap)) := by
    unfold reads; refine ⟨⟨?_, ?_⟩, fun _ => ?_⟩ <;> linarith
  have hd : reads (above gap) 8086 := by unfold reads; constructor <;> linarith
  have he : ¬ reads (above gap) gap.at44 := by intro r; unfold reads at r; linarith
  unfold errors cost
  rw [if_pos hc]
  cases flag : s.dot <;> simp [upper, ha, hb, below, hd, he, flag, bit]

theorem hits_lower (s : Readings) : errors gap s (below gap) = lower s := by
  obtain ⟨p,q,r,t⟩ := room_low gap
  obtain ⟨a, b, c, d, e, f, g, h⟩ := gap.bounds
  have ha : reads (below gap) gap.at22 := by unfold reads; constructor <;> linarith
  have hb : ¬ reads (below gap) gap.at31 := by intro r; unfold reads at r; linarith
  have hc : ¬ reads (below gap) gap.at42 := by intro r; unfold reads at r; linarith
  have hd : ¬ reads (below gap) 8086 := by intro z; unfold reads at z; linarith
  have he : reads (below gap) gap.at44 := by unfold reads; constructor <;> linarith
  simp [lower, errors, cost, ha, hb, hc, hd, he]

theorem hits_mark (s : Readings) : errors gap s 8084.99 = mark s := by
  obtain ⟨a, b, c, d, e, f, g, h⟩ := gap.bounds
  have ha : reads 8084.99 gap.at22 := by unfold reads; constructor <;> linarith
  have hb : reads 8084.99 gap.at31 ∧ (s.dot → 8084.99 < gap.at31) := by
    unfold reads; refine ⟨⟨?_, ?_⟩, fun _ => ?_⟩ <;> linarith
  have hc : reads 8084.99 gap.at42 := by unfold reads; constructor <;> linarith
  have below : ¬ gap.at42 ≤ 8084.99 := by linarith
  have hd : ¬ reads 8084.99 8086 := by unfold reads; norm_num
  have he : reads 8084.99 gap.at44 := by unfold reads; constructor <;> linarith
  unfold errors cost
  rw [if_pos hb]
  cases flag : s.bare <;> simp [mark, ha, hc, below, hd, he, flag, bit]

theorem needs_upper (s : Readings) {y : ℝ} (hy : 8085.5 ≤ y) :
    upper s ≤ errors gap s y := by
  obtain ⟨_, b, _, d, _, _, _, h⟩ := gap.bounds
  have ha : ¬ reads y gap.at22 := by intro r; unfold reads at r; linarith
  have hb : bit (s.b && s.dot) ≤ cost s.b (reads y gap.at31 ∧ (s.dot → y < gap.at31)) := by
    have below : ¬ y < gap.at31 := by linarith
    cases flag : s.dot <;> simp [cost, below, bit]
  have he : ¬ reads y gap.at44 := by intro r; unfold reads at r; linarith
  have aa : cost s.a (reads y gap.at22) = bit s.a := if_neg ha
  have ee : cost s.e (reads y gap.at44) = bit s.e := if_neg he
  unfold upper errors
  rw [aa, ee]
  omega

theorem needs_lower (s : Readings) {y : ℝ} (hy : y < 8084.5) :
    lower s ≤ errors gap s y := by
  obtain ⟨_, _, c, _, e, _⟩ := gap.bounds
  have hb : ¬ reads y gap.at31 := by intro r; unfold reads at r; linarith
  have hc : ¬ reads y gap.at42 := by intro r; unfold reads at r; linarith
  have hd : ¬ reads y 8086 := by intro r; unfold reads at r; linarith
  unfold lower errors cost
  simp only [hb, hc, hd, false_and, if_false]
  omega

theorem needs_mark (s : Readings) {y : ℝ} (hy : y < 8085) :
    mark s ≤ errors gap s y := by
  obtain ⟨_, _, _, _, e, _⟩ := gap.bounds
  have hc : bit (s.c && s.bare) ≤ cost s.c (reads y gap.at42 ∧ (s.bare → gap.at42 ≤ y)) := by
    have below : ¬ gap.at42 ≤ y := by linarith
    cases flag : s.bare <;> simp [cost, below, bit]
  have hd : ¬ reads y 8086 := by intro r; unfold reads at r; linarith
  have dd : cost s.d (reads y 8086) = bit s.d := if_neg hd
  unfold mark errors
  rw [dd]
  omega

/-- Even an incomplete set of readings suffices for this test. -/
theorem clash (s : Readings) :
    (∀ y, errors gap s y > 0) ↔ s.d = true ∧ 0 < upper s := by
  constructor
  · intro h
    have f := h 8085.25
    rw [fits] at f
    have u := h (above gap)
    rw [hits_upper] at u
    exact ⟨by by_contra ne; simp [bit, ne] at f, u⟩
  · rintro ⟨shown, u⟩ y
    by_cases high : 8085.5 ≤ y
    · exact lt_of_lt_of_le u (needs_upper gap s high)
    have hd : ¬ reads y 8086 := by intro r; unfold reads at r; linarith
    unfold errors cost
    rw [if_neg hd, shown]
    have : bit true = 1 := rfl
    omega

theorem wrong (s : Readings) (k : Nat) :
    (∀ y, errors gap s y ≤ k → ¬reads y 8086) ↔ k < upper s := by
  constructor
  · intro h
    apply Nat.lt_of_not_le
    intro bad
    obtain ⟨p,q,_⟩ := room_high gap
    exact h (above gap) (by rwa [hits_upper]) (by unfold reads; constructor <;> linarith)
  · intro u y fit right
    have high : 8085.5 ≤ y := by unfold reads at right; linarith
    exact (Nat.not_le_of_lt u) ((needs_upper gap s high).trans fit)

theorem digit (s : Readings) (k : Nat) :
    (∀ y, errors gap s y ≤ k → reads y 8085) ↔ k < upper s ∧ k < lower s := by
  constructor
  · intro h
    constructor
    · apply Nat.lt_of_not_le
      intro bad
      have p := h (above gap) (by rwa [hits_upper])
      unfold reads at p
      linarith [(room_high gap).1]
    · apply Nat.lt_of_not_le
      intro bad
      have p := h (below gap) (by rwa [hits_lower])
      unfold reads at p
      linarith [(room_low gap).2.1]
  · rintro ⟨u, l⟩ y fit
    constructor
    · by_contra bad
      have low : y < 8084.5 := by linarith
      exact (Nat.not_le_of_lt l) ((needs_lower gap s low).trans fit)
    · by_contra bad
      have high : 8085.5 ≤ y := by linarith
      exact (Nat.not_le_of_lt u) ((needs_upper gap s high).trans fit)

theorem undotted (s : Readings) (k : Nat) :
    (∀ y, errors gap s y ≤ k → reads y 8085 ∧ 8085 ≤ y) ↔ k < upper s ∧ k < mark s := by
  constructor
  · intro h
    have u := ((digit gap s k).mp (fun y fit => (h y fit).1)).1
    refine ⟨u, Nat.lt_of_not_le ?_⟩
    intro bad
    have p := (h 8084.99 (by rwa [hits_mark])).2
    norm_num at p
  · rintro ⟨u, m⟩ y fit
    have lo : 8085 ≤ y := by
      apply le_of_not_gt
      exact fun h => (Nat.not_le_of_lt m) ((needs_mark gap s h).trans fit)
    refine ⟨⟨by linarith, ?_⟩, lo⟩
    by_contra bad
    have high : 8085.5 ≤ y := by linarith
    exact (Nat.not_le_of_lt u) ((needs_upper gap s high).trans fit)

-- Only the new question about 52931 needs this extra precision.
private theorem sharp :
    8084.979 < actual.at22 ∧ actual.at22 < 8084.988 ∧
    8085.476 < actual.at31 ∧ actual.at31 < 8085.481 ∧
    8085.031 < actual.at42 ∧ actual.at42 < 8085.032 ∧
    8084.97 < actual.at44 ∧ actual.at44 < 8084.971 := by
  dsimp [actual]
  have a := fine22
  have b := fine31
  have c := fine42
  have d := fine44
  repeat' first | constructor | linarith

/-- Hide both readings at 52931. The entries 6362 and 8167 rule out
8086 under the one-error limit. Undotted 8003 and 8167 must then be
right and determine the correct digits and mark at 52931. -/
def covered : Readings := ⟨true, false, true, true, true, false, true⟩

theorem prediction (y : ℝ) (fit : errors actual covered y ≤ 1) :
    reads y actual.at31 ∧ y < actual.at31 := by
  have bad := (wrong actual covered 1).mpr (by decide) y fit
  unfold errors cost at fit
  rw [if_neg bad] at fit
  have hc : reads y actual.at42 ∧ (covered.bare → actual.at42 ≤ y) := by
    by_contra h
    rw [if_neg h] at fit
    have cc : bit covered.c = 1 := rfl
    have : bit covered.d = 1 := rfl
    omega
  have he : reads y actual.at44 := by
    by_contra h
    rw [if_neg h] at fit
    have ee : bit covered.e = 1 := rfl
    have : bit covered.d = 1 := rfl
    omega
  obtain ⟨_, _, c, d, e, _, _, h⟩ := sharp
  have lo := hc.2 rfl
  unfold reads at he ⊢
  refine ⟨⟨?_, ?_⟩, ?_⟩ <;> linarith

/-- Remove 6362 as well. Now 8167 can be the mistaken entry.
The same visible readings allow 7101 with or without the dot. -/
theorem without22 :
    let s := {covered with a := false}
    errors actual s 8085.25 ≤ 1 ∧ reads 8085.25 actual.at31 ∧ 8085.25 < actual.at31 ∧
    errors actual s (above actual) ≤ 1 ∧ reads (above actual) actual.at31 ∧
    actual.at31 < above actual := by
  dsimp only
  rw [fits, hits_upper]
  obtain ⟨_, _, c, d, _⟩ := sharp
  obtain ⟨p,q,_⟩ := room_high actual
  unfold reads
  refine ⟨by decide, ⟨?_, ?_⟩, ?_, by decide, ⟨?_, ?_⟩, ?_⟩ <;> linarith

/-- These invented gaps meet even the strict bounds in the graph.
Unlike actual logarithm gaps, they predict no dot below 7101. -/
def loose : Centres where
  at22 := 6362 + 1722.985
  at31 := 7101 + 984.475
  at42 := 8003 + 82.02
  at44 := 8167 - 82.01
  bounds := by norm_num

theorem coarse :
    errors loose covered 8085.48 = 1 ∧
    reads 8085.48 loose.at31 ∧ loose.at31 < 8085.48 := by
  norm_num [errors, cost, bit, covered, loose, reads]

end

/-- k = 0 names the view without an error limit. Only the clash
question can be answered there. Testing 8086 requires seeing it. -/
inductive Query where
  | clash | wrong | digit | undotted

variable (gap : Centres)

def states (q : Query) (k : Nat) (s : Readings) : Prop :=
  match q with
  | .clash => ∀ y, errors gap s y > 0
  | .wrong => k > 0 ∧ s.d ∧ ∀ y, errors gap s y ≤ k → ¬ reads y 8086
  | .digit => k > 0 ∧ ∀ y, errors gap s y ≤ k → reads y 8085
  | .undotted => k > 0 ∧ ∀ y, errors gap s y ≤ k → reads y 8085 ∧ 8085 ≤ y

def counts (q : Query) (k : Nat) (s : Readings) : Bool :=
  match q with
  | .clash => s.d && decide (0 < upper s)
  | .wrong => decide (0 < k) && s.d && decide (k < upper s)
  | .digit => decide (0 < k) && decide (k < upper s) && decide (k < lower s)
  | .undotted => decide (0 < k) && decide (k < upper s) && decide (k < mark s)

theorem exact (q : Query) (k : Nat) (s : Readings) :
    counts q k s = true ↔ states gap q k s := by
  cases q <;> simp only [states, counts, Bool.and_eq_true, decide_eq_true_eq,
    clash, wrong, digit, undotted, and_assoc]

-- The eighth observation is the standing record of the four gap bounds.
def available (s : Readings) : Nat → Bool
  | 0 => s.a
  | 1 => s.b
  | 2 => s.c
  | 3 => s.d
  | 4 => s.e
  | 5 => s.dot
  | 6 => s.bare
  | 7 => true
  | _ => false

private def both (f : Bool → Bool) : Bool := f false && f true

private theorem each {f : Bool → Bool} (h : both f) (b : Bool) : f b := by
  cases b
  · exact (Bool.and_eq_true _ _ ▸ h).1
  · exact (Bool.and_eq_true _ _ ▸ h).2

def check (q : Query) (k : Nat) (paths : Cuts.Family) : Bool :=
  both fun a => both fun b => both fun c => both fun d =>
  both fun e => both fun dot => both fun bare =>
    let s : Readings := ⟨a,b,c,d,e,dot,bare⟩
    paths.any (fun p => p.all (available s)) == counts q k s

/-- Check the support list against the stated problem and the rule for
when to report an answer. Mutually consistent supports and cuts can
still fail this check. -/
theorem covers (q : Query) (k : Nat) (paths : Cuts.Family)
    (h : check q k paths) (s : Readings) :
    Cuts.Has (fun n => available s n) paths ↔ states gap q k s := by
  obtain ⟨a,b,c,d,e,dot,bare⟩ := s
  unfold check at h
  have ok := each (each (each (each (each (each (each h a) b) c) d) e) dot) bare
  rw [← exact]
  have eq := beq_iff_eq.mp ok
  rw [← eq]
  simp [Cuts.Has]

/-- A minimal support is a minimal set that hits all the cuts. This
uses the same theorem in reverse. When no support was reported,
the API returns no cuts. The first check still has to show that the
answer really is open for every selection of readings. -/
def audit (q : Query) (k : Nat) (paths cuts : Cuts.Family) : Bool :=
  check q k paths &&
  (if paths.isEmpty then cuts.isEmpty else
    Cuts.verify (List.range 8) paths cuts && Cuts.verify (List.range 8) cuts paths)

def ListsExactly (routes answers : Cuts.Family) : Prop :=
  ∀ lost : Nat → Prop, Cuts.Minimal routes lost ↔
    ∃ row ∈ answers, ∀ i, lost i ↔ i ∈ row

def Certified (q : Query) (k : Nat) (paths cuts : Cuts.Family) : Prop :=
  (∀ gap s, Cuts.Has (fun n => available s n) paths ↔ states gap q k s) ∧
  ((paths = [] ∧ cuts = []) ∨
    ((∀ lost, Cuts.Has lost cuts ↔ Cuts.Lost paths lost) ∧
     ListsExactly paths cuts ∧ ListsExactly cuts paths))

theorem sound (q : Query) (k : Nat) (paths cuts : Cuts.Family)
    (h : audit q k paths cuts) : Certified q k paths cuts := by
  unfold audit at h
  rw [Bool.and_eq_true] at h
  refine ⟨fun g => covers g _ _ _ h.1, ?_⟩
  have ok := h.2
  split at ok
  · left
    simp_all
  · right
    rw [Bool.and_eq_true] at ok
    exact ⟨Cuts.dual_sound _ _ _ (Bool.and_eq_true _ _ ▸ ok.1).1,
           Cuts.exact_cuts _ _ _ ok.1, Cuts.exact_cuts _ _ _ ok.2⟩

-- Suppose we forgot that dotted 7101 clashes with 8086. These two
-- lists would still agree with each other in both directions.
example : Cuts.verify (List.range 8) [[0,3,7],[3,4,7]] [[3],[7],[0,4]] = true ∧
    Cuts.verify (List.range 8) [[3],[7],[0,4]] [[0,3,7],[3,4,7]] = true := by decide
example : audit .clash 1 [[0,3,7],[3,4,7]] [[3],[7],[0,4]] = false := by decide +kernel
example : states actual .clash 1 ⟨false,true,false,true,false,true,false⟩ := by
  rw [← exact]
  decide

end Page91

#print axioms Page91.fits
#print axioms Page91.sound
#print axioms Page91.prediction
#print axioms Page91.without22
#print axioms Page91.coarse
