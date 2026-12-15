import Mathlib.Combinatorics.Hall.Finite
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Finset.Prod

/-!
# How often can a binary interview skip a question?

An interview must always give the right sheet on the model. Any other
sheet can escape detection on at most b tickets. A ticket fixes all the
random choices for the whole tree, before we learn any replies.
-/

open Finset Function

namespace Audit

abbrev Sheet (I : Type) := I → Bool

inductive Tree (I : Type) where
  | stop (verdict : Option (Sheet I))
  | ask (i : I) (rest : Bool → Tree I)

variable {I : Type} [DecidableEq I]

def outcome (x : Sheet I) : Tree I → Option (Sheet I)
  | .stop v => v
  | .ask i r => outcome x (r (x i))

def asked (x : Sheet I) : Tree I → Finset I
  | .stop _ => ∅
  | .ask i r => insert i (asked x (r (x i)))

def flip (x : Sheet I) (i : I) : Sheet I := fun j => if j = i then !x j else x j

omit [DecidableEq I] in
private theorem ne_bool (b : Bool) : (!b) ≠ b := by cases b <;> decide

theorem flip_ne (x : Sheet I) (i : I) : flip x i ≠ x := by
  intro he
  exact ne_bool (x i) (by simpa [flip] using congrFun he i)

theorem flip_inj (x : Sheet I) : Injective (flip x) := by
  intro i j he
  by_contra h
  exact ne_bool (x i) (by simpa [flip, h] using congrFun he i)

theorem same (x : Sheet I) (i : I) (t : Tree I) (skip : i ∉ asked x t) :
    outcome (flip x i) t = outcome x t := by
  induction t with
  | stop => rfl
  | ask j r ih =>
    simp only [asked, mem_insert, not_or] at skip
    have eq : flip x i j = x j := if_neg (Ne.symm skip.1)
    simp only [outcome, eq]
    exact ih _ skip.2

variable [Fintype I]

def boundary (F S : Finset (Sheet I)) : Finset (Sheet I) :=
  (S.biUnion fun x => univ.image (flip x)) \ F

def Exact (F : Finset (Sheet I)) (t : Tree I) : Prop :=
  ∀ x ∈ F, outcome x t = some x

def skipped (t : Tree I) (x : Sheet I) : Finset I := univ \ asked x t

