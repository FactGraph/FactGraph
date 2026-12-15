import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith

open Finset

noncomputable section
namespace Directions

/-!
A family of minimal positive k-spanning sets. We use the open half-space
definition throughout. A zero dot product never counts.
-/

variable {p q k : ℕ}

abbrev Space (p q : ℕ) := (Fin p ⊕ Fin q) → ℝ
abbrev Block (p k : ℕ) := {s : Finset (Fin p) // s.card = k - 1}
abbrev Label (p q k : ℕ) := (Fin p × Fin k) ⊕ (Block p k × Fin q)

section
variable {I : Type} [Fintype I]

def dot (v w : I → ℝ) : ℝ := ∑ i, v i * w i

def hits (D : Finset (I → ℝ)) (w : I → ℝ) : Finset (I → ℝ) :=
  D.filter fun v => 0 < dot v w

def spans (k : ℕ) (D : Finset (I → ℝ)) : Prop :=
  ∀ w, w ≠ 0 → k ≤ (hits D w).card

def minimal (k : ℕ) (D : Finset (I → ℝ)) : Prop :=
  spans k D ∧ ∀ E, E ⊂ D → ¬spans k E

end

/-- For c indexed from zero the multipliers are 0, 2, 3, ..., k. -/
def coeff (c : Fin k) : ℕ := if c.val = 0 then 0 else c.val + 1

def vec : Label p q k → Space p q
  | .inl (i,c) => Sum.elim (fun j => if j = i then 1 else 0) (fun _ => -(coeff c : ℝ))
  | .inr (s,h) => Sum.elim (fun j => if j ∈ s.valᶜ then -1 else 0)
      (fun j => if j = h then 1 else 0)

def family (p q k : ℕ) : Finset (Space p q) :=
  univ.image (vec (p := p) (q := q) (k := k))

private theorem coeff_inj : Function.Injective (@coeff k) := by
  intro i j h
  apply Fin.ext
  unfold coeff at h
  split_ifs at h <;> omega

theorem vec_injective (hq : 1 ≤ q) : Function.Injective (@vec p q k) := by
  rintro (⟨i,c⟩ | ⟨s,h⟩) (⟨j,d⟩ | ⟨t,g⟩) he
  · have ij : i = j := by
      by_contra hn
      have hh := congrFun he (.inl i)
      simp [vec, hn] at hh
    have cd := congrFun he (.inr ⟨0,hq⟩)
    simp [vec] at cd
    rw [ij, coeff_inj cd]
  · have hh := congrFun he (.inl i)
    simp [vec] at hh
    split at hh <;> linarith
  · have hh := congrFun he (.inl j)
    simp [vec] at hh
    split at hh <;> linarith
  · have hg : h = g := by
      by_contra hn
      have hh := congrFun he (.inr h)
      simp [vec, hn] at hh
    have st : s = t := by
      apply Subtype.ext
      ext i
      have hh := congrFun he (.inl i)
      by_cases h1 : i ∈ s.val <;> by_cases h2 : i ∈ t.val <;> simp [vec, h1, h2] at *
    rw [hg, st]

theorem family_card (hq : 1 ≤ q) :
    (family p q k).card = k*p + q*Nat.choose p (k-1) := by
  rw [family, card_image_of_injective _ (vec_injective hq), card_univ]
  simp [Label, Block, Fintype.card_prod, Fintype.card_finset_len, Nat.mul_comm]

def x (w : Space p q) (i : Fin p) : ℝ := w (.inl i)
def y (w : Space p q) (h : Fin q) : ℝ := w (.inr h)
def total (w : Space p q) : ℝ := ∑ h, y w h

theorem dot_A (w : Space p q) (i : Fin p) (c : Fin k) :
    dot (vec (.inl (i,c))) w = x w i - (coeff c : ℝ) * total w := by
  simp [dot, Fintype.sum_sum_type, vec, ite_mul, x, total, y, mul_sum, sub_eq_add_neg]

theorem dot_B (w : Space p q) (s : Block p k) (h : Fin q) :
    dot (vec (.inr (s,h))) w = y w h - ∑ i ∈ s.valᶜ, x w i := by
  simp [dot, Fintype.sum_sum_type, vec, ite_mul, x, y, -Finset.mem_compl,
    sub_eq_add_neg, sum_neg_distrib, add_comm]

def positive (k : ℕ) (w : Space p q) : Finset (Label p q k) :=
  univ.filter fun a => 0 < dot (vec a) w

theorem hits_card (hq : 1 ≤ q) (w : Space p q) :
    (hits (family p q k) w).card = (positive k w).card := by
  rw [hits, family, filter_image, card_image_of_injective _ (vec_injective hq)]
  rfl

private theorem count {α : Type} [Fintype α] (w : Space p q) (f : α → Label p q k)
    (inj : Function.Injective f) (good : ∀ i, 0 < dot (vec (f i)) w) :
    Fintype.card α ≤ (positive k w).card := by
  rw [← card_univ]
  exact card_le_card_of_injOn f (fun i _ => mem_filter.mpr ⟨mem_univ _, good i⟩)
    inj.injOn

private def zeroIndex (hk : 2 ≤ k) : Fin k := ⟨0, by omega⟩
private def secondIndex (hk : 2 ≤ k) : Fin k := ⟨1, hk⟩

private theorem coeff_zero (hk : 2 ≤ k) : coeff (zeroIndex hk) = 0 := by
  rfl

private theorem coeff_two (hk : 2 ≤ k) : coeff (secondIndex hk) = 2 := by
  rfl

/-- On a k-set T, use A for a positive coordinate and B with that
coordinate removed otherwise. -/
private theorem count_set (hk : 2 ≤ k) (w : Space p q) (h : Fin q)
    (T : Finset (Fin p)) (size : T.card = k)
    (otherwise : ∀ i ∈ T, x w i ≤ 0 → (∑ j ∈ (T.erase i)ᶜ, x w j) < y w h) :
    k ≤ (positive k w).card := by
  let block : ↥T → Block p k := fun i =>
    ⟨T.erase i.val, by rw [card_erase_of_mem i.property, size]⟩
  have different : Function.Injective block := by
    intro i j he
    by_contra hn
    have ne : i.val ≠ j.val := fun h' => hn (Subtype.ext h')
    have hi : i.val ∈ (block j).val := mem_erase.mpr ⟨ne, i.property⟩
    rw [← he] at hi
    exact notMem_erase _ _ hi
  let choose : ↥T → Label p q k := fun i =>
    if 0 < x w i.val then .inl (i.val, zeroIndex hk) else .inr (block i, h)
  have inj : Function.Injective choose := by
    intro i j he
    unfold choose at he
    split_ifs at he <;> simp at he
    · exact he
    · exact different he
  have good : ∀ i, 0 < dot (vec (choose i)) w := by
    intro i
    unfold choose
    split
    · simpa [dot_A, coeff_zero] using ‹0 < x w i.val›
    · rw [dot_B]
      exact sub_pos.mpr (otherwise _ i.property (le_of_not_gt ‹¬0 < x w i.val›))
  simpa [size] using count w choose inj good

