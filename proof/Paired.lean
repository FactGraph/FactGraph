import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
What can we compute from paired observations after losing some of the links?
Scores are integer valued. Margins fix all totals of functions of one answer.
An unordered release also fixes all totals of symmetric scores.
-/

namespace Paired

abbrev Sample (α : Type) := List (α × α)

variable {α : Type}

def total (w : α → α → ℤ) : Sample α → ℤ
  | [] => 0
  | (x,y) :: rest => w x y + total w rest

def Margins (s t : Sample α) : Prop :=
  (∀ f : α → ℤ, total (fun x _ => f x) s = total (fun x _ => f x) t) ∧
  (∀ g : α → ℤ, total (fun _ y => g y) s = total (fun _ y => g y) t)

def SamePairs (s t : Sample α) : Prop :=
  ∀ f : α → α → ℤ, (∀ x y, f x y = f y x) → total f s = total f t

def skew (w : α → α → ℤ) (x y : α) := w x y - w y x

/-- A score is determined for every sample by its margins and the unordered
pairs precisely when reversing any three-cycle preserves its total. -/
theorem triangle_iff (w : α → α → ℤ) :
    (∀ s t, Margins s t → SamePairs s t → total w s = total w t) ↔
    ∀ i j k, skew w i j + skew w j k + skew w k i = 0 := by
  constructor
  · intro h i j k
    have hz := h [(i,j),(j,k),(k,i)] [(j,i),(k,j),(i,k)]
      (by constructor <;> intro f <;> simp only [total] <;> omega)
      (by intro f hs; simp only [total]; rw [hs i j, hs j k, hs k i])
    simp only [total] at hz
    unfold skew
    omega
  · intro h s t hm hu
    by_cases ne : Nonempty α
    · obtain ⟨b⟩ := ne
      let both := fun x y => w x y + w y x
      let p := fun x => skew w x b
      have twice (l : Sample α) :
          2 * total w l = total both l + total (fun x _ => p x) l -
            total (fun _ y => p y) l := by
        induction l with
        | nil => simp [total]
        | cons xy rest ih =>
          obtain ⟨x,y⟩ := xy
          have step := h x y b
          simp only [total, both, p, skew] at step ih ⊢
          omega
      have same := twice s
      rw [hu both (fun x y => add_comm _ _), hm.1 p, hm.2 p] at same
      have rhs := twice t
      omega
    · have empty (l : Sample α) : l = [] := by
        cases l with
        | nil => rfl
        | cons xy _ => exact (ne ⟨xy.1⟩).elim
      rw [empty s, empty t]

open Finset

/-- Both scales start at zero. Threshold i uses a strict inequality. -/
def hit (i j x y : ℕ) : ℤ := if i < x ∧ j < y then 1 else 0

def above (s : Sample ℕ) (i j : ℕ) : ℤ := total (hit i j) s

def diff (w : ℕ → ℕ → ℤ) (i j : ℕ) : ℤ :=
  (w (i+1) (j+1) - w (i+1) j) - (w i (j+1) - w i j)

def Fits (m n : ℕ) (s : Sample ℕ) : Prop :=
  ∀ a ∈ s, a.1 ≤ m ∧ a.2 ≤ n

private theorem telescope (f : ℕ → ℤ) (x m : ℕ) (hx : x ≤ m) :
    ∑ i ∈ range m, (if i < x then f (i+1) - f i else 0) = f x - f 0 := by
  rw [← sum_filter]
  have hh : (range m).filter (fun i => i < x) = range x := by
    ext i
    simp only [mem_filter, mem_range]
    omega
  rw [hh]
  exact sum_range_sub f x

private theorem point (w : ℕ → ℕ → ℤ) (x y m n : ℕ) (hx : x ≤ m) (hy : y ≤ n) :
    w x y = w x 0 + (w 0 y - w 0 0) +
      ∑ i ∈ range m, ∑ j ∈ range n, hit i j x y * diff w i j := by
  have inner (i : ℕ) :
      ∑ j ∈ range n, hit i j x y * diff w i j =
      if i < x then (w (i+1) y - w (i+1) 0) - (w i y - w i 0) else 0 := by
    by_cases h : i < x
    · rw [if_pos h, ← telescope (w (i+1)) y n hy, ← telescope (w i) y n hy,
        ← sum_sub_distrib]
      refine sum_congr rfl fun j _ => ?_
      by_cases k : j < y <;> simp [hit, h, k, diff]
    · simp [hit, h]
  simp_rw [inner]
  rw [telescope (fun i => w i y - w i 0) x m hx]
  omega

