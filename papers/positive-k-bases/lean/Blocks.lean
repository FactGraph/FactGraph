import Directions
import Mathlib.Tactic.NormNum

/-!
A family on p core indices in an n-dimensional coordinate space. Each
(k−1)-subset of the core has its own block of n−p+k−1 vectors.
See experiments/037-directions/vectors.md for the construction.
-/

open Finset Directions

noncomputable section
namespace Blocks

variable {I : Type} [Fintype I] [DecidableEq I]
variable {C : Finset I} {k : ℕ}

abbrev Block (C : Finset I) (k : ℕ) := ↥(C.powersetCard (k-1))

def outside (C : Finset I) {k : ℕ} (T : Block C k) := C \ T.val
def inside (C : Finset I) {k : ℕ} (T : Block C k) := (outside C T)ᶜ

abbrev Idx (C : Finset I) (k : ℕ) := ↥C ⊕ (Σ T : Block C k, ↥(inside C T))

def size (C : Finset I) (k : ℕ) := Fintype.card I - C.card + (k-1)

theorem dimensions (T : Block C k) : (inside C T).card = size C k := by
  obtain ⟨sub,eq⟩ := mem_powersetCard.mp T.property
  rw [inside, card_compl, outside, card_sdiff_of_subset sub, eq]
  have hp := card_le_univ C
  have le := card_le_card sub
  unfold size
  omega

theorem card_index :
    Fintype.card (Idx C k) = C.card + size C k * C.card.choose (k-1) := by
  simp [Idx, Block, Fintype.card_sigma, dimensions, card_powersetCard, Nat.mul_comm]

def vec : Idx C k → (I → ℝ)
  | .inl i => fun a => if a = i.val then 1 else 0
  | .inr ⟨T,j⟩ => fun a =>
    (size C k + (1 : ℝ)) * ((if a = j.val then 1 else 0) -
      (if a ∈ outside C T then 1 else 0)) - 1

def family (C : Finset I) (k : ℕ) : Finset (I → ℝ) := univ.image (@vec I _ _ C k)

theorem eval_A (z : I → ℝ) (i : ↥C) :
    dot (vec (k := k) (.inl i)) z = z i.val := by
  simp [dot, vec, ite_mul]

theorem eval_B (z : I → ℝ) (T : Block C k) (j : ↥(inside C T)) :
    dot (vec (.inr ⟨T,j⟩ : Idx C k)) z =
    (size C k + (1 : ℝ)) * (z j.val - ∑ a ∈ outside C T, z a) - ∑ a, z a := by
  simp [dot, vec, sub_mul, mul_assoc, ite_mul, sum_sub_distrib, ← mul_sum]

def mark (T : Block C k) (j : ↥(inside C T)) (a : I) : ℝ :=
  (if a ∈ inside C T then 1 else 0) + (if a = j.val then 1 else 0)

theorem slice (T : Block C k) (j : ↥(inside C T)) :
    (∑ a, mark T j a) = (size C k : ℝ) + 1 := by
  simp [mark, sum_add_distrib, dimensions]

theorem mark_self (T : Block C k) (j : ↥(inside C T)) :
    mark T j j.val = 2 := by
  simp [mark, j.property, one_add_one_eq_two]

theorem omitted_zero (T : Block C k) (j : ↥(inside C T)) :
    (∑ a ∈ outside C T, mark T j a) = 0 := by
  refine sum_eq_zero ?_
  intro a ha
  have no : a ∉ inside C T := fun h => (mem_compl.mp h) ha
  have ne : a ≠ j.val := fun he => no (he.symm ▸ j.property)
  simp [mark, no, ne]

abbrev Private (C : Finset I) (k : ℕ) := Σ T : Block C k, ↥(inside C T)

theorem stays (T : Block C k) {a : I} (h : a ∈ T.val) : a ∈ inside C T :=
  mem_compl.mpr (fun hm => (mem_sdiff.mp hm).2 h)

