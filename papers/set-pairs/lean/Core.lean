import Critical
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Algebra.BigOperators.Fin

/-!
The Carathéodory number for the b-core. We use indexed points, allow
repetitions and keep convex hull membership explicit in the definition.
-/

open Finset Hemisphere Tolerance Filter Topology
open scoped Classical
noncomputable section
namespace Exchanges
namespace Depth
variable {m d n b : ℕ}

/-- A point stays in the hull after any b indices or fewer are deleted. -/
def survives (b : ℕ) (v : Fin m → Space n) (x : Space n) (S : Finset (Fin m)) : Prop :=
  ∀ R : Finset (Fin m), R.card ≤ b →
    x ∈ convexHull ℝ (v '' (↑(S \ R) : Set (Fin m)))

def coreSize (n b m : ℕ) : Prop :=
  ∃ (v : Fin m → Space n) (x : Space n), survives b v x univ ∧
    ∀ S, S ⊂ univ → ¬survives b v x S

def count (v : Fin m → Space n) (x : Space n) (S : Finset (Fin m)) (w : Space n) :=
  S.filter fun i => row w x ≤ row w (v i)

theorem represent (f : (Space n) →L[ℝ] ℝ) :
    ∃ w : Space n, ∀ y, row w y = f y := by
  let w : Space n := fun i => f (Pi.single i (1 : ℝ))
  refine ⟨w, fun y => ?_⟩
  have h : (∑ i, y i • (Pi.single i (1 : ℝ) : Space n)) = y := by
    funext j
    rw [sum_apply]
    simp [Pi.single_apply, mul_ite]
  calc
    row w y = f (∑ i, y i • (Pi.single i (1 : ℝ) : Space n)) := by
      rw [map_sum]
      simp only [map_smul, smul_eq_mul]
      change (∑ i, w i * y i) = _
      exact sum_congr rfl (fun _ _ => mul_comm _ _)
    _ = f y := congrArg f h

/-- The test uses nonnegative dot products after translation. Testing
also the zero direction handles deletions that leave the empty set. -/
theorem depth_iff {v : Fin m → Space n} {x : Space n} {S : Finset (Fin m)} :
    survives b v x S ↔ ∀ w, b+1 ≤ (count v x S w).card := by
  constructor
  · intro h w
    by_contra! few
    have bad := h (count v x S w) (Nat.le_of_lt_succ few)
    have sub : v '' (↑(S \ count v x S w) : Set (Fin m)) ⊆
        {y | row w y < row w x} := by
      rintro _ ⟨i, hi, rfl⟩
      have e := mem_sdiff.mp hi
      exact lt_of_not_ge (fun a => e.2 (mem_filter.mpr ⟨e.1, a⟩))
    exact (lt_irrefl (row w x))
      (convexHull_min sub (convex_halfSpace_lt (row w).isLinear _) bad)
  · intro h R hr
    by_contra outside
    obtain ⟨f, u, below, above⟩ := geometric_hahn_banach_closed_point
      (convex_convexHull ℝ _) (((S \ R).finite_toSet.image v).isClosed_convexHull) outside
    obtain ⟨w,hw⟩ := represent f
    obtain ⟨i,hi,out⟩ := exists_mem_notMem_of_card_lt_card
      ((Nat.lt_succ_of_le hr).trans_le (h w))
    obtain ⟨mem,ge⟩ := mem_filter.mp hi
    rw [hw,hw] at ge
    apply (not_lt_of_ge ge)
    exact lt_trans (below (v i) (subset_convexHull ℝ _ ⟨i,mem_sdiff.mpr ⟨mem,out⟩,rfl⟩)) above

theorem witness {v : Fin m → Space n} {x : Space n}
    (h : survives b v x univ) (need : ∀ S, S ⊂ univ → ¬survives b v x S)
    (i : Fin m) : ∃ w, i ∈ count v x univ w ∧ (count v x univ w).card ≤ b+1 := by
  have bad := need _ (erase_ssubset (mem_univ i))
  rw [depth_iff] at bad
  push Not at bad
  obtain ⟨w, few⟩ := bad
  have eq : count v x (univ.erase i) w = (count v x univ w).erase i := filter_erase _ _ _
  rw [eq] at few
  have hi : i ∈ count v x univ w := by
    by_contra no
    rw [erase_eq_of_notMem no] at few
    exact (not_lt_of_ge (depth_iff.mp h w)) few
  rw [card_erase_of_mem hi] at few
  exact ⟨w,hi,by omega⟩

