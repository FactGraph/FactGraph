import Std

/-!
A certificate for a reported list of minimal cuts.

The input is two lists of lists of natural numbers. The first gives the
alternative ways to support a claim. The second gives the proposed cuts.
A number names an observation. A support needs all its observations and
survives exactly when none of them is lost.

The checker splits on one observation at a time. It knows nothing about
the method used to generate the cuts. The variables tell it where to
split. Missing a variable cannot make it accept a false certificate.
-/
namespace Cuts

abbrev Family := List (List Nat)

/-- Some row consists entirely of observations satisfying P. -/
def Has (P : Nat → Prop) (rows : Family) : Prop :=
  ∃ row ∈ rows, ∀ x ∈ row, P x

/-- No declared support remains intact. -/
def Lost (paths : Family) (failed : Nat → Prop) : Prop :=
  ¬ Has (fun i => ¬failed i) paths

/-- Keep rows not using x. -/
def without (x : Nat) (rows : Family) : Family :=
  rows.filter fun row => !row.contains x

/-- Delete x from every row. -/
def strike (x : Nat) (rows : Family) : Family :=
  rows.map fun row => row.filter (· != x)

theorem has_without (P : Nat → Prop) (x : Nat) (rows : Family) (hx : ¬P x) :
    Has P (without x rows) ↔ Has P rows := by
  constructor
  · rintro ⟨r, hr, h⟩
    exact ⟨r, (List.mem_filter.mp hr).1, h⟩
  · rintro ⟨r, hr, h⟩
    have hnr : x ∉ r := fun he => hx (h _ he)
    exact ⟨r, List.mem_filter.mpr ⟨hr, by simp [hnr]⟩, h⟩

theorem has_strike (P : Nat → Prop) (x : Nat) (rows : Family) (hx : P x) :
    Has P (strike x rows) ↔ Has P rows := by
  constructor
  · rintro ⟨r, hr, h⟩
    obtain ⟨s, hs, rfl⟩ := List.mem_map.mp hr
    refine ⟨s, hs, ?_⟩
    intro i hi
    by_cases e : i = x
    · exact e ▸ hx
    · exact h i (List.mem_filter.mpr ⟨hi, by simp [e]⟩)
  · rintro ⟨r, hr, h⟩
    exact ⟨_, List.mem_map_of_mem hr, fun i hi => h i (List.mem_filter.mp hi).1⟩

private def done (paths cuts : Family) : Bool :=
  (paths.isEmpty && cuts.any List.isEmpty) || (cuts.isEmpty && paths.any List.isEmpty)

private theorem done_sound (paths cuts : Family) (h : done paths cuts)
    (failed : Nat → Prop) : Has failed cuts ↔ Lost paths failed := by
  simp [done] at h
  rcases h with ⟨rfl, h⟩ | ⟨rfl, h⟩
  · exact iff_of_true ⟨[], h, by simp⟩ (by simp [Lost, Has])
  · exact iff_of_false (by simp [Has]) (fun hl => hl ⟨[], h, by simp⟩)

/-- Check both directions. An intact observation eliminates cuts naming
it and removes one requirement from each support. Failure does the reverse. -/
def dual : List Nat → Family → Family → Bool
  | [], paths, cuts => done paths cuts
  | x :: xs, paths, cuts =>
    if paths.isEmpty || cuts.isEmpty then done paths cuts else
    dual xs (strike x paths) (without x cuts) &&
    dual xs (without x paths) (strike x cuts)

theorem dual_sound (vars : List Nat) (paths cuts : Family)
    (h : dual vars paths cuts) (failed : Nat → Prop) :
    Has failed cuts ↔ Lost paths failed := by
  induction vars generalizing paths cuts with
  | nil => exact done_sound paths cuts h failed
  | cons x xs ih =>
    rw [dual] at h
    split at h
    · exact done_sound paths cuts h failed
    rw [Bool.and_eq_true] at h
    by_cases hx : failed x
    · have hf := ih _ _ h.2
      unfold Lost at *
      rwa [has_strike _ _ _ hx, has_without _ _ _ (not_not_intro hx)] at hf
    · have hf := ih _ _ h.1
      unfold Lost at *
      rwa [has_without _ _ _ hx, has_strike _ _ _ hx] at hf

/-- For each observation in each proposed cut, there must be a path
which would survive if we restored that observation alone. -/
def needed (paths cuts : Family) : Bool :=
  cuts.all fun c => c.all fun x =>
    paths.any fun r => r.all fun y => (y == x) || !c.contains y

