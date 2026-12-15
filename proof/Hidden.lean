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

end Hidden