theorem mark_A (T : Block C k) (j : ↥(inside C T)) (i : ↥C) :
    0 < dot (vec (k := k) (.inl i)) (mark T j) ↔ i.val ∈ T.val := by
  rw [eval_A]
  by_cases hi : i.val ∈ T.val
  · simp only [hi, mark, stays T hi, if_true, iff_true]
    split <;> simp
  · have no : i.val ∉ inside C T := fun h => mem_compl.mp h (mem_sdiff.mpr ⟨i.property, hi⟩)
    have ne : i.val ≠ j.val := fun he => no (he.symm ▸ j.property)
    simp [mark, hi, no, ne]

theorem mark_B (T : Block C k) (j : ↥(inside C T)) (u : Private C k) :
    0 < dot (vec (.inr u : Idx C k)) (mark T j) ↔ u = ⟨T,j⟩ := by
  constructor
  · rintro hit
    rcases u with ⟨R,l⟩
    rw [eval_B, slice] at hit
    have cf : 0 < (size C k : ℝ) + 1 := by linarith [Nat.cast_nonneg (α := ℝ) (size C k)]
    have large : 1 < mark T j l.val - ∑ i ∈ outside C R, mark T j i := by
      apply lt_of_mul_lt_mul_left _ cf.le
      rw [mul_one]
      exact sub_pos.mp hit
    have sub : T.val ⊆ R.val := by
      intro a ha
      by_contra hn
      have ha' : a ∈ outside C R :=
        mem_sdiff.mpr ⟨(mem_powersetCard.mp T.property).1 ha, hn⟩
      have total := single_le_sum (f := mark T j) (fun i _ => by
        unfold mark
        split_ifs <;> simp) ha'
      have atLeast : 1 ≤ mark T j a := by
        simp only [mark, stays T ha, if_true]
        split <;> simp
      have atMost : mark T j l.val ≤ 2 := by
        unfold mark
        split_ifs <;> norm_num
      linarith
    have tr : T = R := Subtype.ext (eq_of_subset_of_card_le sub (by
      rw [(mem_powersetCard.mp R.property).2, (mem_powersetCard.mp T.property).2]))
    subst R
    rw [omitted_zero, sub_zero] at large
    have jl : l = j := by
      by_contra hn
      have ne : l.val ≠ j.val := fun he => hn (Subtype.ext he)
      simp [mark, l.property, ne] at large
    rw [jl]
  · rintro rfl
    rw [eval_B, omitted_zero, mark_self, slice]
    linarith [Nat.cast_nonneg (α := ℝ) (size C k)]

private theorem A_not_B (hp : k+1 ≤ C.card) (i : ↥C) (u : Private C k) :
    vec (k := k) (.inl i) ≠ vec (.inr u : Idx C k) := by
  rcases u with ⟨T,j⟩
  have outsidePos : (outside C T).Nonempty := by
    obtain ⟨sub,h⟩ := mem_powersetCard.mp T.property
    rw [← card_pos, outside, card_sdiff_of_subset sub, h]
    omega
  obtain ⟨a, ha⟩ := outsidePos
  have ne : a ≠ j.val := fun he => mem_compl.mp j.property (he ▸ ha)
  intro eq
  have contra := congrFun eq a
  simp [vec, ha, ne] at contra
  split at contra <;> linarith [Nat.cast_nonneg (α := ℝ) (size C k)]

theorem vec_injective (hp : k+1 ≤ C.card) : Function.Injective (@vec I _ _ C k) := by
  rintro (i | u) (j | v) he
  · have h := congrFun he i.val
    simp [vec] at h
    exact congrArg Sum.inl h
  · exact (A_not_B hp i v he).elim
  · exact (A_not_B hp j u he.symm).elim
  · rcases v with ⟨T,j⟩
    apply congrArg Sum.inr
    apply (mark_B T j u).mp
    rw [he]
    exact (mark_B T j ⟨T,j⟩).mpr rfl

