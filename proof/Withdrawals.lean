/-!
Read after Cuts.lean. A case says which observations to withdraw and
which to retain. The other observations are free. Compare one side of a
claim at a time. Here the first version loses support and the second
keeps it. Swap versions to check the reverse direction.
-/
namespace Withdrawals
open Cuts

abbrev Case := List Nat × List Nat

def Fits (p : Case) (out : Nat → Prop) : Prop :=
  (∀ x ∈ p.1, out x) ∧ (∀ x ∈ p.2, ¬out x)

def Different (a b : Family) (out : Nat → Prop) : Prop :=
  Lost a out ∧ Has (fun x => ¬out x) b

/-- An instruction must be possible and work however we resolve the
unspecified observations. -/
def Forces (a b : Family) (p : Case) : Prop :=
  (∀ i ∈ p.1, i ∉ p.2) ∧ ∀ out, Fits p out → Different a b out

/-- No instruction on either list can be dropped. -/
def Prime (a b : Family) (p : Case) : Prop :=
  Forces a b p ∧ ∀ q : Case,
    (∀ x ∈ q.1, x ∈ p.1) → (∀ x ∈ q.2, x ∈ p.2) → Forces a b q →
    (∀ x ∈ p.1, x ∈ q.1) ∧ (∀ x ∈ p.2, x ∈ q.2)

/-- Only the two extreme choices of the free observations need testing.
Lose the fewest possible in a. Keep the fewest possible in b. -/
theorem extremes (a b : Family) (p : Case) :
    Forces a b p ↔ (∀ i ∈ p.1, i ∉ p.2) ∧ Lost a (· ∈ p.1) ∧ Has (· ∈ p.2) b := by
  constructor
  · rintro ⟨apart, works⟩
    have lo : Fits p (· ∈ p.1) :=
      ⟨fun _ h => h, fun i h h' => apart i h' h⟩
    have hi : Fits p (· ∉ p.2) :=
      ⟨apart, fun _ h => not_not_intro h⟩
    obtain ⟨r, hr, sub⟩ := (works _ hi).2
    exact ⟨apart, (works _ lo).1, r, hr, fun i h => Classical.byContradiction (sub i h)⟩
  · rintro ⟨apart, lost, r, hr, sub⟩
    refine ⟨apart, fun out fit => ⟨?_, r, hr, fun i hi => fit.2 i (sub i hi)⟩⟩
    rintro ⟨s, hs, ok⟩
    exact lost ⟨s, hs, fun i hi h => ok i hi (fit.1 i h)⟩

/-- Pair a minimal cut in the first version with each support in the
second version that uses none of the cut. -/
def pairs (cuts b : Family) : List Case :=
  b.flatMap fun r => (cuts.filter fun c => c.all fun i => !r.contains i).map fun c => (c, r)

theorem mem (cuts b : Family) (p : Case) :
    p ∈ pairs cuts b ↔ p.1 ∈ cuts ∧ p.2 ∈ b ∧ ∀ i ∈ p.1, i ∉ p.2 := by
  simp [pairs, List.mem_flatMap, List.mem_map, List.mem_filter,
    Prod.ext_iff, and_assoc, and_left_comm, and_comm]

/-- The answer covers exactly the withdrawals that distinguish the two
versions in this direction. No minimality of b is needed for coverage. -/
theorem coverage (vars : List Nat) (a b cuts : Family) (h : verify vars a cuts)
    (rows : List Case) (checked : rows = pairs cuts b) (out : Nat → Prop) :
    (∃ p ∈ rows, Fits p out) ↔ Different a b out := by
  subst rows
  have complete := dual_sound vars a cuts (Bool.and_eq_true _ _ ▸ h).1 out
  constructor
  · rintro ⟨p, hp, u, k⟩
    obtain ⟨hc, hr, _⟩ := (mem _ _ _).mp hp
    exact ⟨complete.mp ⟨_, hc, u⟩, _, hr, k⟩
  · rintro ⟨lost, r, hr, k⟩
    obtain ⟨c, hc, u⟩ := complete.mpr lost
    exact ⟨(c,r), (mem _ _ _).mpr ⟨hc, hr, fun i hi hr' => k i hr' (u i hi)⟩, u, k⟩

def Short (b : Family) : Prop :=
  ∀ r ∈ b, ∀ s ∈ b, (∀ i ∈ s, i ∈ r) → ∀ i ∈ r, i ∈ s

/-- If no support in the surviving version properly contains another,
every reported case is minimal. -/
theorem minimal (vars : List Nat) (a b cuts : Family) (h : verify vars a cuts)
    (hb : Short b) (rows : List Case) (checked : rows = pairs cuts b) :
    ∀ p ∈ rows, Prime a b p := by
  subst rows
  intro p hp
  obtain ⟨hc, hr, apart⟩ := (mem _ _ _).mp hp
  have hm := (exact_cuts vars a cuts h (· ∈ p.1)).mpr ⟨_, hc, fun _ => Iff.rfl⟩
  refine ⟨(extremes _ _ _).mpr ⟨apart, hm.1, _, hr, fun _ hi => hi⟩, ?_⟩
  intro q u k force
  obtain ⟨_, gone, s, hs, sub⟩ := (extremes _ _ _).mp force
  refine ⟨hm.2 _ u gone, ?_⟩
  intro i hi
  exact sub i (hb _ hr _ hs (fun j hj => k j (sub j hj)) i hi)

/-- Conversely each minimal instruction is represented, allowing for
permutations of the names within a set. -/
theorem all_minimal (vars : List Nat) (a b cuts : Family) (h : verify vars a cuts)
    (rows : List Case) (checked : rows = pairs cuts b) (p : Case) (hp : Prime a b p) :
    ∃ q ∈ rows, (∀ i, i ∈ p.1 ↔ i ∈ q.1) ∧ (∀ i, i ∈ p.2 ↔ i ∈ q.2) := by
  subst rows
  obtain ⟨apart, gone, r, hr, k⟩ := (extremes _ _ _).mp hp.1
  have complete := dual_sound vars a cuts (Bool.and_eq_true _ _ ▸ h).1
  obtain ⟨c, hc, u⟩ := (complete _).mpr gone
  have dis : ∀ i ∈ c, i ∉ r := fun i hi h' => apart i (u i hi) (k i h')
  have force : Forces a b (c,r) := (extremes _ _ _).mpr
    ⟨dis, (complete _).mp ⟨c, hc, fun _ hi => hi⟩, r, hr, fun _ hi => hi⟩
  obtain ⟨ru, rk⟩ := hp.2 (c,r) u k force
  exact ⟨(c,r), (mem _ _ _).mpr ⟨hc, hr, dis⟩,
    fun i => ⟨ru i, u i⟩, fun i => ⟨rk i, k i⟩⟩

-- With no source of support on the left there is nothing to withdraw.
-- A permanent support on the right requires nothing to be kept.
example : pairs [[]] [[]] = [([], [])] := by decide
example : pairs [[0], [1,2]] [[0,1]] = [] := by decide
example : pairs [[0], [1]] [[0,1], [0,2]] = [([1], [0,2])] := by decide

end Withdrawals

#print axioms Withdrawals.extremes
#print axioms Withdrawals.coverage
#print axioms Withdrawals.minimal
#print axioms Withdrawals.all_minimal
