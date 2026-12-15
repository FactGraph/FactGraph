import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
A bound on additive values inferred from comparisons of two lists.
The file contains no data about people's choices. See
experiments/034-priority/argument.md for the model and proof.
-/

open Matrix Finset
open scoped BigOperators

namespace Comparisons

variable {m n k : ℕ}

/-- One item, or a blank to pad a shorter list. -/
def Point (p : Fin n → ℤ) : Prop := p = 0 ∨ ∃ j, p = Pi.single j 1

/-- The contribution of one pair of slots to a comparison. -/
def Step (a : Fin n → ℤ) : Prop := ∃ p q, Point p ∧ Point q ∧ a = p - q

def Budget (k : ℕ) (a : Fin n → ℤ) : Prop :=
  ∃ g : Fin k → Fin n → ℤ, (∀ t, Step (g t)) ∧ a = ∑ t, g t

lemma Point.comp {p : Fin n → ℤ} (hp : Point p) {f : Fin m → Fin n}
    (hf : Function.Injective f) : Point (p ∘ f) := by
  rcases hp with rfl | ⟨i, rfl⟩
  · exact Or.inl rfl
  by_cases hi : ∃ j, f j = i
  · obtain ⟨j, rfl⟩ := hi
    right
    refine ⟨j, ?_⟩
    ext t
    simp [Pi.single_apply, hf.eq_iff]
  · left
    ext t
    simp [Pi.single_apply]
    exact fun eq => hi ⟨t, eq⟩

lemma Step.comp {p : Fin n → ℤ} (hp : Step p) {f : Fin m → Fin n}
    (hf : Function.Injective f) : Step (p ∘ f) := by
  obtain ⟨u, v, hu, hv, rfl⟩ := hp
  exact ⟨_, _, hu.comp hf, hv.comp hf, rfl⟩

lemma Step.nonzero_sum {p : Fin n → ℤ} (hp : Step p) (hs : ∑ j, p j ≠ 0) :
    ∃ j, |p j| = 1 ∧ ∀ t, t ≠ j → p t = 0 := by
  obtain ⟨u, v, hu, hv, rfl⟩ := hp
  rcases hu with rfl | ⟨i, rfl⟩ <;> rcases hv with rfl | ⟨j, rfl⟩
  · simp at hs
  · exact ⟨j, by simp, fun t h => by simp [h]⟩
  · exact ⟨i, by simp, fun t h => by simp [h]⟩
  · simp [sum_sub_distrib, Pi.single_apply] at hs

/-- Laplace expansion for the signed incidence rows. -/
theorem det_step (A : Matrix (Fin n) (Fin n) ℤ) (h : ∀ i, Step (A i)) :
    |A.det| ≤ 1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    by_cases hs : ∃ i, ∑ j, A i j ≠ 0
    · obtain ⟨i, hi⟩ := hs
      obtain ⟨j, hj, hz⟩ := (h i).nonzero_sum hi
      rw [det_succ_row A i, sum_eq_single j]
      · simpa [abs_mul, abs_pow, hj] using
          ih (A.submatrix i.succAbove j.succAbove) (fun t =>
            (h (i.succAbove t)).comp Fin.succAbove_right_injective)
      · intro t _ ht
        simp [hz t ht]
      · simp
    · push_neg at hs
      have h0 : A.det = 0 := by
        apply (Matrix.exists_mulVec_eq_zero_iff).mp
        refine ⟨fun _ => 1, fun e => ?_, ?_⟩
        · exact one_ne_zero (congrFun e 0)
        · ext i
          simp [mulVec, dotProduct, hs]
      simp [h0]

lemma expand {R : Type} [CommRing R] {J : Fin n → Type} [∀ i, Fintype (J i)]
    (g : ∀ i, J i → Fin n → R) :
    (Matrix.of fun i => ∑ j, g i j).det =
      ∑ r : ∀ i, J i, (Matrix.of fun i => g i (r i)).det :=
  MultilinearMap.map_sum Matrix.detRowAlternating.toMultilinearMap g