theorem family_card (hp : k+1 ≤ C.card) :
    (family C k).card = C.card + size C k * C.card.choose (k-1) := by
  rw [family, card_image_of_injective _ (vec_injective hp), card_univ, card_index]

/-- Pick a block that contains all positive core entries and omits one minimum.
At its largest inside coordinate the B vector has strictly positive dot product. -/
theorem private_hit (hk : 2 ≤ k) (z : I → ℝ) (ne : z ≠ 0)
    (T : Block C k) {i : I} (hi : i ∈ outside C T)
    (least : ∀ a ∈ C, z i ≤ z a)
    (nonpos : ∀ a ∈ outside C T, z a ≤ 0) :
    ∃ j : ↥(inside C T), 0 < dot (vec (.inr ⟨T,j⟩ : Idx C k)) z := by
  obtain ⟨sub, sizeT⟩ := mem_powersetCard.mp T.property
  obtain ⟨a, ha⟩ := card_pos.mp (show 0 < T.val.card by omega)
  obtain ⟨j, hj, maxj⟩ := exists_max_image (inside C T) z ⟨a, stays T ha⟩
  refine ⟨⟨j,hj⟩, ?_⟩
  rw [eval_B]
  have bound := sum_le_card_nsmul (inside C T) z (z j) maxj
  rw [dimensions, nsmul_eq_mul] at bound
  have part := sum_add_sum_compl (outside C T) z
  change _ + (∑ a ∈ inside C T, z a) = _ at part
  let d := ∑ a ∈ outside C T, z a
  have hd : d ≤ z i := by
    dsimp only [d]
    rw [← sum_erase_add _ _ hi]
    refine add_le_of_nonpos_left (sum_nonpos ?_)
    exact fun h hh => nonpos h (mem_of_mem_erase hh)
  have dij : d ≤ z j := hd.trans ((least a (sub ha)).trans (maxj a (stays T ha)))
  have hsd := mul_nonpos_of_nonneg_of_nonpos
    (Nat.cast_nonneg (α := ℝ) (size C k)) (hd.trans (nonpos i hi))
  change 0 < (size C k + (1 : ℝ)) * (z j - d) - ∑ a, z a
  change d + _ = _ at part
  rcases (hd.trans (nonpos i hi)).lt_or_eq with neg | zero
  · linarith
  rcases dij.lt_or_eq with pos | eq
  · linarith
  have all : ∀ a, z a ≤ 0 := by
    intro h
    by_cases hh : h ∈ outside C T
    · exact nonpos h hh
    · exact (maxj h (mem_compl.mpr hh)).trans (eq.symm.trans zero).le
  have hz : (∑ a, z a) < 0 := by
    apply lt_of_le_of_ne (sum_nonpos (fun h _ => all h))
    intro h
    exact ne (funext fun t => (sum_eq_zero_iff_of_nonpos
      (s := univ) (fun b _ => all b)).mp h t (mem_univ t))
  rw [← eq, sub_self, mul_zero]
  exact sub_pos.mpr hz

