/-!
# How a wrong prediction survives the loss of any other answer

A model is an arbitrary set of complete binary answer sheets. Hiding
question j, ask which choices occur there on sheets still possible.
There may be no such sheet. The model must stay fixed on every deletion.
-/

namespace Hidden

variable {I : Type} (fits : (I → Bool) → Prop) (record : I → Bool)

/-- A model sheet matches the record outside the erased positions. -/
def Restores (erase : I → Prop) : Prop :=
  ∃ sheet, fits sheet ∧ ∀ i, ¬erase i → sheet i = record i

/-- Cover j as well as any erasures, and ask if b could go at j. -/
def Possible (j : I) (erase : I → Prop) (b : Bool) : Prop :=
  ∃ sheet, fits sheet ∧ sheet j = b ∧
    ∀ i, i ≠ j → ¬erase i → sheet i = record i

def Predicts (j : I) (erase : I → Prop) (b : Bool) : Prop :=
  Possible fits record j erase b ∧ ¬Possible fits record j erase (!b)

/-- Revealing the covered answer leaves just the original erasures. -/
theorem reveal (j : I) (e : I → Prop) (h : ¬e j) :
    Possible fits record j e (record j) ↔ Restores fits record e := by
  constructor
  · rintro ⟨s, hs, hj, rest⟩
    refine ⟨s, hs, ?_⟩
    intro i hi
    by_cases hij : i = j
    · rw [hij, hj]
    · exact rest i hij hi
  · rintro ⟨s, hs, rest⟩
    exact ⟨s, hs, rest j h, fun i _ => rest i⟩

theorem all_answers (j : I) :
    Possible fits record j (fun _ => False) (record j) ↔ fits record := by
  rw [reveal fits record j _ (by simp)]
  constructor
  · rintro ⟨s, hs, rest⟩
    have he : s = record := funext fun i => rest i (by simp)
    exact he ▸ hs
  · exact fun h => ⟨record, h, fun _ _ => rfl⟩

def Repair (i : I) : Prop := Restores fits record (fun k => k = i)

/-- The wrong answer must be possible. An empty model never predicts. -/
theorem wrong (j : I) :
    Predicts fits record j (fun _ => False) (!record j) ↔
      ¬fits record ∧ Repair fits record j := by
  unfold Predicts
  rw [Bool.not_not, all_answers]
  constructor
  · rintro ⟨⟨s, hs, _, rest⟩, hn⟩
    exact ⟨hn, s, hs, fun i hi => rest i hi (by simp)⟩
  · rintro ⟨hn, s, hs, rest⟩
    have different : s j ≠ record j := by
      intro he
      apply hn
      have eq : s = record := by
        funext i
        by_cases h : i = j
        · rw [h, he]
        · exact rest i h
      exact eq ▸ hs
    exact ⟨⟨s, hs, by cases h : s j <;> cases g : record j <;> simp_all,
             fun i hi _ => rest i hi⟩, hn⟩

/-- Once we predict wrongly, further erasures can only admit alternatives.
The error survives exactly when those erasures cannot repair the record. -/
theorem survives (j : I) (initial : Predicts fits record j (fun _ => False) (!record j))
    (e : I → Prop) (keep : ¬e j) :
    Predicts fits record j e (!record j) ↔ ¬Restores fits record e := by
  unfold Predicts
  rw [Bool.not_not, reveal fits record j e keep]
  obtain ⟨s, hs, hj, rest⟩ := initial.1
  exact ⟨And.right, fun hn => ⟨⟨s, hs, hj, fun i hi _ => rest i hi (by simp)⟩, hn⟩⟩

theorem unique_repair (j : I) :
    (Predicts fits record j (fun _ => False) (!record j) ∧
      ∀ i, i ≠ j → Predicts fits record j (fun k => k = i) (!record j)) ↔
    (¬fits record ∧ Repair fits record j ∧ ∀ i, Repair fits record i → i = j) := by
  constructor
  · rintro ⟨hw, always⟩
    obtain ⟨hn, hr⟩ := (wrong fits record j).mp hw
    refine ⟨hn, hr, ?_⟩
    intro i hi
    by_cases hij : i = j
    · exact hij
    · exact ((survives fits record j hw (fun k => k = i) (Ne.symm hij)).mp (always i hij) hi).elim
  · rintro ⟨hn, hr, only⟩
    have hw := (wrong fits record j).mpr ⟨hn, hr⟩
    exact ⟨hw, fun i hi => (survives fits record j hw (fun k => k = i) (Ne.symm hi)).mpr
      fun h => hi (only i h)⟩

/-! ## Which guesses can an interviewer make?

There is a fixed reply to every question. Ask a question only when two
surviving sheets disagree. The replies to asked questions are observable.
The rest can only be filled in once a unique sheet remains. -/

def Agrees (asked : List I) (sheet : I → Bool) : Prop :=
  ∀ i ∈ asked, sheet i = record i