private theorem below_member {α : Type} (s : Finset α) (f : α → ℝ)
    (neg : ∀ i, f i ≤ 0) {a : α} (ha : a ∈ s) : (∑ i ∈ s, f i) ≤ f a := by
  classical
  rw [← sum_erase_add _ _ ha]
  exact add_le_of_nonpos_left (sum_nonpos fun i _ => neg i)

private theorem case_y_pos (hk : 2 ≤ k) (hp : k+1 ≤ p) (w : Space p q)
    (h : Fin q) (pos : 0 < y w h) : k ≤ (positive k w).card := by
  let P := univ.filter fun i => 0 < x w i
  by_cases enough : k ≤ P.card
  · refine enough.trans (card_le_card_of_injOn
      (fun i => Sum.inl (i, zeroIndex hk)) ?_ ?_)
    · intro i hi
      have posi : 0 < x w i := (mem_filter.mp (show i ∈ P from hi)).2
      exact mem_filter.mpr ⟨mem_univ _, by simpa [dot_A, coeff_zero] using posi⟩
    · intro i _ j _ he
      simpa using he
  obtain ⟨T, sub, _, size⟩ := exists_subsuperset_card_eq (subset_univ P)
    (le_of_not_ge enough) (by simp; omega)
  apply count_set hk w h T size
  intro i _ hi
  refine lt_of_le_of_lt (sum_nonpos ?_) pos
  intro j hj
  by_contra! hpos
  have hjT := sub (mem_filter.mpr ⟨mem_univ j, hpos⟩)
  have ne : j ≠ i := by rintro rfl; exact (not_lt_of_ge hi) hpos
  exact (mem_compl.mp hj) (mem_erase.mpr ⟨ne, hjT⟩)