/-- Either all tight directions fit in one open hemisphere, or n+1
directions suffice to count every point. The strict misses matter here. -/
theorem dichotomy {v : Fin m → Space n} {x : Space n} (w : Fin m → Space n)
    (small : ∀ i, (count v x univ (w i)).card ≤ b+1) :
    (∃ g, ∀ i, 0 < row (w i) g) ∨ m ≤ (n+1)*(b+1) := by
  by_cases h : ∃ g, ∀ i, 0 < row (w i) g
  · exact Or.inl h
  right
  let F := fun i => {g | 0 < row (w i) g}
  have cv : ∀ i ∈ univ, Convex ℝ (F i) :=
    fun i _ => convex_halfSpace_gt (row (w i)).isLinear _
  have empty : ¬(⋂ i ∈ univ, F i).Nonempty := by
    rintro ⟨g,hg⟩
    exact h ⟨g, fun i => Set.mem_iInter₂.mp hg i (mem_univ _)⟩
  have pick := mt (Convex.helly_theorem' cv) empty
  push Not at pick
  obtain ⟨T,_,size,fail⟩ := pick
  rw [show Module.finrank ℝ (Space n) = n by simp [Space]] at size
  let P := fun i => count v x univ (w i)
  have sub : univ ⊆ T.biUnion P := by
    intro j _
    by_contra no
    have mem : x - v j ∈ ⋂ i ∈ T, F i := by
      apply Set.mem_iInter₂.mpr
      intro i hi
      change 0 < row (w i) (x - v j)
      rw [map_sub,sub_pos]
      exact lt_of_not_ge (fun ge =>
        no (mem_biUnion.mpr ⟨i,hi,mem_filter.mpr ⟨mem_univ _,ge⟩⟩))
    rw [fail] at mem
    exact mem
  calc
    m = (univ : Finset (Fin m)).card := by simp
    _ ≤ _ := card_le_card sub
    _ ≤ _ := card_biUnion_le
    _ ≤ ∑ _i ∈ T, (b+1) := sum_le_sum (fun i _ => small i)
    _ = T.card * (b+1) := by simp
    _ ≤ _ := Nat.mul_le_mul_right _ size

section Chart

variable (g : Space (d+1)) (i : Fin (d+1))

def coords (u : Space (d+1)) : Space d := fun j => u (i.succAbove j)

def onPlane (y : Space d) : Space (d+1) :=
  i.insertNth (α := fun _ => ℝ) ((1 - row (coords i g) y) / g i) y

theorem product (v : Space (d+1)) (y : Space d) :
    row v (onPlane g i y) =
      v i * ((1 - row (coords i g) y) / g i) + row (coords i v) y := by
  change (∑ j, v j * onPlane g i y j) = _
  rw [Fin.sum_univ_succAbove _ i]
  simp only [onPlane, Fin.insertNth_apply_same, Fin.insertNth_apply_succAbove]
  rfl

theorem normalized (nz : g i ≠ 0) (y : Space d) :
    row g (onPlane g i y) = 1 := by
  rw [product, mul_div_cancel₀ _ nz]
  ring

theorem onto_chart (nz : g i ≠ 0) {w : Space (d+1)} (eq : row g w = 1) :
    onPlane g i (coords i w) = w := by
  unfold onPlane
  apply Fin.insertNth_eq_iff.mpr
  refine ⟨(div_eq_iff nz).mpr ?_, rfl⟩
  have sum : row g w = g i * w i + row (coords i g) (coords i w) :=
    Fin.sum_univ_succAbove (fun j => g j * w j) i
  linarith

theorem convex_loss (x v : Space (d+1)) :
    Convex ℝ {y | row (onPlane g i y) v < row (onPlane g i y) x} := by
  intro y hy z hz a c ha hc one
  change row _ _ < row _ _ at hy hz ⊢
  rw [Hemisphere.flip, Hemisphere.flip _ x] at hy hz ⊢
  have affine (u : Space (d+1)) :
      row u (onPlane g i (a • y + c • z)) =
      a * row u (onPlane g i y) + c * row u (onPlane g i z) := by
    rw [product, product, product, map_add, map_smul, map_smul, map_add, map_smul, map_smul]
    simp only [smul_eq_mul, div_eq_mul_inv]
    linear_combination (-u i * (g i)⁻¹) * one
  rw [affine, affine]
  rcases ha.eq_or_lt with rfl | pos
  · have e : c = 1 := by simpa using one
    simpa [e] using hz
  exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left hy pos) (mul_le_mul_of_nonneg_left hz.le hc)