/-- Require both coverage and minimality. The empty family of paths is
already lost, so its unique minimal cut in this convention is empty.
A family containing an empty path can never be lost. -/
def verify (vars : List Nat) (paths cuts : Family) : Bool :=
  dual vars paths cuts && needed paths cuts

def Minimal (paths : Family) (failed : Nat → Prop) : Prop :=
  Lost paths failed ∧ ∀ other : Nat → Prop,
    (∀ i, other i → failed i) → Lost paths other → ∀ i, failed i → other i

/-- A successful check means the proposed list describes exactly all
inclusion-minimal ways to lose every declared support. -/
theorem exact_cuts (vars : List Nat) (paths cuts : Family) (h : verify vars paths cuts)
    (failed : Nat → Prop) :
    Minimal paths failed ↔ ∃ c ∈ cuts, ∀ i, failed i ↔ i ∈ c := by
  unfold verify at h
  rw [Bool.and_eq_true] at h
  have complete := dual_sound vars paths cuts h.1
  constructor
  · rintro ⟨hf, hm⟩
    obtain ⟨c, hc, sub⟩ := (complete failed).mpr hf
    have lc := (complete (· ∈ c)).mp ⟨c, hc, fun _ hi => hi⟩
    exact ⟨c, hc, fun i => ⟨hm _ sub lc i, sub i⟩⟩
  · rintro ⟨c, hc, same⟩
    refine ⟨(complete failed).mp ⟨c, hc, fun i hi => (same i).mpr hi⟩, ?_⟩
    intro other sub lost x hx
    have req := h.2
    simp [needed] at req
    obtain ⟨r, hr, hr'⟩ := req c hc x ((same x).mp hx)
    apply Classical.byContradiction
    intro miss
    apply lost
    refine ⟨r, hr, ?_⟩
    intro i hi ho
    rcases hr' i hi with rfl | hn
    · exact miss ho
    · exact hn ((same i).mp (sub i ho))

private theorem size_le (xs ys : List Nat) (h : xs.Nodup)
    (sub : ∀ i ∈ xs, i ∈ ys) : xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => simp
  | cons x xs ih =>
    have hx := sub x (by simp)
    obtain ⟨hne, nodup⟩ := List.nodup_cons.mp h
    have rest : xs.length ≤ (ys.erase x).length := by
      apply ih _ nodup
      intro i hi
      have ne : i ≠ x := by
        intro e
        exact hne (e ▸ hi)
      exact (List.mem_erase_of_ne ne).mpr (sub _ (List.mem_cons.mpr (.inr hi)))
    rw [List.length_erase_of_mem hx] at rest
    have positive := List.length_pos_of_mem hx
    rw [List.length_cons]
    omega

/-- There is a loss of size n and every loss has size at least n. -/
def Minimum (paths : Family) (n : Nat) : Prop :=
  (∃ c : List Nat, c.Nodup ∧ c.length = n ∧ Lost paths (· ∈ c)) ∧
  ∀ c : List Nat, Lost paths (· ∈ c) → n ≤ c.length

theorem minimum_sound (vars : List Nat) (paths cuts : Family) (n : Nat)
    (h : verify vars paths cuts)
    (lo : ∀ c ∈ cuts, c.Nodup ∧ n ≤ c.length)
    (attained : ∃ c ∈ cuts, c.length = n) : Minimum paths n := by
  have complete := dual_sound vars paths cuts (Bool.and_eq_true _ _ ▸ h).1
  constructor
  · obtain ⟨c, hc, he⟩ := attained
    exact ⟨c, (lo _ hc).1, he, (complete _).mp ⟨c, hc, fun _ hi => hi⟩⟩
  · intro c hLost
    obtain ⟨row, hr, sub⟩ := (complete _).mpr hLost
    obtain ⟨nodup, lower⟩ := lo _ hr
    exact Nat.le_trans lower (size_le row c nodup sub)

-- Negative controls on two routes, each with a private input and one
-- common input. Coverage alone would accept the redundant third cut.
example : verify [0,1,2] [[0,1],[0,2]] [[0],[1,2]] = true := by decide
example : verify [0,1,2] [[0,1],[0,2]] [[0]] = false := by decide
example : verify [0,1,2] [[0,1],[0,2]] [[0],[1,2],[0,1]] = false := by decide
example : verify [] [] [[]] = true := by decide
example : verify [] [] [] = false := by decide
example : verify [] [[]] [] = true := by decide

end Cuts

#print axioms Cuts.dual_sound
#print axioms Cuts.exact_cuts
#print axioms Cuts.minimum_sound
