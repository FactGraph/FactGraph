import Growth

/-!
An affine version. No assumptions on the boundary of a convex set are needed
for the upper bound. Proper closed half-spaces suffice for the lower bound.
-/

open Finset Directions SmallCovers Hemisphere

noncomputable section
namespace Tolerance

variable {J : Type} {d b : ℕ}
abbrev Space (d : ℕ) := Fin d → ℝ

def misses (F : J → Set (Space d)) (S : Finset J) (x : Space d) : Finset J := by
  classical
  exact S.filter (fun i => x ∉ F i)

theorem miss {F : J → Set (Space d)} {S : Finset J} {x : Space d} {i : J} :
    i ∈ misses F S x ↔ i ∈ S ∧ x ∉ F i := by
  classical
  simp [misses]

def obstruction (b : ℕ) (F : J → Set (Space d)) (S : Finset J) : Prop :=
  ∀ x, b+1 ≤ (misses F S x).card

def critical (b : ℕ) (F : J → Set (Space d)) (S : Finset J) : Prop :=
  obstruction b F S ∧ ∀ T, T ⊂ S → ¬obstruction b F T

/-- A small subfamily still has no common point after any b exceptions. -/
theorem extract [Fintype J] {S : Finset J} {F : J → Set (Space d)}
    (convex : ∀ i ∈ S, Convex ℝ (F i)) (full : obstruction b F S) :
    ∃ W ⊆ S, W.card ≤ bound (d+1+2*b) b ∧ obstruction b F W := by
  classical
  let edges := S.powerset.filter (fun e =>
    e.card ≤ d+1 ∧ ¬(⋂ i ∈ e, F i).Nonempty)
  have part : ∀ e ∈ edges, e ⊆ S := fun _ h => mem_powerset.mp (mem_filter.mp h).1
  have small : ∀ e ∈ edges, e.card ≤ d+1 := fun _ h => (mem_filter.mp h).2.1
  have nonempty : ∀ e ∈ edges, e.Nonempty := by
    intro e h
    by_contra empty
    apply (mem_filter.mp h).2.2
    exact ⟨0, Set.mem_iInter₂.mpr (fun i hi => (empty ⟨i,hi⟩).elim)⟩
  have keep : robust b edges := by
    intro X budget
    have cv : ∀ i ∈ S \ X, Convex ℝ (F i) :=
      fun i hi => convex i (mem_sdiff.mp hi).1
    have fail : ¬(⋂ i ∈ S \ X, F i).Nonempty := by
      rintro ⟨x,hx⟩
      obtain ⟨j,hj,notX⟩ := exists_mem_notMem_of_card_lt_card
        ((Nat.lt_succ_of_le budget).trans_le (full x))
      exact (miss.mp hj).2 (Set.mem_iInter₂.mp hx j (mem_sdiff.mpr ⟨(miss.mp hj).1,notX⟩))
    have chosen := mt (Convex.helly_theorem' cv) fail
    push Not at chosen
    obtain ⟨e, sub, size, eq⟩ := chosen
    rw [show Module.finrank ℝ (Space d) = d by simp [Space]] at size
    refine ⟨e, mem_filter.mpr ⟨mem_powerset.mpr (sub.trans sdiff_subset), size, ?_⟩, ?_⟩
    · rw [eq]
      simp
    · exact disjoint_left.mpr (fun _ hi => (mem_sdiff.mp (sub hi)).2)
  obtain ⟨U, hu, strong⟩ := compress edges small nonempty keep
  refine ⟨U ∩ S, inter_subset_right, (card_le_card inter_subset_left).trans hu, ?_⟩
  intro x
  by_contra! few
  obtain ⟨e, he, sub, dis⟩ := strong _ (Nat.le_of_lt_succ few)
  apply (mem_filter.mp he).2.2
  refine ⟨x, Set.mem_iInter₂.mpr ?_⟩
  intro i hi
  by_contra hn
  exact disjoint_left.mp dis hi (miss.mpr ⟨mem_inter.mpr ⟨sub hi, part _ he hi⟩, hn⟩)

theorem upper [Fintype J] {S : Finset J} {F : J → Set (Space d)}
    (convex : ∀ i ∈ S, Convex ℝ (F i)) (minF : critical b F S) :
    S.card ≤ bound (d+1+2*b) b := by
  obtain ⟨W,sub,le,h⟩ := extract convex minF.1
  have rev : S ⊆ W := by
    by_contra no
    exact minF.2 W ⟨sub,no⟩ h
  exact (card_le_card rev).trans le

abbrev Lift (d : ℕ) := Option (Fin d) → ℝ

def chart (c : ℝ) (x : Space d) : Lift d
  | none => c - ∑ i, x i
  | some i => x i

theorem total (c : ℝ) (x : Space d) : ∑ i, chart c x i = c := by
  rw [Fintype.sum_option]
  simp [chart]

theorem chart_onto {w : Lift d} {c : ℝ} (h : ∑ i, w i = c) :
    ∃ x : Space d, chart c x = w := by
  rw [Fintype.sum_option] at h
  refine ⟨(fun i => w (some i)), ?_⟩
  ext i
  cases i with
  | none => simp [chart, ← h]
  | some => rfl

def normal (v : Lift d) : Space d := fun i => v (some i) - v none
def half (c : ℝ) (v : Lift d) : Set (Space d) :=
  {x | row (normal v) x ≤ -v none * c}

theorem chart_miss (c : ℝ) (v : Lift d) (x : Space d) :
    x ∉ half c v ↔ 0 < dot v (chart c x) := by
  change ¬dot (normal v) x ≤ _ ↔ _
  simp only [dot, Fintype.sum_option, normal, chart, sub_mul, sum_sub_distrib, ← mul_sum]
  constructor <;> intro h <;> linarith

theorem violations (c : ℝ) (S : Finset (Lift d)) (x : Space d) :
    misses (half c) S x = hits S (chart c x) := by
  classical
  ext v
  rw [miss, chart_miss]
  unfold hits
  rw [mem_filter]

theorem proper {C : Finset (Option (Fin d))} {k : ℕ}
    (hk : 2 ≤ k) (hp : k+1 ≤ C.card) (v : Lift d) (hv : v ∈ Blocks.family C k) :
    normal v ≠ 0 := by
  intro zero
  have const (a : Option (Fin d)) : v a = v none := by
    cases a with
    | none => rfl
    | some i => exact sub_eq_zero.mp (congrFun zero i)
  obtain ⟨a,_,rfl⟩ := mem_image.mp hv
  rcases a with i | ⟨T,j⟩
  · obtain ⟨l,_,ne⟩ := exists_mem_ne (show 1 < C.card by omega) i.val
    have eq := (const i.val).trans (const l).symm
    simp [Blocks.vec, ne] at eq
  · have one : 1 < C.card := by omega
    obtain ⟨l,_,ne⟩ := exists_mem_ne one j.val
    have eq := (const j.val).trans (const l).symm
    have out : j.val ∉ Blocks.outside C T := mem_compl.mp j.property
    have pos := Nat.cast_nonneg (α := ℝ) (Blocks.size C k)
    by_cases mem : l ∈ Blocks.outside C T <;>
      simp [Blocks.vec, ne, out, mem] at eq <;> linarith

theorem reindex {K : Type} {F : J → Set (Space d)} {S : Finset K} (e : K ↪ J) :
    critical b F (S.map e) → critical b (F ∘ e) S := by
  classical
  have iff (T : Finset K) : obstruction b F (T.map e) ↔ obstruction b (F ∘ e) T := by
    unfold obstruction
    apply forall_congr'
    intro x
    have eq : misses F (T.map e) x = (misses (F ∘ e) T x).map e := by
      ext j
      rw [miss, mem_map, mem_map]
      constructor
      · rintro ⟨⟨i,hi,rfl⟩,hn⟩
        exact ⟨i,miss.mpr ⟨hi,hn⟩, rfl⟩
      · rintro ⟨i,hi,rfl⟩
        exact ⟨⟨i,(miss.mp hi).1,rfl⟩,(miss.mp hi).2⟩
    rw [eq, card_map]
  intro h
  exact ⟨(iff S).mp h.1, fun _ lt x => h.2 _ (map_ssubset_map.mpr lt) ((iff _).mpr x)⟩

def halfSize (d b m : ℕ) : Prop :=
  ∃ (u : Fin m → Space d) (a : Fin m → ℝ), (∀ i, u i ≠ 0) ∧
    critical b (fun i => {x | row (u i) x ≤ a i}) univ

def convexSize (d b m : ℕ) : Prop :=
  ∃ F : Fin m → Set (Space d), (∀ i, Convex ℝ (F i)) ∧ critical b F univ

theorem include_half {m : ℕ} (h : halfSize d b m) : convexSize d b m := by
  obtain ⟨u,a,_,crit⟩ := h
  exact ⟨_, fun i => convex_halfSpace_le (row (u i)).isLinear (a i), crit⟩

theorem upper_convex {m : ℕ} (h : convexSize d b m) :
    m ≤ bound (d+1+2*b) b := by
  obtain ⟨F, cv, minF⟩ := h
  simpa using upper (fun i _ => cv i) minF

theorem number {S : Finset (Lift d)} {c : ℝ} (crit : critical b (half c) S)
    (ok : ∀ v ∈ S, normal v ≠ 0) : halfSize d b S.card := by
  classical
  let f := (Fintype.equivFinOfCardEq (Fintype.card_coe S)).symm
  let e := f.toEmbedding.trans (Function.Embedding.subtype (· ∈ S))
  have eq : univ.map e = S := by
    ext v
    rw [mem_map]
    constructor
    · rintro ⟨i,_,rfl⟩
      exact (f i).property
    · intro hv
      obtain ⟨i,hi⟩ := f.surjective ⟨v,hv⟩
      exact ⟨i,mem_univ _,congrArg Subtype.val hi⟩
  refine ⟨normal ∘ e, fun i => -(e i) none * c, fun i => ok _ (f i).property, ?_⟩
  exact reindex (F := half c) (S := univ) e (eq.symm ▸ crit)

theorem lower {p : ℕ} (hb : 1 ≤ b) (hp : b+2 ≤ p) (hn : p ≤ d+1) :
    halfSize d b (p + (d+1-p+b) * p.choose b) := by
  classical
  obtain ⟨C, _, _, hC⟩ := exists_subsuperset_card_eq (empty_subset (univ : Finset (Option (Fin d))))
    (Nat.zero_le p) (by simpa)
  have hk : 2 ≤ b+1 := by omega
  have enough : b+1+1 ≤ C.card := by omega
  let c := (Blocks.size C (b+1) : ℝ) + 1
  let D := Blocks.family C (b+1)
  have eq : D.card = p + (d+1-p+b)*p.choose b := by
    simp [D, Blocks.family_card enough, Blocks.size, hC]
  rw [←eq]
  apply number (c := c) _ (proper hk enough)
  constructor
  · intro x
    rw [violations]
    apply Blocks.coverage hk enough
    intro zero
    have t := total c x
    rw [zero] at t
    simp only [Pi.zero_apply, sum_const_zero, c] at t
    linarith [Nat.cast_nonneg (α := ℝ) (Blocks.size C (b+1))]
  · intro E he h
    obtain ⟨w, hw, lt⟩ := Blocks.failure_on_slice hk enough he
    obtain ⟨x,rfl⟩ := chart_onto hw
    have good := h x
    rw [violations] at good
    exact (not_lt_of_ge good) lt

theorem optimized {d b : ℕ} (hb : 1 ≤ b) (hd : (b+1)^2 ≤ d+1) :
    halfSize d b (Growth.lower (d+1) b) := by
  obtain ⟨hp, le, eq, _⟩ := Growth.parameters hb hd
  rw [eq]
  exact lower hb hp le

/-- The largest obstruction made of proper half-spaces and the largest
convex obstruction have the same leading term, even with repetitions. -/
theorem growth {b : ℕ} (hb : 1 ≤ b) :
    ∃ A : ℕ, ∀ d : ℕ, (b+1)^2 ≤ d+1 →
      ∃ h c : ℕ,
        halfSize d b h ∧ (∀ r, halfSize d b r → r ≤ h) ∧
        convexSize d b c ∧ (∀ r, convexSize d b r → r ≤ c) ∧
        Growth.lower (d+1) b ≤ h ∧ h ≤ c ∧ c ≤ bound (d+1+2*b) b ∧
        b^b * (d+1)^(b+1) ≤ Growth.scale b * h + A * (d+1)^b ∧
        Growth.scale b * c ≤ b^b * (d+1)^(b+1) + A * (d+1)^b := by
  obtain ⟨A, error⟩ := Growth.squeeze hb
  refine ⟨A, fun d hd => ?_⟩
  have start := optimized hb hd
  have cap : ∀ r, convexSize d b r → r ≤ bound (d+1+2*b) b := fun _ => upper_convex
  obtain ⟨h,hh,top,lo,_⟩ := Growth.largest start (fun r u => cap r (include_half u))
  obtain ⟨c,hc,best,mid,hi⟩ := Growth.largest (include_half hh) cap
  have high : c ≤ Growth.high (d+1) b := hi.trans (Nat.le_add_right _ _)
  exact ⟨h, c, hh, top, hc, best, lo, mid, hi,
    (error _ hd _ lo (mid.trans high)).1, (error _ hd _ (lo.trans mid) high).2⟩

end Tolerance