/-- Use a k-set of core indices. At each nonpositive coordinate, use the
private hit belonging to the block obtained by erasing that coordinate. -/
theorem coverage (hk : 2 ≤ k) (hp : k+1 ≤ C.card) : spans k (family C k) := by
  intro z ne
  let P := C.filter fun i => 0 < z i
  have sub : P ⊆ C := filter_subset _ _
  rw [hits, family, filter_image, card_image_of_injective _ (vec_injective hp)]
  by_cases enough : k ≤ P.card
  · let f : ↥P → Idx C k := fun i => .inl ⟨i.val,sub i.property⟩
    have inj : Function.Injective f := by
      intro i j h
      simpa [f] using h
    have gain : ∀ i, 0 < dot (vec (f i)) z := by
      intro i
      rw [show f i = Sum.inl _ from rfl, eval_A]
      exact (mem_filter.mp i.property).2
    rw [← Fintype.card_coe P, ← card_univ] at enough
    exact enough.trans (card_le_card_of_injOn f
      (fun i _ => mem_filter.mpr ⟨mem_univ _, gain i⟩) inj.injOn)
  obtain ⟨i, hi, least⟩ := exists_min_image C z (card_pos.mp (by omega))
  have low : z i ≤ 0 := by
    by_contra! high
    have rev : C ⊆ P := fun a ha => mem_filter.mpr ⟨ha, high.trans_le (least a ha)⟩
    have := card_le_card rev
    omega
  have keep : P ⊆ C.erase i := by
    intro a ha
    have pos : 0 < z a := (mem_filter.mp ha).2
    exact mem_erase.mpr ⟨fun he => (not_lt_of_ge low) (he ▸ pos), sub ha⟩
  obtain ⟨W, contains, within, hw⟩ := exists_subsuperset_card_eq keep
    (le_of_not_ge enough) (by rw [card_erase_of_mem hi]; omega)
  have sw : W ⊆ C := within.trans (erase_subset _ _)
  let block : ↥W → Block C k := fun a =>
    ⟨W.erase a.val, mem_powersetCard.mpr ⟨(erase_subset _ _).trans sw,
      by rw [card_erase_of_mem a.property, hw]⟩⟩
  have pick (a : ↥W) (ha : ¬0 < z a.val) :
      ∃ j : ↥(inside C (block a)), 0 < dot (vec (.inr ⟨block a,j⟩ : Idx C k)) z := by
    apply private_hit hk z ne _ (i := i) _ least
    · intro h hh
      obtain ⟨hc, no⟩ := mem_sdiff.mp hh
      by_contra! good
      refine no (mem_erase.mpr ⟨?_, contains (mem_filter.mpr ⟨hc,good⟩)⟩)
      exact fun he => ha (he ▸ good)
    · exact mem_sdiff.mpr ⟨hi, fun h => notMem_erase i C (within (mem_of_mem_erase h))⟩
  let f : ↥W → Idx C k := fun a => if h : 0 < z a.val then
    .inl ⟨a.val, sw a.property⟩ else .inr ⟨block a, Classical.choose (pick a h)⟩
  have inj : Function.Injective f := by
    intro a b he
    by_contra hn
    have different : block a ≠ block b := by
      intro eq
      have ha : a.val ∈ (block b).val :=
        mem_erase.mpr ⟨fun h => hn (Subtype.ext h), a.property⟩
      rw [← eq] at ha
      exact notMem_erase _ _ ha
    unfold f at he
    split_ifs at he <;> simp at he
    · exact hn he
    · exact different he.1
  have gain : ∀ a, 0 < dot (vec (f a)) z := by
    intro a
    unfold f
    split
    · rw [eval_A]
      assumption
    · exact Classical.choose_spec (pick a ‹_›)
  have enoughW : k ≤ (univ : Finset ↥W).card := by simp [hw]
  exact enoughW.trans (card_le_card_of_injOn f
    (fun a _ => mem_filter.mpr ⟨mem_univ _, gain a⟩) inj.injOn)

theorem few_hits (hk : 2 ≤ k) (hp : k+1 ≤ C.card) (T : Block C k) (j : ↥(inside C T)) :
    (hits (family C k) (mark T j)).card ≤ k := by
  rw [hits, family, filter_image, card_image_of_injective _ (vec_injective hp)]
  obtain ⟨sub, hT⟩ := mem_powersetCard.mp T.property
  let as := (univ : Finset ↥T.val).image (fun i =>
    (Sum.inl (⟨i.val, sub i.property⟩ : ↥C) : Idx C k))
  have all : (univ.filter fun a : Idx C k => 0 < dot (vec a) (mark T j)) ⊆
      insert (.inr ⟨T,j⟩) as := by
    rintro (i | u) hm
    · have hi := (mark_A T j i).mp (mem_filter.mp hm).2
      exact mem_insert_of_mem (mem_image.mpr ⟨⟨i.val,hi⟩, mem_univ _, rfl⟩)
    · have hu := (mark_B T j u).mp (mem_filter.mp hm).2
      rw [hu]
      exact mem_insert_self _ _
  have small : as.card ≤ k-1 := card_image_le.trans (by simp [hT])
  exact (card_le_card all).trans ((card_insert_le _ as).trans (by omega))