/-- Charge each skip to a distinct missed sheet, fixing all coins. -/
theorem charge {F S : Finset (Sheet I)} (sub : S ⊆ F) {t : Tree I} (ok : Exact F t) :
    (∑ x ∈ S, #(skipped t x)) ≤
    #((boundary F S).filter fun y => outcome y t ≠ none) := by
  let bills (x : Sheet I) := (skipped t x).image (flip x)
  have bill {x y} (hx : x ∈ S) (hy : y ∈ bills x) :
      outcome y t = some x ∧ y ≠ x := by
    obtain ⟨i, hi, rfl⟩ := mem_image.mp hy
    exact ⟨(same x i t (mem_sdiff.mp hi).2).trans (ok x (sub hx)), flip_ne x i⟩
  have disj : (S : Set (Sheet I)).PairwiseDisjoint bills := by
    intro x hx z hz ne
    apply disjoint_left.mpr
    intro y hy hy'
    exact ne (Option.some.inj ((bill hx hy).1.symm.trans (bill hz hy').1))
  have count : #(S.biUnion bills) = ∑ x ∈ S, #(skipped t x) := by
    rw [card_biUnion disj]
    exact sum_congr rfl fun x _ => card_image_of_injective _ (flip_inj x)
  rw [← count]
  apply card_le_card
  intro y hy
  obtain ⟨x, hx, byx⟩ := mem_biUnion.mp hy
  obtain ⟨eq, ne⟩ := bill hx byx
  refine mem_filter.mpr ⟨mem_sdiff.mpr ⟨?_, ?_⟩, by simp [eq]⟩
  · obtain ⟨i, _, rfl⟩ := mem_image.mp byx
    exact mem_biUnion.mpr ⟨x, hx, mem_image.mpr ⟨i, mem_univ i, rfl⟩⟩
  · intro h
    exact ne (Option.some.inj ((ok y h).symm.trans eq))

variable {R : Type} [Fintype R]

/-- Across equally likely tickets, if every compatible sheet saves at
least p questions in total, each group needs a large enough boundary. -/
theorem necessary (F : Finset (Sheet I)) (t : R → Tree I) (p b : ℕ)
    (ok : ∀ r, Exact F (t r))
    (escapes : ∀ y ∉ F, #{r | outcome y (t r) ≠ none} ≤ b)
    (saved : ∀ x ∈ F, p ≤ ∑ r, #(skipped (t r) x)) :
    ∀ S ⊆ F, #S * p ≤ #(boundary F S) * b := by
  intro S sub
  calc
    _ = ∑ _ ∈ S, p := by simp
    _ ≤ ∑ x ∈ S, ∑ r, #(skipped (t r) x) := sum_le_sum fun x hx => saved x (sub hx)
    _ = ∑ r, ∑ x ∈ S, #(skipped (t r) x) := sum_comm
    _ ≤ ∑ r, #((boundary F S).filter fun y => outcome y (t r) ≠ none) :=
      sum_le_sum fun r _ => charge sub (ok r)
    _ = ∑ y ∈ boundary F S, #{r | outcome y (t r) ≠ none} := by
      simp_rw [card_filter]
      exact sum_comm
    _ ≤ ∑ _ ∈ boundary F S, b := sum_le_sum fun y hy => escapes y (mem_sdiff.mp hy).2
    _ = _ := by simp

/-! ### Distribute the allowed misses -/

private theorem allocate (F : Finset (Sheet I)) (p b : ℕ)
    (bound : ∀ S ⊆ F, #S * p ≤ #(boundary F S) * b) :
    ∃ f : (↥F × Fin p) → (Sheet I × Fin b), Injective f ∧
      ∀ a, (f a).1 ∉ F ∧ ∃ i, flip a.1.val i = (f a).1 := by
  let edges (a : ↥F × Fin p) :=
    (univ.image (flip a.1.val) \ F) ×ˢ (univ : Finset (Fin b))
  suffices ∀ s, #s ≤ #(s.biUnion edges) by
    obtain ⟨f, inj, hf⟩ := (all_card_le_biUnion_card_iff_existsInjective' edges).mp this
    refine ⟨f, inj, fun a => ?_⟩
    obtain ⟨h, out⟩ := mem_sdiff.mp (mem_product.mp (hf a)).1
    obtain ⟨i, _, hi⟩ := mem_image.mp h
    exact ⟨out, i, hi⟩
  intro s
  let U := s.image Prod.fst
  let S := U.image Subtype.val
  have sub : S ⊆ F := by
    intro x hx
    obtain ⟨a, _, rfl⟩ := mem_image.mp hx
    exact a.property
  calc
    #s ≤ #(U ×ˢ (univ : Finset (Fin p))) := by
      apply card_le_card
      intro a ha
      exact mem_product.mpr ⟨mem_image.mpr ⟨a, ha, rfl⟩, mem_univ _⟩
    _ = #S * p := by simp [S, card_image_of_injective _ Subtype.val_injective]
    _ ≤ #(boundary F S) * b := bound S sub
    _ = #((boundary F S) ×ˢ (univ : Finset (Fin b))) := by simp
    _ ≤ #(s.biUnion edges) := by
      apply card_le_card
      intro y hy
      obtain ⟨h, hb⟩ := mem_product.mp hy
      obtain ⟨h, out⟩ := mem_sdiff.mp h
      obtain ⟨x, hx, adj⟩ := mem_biUnion.mp h
      obtain ⟨a, ha, rfl⟩ := mem_image.mp hx
      obtain ⟨z, hz, rfl⟩ := mem_image.mp ha
      exact mem_biUnion.mpr ⟨z, hz, mem_product.mpr ⟨mem_sdiff.mpr ⟨adj, out⟩, hb⟩⟩

omit [Fintype I] in
theorem flip_flip (x : Sheet I) (i : I) : flip (flip x i) i = x := by
  funext j
  by_cases h : j = i <;> simp [flip, h]

/-! ### Ask a fixed list and then use the answers -/

def collect (x : Sheet I) (l : List I) : Sheet I :=
  fun i => if i ∈ l then x i else false

def scan : List I → (Sheet I → Tree I) → Tree I
  | [], finish => finish (fun _ => false)
  | i :: l, finish => .ask i fun v => scan l fun s => finish (update s i v)

omit [Fintype I] in
private theorem fields (x : Sheet I) (l : List I) (i : I) :
    update (collect x l) i (x i) = collect x (i :: l) := by
  funext j
  by_cases h : j = i <;> simp [collect, h, update]

omit [Fintype I] in
private theorem scan_eq (l : List I) (finish : Sheet I → Tree I) (x : Sheet I) :
    outcome x (scan l finish) = outcome x (finish (collect x l)) ∧
    asked x (scan l finish) = l.toFinset ∪ asked x (finish (collect x l)) := by
  induction l generalizing finish with
  | nil => simp [scan, show collect x [] = (fun _ => false) by funext j; simp [collect]]
  | cons i l ih =>
    obtain ⟨a, b⟩ := ih (fun s => finish (update s i (x i)))
    simp only [scan, outcome, asked, a, b, fields, List.toFinset_cons, insert_union]
    exact ⟨trivial, trivial⟩

section Last

variable (F : Finset (Sheet I)) (i : I) (use : Sheet I → Prop) [DecidablePred use]

/-- If a paired valid sheet gets a shortcut, accept both endpoints as that sheet. -/
def pick (x : Sheet I) : Option (Sheet I) :=
  if use x then some x else if use (flip x i) then some (flip x i) else none

noncomputable def lastQuestion : Tree I :=
  scan (univ.erase i).toList fun s =>
    match pick i use s with
    | some y => .stop (some y)
    | none => .ask i fun v =>
        .stop (if update s i v ∈ F then some (update s i v) else none)

variable (law : ∀ x, use x → x ∈ F ∧ flip x i ∉ F)

omit [Fintype I] in
include law in
private theorem pick_eq (x : Sheet I) : pick i use (flip x i) = pick i use x := by
  by_cases hx : use x
  · have no : ¬use (flip x i) := fun h => (law x hx).2 (law _ h).1
    simp [pick, hx, no, flip_flip]
  · simp [pick, hx, flip_flip]

include law in
private theorem evaluation (x : Sheet I) :
    (outcome x (lastQuestion F i use) =
      match pick i use x with
      | some y => some y
      | none => if x ∈ F then some x else none) ∧
    (pick i use x ≠ none → i ∈ skipped (lastQuestion F i use) x) := by
  let l := (univ.erase i).toList
  have keep (j : I) (h : j ≠ i) : collect x l j = x j := by simp [collect, l, h]
  have filled : update (collect x l) i (x i) = x := by
    funext j
    by_cases h : j = i
    · subst j; simp
    · simpa [update, h] using keep j h
  have eq : pick i use (collect x l) = pick i use x := by
    by_cases h : collect x l i = x i
    · have he : collect x l = x := by
        funext j
        by_cases hj : j = i
        · exact hj.symm ▸ h
        · exact keep j hj
      rw [he]
    · have he : collect x l = flip x i := by
        funext j
        by_cases hj : j = i
        · subst j
          simp only [flip]
          cases a : collect x l i <;> cases b : x i <;> simp_all
        · simpa [flip, hj] using keep j hj
      rw [he, pick_eq F i use law]
  unfold lastQuestion skipped
  rw [(scan_eq l _ x).1, (scan_eq l _ x).2, eq]
  cases h : pick i use x <;> simp [outcome, asked, filled, l]

include law in
theorem valid (x : Sheet I) (hx : x ∈ F) :
    outcome x (lastQuestion F i use) = some x := by
  have no : ¬use (flip x i) := by
    intro h
    exact (law _ h).2 (by simpa [flip_flip] using hx)
  rw [(evaluation F i use law x).1]
  by_cases h : use x <;> simp [pick, no, hx, h]

include law in
theorem saved (x : Sheet I) (hx : use x) : i ∈ skipped (lastQuestion F i use) x :=
  (evaluation F i use law x).2 (by simp [pick, hx])

include law in
theorem escaped (x : Sheet I) (hx : x ∉ F)
    (miss : outcome x (lastQuestion F i use) ≠ none) : use (flip x i) := by
  have no : ¬use x := fun h => hx (law _ h).1
  by_contra h
  rw [(evaluation F i use law x).1] at miss
  simp [pick, no, hx, h] at miss

end Last

/-- Conversely, for b slots at each position the inequalities suffice.
Each of these |I| * b tickets can leave at most one question unanswered. -/
theorem sufficient (F : Finset (Sheet I)) (p b : ℕ)
    (bound : ∀ S ⊆ F, #S * p ≤ #(boundary F S) * b) :
    ∃ t : I × Fin b → Tree I, (∀ r, Exact F (t r)) ∧
      (∀ y ∉ F, #{r | outcome y (t r) ≠ none} ≤ b) ∧
      ∀ x ∈ F, p ≤ ∑ r, #(skipped (t r) x) := by
  classical
  obtain ⟨f, inj, outside⟩ := allocate F p b bound
  let choose (r : I × Fin b) (x : Sheet I) :=
    ∃ h : x ∈ F, ∃ a : Fin p, f (⟨x,h⟩,a) = (flip x r.1, r.2)
  have law (r : I × Fin b) (x : Sheet I) (h : choose r x) :
      x ∈ F ∧ flip x r.1 ∉ F := by
    obtain ⟨hx, a, eq⟩ := h
    exact ⟨hx, by simpa [eq] using (outside (⟨x,hx⟩,a)).1⟩
  let t (r : I × Fin b) := lastQuestion F r.1 (choose r)
  refine ⟨t, fun r x hx => valid F r.1 (choose r) (law r) x hx, ?_, ?_⟩
  · intro y hy
    let misses := univ.filter fun r => outcome y (t r) ≠ none
    suffices #misses ≤ #(univ : Finset (Fin b)) by simpa using this
    have source (r : I × Fin b) (hr : r ∈ misses) :
        ∃ a, f a = (y,r.2) ∧ a.1.val = flip y r.1 := by
      obtain ⟨hx, a, eq⟩ := escaped F r.1 (choose r) (law r) y hy (mem_filter.mp hr).2
      exact ⟨(⟨_,hx⟩,a), by simpa [flip_flip] using eq, rfl⟩
    apply card_le_card_of_injOn Prod.snd (fun _ _ => mem_univ _)
    intro r hr s hs eq
    obtain ⟨a, ha, fa⟩ := source r hr
    obtain ⟨c, hc, fc⟩ := source s hs
    have sameCopy : a = c := inj (ha.trans ((congrArg (Prod.mk y) eq).trans hc.symm))
    rw [sameCopy] at fa
    exact Prod.ext (flip_inj y (fa.symm.trans fc)) eq
  · intro x hx
    let ix (a : Fin p) := ((outside (⟨x,hx⟩,a)).2).choose
    let ticket (a : Fin p) := (ix a, (f (⟨x,hx⟩,a)).2)
    have rep (a : Fin p) : f (⟨x,hx⟩,a) = (flip x (ticket a).1, (ticket a).2) :=
      Prod.ext ((outside (⟨x,hx⟩,a)).2.choose_spec.symm) rfl
    have different : Injective ticket := by
      intro a c eq
      have sameCopy := inj (show f (⟨x,hx⟩,a) = f (⟨x,hx⟩,c) by rw [rep a, rep c, eq])
      exact congrArg Prod.snd sameCopy
    calc
      p = #(univ.image ticket) := by rw [card_image_of_injective _ different]; simp
      _ = ∑ _ ∈ univ.image ticket, 1 := by simp
      _ ≤ ∑ r ∈ univ.image ticket, #(skipped (t r) x) := by
        apply sum_le_sum
        intro r hr
        obtain ⟨a, _, rfl⟩ := mem_image.mp hr
        have h : choose (ticket a) x := ⟨hx, a, rep a⟩
        exact card_pos.mpr ⟨_, saved _ _ _ (law _) x h⟩
      _ ≤ _ := sum_le_sum_of_subset (subset_univ _)

/-- With b tickets per question, a worst-case saving of p omissions per
valid sheet and at most b escapes per invalid sheet is possible precisely
under these counting inequalities. For probabilities take I nonempty
and b positive. Repeated questions count only once in the cost. -/
theorem tickets_iff (F : Finset (Sheet I)) (p b : ℕ) :
    (∃ t : I × Fin b → Tree I, (∀ r, Exact F (t r)) ∧
      (∀ y ∉ F, #{r | outcome y (t r) ≠ none} ≤ b) ∧
      ∀ x ∈ F, p ≤ ∑ r, #(skipped (t r) x)) ↔
    ∀ S ⊆ F, #S * p ≤ #(boundary F S) * b := by
  constructor
  · rintro ⟨t, ok, misses, saves⟩
    exact necessary F t p b ok misses saves
  · exact sufficient F p b

end Audit
