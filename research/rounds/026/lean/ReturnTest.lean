import Inward

/-!
The converse bound. A minimum selection larger than the simplex example
supplies a finite open cover attaining its size in the incidence count.
No assumptions about general position are needed.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace ReturnMap
open Hemisphere Exchanges Tolerance Two Depth
variable {n d m b q : ℕ}

variable {v : Fin m → Space d} {u : Fin n → Space d} {g : Space d}

/-- Move a closed side outward, preserving its trace on a finite list of tests. -/
theorem outward (v : Fin m → Space d) (p g : Space d) :
    ∃ t : ℝ, 0 < t ∧ ∀ j, row (v j) p < 0 → row (v j) (p + t • g) < 0 := by
  have ev : ∀ᶠ t : ℝ in 𝓝 0, ∀ j, row (v j) p < 0 → row (v j) (p + t • g) < 0 := by
    apply eventually_all.mpr
    intro j
    by_cases h : row (v j) p < 0
    · have cont : Continuous (fun t : ℝ => row (v j) (p + t • g)) :=
        (row (v j)).continuous_of_finiteDimensional.comp
          (continuous_const.add (continuous_id.smul continuous_const))
      have mem := (isOpen_lt cont continuous_const).mem_nhds
        (show (0:ℝ) ∈ {t : ℝ | row (v j) (p + t • g) < 0} by simpa using h)
      filter_upwards [mem] with t ht _
      exact ht
    exact Eventually.of_forall fun _ a => (h a).elim
  exact ((eventually_mem_nhdsWithin.and
    (ev.filter_mono (nhdsWithin_le_nhds (s := Set.Ioi 0))))).exists

/-- A cover is tested only on the hull, in a chart selected by g. -/
def Test (d b q : ℕ) : Prop :=
  ∀ {m n : ℕ} {v : Fin m → Space d} {u : Fin n → Space d} {g : Space d},
    (∀ j, 0 < row (v j) g) → covers b v u → m * (b+1) ≤ q + ∑ i, cost v (u i)

/-- Recover the incidence count from tight tests. The number of tests
need not equal the number of sides. -/
theorem recover {z : Fin n → Space d} {x : Space d}
    (full : survives b z x univ) (pos : ∀ j, 0 < row (v j) g)
    (tight : ∀ j, (count z x univ (v j)).card ≤ b+1)
    (used : ∀ i, ∃ j, i ∈ count z x univ (v j)) :
    ∃ a : Fin n → Space d, covers b v a ∧
      n + ∑ i, cost v (a i) = m * (b+1) := by
  choose t tp miss using fun i => outward v (z i - x) g
  let a (i) := z i - x + t i • g
  have trace (j) (i) : 0 < row (v j) (a i) ↔ row (v j) x ≤ row (v j) (z i) := by
    constructor
    · intro h
      by_contra! lt
      exact h.not_ge (miss i j (by rwa [map_sub,sub_neg])).le
    intro h
    unfold a
    rw [map_add,map_sub,map_smul,smul_eq_mul]
    exact add_pos_of_nonneg_of_pos (sub_nonneg.mpr h) (mul_pos (tp i) (pos j))
  refine ⟨a,?_,?_⟩
  · intro w hw T small
    have sub : Set.range v ⊆ {y | 0 < row g y} := by
      rintro _ ⟨j,rfl⟩
      rw [Set.mem_setOf_eq,Hemisphere.flip]
      exact pos j
    have positive : 0 < row w g := by
      rw [Hemisphere.flip]
      exact convexHull_min sub (convex_halfSpace_gt (row g).isLinear _) hw
    obtain ⟨i,hi,out⟩ := exists_mem_notMem_of_card_lt_card
      ((Nat.lt_succ_of_le small).trans_le (depth_iff.mp full w))
    refine ⟨i,out,?_⟩
    unfold a
    rw [map_add,map_sub,map_smul,smul_eq_mul]
    exact add_pos_of_nonneg_of_pos (sub_nonneg.mpr (mem_filter.mp hi).2)
      (mul_pos (tp i) positive)
  have val (i) : 1 + cost v (a i) = ∑ j, if row (v j) x ≤ row (v j) (z i) then 1 else 0 := by
    obtain ⟨j,hit⟩ := used i
    have some : 0 < (univ.filter fun j => 0 < row (v j) (a i)).card :=
      card_pos.mpr ⟨j,mem_filter.mpr ⟨mem_univ j,(trace j i).mpr (mem_filter.mp hit).2⟩⟩
    unfold cost
    rw [Nat.add_sub_of_le some,card_filter]
    simp_rw [trace]
  have total (j) : (count z x univ (v j)).card = b+1 :=
    Nat.le_antisymm (tight j) (depth_iff.mp full _)
  calc
    n + ∑ i, cost v (a i) = ∑ i, (1 + cost v (a i)) := by simp [sum_add_distrib]
    _ = ∑ j, (count z x univ (v j)).card := by
      simp_rw [val,count,card_filter]
      exact sum_comm
    _ = m * (b+1) := by simp [total]

theorem from_test (base : (d+1)*(b+1) ≤ q) (test : Test d b q)
    (h : coreSize d b n) : n ≤ q := by
  obtain ⟨z,x,full,need⟩ := h
  choose v hv using witness full need
  rcases dichotomy v (fun j => (hv j).2) with ⟨g,pos⟩|small
  · obtain ⟨a,yes,eq⟩ := recover full pos (fun j => (hv j).2)
      (fun i => ⟨i,(hv i).1⟩)
    exact Nat.le_of_add_le_add_right (eq.le.trans (test pos yes))
  exact small.trans base

/-- A characterization of the exact finite-set bound in every dimension d ≥ 1. -/
theorem test_iff (dim : 0 < d) :
    sufficient d b q ↔ (d+1)*(b+1) ≤ q ∧ Test d b q := by
  constructor
  · intro bound
    refine ⟨?_,fun {_ _ _ _ _} pos yes => open_bound yes pos bound⟩
    obtain ⟨v,x,inj,full,need⟩ := simplex dim b
    let e : Fin ((b+1)*(d+1)) ↪ Space d := ⟨v,inj⟩
    obtain ⟨Y,le,keep,cap⟩ := bound _ _ ((point_set e _ _).mpr full)
    obtain ⟨T,sub,rfl⟩ := pullback le
    have eq : T = univ := by
      by_contra ne
      exact need T (Finset.ssubset_iff_subset_ne.mpr ⟨sub,ne⟩) ((point_set _ _ _).mp keep)
    simpa [eq,mul_comm] using cap
  rintro ⟨base,test⟩ X x h
  let options := X.powerset.filter fun Y => x ∈ core b Y
  have start : X ∈ options := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _),h⟩
  obtain ⟨Y,hy,lower⟩ := exists_min_image options card ⟨_,start⟩
  obtain ⟨sub,keep⟩ := mem_filter.mp hy
  refine ⟨Y,mem_powerset.mp sub,keep,from_test base test (indexed (from_minimal keep ?_))⟩
  intro Z lt ok
  exact (card_lt_card lt).not_ge (lower Z (mem_filter.mpr
    ⟨mem_powerset.mpr (lt.1.trans (mem_powerset.mp sub)),ok⟩))

end ReturnMap