private theorem case_y_nonpos (hk : 2 ≤ k) (hp : k+1 ≤ p) (hq : 1 ≤ q)
    (w : Space p q) (ne : w ≠ 0) (hy : ∀ h, y w h ≤ 0) :
    k ≤ (positive k w).card := by
  have hY : total w ≤ 0 := sum_nonpos (fun h _ => hy h)
  by_cases somePos : ∃ i, 0 < x w i
  · obtain ⟨i, hi⟩ := somePos
    have hb := count w (fun c : Fin k => Sum.inl (i,c))
      (by intro a b he; simpa using he) (by
        intro c
        rw [dot_A]
        exact sub_pos.mpr (lt_of_le_of_lt
          (mul_nonpos_of_nonneg_of_nonpos (Nat.cast_nonneg _) hY) hi))
    simpa using hb
  have hx : ∀ i, x w i ≤ 0 := fun i => le_of_not_gt fun hh => somePos ⟨i, hh⟩
  by_cases low : ∃ i, x w i < total w
  · obtain ⟨i, hi⟩ := low
    have large : k ≤ (univ.erase i).card := by
      rw [card_erase_of_mem (mem_univ _), card_univ, Fintype.card_fin]
      omega
    obtain ⟨T, _, sub, size⟩ := exists_subsuperset_card_eq
      (empty_subset (univ.erase i)) (Nat.zero_le k) large
    let h : Fin q := ⟨0, hq⟩
    apply count_set hk w h T size
    intro j _ _
    have hi' : i ∈ (T.erase j)ᶜ :=
      mem_compl.mpr fun hm => notMem_erase i univ (sub (mem_of_mem_erase hm))
    exact lt_of_le_of_lt (below_member _ _ hx hi')
      (lt_of_lt_of_le hi (below_member univ _ hy (mem_univ h)))
  have high : ∀ i, total w ≤ x w i := fun i => le_of_not_gt fun hh => low ⟨i, hh⟩
  have neg : total w < 0 := by
    apply lt_of_le_of_ne hY
    intro he
    apply ne
    funext z
    cases z with
    | inl i => exact le_antisymm (hx i) (he.ge.trans (high i))
    | inr h => exact (sum_eq_zero_iff_of_nonpos (s := univ)
        (fun j _ => hy j)).mp he h (mem_univ h)
  have hb := count w (fun i : Fin p => Sum.inl (i,secondIndex hk))
    (by intro a b he; simpa using he) (by
      intro i
      rw [dot_A, coeff_two, Nat.cast_ofNat]
      linarith [high i])
  rw [Fintype.card_fin] at hb
  omega

theorem coverage (hk : 2 ≤ k) (hp : k+1 ≤ p) (hq : 1 ≤ q) :
    spans k (family p q k) := by
  intro w ne
  rw [hits_card hq]
  by_cases pos : ∃ h, 0 < y w h
  · obtain ⟨h, hh⟩ := pos
    exact case_y_pos hk hp w h hh
  exact case_y_nonpos hk hp hq w ne fun h => le_of_not_gt fun hh => pos ⟨h, hh⟩

/- Each member has a witness with no more than k hits, including that member. -/

def markA (q : ℕ) (i : Fin p) : Space p q :=
  Sum.elim (fun j => if j = i then 1 else 0) (fun _ => 0)

def markB (s : Block p k) (h : Fin q) : Space p q :=
  Sum.elim (fun i => if i ∈ s.val then 1 else 0) (fun j => if j = h then 1 else 0)

private theorem witness_A (i : Fin p) (c : Fin k) :
    0 < dot (vec (.inl (i,c))) (markA q i) ∧ (positive k (markA q i)).card ≤ k := by
  constructor
  · simp [dot_A, x, total, y, markA]
  let as := (univ : Finset (Fin k)).image (fun d => (Sum.inl (i,d) : Label p q k))
  have sub : positive k (markA q i) ⊆ as := by
    rintro (⟨j,d⟩ | ⟨s,h⟩) hm
    · have pos := (mem_filter.mp hm).2
      have ji : j = i := by
        by_contra hn
        simp [dot_A, x, total, y, markA, hn] at pos
      exact mem_image.mpr ⟨d, mem_univ _, by rw [ji]⟩
    · have pos := (mem_filter.mp hm).2
      rw [dot_B] at pos
      have ge : 0 ≤ ∑ j ∈ s.valᶜ, x (markA q i) j := by
        apply sum_nonneg
        intro j _
        simp [x, markA]
        split <;> simp
      exact False.elim ((not_lt_of_ge ge) (sub_pos.mp pos))
  exact (card_le_card sub).trans
    (card_image_le.trans (by simp))

private theorem witness_B (hk : 2 ≤ k) (s : Block p k) (h : Fin q) :
    0 < dot (vec (.inr (s,h))) (markB s h) ∧ (positive k (markB s h)).card ≤ k := by
  let w := markB s h
  have nonneg : ∀ i, 0 ≤ x w i := by
    intro i
    unfold x w markB
    simp only [Sum.elim_inl]
    split <;> simp
  have one : total w = 1 := by simp [total, w, y, markB]
  constructor
  · have hz : (∑ i ∈ s.valᶜ, x w i) = 0 := by
      refine sum_eq_zero ?_
      intro i hi
      simp [x, w, markB, mem_compl.mp hi]
    rw [dot_B, hz]
    simp [y, markB]
  let as := s.val.image (fun i => (Sum.inl (i, zeroIndex hk) : Label p q k))
  have sub : positive k w ⊆ insert (.inr (s,h)) as := by
    rintro (⟨i,c⟩ | ⟨t,g⟩) hm
    · have pos := (mem_filter.mp hm).2
      rw [dot_A, one, mul_one] at pos
      have mem : i ∈ s.val := by
        by_contra hn
        have hz : x w i = 0 := by simp [x, w, markB, hn]
        rw [hz] at pos
        exact (not_lt_of_ge (Nat.cast_nonneg _)) (sub_pos.mp pos)
      have hi : x w i = 1 := by simp [x, w, markB, mem]
      have zero : coeff c = 0 := by
        by_contra hn
        have hc : (1 : ℝ) ≤ coeff c := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hn
        rw [hi] at pos
        exact (not_lt_of_ge hc) (sub_pos.mp pos)
      have he := coeff_inj (zero.trans (coeff_zero hk).symm)
      exact mem_insert_of_mem (mem_image.mpr ⟨i, mem, by rw [he]⟩)
    · have pos := (mem_filter.mp hm).2
      rw [dot_B] at pos
      have below := sub_pos.mp pos
      have gh : g = h := by
        by_contra hn
        have hz : y w g = 0 := by simp [y, w, markB, hn]
        rw [hz] at below
        exact (not_lt_of_ge (sum_nonneg (fun i _ => nonneg i))) below
      have ts : s = t := by
        apply Subtype.ext
        refine eq_of_subset_of_card_le ?_ (by rw [s.property, t.property])
        intro i hi
        by_contra hn
        have le := single_le_sum (f := x w) (fun j _ => nonneg j)
          (mem_compl.mpr hn : i ∈ t.valᶜ)
        have ho : y w g = x w i := by simp [x, y, w, markB, gh, hi]
        rw [ho] at below
        exact (not_lt_of_ge le) below
      rw [gh, ← ts]
      exact mem_insert_self _ _
  have small : as.card ≤ k-1 := card_image_le.trans (le_of_eq s.property)
  exact (card_le_card sub).trans ((card_insert_le _ as).trans (by omega))

theorem indispensable (hk : 2 ≤ k) (a : Label p q k) :
    ∃ w : Space p q, 0 < dot (vec a) w ∧ (positive k w).card ≤ k := by
  rcases a with (⟨i,c⟩ | ⟨s,h⟩)
  · exact ⟨markA q i, witness_A i c⟩
  · exact ⟨markB s h, witness_B hk s h⟩

theorem family_minimal (hk : 2 ≤ k) (hp : k+1 ≤ p) (hq : 1 ≤ q) :
    minimal k (family p q k) := by
  refine ⟨coverage hk hp hq, ?_⟩
  intro E he cover
  obtain ⟨v, hv, out⟩ := exists_of_ssubset he
  obtain ⟨a, _, rfl⟩ := mem_image.mp hv
  obtain ⟨w, pos, small⟩ := indispensable hk a
  have ne : w ≠ 0 := by
    rintro rfl
    simp [dot] at pos
  have sub : hits E w ⊆ hits (family p q k) w := filter_subset_filter _ he.1
  have lt : (hits E w).card < (hits (family p q k) w).card := by
    apply card_lt_card
    exact (ssubset_iff_of_subset sub).mpr
      ⟨vec a, mem_filter.mpr ⟨hv, pos⟩, fun hm => out (mem_filter.mp hm).1⟩
  rw [hits_card hq] at lt
  exact (not_le_of_gt (lt.trans_le small)) (cover w ne)

/-- A lower bound on the largest minimal positive k-spanning set in dimension p+q. -/
theorem construction (hk : 2 ≤ k) (hp : k+1 ≤ p) (hq : 1 ≤ q) :
    ∃ D : Finset (Space p q), D.card = k*p + q*Nat.choose p (k-1) ∧ minimal k D :=
  ⟨family p q k, family_card hq, family_minimal hk hp hq⟩

theorem sixty_three :
    ∃ D : Finset (Space 6 3), D.card = 63 ∧ minimal 3 D :=
  construction (k := 3) (p := 6) (q := 3) (by decide) (by decide) (by decide)

end Directions