/-- A two-dimensional summation by parts. Once the two margins are given
we only use upper tail counts multiplied by nonzero differences. -/
theorem expand (w : ℕ → ℕ → ℤ) (s : Sample ℕ) {m n : ℕ} (hs : Fits m n s) :
    total w s = total (fun x _ => w x 0) s +
      total (fun _ y => w 0 y - w 0 0) s +
      ∑ i ∈ range m, ∑ j ∈ range n, above s i j * diff w i j := by
  induction s with
  | nil => simp [total, above]
  | cons xy rest ih =>
    obtain ⟨x,y⟩ := xy
    have h : x ≤ m ∧ y ≤ n := hs (x,y) (by simp)
    have h' : Fits m n rest := fun a ha => hs a (List.mem_cons_of_mem _ ha)
    rw [total, point w x y m n h.1 h.2, ih h']
    simp only [total, above, add_mul, sum_add_distrib]
    ring

def Determines (w : ℕ → ℕ → ℤ) (m n : ℕ) (ask : ℕ → ℕ → Prop) : Prop :=
  ∀ s t, Fits m n s → Fits m n t → Margins s t →
    (∀ i j, i < m → j < n → ask i j → above s i j = above t i j) →
    total w s = total w t

private theorem elsewhere (i j a b : ℕ) (h : ¬(a = i ∧ b = j)) :
    above [(i,j),(i+1,j+1)] a b = above [(i+1,j),(i,j+1)] a b := by
  simp only [above, total, hit]
  split_ifs <;> omega

/-- A fixed set of questions works on every sample exactly when it
contains the support of the mixed differences. Necessity uses two records.
The margins of a particular dataset may allow fewer questions. -/
theorem determines_iff (w : ℕ → ℕ → ℤ) (m n : ℕ) (ask : ℕ → ℕ → Prop) :
    Determines w m n ask ↔
      ∀ i j, i < m → j < n → diff w i j ≠ 0 → ask i j := by
  constructor
  · intro enough i j hi hj hd
    by_contra hn
    have he : total w [(i,j),(i+1,j+1)] = total w [(i+1,j),(i,j+1)] := by
      apply enough
      · simp [Fits]; omega
      · simp [Fits]; omega
      · constructor
        · intro f
          simp only [total]
          omega
        · intro f
          rfl
      · intro a b _ _ hab
        apply elsewhere
        rintro ⟨rfl, rfl⟩
        exact hn hab
    simp only [total] at he
    unfold diff at hd
    omega
  · intro h s t hs ht hm ans
    rw [expand w s hs, expand w t ht, hm.1 (fun x => w x 0), hm.2 (fun y => w 0 y - w 0 0)]
    congr 1
    refine sum_congr rfl fun i hi => sum_congr rfl fun j hj => ?_
    by_cases hz : diff w i j = 0
    · simp [hz]
    · have a := mem_range.mp hi
      have b := mem_range.mp hj
      rw [ans i j a b (h i j a b hz)]

/-- The price of one person's direction. Indices start at zero. -/
def direction (i j : ℕ) : ℤ := if j < i then 1 else if i < j then -1 else 0

def agreement (i j : ℕ) : ℤ := if i = j then 1 else 0

theorem direction_diff (i j : ℕ) :
    diff direction i j = if i = j+1 then 1 else if j = i+1 then -1 else 0 := by
  unfold diff direction
  split_ifs <;> omega

theorem match_diff (i j : ℕ) :
    diff agreement i j = if i = j then 2 else if i = j+1 ∨ j = i+1 then -1 else 0 := by
  unfold diff agreement
  split_ifs <;> omega

/-- If a sample contains either diagonal of a particular two-by-two
square, a sufficient transcript there must include its cutoff whenever
the score has a nonzero mixed difference. The rest is the same in
both samples. The order of the records is immaterial to totals. -/
theorem needed_on_path (w : ℕ → ℕ → ℤ) (ask : ℕ → ℕ → Prop)
    (s rest : Sample ℕ) (i j : ℕ)
    (decides : ∀ t, Margins s t →
      (∀ a b, ask a b → above s a b = above t a b) → total w s = total w t)
    (present :
      (∀ f, total f s = total f ((i,j) :: (i+1,j+1) :: rest)) ∨
      (∀ f, total f s = total f ((i+1,j) :: (i,j+1) :: rest)))
    (hd : diff w i j ≠ 0) : ask i j := by
  by_contra hn
  let left : Sample ℕ := (i,j) :: (i+1,j+1) :: rest
  let right : Sample ℕ := (i+1,j) :: (i,j+1) :: rest
  have hm : Margins left right := by
    constructor
    · intro f
      simp only [left, right, total]
      omega
    · intro f
      rfl
  have agree (a b : ℕ) (h : ask a b) : above left a b = above right a b := by
    have he := elsewhere i j a b (by rintro ⟨rfl,rfl⟩; exact hn h)
    simp only [left, right, above, total] at he ⊢
    omega
  have eq : total w left = total w right := by
    rcases present with h | h
    · change ∀ f, total f s = total f left at h
      rw [← h w]
      apply decides
      · exact ⟨fun p => (h _).trans (hm.1 p), fun p => (h _).trans (hm.2 p)⟩
      · exact fun a b ha => (h _).trans (agree a b ha)
    · change ∀ f, total f s = total f right at h
      rw [← h w]
      symm
      apply decides
      · exact ⟨fun p => (h _).trans (hm.1 p).symm, fun p => (h _).trans (hm.2 p).symm⟩
      · exact fun a b ha => (h _).trans (agree a b ha).symm
  simp only [left, right, total] at eq
  unfold diff at hd
  omega

end Paired