end Chart

/-- If all the deletion tests fit on a chart, each strict miss defines
a convex set on that chart. There are b+1 guaranteed violations. -/
theorem one_side {v : Fin m → Space (d+1)} {x : Space (d+1)}
    (full : survives b v x univ) (w : Fin m → Space (d+1))
    (need : ∀ j, j ∈ count v x univ (w j) ∧ (count v x univ (w j)).card ≤ b+1)
    {g : Space (d+1)} (pos : ∀ j, 0 < row (w j) g) (hm : 0 < m) :
    convexSize d b m := by
  obtain ⟨i,nz⟩ : ∃ i, g i ≠ 0 := by
    by_contra! h
    have zero : g = 0 := funext h
    have u := pos ⟨0,hm⟩
    simp [zero] at u
  let F := fun j => {y | row (onPlane g i y) (v j) < row (onPlane g i y) x}
  have eq (S : Finset (Fin m)) (y : Space d) :
      misses F S y = count v x S (onPlane g i y) := by
    ext j
    rw [miss, count, mem_filter]
    simp only [F, Set.mem_setOf_eq, not_lt]
  refine ⟨F, fun j => convex_loss g i x (v j), ⟨?_,?_⟩⟩
  · intro y
    rw [eq]
    exact depth_iff.mp full _
  · intro T lt keep
    obtain ⟨j,_,absent⟩ := exists_of_ssubset lt
    let a := (row (w j) g)⁻¹
    have ha : 0 < a := inv_pos.mpr (pos j)
    let y := coords i (a • w j)
    have hy := onto_chart g i nz (w := a • w j) (by
      rw [map_smul, smul_eq_mul, Hemisphere.flip g]
      exact inv_mul_cancel₀ (pos j).ne')
    have all := keep y
    rw [eq,hy] at all
    have sub : count v x T (a • w j) ⊂ count v x univ (w j) := by
      refine (ssubset_iff_of_subset ?_).mpr ⟨j,(need j).1,fun mem => absent (mem_filter.mp mem).1⟩
      intro r hr
      obtain ⟨_,le⟩ := mem_filter.mp hr
      rw [Hemisphere.flip, Hemisphere.flip _ (v r), map_smul, map_smul, smul_eq_mul,
        smul_eq_mul, Hemisphere.flip x, Hemisphere.flip (v r)] at le
      exact mem_filter.mpr ⟨mem_univ _,le_of_mul_le_mul_left le ha⟩
    exact (not_lt_of_ge all) ((card_lt_card sub).trans_le (need j).2)

theorem coarse (hb : 2 ≤ b) (hn : (b+1)^2 ≤ n) :
    (n+1)*(b+1) ≤ Growth.lower n b := by
  have l : 2*b+3 ≤ n := by nlinarith
  have step : b+2 ≤ (b+2).choose b := by
    have e := Nat.choose_succ_succ (b+1) (b-1)
    simp only [Nat.succ_eq_add_one, Nat.sub_add_cancel (show 1 ≤ b by omega),
      Nat.choose_succ_self_right] at e
    change b+2 ≤ (b+1+1).choose b
    have q := Nat.choose_pos (show b-1 ≤ b+1 by omega)
    omega
  have eq : n+b-(b+2) = n-2 := by omega
  apply le_trans _ (full_peak hb hn (b+2) (by omega) (by omega))
  rw [eq]
  apply le_trans _ (Nat.add_le_add_left (Nat.mul_le_mul_left (n-2) step) (b+2))
  nlinarith [Nat.sub_add_cancel (show 2 ≤ n by omega)]

/-- An upper bound in the dimension of the point configuration. -/
theorem core_cap (hb : 2 ≤ b) (hn : cutoff b ≤ n) (h : coreSize n b m) :
    m ≤ Growth.lower n b := by
  obtain ⟨v,x,full,need⟩ := h
  obtain ⟨w,hw⟩ := Classical.axiomOfChoice (witness full need)
  have small := coarse hb (initial hn)
  rcases dichotomy (v := v) (x := x) w (fun i => (hw i).2) with ⟨g,pos⟩ | low
  · by_cases hm : 0 < m
    · cases n with
      | zero => have lt := initial hn; nlinarith
      | succ d =>
        exact (exact_helly hb hn).2.1.2 (one_side full w hw pos hm)
    · omega
  · exact low.trans small

/-- Strict positive spanning persists for a small movement of the test
point. Compactness makes the choice uniform over test directions. -/
theorem move (dim : 0 < n) {v : Fin m → Space n}
    (enough : ∀ w, w ≠ 0 → b+1 ≤ (positive v w).card) :
    ∃ t : ℝ, 0 < t ∧ survives b v (t • 1) univ := by
  let P (t : ℝ) (w : Space n) := ∀ R : Finset (Fin m), R.card ≤ b →
    ∃ i ∉ R, row w (t • 1) < row w (v i)
  have around : ∀ᶠ t in 𝓝 (0 : ℝ), ∀ w ∈ Metric.sphere (0 : Space n) 1, P t w := by
    apply (isCompact_sphere (0 : Space n) 1).eventually_forall_of_forall_eventually (P := P)
    intro w hw
    have ne : w ≠ 0 := by
      intro h
      simp [h] at hw
    unfold P
    apply eventually_all.mpr
    intro R
    by_cases countR : R.card ≤ b
    · obtain ⟨i,hi,out⟩ := exists_mem_notMem_of_card_lt_card
        ((Nat.lt_succ_of_le countR).trans_le (enough w ne))
      have pos := (mem_filter.mp hi).2
      have cont (u : Space n) : Continuous (row u) :=
        (row u).continuous_of_finiteDimensional
      have lhs : Continuous (fun z : ℝ × Space n => z.1 * row 1 z.2) :=
        continuous_fst.mul ((cont 1).comp continuous_snd)
      have rhs : Continuous (fun z : ℝ × Space n => row (v i) z.2) :=
        (cont _).comp continuous_snd
      have ok := (isOpen_lt lhs rhs).mem_nhds
        (show ((0:ℝ),w) ∈ {z : ℝ × Space n | z.1 * row 1 z.2 < row (v i) z.2} by
          simpa only [Set.mem_setOf_eq, zero_mul] using pos)
      filter_upwards [ok] with z hz _
      refine ⟨i,out,?_⟩
      rw [map_smul,smul_eq_mul,Hemisphere.flip _ 1,Hemisphere.flip _ (v i)]
      exact hz
    · exact Eventually.of_forall (fun _ hr => (countR hr).elim)
  obtain ⟨t,ht,h⟩ := ((eventually_mem_nhdsWithin.and
    (around.filter_mono (nhdsWithin_le_nhds (s := Set.Ioi 0))))).exists
  refine ⟨t,ht,depth_iff.mpr ?_⟩
  intro w
  by_cases z : w = 0
  · subst w
    haveI : NeZero n := ⟨dim.ne'⟩
    have hnz : (1 : Space n) ≠ 0 := one_ne_zero
    rw [count,filter_true_of_mem (by intro i _; simp [row,Directions.dot])]
    exact (enough 1 hnz).trans (card_le_card (filter_subset _ _))
  by_contra! few
  let a := ‖w‖⁻¹
  have ha : 0 < a := inv_pos.mpr (norm_pos_iff.mpr z)
  have sphere : a • w ∈ Metric.sphere (0 : Space n) 1 := by
    rw [Metric.mem_sphere,dist_zero_right,norm_smul,Real.norm_of_nonneg ha.le]
    exact inv_mul_cancel₀ (norm_ne_zero_iff.mpr z)
  obtain ⟨i,out,lt⟩ := h _ sphere (count v (t • 1) univ w) (Nat.le_of_lt_succ few)
  apply out
  rw [Hemisphere.flip,Hemisphere.flip _ (v i),map_smul,map_smul,smul_eq_mul,smul_eq_mul,
    Hemisphere.flip _ w,Hemisphere.flip (v i)] at lt
  exact mem_filter.mpr ⟨mem_univ _,(lt_of_mul_lt_mul_left lt ha.le).le⟩

/-- All the deletion witnesses have a strictly positive sum. Moving the
test point in direction 1 therefore keeps every one of them valid for
the closed rule. -/
theorem block_example (hb : 1 ≤ b) {p : ℕ} (hp : b+2 ≤ p) (le : p ≤ n) :
    ∃ (v : Fin (p + (n-p+b)*p.choose b) → Space n) (x : Space n), Function.Injective v ∧
      survives b v x univ ∧ ∀ S, S ⊂ univ → ¬survives b v x S := by
  have dim : 0 < n := by omega
  obtain ⟨C,_,_,hC⟩ := exists_subsuperset_card_eq (empty_subset (univ : Finset (Fin n)))
    (Nat.zero_le p) (by simpa)
  have hk : 2 ≤ b+1 := by omega
  have h : b+1+1 ≤ C.card := by omega
  let D := Blocks.family C (b+1)
  have card : D.card = p + (n-p+b)*p.choose b := by
    simp [D, Blocks.family_card h, Blocks.size, hC]
  rw [←card]
  let f := (Fintype.equivFinOfCardEq (Fintype.card_coe D)).symm
  let e := f.toEmbedding.trans (Function.Embedding.subtype (· ∈ D))
  have eq : univ.map e = D := by
    ext v
    rw [Finset.mem_map]
    constructor
    · rintro ⟨i,_,rfl⟩
      exact (f i).property
    · intro hv
      obtain ⟨i,hi⟩ := f.surjective ⟨v,hv⟩
      exact ⟨i,mem_univ _,congrArg Subtype.val hi⟩
  have same (S : Finset (Fin D.card)) (w : Space n) :
      Directions.hits (S.map e) w = (S.filter (fun i => 0 < row (e i) w)).map e := by
    unfold Directions.hits
    rw [Finset.filter_map]
    rfl
  have enough : ∀ w, w ≠ 0 → b+1 ≤ (positive e w).card := by
    intro w ne
    have good := Blocks.coverage hk h w ne
    change _ ≤ (Directions.hits D w).card at good
    rwa [←eq,same,card_map] at good
  obtain ⟨t,pos,kept⟩ := move dim enough
  refine ⟨e,t • 1,e.injective,kept,?_⟩
  intro S lt valid
  have sub : S.map e ⊂ D := by
    calc
      S.map e ⊂ univ.map e := map_ssubset_map.mpr lt
      _ = D := eq
  obtain ⟨w,hw,few⟩ := Blocks.failure_on_slice hk h sub
  have sum : 0 < row w (t • 1) := by
    rw [map_smul,smul_eq_mul]
    have a : row w 1 = (Blocks.size C (b+1) : ℝ)+1 := by
      simpa [row,Directions.dot] using hw
    rw [a]
    exact mul_pos pos (by positivity)
  rw [same,card_map] at few
  apply (not_lt_of_ge (depth_iff.mp valid w))
  refine lt_of_le_of_lt (card_le_card ?_) few
  intro i hi
  obtain ⟨mem,ge⟩ := mem_filter.mp hi
  rw [Hemisphere.flip w (e i)] at ge
  exact mem_filter.mpr ⟨mem,sum.trans_le ge⟩

theorem attain (hb : 2 ≤ b) (hn : (b+1)^2 ≤ n) :
    coreSize n b (Growth.lower n b) := by
  obtain ⟨hp,le,val,_⟩ := Growth.parameters (show 1 ≤ b by omega) hn
  rw [val]
  obtain ⟨v,x,_,crit⟩ := block_example (by omega : 1 ≤ b) hp le
  exact ⟨v,x,crit⟩

/-- Sharp large-dimensional answer for the Carathéodory number of
the b-core. In particular b=2 needs only the sufficient cutoff 40000. -/
theorem exact_core (hb : 2 ≤ b) (hn : cutoff b ≤ n) :
    IsGreatest {m | coreSize n b m} (Growth.lower n b) :=
  ⟨attain hb (initial hn), fun _ h => core_cap hb hn h⟩

/-- The first part of Bárány and Kalai, Problem 7.4, in large dimension.
There is no assertion about the least dimension where this starts. -/
theorem two_core (hn : 40000 ≤ n) :
    let s := (n+2)/3
    let p := n+2-s
    IsGreatest {m | coreSize n 2 m} (p + s * p.choose 2) := by
  have ok := exact_core (b := 2) le_rfl (show cutoff 2 ≤ n from hn)
  have value := (Growth.parameters (by decide : 1 ≤ 2) (show (2+1)^2 ≤ n by omega)).2.2.1
  have eq : n-Growth.core n 2+2 = (n+2)/3 := by unfold Growth.core; omega
  rw [value,eq] at ok
  exact ok

end Depth
end Exchanges