/-- The list is in reverse time order. A question on which all surviving
    sheets agree can never be asked, even if the respondent would disagree. -/
inductive Reached : List I → Prop
  | start : Reached []
  | ask {asked : List I} {i : I} {s t : I → Bool} :
    Reached asked →
    fits s → Agrees record asked s →
    fits t → Agrees record asked t →
    s i ≠ t i → Reached (i :: asked)

/-- No possible record can exhaust a nonempty binary model this way. -/
theorem still_possible (start : ∃ s, fits s) {asked : List I}
    (run : Reached fits record asked) : ∃ s, fits s ∧ Agrees record asked s := by
  cases run with
  | start =>
    obtain ⟨s, hs⟩ := start
    exact ⟨s, hs, by simp [Agrees]⟩
  | @ask a i s t _ hs ms ht mt ne =>
    by_cases h : s i = record i
    · exact ⟨s, hs, by simpa [Agrees, h] using ms⟩
    · have g : t i = record i := by
        cases x : s i <;> cases y : t i <;> cases z : record i <;> simp_all
      exact ⟨t, ht, by simpa [Agrees, g] using mt⟩

def Ending (guess : I → Bool) : Prop :=
  ∃ asks, Reached fits record asks ∧ fits guess ∧ Agrees record asks guess ∧
    ∀ s, fits s → Agrees record asks s → s = guess

def MinimalRepair (erase : I → Prop) : Prop :=
  Restores fits record erase ∧
    ∀ e, (∀ i, e i → erase i) → Restores fits record e → ∀ i, erase i → e i

/-- Try the positions where a desired guess agrees with the record.
    Either we can ask, or all survivors already have the desired reply. -/
private theorem try_agreements {p : I → Bool} (hp : fits p) (todo : List I) :
    ∃ asks, Reached fits record asks ∧ Agrees record asks p ∧
      ∀ s, fits s → Agrees record asks s →
        ∀ i ∈ todo, p i = record i → s i = record i := by
  induction todo with
  | nil => exact ⟨[], .start, by simp [Agrees], by simp⟩
  | cons i todo ih =>
    obtain ⟨a, run, good, old⟩ := ih
    by_cases h : p i = record i ∧ ∃ t, fits t ∧ Agrees record a t ∧ p i ≠ t i
    · obtain ⟨eq, t, ht, mt, ne⟩ := h
      refine ⟨i :: a, .ask run hp good ht mt ne, ?_, ?_⟩
      · simpa [Agrees, eq] using good
      · intro s hs ms j mem same
        rcases List.mem_cons.mp mem with rfl | rest
        · exact ms _ (by simp)
        · exact old s hs (fun k hk => ms k (List.mem_cons_of_mem _ hk)) j rest same
    · refine ⟨a, run, good, ?_⟩
      intro s hs ms j mem same
      rcases List.mem_cons.mp mem with rfl | rest
      · apply Classical.byContradiction
        intro ne
        exact h ⟨same, s, hs, ms, fun eq => ne (eq.symm.trans same)⟩
      · exact old s hs ms j rest same

/-- For finitely many questions, precisely the inclusion-minimal repairs
    occur. Binary replies matter since erasing a position that must change
    then determines its new value. This is existence of an order for a
    fixed record, with no claim that we can pick it without seeing replies. -/
theorem ending_iff (questions : List I) (covers : ∀ i, i ∈ questions) (p : I → Bool) :
    Ending fits record p ↔ MinimalRepair fits record (fun i => p i ≠ record i) := by
  constructor
  · rintro ⟨a, _, hp, seen, only⟩
    refine ⟨⟨p, hp, fun i h => Classical.byContradiction h⟩, ?_⟩
    rintro e sub ⟨s, hs, ms⟩ i diff
    have eq := only s hs (fun j hj => ms j (fun he => sub j he (seen j hj)))
    subst s
    exact Classical.byContradiction fun h => diff (ms i h)
  · rintro ⟨⟨q, hq, mq⟩, minimal⟩
    have unique : ∀ s, fits s → (∀ i, p i = record i → s i = record i) → s = p := by
      intro s hs ms
      have forced := minimal (fun i => s i ≠ record i)
        (fun i ne eq => ne (ms i eq)) ⟨s, hs, fun i h => Classical.byContradiction h⟩
      funext i
      by_cases eq : p i = record i
      · exact (ms i eq).trans eq.symm
      · have ne := forced i eq
        cases x : p i <;> cases y : s i <;> cases z : record i <;> simp_all
    have qp := unique q hq (fun i eq => mq i (fun h => h eq))
    subst q
    obtain ⟨a, run, good, yes⟩ := try_agreements fits record hq questions
    exact ⟨a, run, hq, good, fun s hs ms => unique s hs (fun i => yes s hs ms i (covers i))⟩

end Hidden
