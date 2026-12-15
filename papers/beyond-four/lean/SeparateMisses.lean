import SetCore

/-!
Complete a finite cover of a convex hull. For each set of up to b
rows we may lose, separate the hull from the cone on which all
other rows fail. One new vector, repeated b+1 times, closes that
gap without scoring at any of the test points.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace ReturnMap
open Hemisphere Exchanges Tolerance Two Depth
variable {n d m b q : ℕ}

/-- The selected points may repeat. Each deletion removes a single index. -/
def covers (b : ℕ) (v : Fin m → Space d) (u : Fin n → Space d) : Prop :=
  ∀ w ∈ convexHull ℝ (Set.range v), ∀ T : Finset (Fin n), T.card ≤ b →
    ∃ i ∉ T, 0 < row w (u i)

abbrev Loss (n b : ℕ) := {T : Finset (Fin n) // T.card ≤ b}

variable {v : Fin m → Space d} {u : Fin n → Space d}

/-- Every failed direction for this particular deletion gets a new hit.
The new point is strictly negative at every test. -/
theorem backup (yes : covers b v u) (T : Loss n b) :
    ∃ a : Space d, (∀ j, row (v j) a < 0) ∧
      ∀ w : Space d, (∀ i ∉ T.val, row w (u i) ≤ 0) → 0 ≤ row w a := by
  let K := ⋂ i, ⋂ (_ : i ∉ T.val), {w | row (u i) w ≤ 0}
  have inside (w : Space d) : w ∈ K ↔ ∀ i ∉ T.val, row w (u i) ≤ 0 := by
    simp only [K,Set.mem_iInter,Set.mem_setOf_eq,Hemisphere.flip _ w]
  have cv : Convex ℝ K := convex_iInter fun i => convex_iInter fun _ =>
    convex_halfSpace_le (row (u i)).isLinear 0
  have cl : IsClosed K := isClosed_iInter fun i => isClosed_iInter fun _ =>
    isClosed_le (row (u i)).continuous_of_finiteDimensional continuous_const
  have apart : Disjoint (convexHull ℝ (Set.range v)) K := by
    apply Set.disjoint_left.mpr
    intro w hw hk
    obtain ⟨i,hi,pos⟩ := yes w hw T.val T.property
    exact pos.not_ge ((inside w).mp hk i hi)
  obtain ⟨f,s,t,below,lt,above⟩ := geometric_hahn_banach_compact_closed
    (convex_convexHull ℝ _) (Set.finite_range v).isCompact_convexHull cv cl apart
  have ht : t < 0 := by
    simpa only [map_zero] using above 0 ((inside 0).mpr fun i _ => by
      rw [Hemisphere.flip,map_zero])
  obtain ⟨a,rep⟩ := represent f
  refine ⟨a,fun j => ?_,fun w hw => ?_⟩
  · rw [Hemisphere.flip,rep]
    exact (below _ (subset_convexHull ℝ _ (Set.mem_range_self j))).trans (lt.trans ht)
  rw [Hemisphere.flip,rep]
  by_contra! neg
  have pos : 0 < t / f w := div_pos_of_neg_of_neg ht neg
  have mem : (t / f w) • w ∈ K := by
    apply (inside _).mpr
    intro i hi
    rw [Hemisphere.flip,map_smul,smul_eq_mul,Hemisphere.flip]
    exact mul_nonpos_of_nonneg_of_nonpos pos.le (hw i hi)
  have bad := above _ mem
  rw [map_smul,smul_eq_mul,div_mul_cancel₀ _ neg.ne] at bad
  exact lt_irrefl _ bad

/-- Separate indices even on identical rays, by giving every point a different norm. -/
theorem separate_rays {I : Type} [Fintype I] (p : I → Space d) (nz : ∀ i, p i ≠ 0) :
    ∃ e : I ↪ Space d, ∀ i w, 0 ≤ row w (e i) ↔ 0 ≤ row w (p i) := by
  let f := Fintype.equivFin I
  let r (i : I) := ((f i).val : ℝ) + 1
  have pos (i : I) : 0 < r i := by unfold r; positivity
  let l (i : I) := r i / ‖p i‖
  have pl (i : I) : 0 < l i := div_pos (pos i) (norm_pos_iff.mpr (nz i))
  have norm (i : I) : ‖l i • p i‖ = r i := by
    rw [norm_smul,Real.norm_of_nonneg (pl i).le]
    exact div_mul_cancel₀ _ (norm_ne_zero_iff.mpr (nz i))
  have inj : Function.Injective (fun i => l i • p i) := by
    intro i j h
    change l i • p i = l j • p j at h
    have eq : r i = r j := by rw [← norm,← norm j,h]
    exact f.injective (Fin.ext (by exact_mod_cast (add_right_cancel eq :
      ((f i).val : ℝ) = ((f j).val : ℝ))))
  refine ⟨⟨_,inj⟩,fun i w => ?_⟩
  change 0 ≤ row w (l i • p i) ↔ _
  rw [map_smul,smul_eq_mul,mul_nonneg_iff_of_pos_left (pl i)]

end ReturnMap