/-- A row of width k is a sum of k one-item rows. Expand by rows. -/
theorem det_budget (A : Matrix (Fin n) (Fin n) ℤ) (w : Fin n → ℕ)
    (h : ∀ i, Budget (w i) (A i)) : |A.det| ≤ ∏ i, (w i : ℤ) := by
  unfold Budget at h
  choose g hg he using h
  have heq : A = Matrix.of fun i => ∑ t, g i t :=
    Matrix.ext fun i t => congrFun (he i) t
  rw [heq, expand g]
  refine le_trans (abs_sum_le_sum_abs _ _) ?_
  calc
    _ ≤ ∑ _r : ∀ i, Fin (w i), (1 : ℤ) :=
      sum_le_sum fun r _ => det_step _ fun i => hg i (r i)
    _ = _ := by simp [Fintype.card_pi]

/-- Extract independent rows by expanding a left inverse times the matrix. -/
lemma select {I : Type} [Fintype I] (A : Matrix I (Fin n) ℝ)
    (h : ∀ v, A *ᵥ v = 0 → v = 0) :
    ∃ pick : Fin n → I, (A.submatrix pick id).det ≠ 0 := by
  classical
  obtain ⟨f, hf⟩ := LinearMap.exists_leftInverse_of_injective A.mulVecLin
    (LinearMap.ker_eq_bot'.mpr h)
  let B := LinearMap.toMatrix' f
  have hBA : B * A = 1 := by
    apply Matrix.ext_of_mulVec_single
    intro j
    rw [← mulVec_mulVec, one_mulVec, LinearMap.toMatrix'_mulVec]
    exact DFunLike.congr_fun hf _
  let g (i : Fin n) (j : I) := B i j • A j
  have he : B * A = Matrix.of fun i => ∑ j, g i j := by
    ext i k
    simp [Matrix.mul_apply, g, Finset.sum_apply]
  by_contra! hc
  have hdet : (B * A).det = 0 := by
    rw [he, expand (J := fun _ => I) g]
    apply sum_eq_zero
    intro r _
    change (Matrix.of fun i j => B i (r i) * (A.submatrix r id) i j).det = _
    rw [Matrix.det_mul_column (fun i => B i (r i)) (A.submatrix r id), hc, mul_zero]
  simp [hBA] at hdet

section Motion
variable {I : Type} [Fintype I] (A : I → Fin n → ℝ)

/-- A direction can flatten a win to a tie, but it must preserve every tie. -/
def Weakens (x y : Fin n → ℝ) : Prop :=
  ∀ i, 0 ≤ A i ⬝ᵥ y ∧ (A i ⬝ᵥ x = 0 → A i ⬝ᵥ y = 0)

omit [Fintype I] in
lemma Weakens.trans {x y z : Fin n → ℝ} (h : Weakens A x y) (g : Weakens A y z) :
    Weakens A x z :=
  fun i => ⟨(g i).1, (g i).2 ∘ (h i).2⟩

/-- Move to the first new tight row. -/
lemma walk {x u : Fin n → ℝ} (hx : ∀ i, 0 ≤ A i ⬝ᵥ x)
    (hu : ∀ i, A i ⬝ᵥ x = 0 → A i ⬝ᵥ u = 0)
    (hd : ∃ i, A i ⬝ᵥ u < 0) :
    ∃ t : ℝ, 0 < t ∧ Weakens A x (x + t • u) ∧
      ∃ j, A j ⬝ᵥ x ≠ 0 ∧ A j ⬝ᵥ (x + t • u) = 0 := by
  classical
  let F := univ.filter fun i => A i ⬝ᵥ u < 0
  let R (i : I) := A i ⬝ᵥ x / -(A i ⬝ᵥ u)
  have hn : F.Nonempty := by
    obtain ⟨j, hj⟩ := hd
    exact ⟨j, mem_filter.mpr ⟨mem_univ _, hj⟩⟩
  obtain ⟨j, hj, hmin⟩ := Finset.exists_min_image F R hn
  have hneg := (mem_filter.mp hj).2
  have hne : A j ⬝ᵥ x ≠ 0 := fun hz => hneg.ne (hu j hz)
  have hp : 0 < R j := div_pos (lt_of_le_of_ne (hx j) (Ne.symm hne)) (neg_pos.mpr hneg)
  refine ⟨R j, hp, ?_, j, hne, ?_⟩
  · intro i
    rw [dotProduct_add, dotProduct_smul, smul_eq_mul]
    constructor
    · by_cases h : A i ⬝ᵥ u < 0
      · have hm := (le_div_iff₀ (neg_pos.mpr h)).mp
          (hmin i (mem_filter.mpr ⟨mem_univ _, h⟩))
        linarith
      · exact add_nonneg (hx i) (mul_nonneg hp.le (le_of_not_gt h))
    · intro e
      simp [e, hu i e]
  · rw [dotProduct_add, dotProduct_smul, smul_eq_mul]
    have h : R j * -(A j ⬝ᵥ u) = A j ⬝ᵥ x := div_mul_cancel₀ _ (neg_pos.mpr hneg).ne'
    linarith

/-- Pick a point past the proposed ceiling with as many tight rows as possible. -/
lemma tighten (w : Fin n → ℝ) (H L : Fin n) (K : ℝ) (hK : 0 ≤ K)
    (hw : ∀ i, 0 ≤ A i ⬝ᵥ w) (hbig : K * w L < w H)
    (axes : ∀ j, ∃ i, A i = Pi.single j 1) :
    ∃ x, Weakens A w x ∧ K * x L < x H ∧
      ∀ v, v H = 0 → (∀ i, A i ⬝ᵥ x = 0 → A i ⬝ᵥ v = 0) → v = 0 := by
  classical
  let pos (x : Fin n → ℝ) := univ.filter fun i => A i ⬝ᵥ x ≠ 0
  let P (d : ℕ) := ∃ x, Weakens A w x ∧ K * x L < x H ∧ (pos x).card = d
  have hex : ∃ d, P d := ⟨_, w, fun i => ⟨hw i, id⟩, hbig, rfl⟩
  obtain ⟨x, hx, hb, hc⟩ := Nat.find_spec hex
  refine ⟨x, hx, hb, ?_⟩
  have fixed (u : Fin n → ℝ) (hu : u H = 0) (hl : u L ≤ 0)
      (ht : ∀ i, A i ⬝ᵥ x = 0 → A i ⬝ᵥ u = 0) (hd : ∃ i, A i ⬝ᵥ u < 0) :
      False := by
    obtain ⟨t, hp, hy, j, hne, hz⟩ := walk A (fun i => (hx i).1) ht hd
    have hsub : pos (x + t • u) ⊂ pos x := by
      constructor
      · intro i hi
        exact mem_filter.mpr ⟨mem_univ _,
          fun e => (mem_filter.mp hi).2 ((hy i).2 e)⟩
      · intro h
        exact (mem_filter.mp (h (mem_filter.mpr ⟨mem_univ j, hne⟩))).2 hz
    have hlt := Finset.card_lt_card hsub
    rw [hc] at hlt
    apply (Nat.find_min hex hlt)
    refine ⟨_, Weakens.trans A hx hy, ?_, rfl⟩
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, hu, mul_zero, add_zero]
    exact lt_of_le_of_lt (mul_le_mul_of_nonneg_left
      (add_le_of_nonpos_right (mul_nonpos_of_nonneg_of_nonpos hp.le hl)) hK) hb
  intro v hv hact
  have pos_or_zero (u : Fin n → ℝ) (hu : u H = 0) (hl : u L ≤ 0)
      (ht : ∀ i, A i ⬝ᵥ x = 0 → A i ⬝ᵥ u = 0) (j : Fin n) : 0 ≤ u j := by
    obtain ⟨i, hi⟩ := axes j
    apply le_of_not_gt
    intro h
    exact fixed u hu hl ht ⟨i, by simpa [hi, single_dotProduct] using h⟩
  have neg : ∀ i, A i ⬝ᵥ x = 0 → A i ⬝ᵥ (-v) = 0 := by
    intro i h
    simp [dotProduct_neg, hact i h]
  have hl : v L = 0 := by
    rcases le_total (v L) 0 with h | h
    · exact le_antisymm h (pos_or_zero v hv h hact L)
    · have e := pos_or_zero (-v) (by simp [hv]) (by simpa using h) neg L
      exact le_antisymm (by simpa using e) h
  ext j
  exact le_antisymm
    (by simpa using pos_or_zero (-v) (by simp [hv]) (by simp [hl]) neg j)
    (pos_or_zero v hv hl.le hact j)

end Motion

/-- With all other rows tight, exchanging the H row for L compares two
integer determinants. The second, when nonzero, has magnitude at least one. -/
lemma ratio (M : Matrix (Fin n) (Fin n) ℤ) (x : Fin n → ℝ) (H L i : Fin n)
    (hx : 0 < x H) (hl : 0 < x L) (hd : (M.det : ℝ) ≠ 0)
    (hi : M i = Pi.single H 1)
    (hz : ∀ j, j ≠ i → (fun a => (M j a : ℝ)) ⬝ᵥ x = 0) :
    x H ≤ (|M.det| : ℤ) * x L := by
  let A : Matrix (Fin n) (Fin n) ℝ := M.map Int.cast
  let N := M.updateRow i (Pi.single L 1)
  let b : Fin n → ℝ := Pi.single L 1
  have hAi : A i = Pi.single H 1 := by
    ext j
    simp [A, hi, Pi.single_apply]
  have hN : A.updateRow i b = N.map Int.cast := by
    ext s j
    by_cases hs : s = i
    · subst s
      simp [N, b, Pi.single_apply]
    · simp [N, hs, A]
  have h0 : (A.updateRow i (x L • A i + (-x H) • b)).det = 0 := by
    apply Matrix.exists_mulVec_eq_zero_iff.mp
    refine ⟨x, fun e => hx.ne' (congrFun e H), ?_⟩
    ext s
    change (A.updateRow i _ s) ⬝ᵥ x = 0
    by_cases hs : s = i
    · subst s
      rw [updateRow_self, add_dotProduct, smul_dotProduct, smul_dotProduct, hAi]
      simp [b, single_dotProduct]
      ring
    · rw [updateRow_ne hs]
      exact hz s hs
  rw [det_updateRow_add, det_updateRow_smul, det_updateRow_smul, updateRow_eq_self, hN] at h0
  have he : x H * (N.det : ℝ) = x L * (M.det : ℝ) := by
    rw [Int.cast_det, Int.cast_det]
    change x H * (N.map Int.cast).det = x L * A.det
    linarith
  have hn : (N.det : ℝ) ≠ 0 := fun h => (mul_ne_zero hl.ne' hd) (by rw [← he, h, mul_zero])
  have hn' : (1 : ℤ) ≤ |N.det| := by
    have h : 0 < |N.det| := abs_pos.mpr (by exact_mod_cast hn)
    exact Int.add_one_le_of_lt h
  have hn1 : (1 : ℝ) ≤ |(N.det : ℝ)| := by exact_mod_cast hn'
  have he' := congrArg abs he
  rw [abs_mul, abs_mul, abs_of_pos hx, abs_of_pos hl] at he'
  rw [Int.cast_abs, mul_comm, ← he']
  exact le_mul_of_one_le_right hx.le hn1

/-- The left summand indexes the m responses. The right indexes nonnegativity. -/
def row (D : Fin m → Fin n → ℤ) : Fin m ⊕ Fin n → Fin n → ℤ
  | .inl a => D a
  | .inr j => Pi.single j 1

lemma width (D : Fin m → Fin n → ℤ) (hb : ∀ i, Budget k (D i)) (t : Fin m ⊕ Fin n) :
    Budget (if t.isLeft then k else 1) (row D t) := by
  cases t with
  | inl a => exact hb a
  | inr j =>
    change Budget 1 (Pi.single j 1 : Fin n → ℤ)
    refine ⟨fun _ => Pi.single j 1, fun _ => ?_, by simp⟩
    exact ⟨Pi.single j 1, 0, Or.inr ⟨j, rfl⟩, Or.inl rfl, (sub_zero _).symm⟩

lemma slots {t : ℕ} (B : Matrix (Fin t) (Fin t) ℤ) (S : Finset (Fin t))
    (h : ∀ i, Budget (if i ∈ S then k else 1) (B i)) : |B.det| ≤ (k : ℤ) ^ S.card := by
  refine (det_budget _ _ h).trans ?_
  simp only [apply_ite (Nat.cast : ℕ → ℤ), Nat.cast_one]
  rw [← prod_filter (fun a => a ∈ S) (fun _ => (k : ℤ)), prod_const]
  simp

/-- If one of the distinct rows is a unit row, at most n - 1 rows can be replies. -/
lemma count_replies {t : ℕ} (p : Fin t → Fin m ⊕ Fin n) (hp : Function.Injective p)
    (ht : t ≤ n) (i : Fin t) (hi : (p i).isLeft = false) :
    (univ.filter fun a => (p a).isLeft).card ≤ min m (n - 1) := by
  let S := univ.filter fun a => (p a).isLeft
  have hsub : S.image p ⊆ univ.image (@Sum.inl (Fin m) (Fin n)) := by
    intro t ht
    obtain ⟨a, ha, rfl⟩ := mem_image.mp ht
    have h := (mem_filter.mp ha).2
    cases e : p a with
    | inl j => exact mem_image.mpr ⟨j, mem_univ _, rfl⟩
    | inr j => simp [e] at h
  have hc := card_le_card hsub
  rw [card_image_of_injective _ hp] at hc
  have hn : S.card < t := by
    have hsub : S ⊂ univ := ⟨subset_univ _, fun e => by
      have h := (mem_filter.mp (e (mem_univ i))).2
      simp [hi] at h⟩
    simpa using Finset.card_lt_card hsub
  exact le_min (hc.trans (card_image_le.trans (by simp))) (Nat.le_pred_of_lt (hn.trans_le ht))

/-- At most m rows are comparisons and at least one row is a coordinate. -/
theorem count (D : Fin m → Fin n → ℤ) (hb : ∀ i, Budget k (D i)) (hk : 1 ≤ k)
    (p : Fin n → Fin m ⊕ Fin n) (hp : Function.Injective p) (i : Fin n)
    (hi : (p i).isLeft = false) :
    |(Matrix.of fun j => row D (p j)).det| ≤ (k : ℤ) ^ min m (n - 1) := by
  let S := univ.filter fun a => (p a).isLeft
  apply (slots _ S ?_).trans (pow_le_pow_right₀ (by exact_mod_cast hk)
    (count_replies p hp le_rfl i hi))
  intro j
  simpa [S] using width D hb (p j)

def realRow (c : Fin n → ℤ) : Fin n → ℝ := fun j => (c j : ℝ)

lemma axis (D : Fin m → Fin n → ℤ) (j : Fin n) :
    realRow (row D (.inr j)) = Pi.single j 1 := by
  ext a
  simp [realRow, row, Pi.single_apply]

/-- A fit beyond the ceiling gives a direction that favours H over any
number of Ls. Rows with equal totals stay equal. -/
theorem priority (D : Fin m → Fin n → ℤ) (hb : ∀ i, Budget k (D i)) (hk : 1 ≤ k)
    (H L : Fin n) (w : Fin n → ℝ)
    (hw : ∀ j, 0 < w j) (hc : ∀ i, 0 ≤ realRow (D i) ⬝ᵥ w)
    (hbig : (k : ℝ) ^ min m (n - 1) * w L < w H) :
    ∃ v, (∀ j, 0 ≤ v j) ∧ 0 < v H ∧ v L = 0 ∧ Weakens (realRow ∘ D) w v := by
  classical
  let A := realRow ∘ row D
  have hw' : ∀ i, 0 ≤ A i ⬝ᵥ w := by
    rintro (i|j)
    · exact hc i
    · simpa [A, axis, single_dotProduct] using (hw j).le
  obtain ⟨x, hx, hbeyond, hspan⟩ := tighten A w H L _
    (pow_nonneg (Nat.cast_nonneg k) _) hw' hbig (fun j => ⟨.inr j, axis D j⟩)
  have hx0 : ∀ j, 0 ≤ x j := fun j => by
    simpa [A, axis, single_dotProduct] using (hx (.inr j)).1
  have hxH : 0 < x H :=
    lt_of_le_of_lt (mul_nonneg (pow_nonneg (Nat.cast_nonneg _) _) (hx0 L)) hbeyond
  refine ⟨x, hx0, hxH, ?_, fun i => hx (.inl i)⟩
  by_contra hL
  let J := {i // A i ⬝ᵥ x = 0 ∨ i = Sum.inr H}
  let T : Matrix J (Fin n) ℝ := Matrix.of fun a => A a.val
  obtain ⟨pick, hdet⟩ := select T (by
    intro u he
    apply hspan u
    · have hz : A (.inr H) ⬝ᵥ u = 0 := congrFun he ⟨.inr H, Or.inr rfl⟩
      simpa [A, axis, single_dotProduct] using hz
    · intro i hi
      exact congrFun he ⟨i, Or.inl hi⟩)
  let p := fun i => (pick i).val
  let M : Matrix (Fin n) (Fin n) ℤ := Matrix.of fun i => row D (p i)
  have hd : (M.det : ℝ) ≠ 0 := by
    rw [Int.cast_det]
    exact hdet
  have hp : Function.Injective p := by
    intro i j e
    by_contra he
    exact hdet (Matrix.det_zero_of_row_eq he (congrArg A e))
  have he : ∃ i, p i = Sum.inr H := by
    by_contra! he
    apply hdet
    apply Matrix.exists_mulVec_eq_zero_iff.mp
    refine ⟨x, fun hz => hxH.ne' (congrFun hz H), ?_⟩
    exact funext fun i => (pick i).property.resolve_right (he i)
  obtain ⟨i, hi⟩ := he
  have hr := ratio M x H L i hxH (lt_of_le_of_ne (hx0 L) (Ne.symm hL)) hd
    (show row D (p i) = _ from by rw [hi]; rfl)
    (fun j hj => (pick j).property.resolve_right (fun e => hj (hp (e.trans hi.symm))))
  have hu : |M.det| ≤ (k : ℤ) ^ min m (n - 1) := count D hb hk p hp i (by rw [hi]; rfl)
  exact (not_le.mpr hbeyond) (hr.trans
    (mul_le_mul_of_nonneg_right (by exact_mod_cast hu) (hx0 L)))

/-- Rows point towards the chosen side. A zero product with w records an exact tie. -/
def SameReplies {I : Type} (A : I → Fin n → ℝ) (w u : Fin n → ℝ) : Prop :=
  ∀ i, 0 ≤ A i ⬝ᵥ u ∧ (A i ⬝ᵥ u = 0 ↔ A i ⬝ᵥ w = 0)

lemma follow {I : Type} (A : I → Fin n → ℝ) (w v : Fin n → ℝ)
    (hw : ∀ i, 0 ≤ A i ⬝ᵥ w) (h : Weakens A w v) (t : ℝ) (ht : 0 ≤ t) :
    SameReplies A w (w + t • v) := by
  intro i
  rw [dotProduct_add, dotProduct_smul, smul_eq_mul]
  have hn := mul_nonneg ht (h i).1
  refine ⟨add_nonneg (hw i) hn, ?_, ?_⟩
  · intro he
    exact le_antisymm (by linarith) (hw i)
  · intro he
    simp [he, (h i).2 he]

/-- One fit past the cutoff is equivalent to fits past *every* cutoff. -/
theorem unbounded_iff (D : Fin m → Fin n → ℤ) (hb : ∀ i, Budget k (D i)) (hk : 1 ≤ k)
    (H L : Fin n) (w : Fin n → ℝ) :
    (∀ C : ℝ, ∃ u, (∀ j, 0 < u j) ∧ SameReplies (realRow ∘ D) w u ∧ C * u L < u H) ↔
    (∃ u, (∀ j, 0 < u j) ∧ SameReplies (realRow ∘ D) w u ∧
      (k : ℝ) ^ min m (n - 1) * u L < u H) := by
  refine ⟨fun h => h _, ?_⟩
  rintro ⟨u, hu, hs, hg⟩ C
  obtain ⟨v, hv, hH, hL, hf⟩ := priority D hb hk H L u hu (fun i => (hs i).1) hg
  obtain ⟨t, ht, he⟩ : ∃ t : ℝ, 0 ≤ t ∧ C * u L < u H + t * v H := by
    let t := max 0 ((C * u L - u H) / v H + 1)
    have h1 : (C * u L - u H) / v H < t :=
      lt_of_lt_of_le (lt_add_one _) (le_max_right _ _)
    exact ⟨t, le_max_left _ _, by linarith [(div_lt_iff₀ hH).mp h1]⟩
  have hy := follow (realRow ∘ D) u v (fun i => (hs i).1) hf t ht
  refine ⟨u + t • v, fun j => add_pos_of_pos_of_nonneg (hu j) (mul_nonneg ht (hv j)),
    fun i => ⟨(hy i).1, (hy i).2.trans (hs i).2⟩, ?_⟩
  simpa [hL] using he

/-- Tie one item of type i with k items of the next type. -/
def link (k : ℕ) (i : Fin n) : Fin (n + 1) → ℤ :=
  Pi.single i.castSucc 1 - (k : ℤ) • Pi.single i.succ 1

lemma link_budget (hk : 1 ≤ k) (i : Fin n) : Budget k (link k i) := by
  let j : Fin k := ⟨0, hk⟩
  let a : Fin (n + 1) → ℤ := Pi.single i.castSucc 1
  let b : Fin (n + 1) → ℤ := Pi.single i.succ 1
  refine ⟨fun t => (if t = j then a else 0) - b, fun t => ?_, ?_⟩
  · refine ⟨_, b, ?_, Or.inr ⟨i.succ, rfl⟩, rfl⟩
    split
    · exact Or.inr ⟨i.castSucc, rfl⟩
    · exact Or.inl rfl
  · simp [sum_sub_distrib, a, b, link]

lemma link_eval (x : Fin (n + 1) → ℝ) (i : Fin n) :
    realRow (link k i) ⬝ᵥ x = x i.castSucc - (k : ℝ) * x i.succ := by
  have e : realRow (link k i) =
      (Pi.single i.castSucc 1 : Fin (n + 1) → ℝ) -
        (k : ℝ) • (Pi.single i.succ 1 : Fin (n + 1) → ℝ) := by
    ext j
    simp [realRow, link, Pi.single_apply]
  simp [e, sub_dotProduct, smul_dotProduct, single_dotProduct]

lemma pow_step (i : Fin n) : (k : ℝ) ^ (n - i.val) =
    (k : ℝ) * (k : ℝ) ^ (n - (i.val + 1)) := by
  have e : n - i.val = n - (i.val + 1) + 1 := by omega
  rw [e, pow_succ']

/-- With n replies and n + 1 types the ceiling is attained by a chain of ties. -/
theorem sharp (n : ℕ) (hk : 1 ≤ k) :
    (∀ i : Fin n, Budget k (link k i)) ∧
    (∃ w : Fin (n + 1) → ℝ, (∀ j, 0 < w j) ∧ ∀ i : Fin n, realRow (link k i) ⬝ᵥ w = 0) ∧
    (∀ x : Fin (n + 1) → ℝ, (∀ i : Fin n, realRow (link k i) ⬝ᵥ x = 0) →
      x 0 = (k : ℝ) ^ n * x (Fin.last n)) := by
  refine ⟨link_budget hk, ⟨fun j => (k : ℝ) ^ (n - j.val), ?_, ?_⟩, ?_⟩
  · exact fun _ => pow_pos (by exact_mod_cast hk : (0 : ℝ) < k) _
  · intro i
    rw [link_eval, sub_eq_zero]
    exact pow_step i
  intro x hx
  have gen : ∀ j : Fin (n + 1), x j = (k : ℝ) ^ (n - j.val) * x (Fin.last n) := by
    intro j
    induction j using Fin.reverseInduction with
    | last => simp
    | cast i ih =>
      have e := hx i
      rw [link_eval, sub_eq_zero] at e
      rw [e, ih]
      change (k : ℝ) * ((k : ℝ) ^ (n - (i.val + 1)) * x (Fin.last n)) =
        (k : ℝ) ^ (n - i.val) * x (Fin.last n)
      rw [pow_step i, mul_assoc]
  simpa using gen 0

end Comparisons
