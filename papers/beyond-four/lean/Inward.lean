import CoverBudget

/-!
In the open half-space problem, a zero product misses. In the core
problem it counts. Move each cut inward by a common small amount.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace ReturnMap
open Hemisphere Exchanges Tolerance Two Depth
variable {n d m b q : ℕ}

def cost (v : Fin m → Space d) (p : Space d) : ℕ :=
  (univ.filter fun j => 0 < row (v j) p).card - 1

variable {v : Fin m → Space d} {u : Fin n → Space d} {g : Space d}

/-- Enough inward movement to make all vertex misses strict, while retaining
the open cover. Further losses at the vertices can only lower the price. -/
theorem inward (yes : covers b v u) (pos : ∀ j, 0 < row (v j) g) :
    ∃ a : Fin n → Space d, covers b v a ∧
      (∀ i j, 0 ≤ row (v j) (a i) → 0 < row (v j) (u i)) ∧
      (∀ i j, 0 < row (v j) (u i) → 0 < row (v j) (a i)) := by
  let P (t : ℝ) (w : Space d) := ∀ T : Finset (Fin n), T.card ≤ b →
    ∃ i ∉ T, t * row g w < row (u i) w
  have cont (x : Space d) : Continuous (row x) := (row x).continuous_of_finiteDimensional
  have around : ∀ᶠ t in 𝓝 (0 : ℝ), ∀ w ∈ convexHull ℝ (Set.range v), P t w := by
    apply (Set.finite_range v).isCompact_convexHull.eventually_forall_of_forall_eventually
      (P := P)
    intro w hw
    unfold P
    apply eventually_all.mpr
    intro T
    by_cases ok : T.card ≤ b
    · obtain ⟨i,hi,h⟩ := yes w hw T ok
      have lhs : Continuous (fun z : ℝ × Space d => z.1 * row g z.2) :=
        continuous_fst.mul ((cont g).comp continuous_snd)
      have rhs : Continuous (fun z : ℝ × Space d => row (u i) z.2) :=
        (cont _).comp continuous_snd
      have mem := (isOpen_lt lhs rhs).mem_nhds
        (show ((0:ℝ),w) ∈ {z : ℝ × Space d | z.1 * row g z.2 < row (u i) z.2} by
          simpa only [Set.mem_setOf_eq, zero_mul, Hemisphere.flip (u i)] using h)
      filter_upwards [mem] with z hz _
      exact ⟨i,hi,hz⟩
    exact Eventually.of_forall (fun _ h => (ok h).elim)
  have keep : ∀ᶠ t in 𝓝 (0 : ℝ), ∀ i j,
      0 < row (v j) (u i) → t * row (v j) g < row (v j) (u i) := by
    apply eventually_all.mpr
    intro i
    apply eventually_all.mpr
    intro j
    by_cases h : 0 < row (v j) (u i)
    · have ev := (isOpen_lt (continuous_id.mul continuous_const) continuous_const).mem_nhds
        (show (0:ℝ) ∈ {t : ℝ | t * row (v j) g < row (v j) (u i)} by simpa using h)
      filter_upwards [ev] with t ht _
      exact ht
    exact Eventually.of_forall fun _ a => (h a).elim
  obtain ⟨t,ht,h,good⟩ := ((eventually_mem_nhdsWithin.and
    ((around.and keep).filter_mono (nhdsWithin_le_nhds (s := Set.Ioi 0))))).exists
  refine ⟨fun i => u i - t • g,?_,?_,?_⟩
  · intro w hw T small
    obtain ⟨i,hi,lt⟩ := h w hw T small
    refine ⟨i,hi,?_⟩
    rw [map_sub,map_smul,smul_eq_mul,sub_pos,Hemisphere.flip w g,Hemisphere.flip w (u i)]
    exact lt
  · intro i j ge
    rw [map_sub,map_smul,smul_eq_mul,sub_nonneg] at ge
    exact (mul_pos (show 0 < t from ht) (pos j)).trans_le ge
  intro i j hits
  rw [map_sub,map_smul,smul_eq_mul,sub_pos]
  exact good i j hits

/-- Every integer cover of any such hull, in any positive chart, bounds
the ordinary finite-set Carathéodory number from below. -/
theorem open_bound (yes : covers b v u) (pos : ∀ j, 0 < row (v j) g)
    (bound : sufficient d b q) : m * (b+1) ≤ q + ∑ i, cost v (u i) := by
  by_cases hm : 0 < m
  · obtain ⟨a,active,miss,hit⟩ := inward yes pos
    have nz (i) : a i ≠ 0 := by
      intro h
      let j : Fin m := ⟨0,hm⟩
      have z : row (v j) (a i) = 0 := by rw [h,map_zero]
      exact (hit i j (miss i j z.ge)).ne' z
    apply (cover_bound hm active nz bound).trans
    apply Nat.add_le_add_left
    apply sum_le_sum
    intro i _
    apply Nat.sub_le_sub_right
    apply card_le_card
    intro j hj
    exact mem_filter.mpr ⟨mem_univ _,miss i j (mem_filter.mp hj).2⟩
  simp [Nat.eq_zero_of_not_pos hm]

end ReturnMap