theorem indispensable (hk : 2 ≤ k) (hp : k+1 ≤ C.card)
    (a : Idx C k) : ∃ w : I → ℝ,
    (∑ i, w i) = (size C k : ℝ) + 1 ∧
    0 < dot (vec a) w ∧ (hits (family C k) w).card ≤ k := by
  rcases a with (i | ⟨T,j⟩)
  · obtain ⟨t, hi, sub, ht⟩ := exists_subsuperset_card_eq (singleton_subset_iff.mpr i.property)
      (show ({i.val} : Finset I).card ≤ k - 1 by rw [card_singleton]; omega) (by omega)
    let T : Block C k := ⟨t, mem_powersetCard.mpr ⟨sub,ht⟩⟩
    have mem : i.val ∈ T.val := hi (mem_singleton_self _)
    let j : ↥(inside C T) := ⟨i.val, stays T mem⟩
    exact ⟨mark T j, slice T j, (mark_A T j i).mpr mem, few_hits hk hp T j⟩
  · exact ⟨mark T j, slice T j, (mark_B T j ⟨T,j⟩).mpr rfl, few_hits hk hp T j⟩

/-- The same hyperplane contains witnesses against every proper subset. -/
theorem failure_on_slice (hk : 2 ≤ k) (hp : k+1 ≤ C.card)
    {E : Finset (I → ℝ)} (he : E ⊂ family C k) :
    ∃ w : I → ℝ, (∑ i, w i) = (size C k : ℝ) + 1 ∧ (hits E w).card < k := by
  obtain ⟨_, hv, out⟩ := exists_of_ssubset he
  obtain ⟨a, _, rfl⟩ := mem_image.mp hv
  obtain ⟨w, eq, pos, small⟩ := indispensable hk hp a
  have sub : hits E w ⊆ hits (family C k) w := filter_subset_filter _ he.1
  have lt : hits E w ⊂ hits (family C k) w :=
    (ssubset_iff_of_subset sub).mpr
      ⟨vec a, mem_filter.mpr ⟨hv, pos⟩, fun hm => out (mem_filter.mp hm).1⟩
  exact ⟨w, eq, (card_lt_card lt).trans_le small⟩

theorem family_minimal (hk : 2 ≤ k) (hp : k+1 ≤ C.card) :
    minimal k (family C k) := by
  refine ⟨coverage hk hp, ?_⟩
  intro E he spansE
  obtain ⟨w,eq,lt⟩ := failure_on_slice hk hp he
  have ne : w ≠ 0 := by
    rintro rfl
    simp only [Pi.zero_apply, sum_const_zero] at eq
    linarith [Nat.cast_nonneg (α := ℝ) (size C k)]
  exact (not_lt_of_ge (spansE w ne)) lt

theorem construction {p n : ℕ} (hk : 2 ≤ k) (hp : k+1 ≤ p) (hn : p ≤ n) :
    ∃ D : Finset (Fin n → ℝ), D.card = p + (n-p+(k-1))*p.choose (k-1) ∧ minimal k D := by
  obtain ⟨C, _, _, hC⟩ := exists_subsuperset_card_eq (empty_subset (univ : Finset (Fin n)))
    (Nat.zero_le p) (by simpa)
  have enough : k+1 ≤ C.card := by omega
  exact ⟨family C k, by simp [family_card enough, size, hC], family_minimal hk enough⟩

theorem ninety_two :
    ∃ D : Finset (Fin 9 → ℝ), D.card = 92 ∧ minimal 3 D :=
  construction (k := 3) (n := 9) (p := 8) (by decide) (by decide) (by decide)

end Blocks
