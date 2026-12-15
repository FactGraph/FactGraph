import Priority
import Mathlib.Data.Real.Archimedean

open Matrix Finset

namespace Comparisons

/- A reply is a strict win or an exact tie, as witnessed by w. The question
is whether H is worth at most R units of L in every model fitting the replies.

The statements a reader can apply are at the end of this file.
* certificate_iff characterises valid upper bounds by small integer sums.
* least_certificate gives the exact numerator and denominator at the ceiling.
* Certificate.attainment distinguishes ties from an unreachable limit.
* check_ceiling combines any valid sum with a list reaching the weak limit.
-/

variable {I : Type} {n m k : ℕ} (A : I → Fin n → ℝ) (w : Fin n → ℝ)

/-- The responses on s, allowing a strict win to become a tie. -/
def admits (s : Finset I) (x : Fin n → ℝ) : Prop :=
  ∀ i ∈ s, 0 ≤ A i ⬝ᵥ x ∧ (A i ⬝ᵥ w = 0 → A i ⬝ᵥ x = 0)

section
variable {A w} {s : Finset I}

lemma blend {x y : Fin n → ℝ} (hx : admits A w s x) (hy : admits A w s y)
    {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) : admits A w s (a • x + b • y) := by
  intro i hi
  rw [dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
  exact ⟨add_nonneg (mul_nonneg ha (hx i hi).1) (mul_nonneg hb (hy i hi).1),
    fun h => by simp [(hx i hi).2 h, (hy i hi).2 h]⟩

/-- Move from w in the direction opposite x. The original ties stay tight. -/
lemma reflect (hw : ∀ i, 0 ≤ A i ⬝ᵥ w) {x : Fin n → ℝ} (hx : admits A w s x) :
    ∃ t : ℝ, admits A w s (t • w - x) := by
  let f (i : I) := A i ⬝ᵥ x / (A i ⬝ᵥ w)
  refine ⟨∑ i ∈ s, f i, ?_⟩
  intro i hi
  rw [dotProduct_sub, dotProduct_smul, smul_eq_mul]
  refine ⟨?_, fun h => by simp [h, (hx i hi).2 h]⟩
  rcases (hw i).eq_or_lt with e | e
  · simp [← e, (hx i hi).2 e.symm]
  · apply sub_nonneg.mpr
    apply (div_le_iff₀ e).mp
    exact single_le_sum (f := f) (fun j hj => div_nonneg (hx j hj).1 (hw j)) hi

/-- Eliminate one response. The upper limits on the multiplier come from
positive instances of that response. Any lower limit from a negative
instance is valid because the two instances can be mixed to give a tie. -/
lemma cut (hw : ∀ i, 0 ≤ A i ⬝ᵥ w)
    {f b : Fin n → ℝ} (hf : 0 ≤ f ⬝ᵥ w)
    (h : ∀ x, admits A w s x → 0 ≤ f ⬝ᵥ x →
      (f ⬝ᵥ w = 0 → f ⬝ᵥ x = 0) → 0 ≤ b ⬝ᵥ x) :
    ∃ a : ℝ, (0 < f ⬝ᵥ w → 0 ≤ a) ∧
      ∀ x, admits A w s x → 0 ≤ (b - a • f) ⬝ᵥ x := by
  let U := {r : ℝ | ∃ y, admits A w s y ∧ 0 < f ⬝ᵥ y ∧ r = b ⬝ᵥ y / (f ⬝ᵥ y)}
  have lower {x} (hx : admits A w s x) (hn : f ⬝ᵥ x < 0) :
      ∀ r ∈ U, b ⬝ᵥ x / (f ⬝ᵥ x) ≤ r := by
    rintro _ ⟨y, hy, hp, rfl⟩
    have he : f ⬝ᵥ ((f ⬝ᵥ y) • x + (-(f ⬝ᵥ x)) • y) = 0 := by
      rw [dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
      ring
    have hh := h _ (blend hx hy hp.le (neg_nonneg.mpr hn.le)) he.ge (fun _ => he)
    rw [dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul] at hh
    rw [div_le_iff_of_neg hn, div_mul_eq_mul_div, div_le_iff₀ hp]
    linarith
  have lower0 (hp : 0 < f ⬝ᵥ w) : ∀ r ∈ U, 0 ≤ r := by
    rintro _ ⟨y, hy, hpos, rfl⟩
    exact div_nonneg (h _ hy hpos.le (fun he => False.elim (hp.ne' he))) hpos.le
  by_cases hu : U.Nonempty
  · have hl : BddBelow U := by
      rcases hf.eq_or_lt with he | hp
      · obtain ⟨_, y, hy, hp, _⟩ := hu
        obtain ⟨t, ht⟩ := reflect hw hy
        refine ⟨_, lower ht ?_⟩
        rw [dotProduct_sub, dotProduct_smul, smul_eq_mul, ← he]
        simpa using hp
      · exact ⟨0, lower0 hp⟩
    refine ⟨sInf U, fun hp => le_csInf hu (lower0 hp), ?_⟩
    intro x hx
    rw [sub_dotProduct, smul_dotProduct, smul_eq_mul, sub_nonneg]
    rcases lt_trichotomy (f ⬝ᵥ x) 0 with hn | he | hp
    · exact (div_le_iff_of_neg hn).mp (le_csInf hu (lower hx hn))
    · rw [he, mul_zero]
      exact h _ hx he.ge (fun _ => he)
    · exact (le_div_iff₀ hp).mp (csInf_le hl ⟨x, hx, hp, rfl⟩)
  · have nonpos {y} (hy : admits A w s y) : f ⬝ᵥ y ≤ 0 :=
      le_of_not_gt fun hp => hu ⟨_, y, hy, hp, rfl⟩
    have he : f ⬝ᵥ w = 0 :=
      le_antisymm (nonpos (fun i _ => ⟨hw i, id⟩)) hf
    refine ⟨0, fun _ => le_rfl, ?_⟩
    intro x hx
    obtain ⟨_, ht⟩ := reflect hw hx
    have hn := nonpos ht
    rw [dotProduct_sub, dotProduct_smul, smul_eq_mul, he, mul_zero] at hn
    have hz : f ⬝ᵥ x = 0 := le_antisymm (nonpos hx) (by linarith)
    rw [zero_smul, sub_zero]
    exact h x hx hz.ge (fun _ => hz)

/-- Farkas' lemma for the responses, with tie multipliers of either sign. -/
theorem represent (hw : ∀ i, 0 ≤ A i ⬝ᵥ w) (b : Fin n → ℝ)
    (h : ∀ x, admits A w s x → 0 ≤ b ⬝ᵥ x) :
    ∃ c : I → ℝ, (∀ i ∈ s, 0 < A i ⬝ᵥ w → 0 ≤ c i) ∧
      ∑ i ∈ s, c i • A i = b := by
  classical
  induction s using Finset.induction_on generalizing b with
  | empty =>
    refine ⟨0, by simp, ?_⟩
    rw [sum_empty]
    ext j
    have h1 := h (Pi.single j 1) (by simp [admits])
    have h2 := h (Pi.single j (-1)) (by simp [admits])
    rw [dotProduct_single, mul_one] at h1
    rw [dotProduct_single, mul_neg_one] at h2
    exact le_antisymm h1 (neg_nonneg.mp h2)
  | @insert i s hi ih =>
    obtain ⟨a, ha, hh⟩ := cut (s := s) hw (hw i) (b := b) (by
      intro x hx h1 h2
      apply h
      intro j hj
      rcases mem_insert.mp hj with rfl|hj
      · exact ⟨h1, h2⟩
      · exact hx j hj)
    obtain ⟨c, hc, he⟩ := ih _ hh
    refine ⟨Function.update c i a, ?_, ?_⟩
    · intro j hj
      rcases mem_insert.mp hj with rfl|hj
      · simpa using ha
      · rw [Function.update_of_ne (show j ≠ i from fun e => hi (e ▸ hj))]
        exact hc j hj
    · rw [sum_insert hi, Function.update_self]
      have hh' : ∑ j ∈ s, Function.update c i a j • A j = ∑ j ∈ s, c j • A j :=
        sum_congr rfl fun j hj => by
          rw [Function.update_of_ne (show j ≠ i from fun e => hi (e ▸ hj))]
      rw [hh', he, add_comm, sub_add_cancel]

end

section Sparse

variable [Fintype I] (M : Matrix I (Fin n) ℝ) (l : I) (H : Fin n) (R : ℝ)

/-- Write -H as a sum with a negative price for L. The price may improve
on R. Coefficients on exact ties are free. -/
def Price (c : I → ℝ) : Prop :=
  c ᵥ* M = Pi.single H (-1) ∧ -R ≤ c l ∧
    ∀ i, i ≠ l → 0 < M i ⬝ᵥ w → 0 ≤ c i

lemma Price.neg {c : I → ℝ} (hc : Price w M l H R c)
    (hM : ∀ i, 0 ≤ M i ⬝ᵥ w) (hH : 0 < w H) : c l < 0 := by
  by_contra! h
  have hz : 0 ≤ c ⬝ᵥ M *ᵥ w := by
    apply sum_nonneg
    intro i _
    change 0 ≤ c i * (M i ⬝ᵥ w)
    rcases (hM i).eq_or_lt with he|hi
    · simp [← he]
    · by_cases e : i = l
      · exact mul_nonneg (e.symm ▸ h) hi.le
      · exact mul_nonneg (hc.2.2 i e hi) hi.le
  rw [dotProduct_mulVec, hc.1, single_dotProduct, neg_one_mul] at hz
  exact (not_le.mpr hH) (neg_nonneg.mp hz)

/-- A representation with the fewest rows has independent rows. Move along
any dependence in the direction that preserves or improves the bound. -/
lemma sparse (hM : ∀ i, 0 ≤ M i ⬝ᵥ w) (hH : 0 < w H)
    (hex : ∃ c, Price w M l H R c) :
    ∃ c, Price w M l H R c ∧
      ∀ u, u ᵥ* M = 0 → (∀ i, c i = 0 → u i = 0) → u = 0 := by
  classical
  let supp (c : I → ℝ) := univ.filter fun i => c i ≠ 0
  let P (d : ℕ) := ∃ c, Price w M l H R c ∧ (supp c).card = d
  obtain ⟨c₀, hc₀⟩ := hex
  have ex : ∃ d, P d := ⟨_, c₀, hc₀, rfl⟩
  obtain ⟨c, hc, he⟩ := Nat.find_spec ex
  have hl := Price.neg w M l H R hc hM hH
  refine ⟨c, hc, ?_⟩
  have fixed (u : I → ℝ) (hu : u ᵥ* M = 0) (hz : ∀ i, c i = 0 → u i = 0)
      (ul : 0 ≤ u l) (neg : ∃ j, c j * u j < 0) : False := by
    let S := univ.filter fun j => c j * u j < 0
    have hn : S.Nonempty := by
      obtain ⟨j, hj⟩ := neg
      exact ⟨j, mem_filter.mpr ⟨mem_univ _, hj⟩⟩
    let f (j : I) := -(c j) / u j
    obtain ⟨j, hj, hm⟩ := exists_min_image S f hn
    have hneg := (mem_filter.mp hj).2
    have hnc : c j ≠ 0 := fun h => by simp [h] at hneg
    have hnu : u j ≠ 0 := fun h => by simp [h] at hneg
    have hf : 0 < f j := by
      rcases mul_neg_iff.mp hneg with ⟨hp, hq⟩|⟨hp, hq⟩
      · exact div_pos_of_neg_of_neg (neg_neg_of_pos hp) hq
      · exact div_pos (neg_pos.mpr hp) hq
    let d := c + f j • u
    have hsub : supp d ⊂ supp c := by
      constructor
      · intro i hi
        apply mem_filter.mpr
        refine ⟨mem_univ _, fun e => (mem_filter.mp hi).2 ?_⟩
        simp [d, e, hz i e]
      · intro hs
        have zero : d j = 0 := by
          simp [d, f, div_mul_cancel₀ _ hnu]
        exact (mem_filter.mp (hs (mem_filter.mpr ⟨mem_univ j, hnc⟩))).2 zero
    have hlt := card_lt_card hsub
    rw [he] at hlt
    apply Nat.find_min ex hlt
    refine ⟨d, ⟨?_, hc.2.1.trans (le_add_of_nonneg_right (mul_nonneg hf.le ul)), ?_⟩, rfl⟩
    · unfold d
      rw [add_vecMul, smul_vecMul, hu, smul_zero, add_zero, hc.1]
    · intro i hi hp
      have hp' := hc.2.2 i hi hp
      change 0 ≤ c i + f j * u i
      rcases hp'.eq_or_lt with h|h
      · simp [← h, hz i h.symm]
      by_cases h' : u i < 0
      · have hb := hm i (mem_filter.mpr ⟨mem_univ _, mul_neg_of_pos_of_neg h h'⟩)
        have hm' := (le_div_iff_of_neg h').mp hb
        linarith
      · exact add_nonneg hp' (mul_nonneg hf.le (le_of_not_gt h'))
  intro u hu hz
  have rev : (-u) ᵥ* M = 0 := by simp [neg_vecMul, hu]
  have zrev : ∀ i, c i = 0 → (-u) i = 0 := fun i h => by simp [hz i h]
  rcases lt_trichotomy (u l) 0 with h|h|h
  · exact (fixed (-u) rev zrev (neg_nonneg.mpr h.le)
      ⟨l, mul_neg_of_neg_of_pos hl (neg_pos.mpr h)⟩).elim
  · ext i
    by_cases hi : c i = 0
    · exact hz i hi
    rcases lt_trichotomy (c i * u i) 0 with hn|he|hp
    · exact (fixed u hu hz h.ge ⟨i, hn⟩).elim
    · exact (mul_eq_zero.mp he).resolve_left hi
    · exact (fixed (-u) rev zrev (by simp [h]) ⟨i, by simpa using hp⟩).elim
  · exact (fixed u hu hz h.le ⟨l, mul_neg_of_neg_of_pos hl h⟩).elim

end Sparse

section Price

variable [Fintype I] [DecidableEq I]

lemma start (M : Matrix I (Fin n) ℝ) (hw : ∀ i, 0 ≤ M i ⬝ᵥ w)
    (l : I) (H L : Fin n) (R : ℝ) (hl : M l = Pi.single L 1) (hL : 0 < w L)
    (hle : ∀ x, Weakens M w x → x H ≤ R * x L) :
    ∃ c, Price w M l H R c := by
  let b : Fin n → ℝ := R • (Pi.single L 1 : Fin n → ℝ) - Pi.single H 1
  have h : ∀ x, admits M w univ x → 0 ≤ b ⬝ᵥ x := by
    intro x hx
    have hp := hle x (fun i => hx i (mem_univ _))
    simpa [b, sub_dotProduct, smul_dotProduct, single_dotProduct] using sub_nonneg.mpr hp
  obtain ⟨u, hu, he⟩ := represent hw b h
  refine ⟨u - Pi.single l R, ?_, ?_, ?_⟩
  · rw [sub_vecMul, vecMul_eq_sum, he, single_vecMul]
    change b - R • M l = _
    rw [hl]
    ext j
    by_cases e : j = H <;> simp [b, Pi.single_apply, e]
  · have hp := hu l (mem_univ _) (show 0 < M l ⬝ᵥ w by
      rw [hl, single_dotProduct, one_mul]
      exact hL)
    simp [sub_eq_add_neg, hp]
  · intro i hi hi'
    simpa [hi] using hu i (mem_univ _) hi'

end Price

/-- Retain the nonzero coefficients. Some equally large set of columns
makes the resulting minor invertible. -/
lemma minor [Fintype I] (M : Matrix I (Fin n) ℝ) (c : I → ℝ)
    (hk : ∀ u, u ᵥ* M = 0 → (∀ i, c i = 0 → u i = 0) → u = 0) :
    ∃ (t : ℕ) (p : Fin t → I) (j : Fin t → Fin n), Function.Injective p ∧
      Function.Injective j ∧ (∀ i, c i ≠ 0 ↔ i ∈ Set.range p) ∧
      (c ∘ p) ᵥ* M.submatrix p id = c ᵥ* M ∧ (M.submatrix p j).det ≠ 0 := by
  classical
  let S := univ.filter fun i => c i ≠ 0
  let e := S.equivFin.symm
  let p := fun j => (e j).val
  have hp : Function.Injective p :=
    fun _ _ h => e.injective (Subtype.ext h)
  have hs (i) : c i ≠ 0 ↔ i ∈ Set.range p := by
    constructor
    · intro h
      obtain ⟨j, hj⟩ := e.surjective ⟨i, mem_filter.mpr ⟨mem_univ _, h⟩⟩
      exact ⟨j, congrArg Subtype.val hj⟩
    · rintro ⟨j, rfl⟩
      exact (mem_filter.mp (e j).property).2
  have push (u : I → ℝ) (hu : ∀ i, c i = 0 → u i = 0) :
      (u ∘ p) ᵥ* M.submatrix p id = u ᵥ* M := by
    rw [vecMul_eq_sum, vecMul_eq_sum]
    refine Fintype.sum_of_injective p hp _ _ ?_ (fun _ => rfl)
    intro i hi
    rw [hu i (not_ne_iff.mp (mt (hs i).mp hi)), zero_smul]
  obtain ⟨j, hj⟩ := select (M.submatrix p id)ᵀ (by
    intro a ha
    rw [mulVec_transpose] at ha
    let u : I → ℝ := fun i => if h : i ∈ S then a (e.symm ⟨i,h⟩) else 0
    have he : u ∘ p = a := by
      ext q
      simp [u, p, (e q).property]
    have hu (i) (hi : c i = 0) : u i = 0 := by simp [u, S, hi]
    rw [← he, push u hu] at ha
    rw [← he, hk u ha hu]
    rfl)
  have hd : (M.submatrix p j).det ≠ 0 := by
    rw [← det_transpose]
    exact hj
  refine ⟨_, p, j, hp, ?_, hs, push c (fun _ => id), hd⟩
  intro a b hab
  by_contra hn
  exact hd (det_zero_of_column_eq hn (fun i => congrArg (M (p i)) hab))

lemma Budget.comp {c : Fin n → ℤ} (hb : Budget k c) {p : Fin m → Fin n}
    (hp : Function.Injective p) : Budget k (c ∘ p) := by
  obtain ⟨g, hg, rfl⟩ := hb
  refine ⟨fun t => g t ∘ p, fun t => (hg t).comp hp, ?_⟩
  ext j
  simp [Finset.sum_apply]

lemma unit_budget (H : Fin n) : Budget 1 (Pi.single H (-1) : Fin n → ℤ) := by
  let q : Fin n → ℤ := Pi.single H 1
  refine ⟨fun _ => 0 - q, fun _ => ⟨0,q,Or.inl rfl, Or.inr ⟨H, rfl⟩, rfl⟩, ?_⟩
  ext j
  by_cases h : j = H <;> simp [q, Pi.single_apply, h]


section Clearing

variable {t : ℕ}

/-- Replacing row i by the target gives the numerator of multiplier i. -/
lemma integer_multiple (B : Matrix (Fin t) (Fin t) ℤ) (x : Fin t → ℝ)
    (b : Fin t → ℤ) (he : x ᵥ* (B.map Int.cast) = realRow b) (i : Fin t) :
    ∃ z : ℤ, (z : ℝ) = (↑|B.det| : ℝ) * x i ∧ |z| = |(B.updateRow i b).det| := by
  let C : Matrix (Fin t) (Fin t) ℝ := B.map Int.cast
  have he' : ((B.updateRow i b).det : ℝ) = (B.det : ℝ) * x i := by
    have em : (B.updateRow i b).map (fun a => (a : ℝ)) = C.updateRow i (realRow b) := by
      ext j a
      by_cases hj : j = i
      · subst j
        simp [realRow]
      · simp [C, hj]
    rw [Int.cast_det, em, ← he, vecMul_eq_sum, det_updateRow_sum, Int.cast_det]
    exact mul_comm _ _
  rcases le_total 0 B.det with h|h
  · exact ⟨(B.updateRow i b).det, by simpa [abs_of_nonneg h] using he', rfl⟩
  · refine ⟨-(B.updateRow i b).det, ?_, abs_neg _⟩
    rw [abs_of_nonpos h, Int.cast_neg, Int.cast_neg, he', neg_mul]

lemma slots_update (B : Matrix (Fin t) (Fin t) ℤ) (S : Finset (Fin t))
    (h : ∀ i, Budget (if i ∈ S then k else 1) (B i))
    {b : Fin t → ℤ} (hb : Budget 1 b) (i : Fin t) :
    |(B.updateRow i b).det| ≤ (k : ℤ) ^ (S.erase i).card := by
  apply slots _ (S.erase i)
  intro j
  by_cases hj : j = i
  · subst j
    simpa using hb
  · simpa [hj] using h j

lemma lift_identity (D : Fin m → Fin n → ℤ) (p : Fin t → Fin m ⊕ Fin n)
    (H : Fin n) (x : Fin t → ℝ) (z : Fin t → ℤ) (q : ℤ)
    (he : x ᵥ* (Matrix.of fun i => realRow (row D (p i))) = Pi.single H (-1))
    (hz : ∀ i, (z i : ℝ) = q * x i) :
    ∑ i, z i • row D (p i) = Pi.single H (-q) := by
  ext a
  apply (Int.cast_injective (α := ℝ))
  rw [Finset.sum_apply, Int.cast_sum]
  have h : ∑ i, x i * (row D (p i) a : ℝ) = (Pi.single H (-1) : Fin n → ℝ) a :=
    congrFun he a
  calc
    _ = ∑ i, (q : ℝ) * (x i * (row D (p i) a : ℝ)) :=
      sum_congr rfl fun i _ => by simp [hz, mul_assoc]
    _ = _ := by
      rw [← Finset.mul_sum, h]
      by_cases e : a = H <;> simp [Pi.single_apply, e]

/-- Clearing denominators preserves the signed identity. We keep one
negative coefficient at index L to record the cost of one H. -/
theorem clear_minor (D : Fin m → Fin n → ℤ)
    (hb : ∀ i, Budget k (D i)) (p : Fin t → Fin m ⊕ Fin n)
    (H : Fin n) (x : Fin t → ℝ)
    (he : x ᵥ* (Matrix.of fun i => realRow (row D (p i))) = Pi.single H (-1))
    (j : Fin t → Fin n) (hj : Function.Injective j)
    (hd : (Matrix.of fun i a => realRow (row D (p i)) (j a)).det ≠ 0) :
    ∃ (q : ℤ) (z : Fin t → ℤ), 0 < q ∧
      q ≤ (k : ℤ) ^ (univ.filter fun a => (p a).isLeft).card ∧
      (∀ i, (z i : ℝ) = q * x i) ∧
      (∀ i, |z i| ≤ (k : ℤ) ^ ((univ.filter fun a => (p a).isLeft).erase i).card) ∧
      (∑ i, z i • row D (p i)) = Pi.single H (-q) := by
  let S := univ.filter fun a => (p a).isLeft
  let B : Matrix (Fin t) (Fin t) ℤ := Matrix.of fun i => row D (p i) ∘ j
  let b : Fin t → ℤ := (Pi.single H (-1) : Fin n → ℤ) ∘ j
  have hbs : ∀ i, Budget (if i ∈ S then k else 1) (B i) := by
    intro i
    simpa [S, B] using (width D hb (p i)).comp hj
  have hb1 : Budget 1 b := (unit_budget H).comp hj
  have hd' : (B.det : ℝ) ≠ 0 := by
    rw [Int.cast_det]
    exact hd
  have hh : x ᵥ* (B.map Int.cast) = realRow b := by
    ext a
    have h : (x ᵥ* (B.map Int.cast)) a = (Pi.single H (-1) : Fin n → ℝ) (j a) :=
      congrFun he (j a)
    rw [h]
    simp [b, realRow, Pi.single_apply]
  choose z hz hdet using integer_multiple B x b hh
  refine ⟨|B.det|, z, abs_pos.mpr (by exact_mod_cast hd'), slots B S hbs, hz,
    fun i => ?_, lift_identity D p H x z _ he hz⟩
  rw [hdet i]
  exact slots_update B S hbs hb1 i

end Clearing

/-- A bound valid on strict fits remains valid on directions preserving
their weak inequalities. Otherwise w plus a large multiple would break it. -/
lemma direction_bound (D : Fin m → Fin n → ℤ) (H L : Fin n) (R : ℝ)
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (hb : ∀ u, (∀ i, 0 < u i) → SameReplies (realRow ∘ D) w u → u H ≤ R * u L)
    (v : Fin n → ℝ) (hv : Weakens (realRow ∘ row D) w v) :
    v H ≤ R * v L := by
  have hn : ∀ i, 0 ≤ v i := fun i => by
    simpa [axis, single_dotProduct] using (hv (.inr i)).1
  by_contra! he
  obtain ⟨t, ht⟩ := exists_nat_gt ((R * w L - w H) / (v H - R * v L))
  have ht' := (div_lt_iff₀ (sub_pos.mpr he)).mp ht
  have h := hb (w + (t : ℝ) • v)
    (fun j => add_pos_of_pos_of_nonneg (hw j) (mul_nonneg (Nat.cast_nonneg _) (hn j)))
    (follow _ w v (fun i => ha i) (fun i => hv (.inl i)) _ (Nat.cast_nonneg _))
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at h
  linarith

/-- p i names the row and z i its integer multiplier. Replies come first
in the sum type. Coordinate rows contribute positive slack except for the
distinguished L row, whose negative multiplier records the numerator. -/
structure Certificate (m n : ℕ) where
  t : ℕ
  p : Fin t → Fin m ⊕ Fin n
  z : Fin t → ℤ
  price : Fin t
  q : ℤ

variable (D : Fin m → Fin n → ℤ) (H L : Fin n) (R : ℝ)

def Certificate.sums (d : Certificate m n) : Prop :=
  d.p d.price = Sum.inr L ∧ d.z d.price < 0 ∧ 0 < d.q ∧
  -(d.z d.price : ℝ) ≤ (d.q : ℝ) * R ∧
  (∀ i, i ≠ d.price → 0 < realRow (row D (d.p i)) ⬝ᵥ w → 0 ≤ d.z i) ∧
  (∑ i, d.z i • row D (d.p i)) = Pi.single H (-d.q)

def Certificate.short (k : ℕ) (d : Certificate m n) : Prop :=
  Function.Injective d.p ∧ d.t ≤ n ∧ (∀ i, d.z i ≠ 0) ∧
  (univ.filter fun i => (d.p i).isLeft).card ≤ min m (n - 1) ∧
  d.q ≤ (k : ℤ) ^ min m (n - 1) ∧
  ∀ i, |d.z i| ≤ (k : ℤ) ^ (min m (n - 1) - if (d.p i).isLeft then 1 else 0)

/-- Any valid upper bound admits a small integer certificate at least as
strong. Applying this to the least upper bound proves the copy limits. -/
theorem short_certificate (hk : 1 ≤ k) (hsize : ∀ i, Budget k (D i))
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (hb : ∀ u, (∀ i, 0 < u i) → SameReplies (realRow ∘ D) w u → u H ≤ R * u L) :
    ∃ d : Certificate m n, d.sums w D H L R ∧ d.short k := by
  classical
  let M : Matrix (Fin m ⊕ Fin n) (Fin n) ℝ := Matrix.of (realRow ∘ row D)
  have hm : ∀ i, 0 ≤ M i ⬝ᵥ w := by
    rintro (i|j)
    · exact ha i
    · change 0 ≤ realRow (row D (Sum.inr j)) ⬝ᵥ w
      simpa [axis, single_dotProduct] using (hw j).le
  have h0 := start w M hm (.inr L) H L R (axis D L) (hw L)
    (direction_bound w D H L R hw ha hb)
  obtain ⟨c, hc, hi⟩ := sparse w M (.inr L) H R hm (hw H) h0
  have hl := Price.neg w M _ _ _ hc hm (hw H)
  obtain ⟨t, p, j, hp, hj, hs, he, hd⟩ := minor M c hi
  obtain ⟨l, hpl⟩ := (hs (.inr L)).mp hl.ne
  have ht : t ≤ n := by simpa using Fintype.card_le_of_injective j hj
  have hcount := count_replies p hp ht l (by rw [hpl]; rfl)
  obtain ⟨q, z, hq, hu, hz, hz', heq⟩ := clear_minor D hsize p H (c ∘ p)
    (he.trans hc.1) j hj hd
  have hq' : 0 < (q : ℝ) := by exact_mod_cast hq
  have hzl : (z l : ℝ) = (q : ℝ) * c (.inr L) := by rw [hz l, Function.comp_apply, hpl]
  have hk' : (1 : ℤ) ≤ k := by exact_mod_cast hk
  refine ⟨⟨t, p, z, l, q⟩, ⟨hpl, ?_, hq, ?_, ?_, heq⟩,
    hp, ht, ?_, hcount, hu.trans (pow_le_pow_right₀ hk' hcount), ?_⟩
  · change z l < 0
    exact_mod_cast (show (z l : ℝ) < 0 by rw [hzl]; exact mul_neg_of_pos_of_neg hq' hl)
  · change -(z l : ℝ) ≤ q * R
    rw [hzl, ← mul_neg]
    exact mul_le_mul_of_nonneg_left (neg_le.mp hc.2.1) hq'.le
  · intro i hne hw'
    have hpos := hc.2.2 (p i) (fun e => hne (hp (e.trans hpl.symm))) hw'
    change 0 ≤ z i
    exact_mod_cast (show (0 : ℝ) ≤ z i by rw [hz i]; exact mul_nonneg hq'.le hpos)
  · intro i
    have hn := (hs (p i)).mpr ⟨i, rfl⟩
    change z i ≠ 0
    exact_mod_cast (show (z i : ℝ) ≠ 0 by rw [hz i]; exact mul_ne_zero hq'.ne' hn)
  · intro i
    refine (hz' i).trans (pow_le_pow_right₀ hk' ?_)
    change _ ≤ min m (n - 1) - if (p i).isLeft then 1 else 0
    split
    next h =>
      have hmem : i ∈ univ.filter (fun a => (p a).isLeft) := mem_filter.mpr ⟨mem_univ _, h⟩
      rw [card_erase_of_mem hmem]
      exact Nat.sub_le_sub_right hcount _
    next =>
      rw [Nat.sub_zero]
      exact (card_le_card (erase_subset _ _)).trans hcount

section Soundness
variable {w D H L R}

/-- What is left when the reader cancels all copies of intermediate items. -/
lemma Certificate.balance (d : Certificate m n) (h : d.sums w D H L R)
    (u : Fin n → ℝ) :
    ∑ i ∈ univ.erase d.price, (d.z i : ℝ) * (realRow (row D (d.p i)) ⬝ᵥ u) =
      -(d.z d.price : ℝ) * u L - (d.q : ℝ) * u H := by
  obtain ⟨hl, _, _, _, _, he⟩ := h
  have he' : ∑ i, (d.z i : ℝ) • realRow (row D (d.p i)) = Pi.single H (-(d.q : ℝ)) := by
    ext j
    have hh := congrArg (fun a : Fin n → ℤ => (a j : ℝ)) he
    by_cases e : j = H <;> simpa [Finset.sum_apply, realRow, Pi.single_apply, e] using hh
  have hsum := congrArg (fun v => v ⬝ᵥ u) he'
  simp only [sum_dotProduct, smul_dotProduct, smul_eq_mul, single_dotProduct] at hsum
  rw [← sum_erase_add _ _ (mem_univ d.price), hl, axis, single_dotProduct, one_mul] at hsum
  linarith

/-- Apart from the L price, only ties may have negative multipliers. Every positive copy of a
strict reply or a coordinate row makes a strictly positive contribution. -/
lemma Certificate.terms (d : Certificate m n) (h : d.sums w D H L R)
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (u : Fin n → ℝ) (hu : ∀ i, 0 < u i) (hf : SameReplies (realRow ∘ D) w u)
    (i : Fin d.t) (hi : i ∈ univ.erase d.price) :
    0 ≤ (d.z i : ℝ) * (realRow (row D (d.p i)) ⬝ᵥ u) ∧
      ((d.z i : ℝ) * (realRow (row D (d.p i)) ⬝ᵥ u) = 0 ↔
        (d.z i ≠ 0 → realRow (row D (d.p i)) ⬝ᵥ w = 0)) := by
  have hh : ∀ a, 0 ≤ realRow (row D a) ⬝ᵥ w ∧ 0 ≤ realRow (row D a) ⬝ᵥ u ∧
      (realRow (row D a) ⬝ᵥ u = 0 ↔ realRow (row D a) ⬝ᵥ w = 0) := by
    rintro (i|j)
    · exact ⟨ha i, hf i⟩
    · simp [axis, single_dotProduct, (hw j).ne', (hu j).ne', (hu j).le, (hw j).le]
  obtain ⟨hw', hu', he⟩ := hh (d.p i)
  constructor
  · rcases hw'.eq_or_lt with e | e
    · simp [he.mpr e.symm]
    · have hz := h.2.2.2.2.1 i (mem_erase.mp hi).1 e
      exact mul_nonneg (by exact_mod_cast hz) hu'
  · rw [mul_eq_zero, Int.cast_eq_zero, he]
    by_cases hz : d.z i = 0 <;> simp [hz]

/-- Equality at the certified ratio holds for every fit or for none.
A coordinate left over counts as a strict step. -/
theorem Certificate.attainment (d : Certificate m n) (h : d.sums w D H L R)
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (u : Fin n → ℝ) (hu : ∀ i, 0 < u i) (hf : SameReplies (realRow ∘ D) w u) :
    -(d.z d.price : ℝ) * u L = (d.q : ℝ) * u H ↔
      ∀ i, i ≠ d.price → d.z i ≠ 0 → realRow (row D (d.p i)) ⬝ᵥ w = 0 := by
  have ht := d.terms h hw ha u hu hf
  rw [← sub_eq_zero, ← d.balance h u, sum_eq_zero_iff_of_nonneg (fun i hi => (ht i hi).1)]
  constructor
  · intro he i hi
    have hm := mem_erase.mpr ⟨hi, mem_univ _⟩
    exact (ht i hm).2.mp (he i hm)
  · intro he i hi
    exact (ht i hi).2.mpr (he i (mem_erase.mp hi).1)

/-- A reader checking a sum does not need a bound on the size of the sum. -/
theorem Certificate.sound (d : Certificate m n) (h : d.sums w D H L R)
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (u : Fin n → ℝ) (hu : ∀ i, 0 < u i) (hf : SameReplies (realRow ∘ D) w u) :
    u H ≤ R * u L := by
  have hq : (0 : ℝ) < d.q := by exact_mod_cast h.2.2.1
  apply le_of_mul_le_mul_left _ hq
  rw [← mul_assoc]
  have he := d.balance h u
  have hle := sum_nonneg (fun i hi => (d.terms h hw ha u hu hf i hi).1)
  rw [he] at hle
  exact (sub_nonneg.mp hle).trans (mul_le_mul_of_nonneg_right h.2.2.2.1 (hu L).le)

end Soundness

/-- Exactly the valid bounds have a short certificate. -/
theorem certificate_iff (hk : 1 ≤ k) (hsize : ∀ i, Budget k (D i))
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w) :
    (∀ u, (∀ i, 0 < u i) → SameReplies (realRow ∘ D) w u → u H ≤ R * u L) ↔
    ∃ d : Certificate m n, d.sums w D H L R ∧ d.short k := by
  refine ⟨short_certificate w D H L R hk hsize hw ha, ?_⟩
  rintro ⟨d, hd, _⟩
  exact d.sound hd hw ha


/-- Even if R is approached only in the limit, a short sum gives R exactly. -/
theorem least_certificate (hk : 1 ≤ k) (hsize : ∀ i, Budget k (D i))
    (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (hr : IsLeast {b : ℝ | ∀ u, (∀ i, 0 < u i) →
      SameReplies (realRow ∘ D) w u → u H ≤ b * u L} R) :
    ∃ d : Certificate m n, d.sums w D H L R ∧ d.short k ∧
      -(d.z d.price : ℝ) = (d.q : ℝ) * R := by
  obtain ⟨d, hd, hs⟩ := short_certificate w D H L R hk hsize hw ha hr.1
  refine ⟨d, hd, hs, le_antisymm hd.2.2.2.1 ?_⟩
  have hq : (0 : ℝ) < d.q := by exact_mod_cast hd.2.2.1
  let b := -(d.z d.price : ℝ) / d.q
  have he : (d.q : ℝ) * b = -(d.z d.price : ℝ) := mul_div_cancel₀ _ hq.ne'
  have h' : d.sums w D H L b :=
    ⟨hd.1, hd.2.1, hd.2.2.1, he.ge, hd.2.2.2.2⟩
  have hle : R ≤ b := by
    apply hr.2
    exact d.sound h' hw ha
  exact (mul_le_mul_of_nonneg_left hle hq.le).trans he.le

/-- To check that the certificate is tight, the second list of values
may use zero and turn wins into ties. Only the L value must stay positive. -/
theorem check_ceiling (hw : ∀ i, 0 < w i) (ha : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (d : Certificate m n) (hd : d.sums w D H L R)
    (v : Fin n → ℝ) (hv : Weakens (realRow ∘ row D) w v)
    (hl : 0 < v L) (he : R * v L = v H) :
    IsLeast {b : ℝ | ∀ u, (∀ i, 0 < u i) →
      SameReplies (realRow ∘ D) w u → u H ≤ b * u L} R := by
  refine ⟨d.sound hd hw ha, ?_⟩
  intro b hb
  exact le_of_mul_le_mul_right (he.le.trans (direction_bound w D H L b hw ha hb v hv)) hl

end Comparisons
