import Every
import Tuza
import Core
import Sphere

/-!
Apply the graph bound to transversal number three and to deletion of two points.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

theorem pairs_exact (hn : 2 ≤ n) :
    attained n 2 (W (n+2)) ∧
    ∀ {X I : Type} [Fintype X] [Fintype I] [DecidableEq X] (P : Family X I n 2),
      P.points.card ≤ W (n+2) := by
  refine ⟨?_,fun P => pairs P⟩
  rw [W_eq (by omega)]
  exact tuza (by unfold p; omega) (by unfold p; omega)

theorem edge_cap (h : edgeSize n 2 m) : m ≤ W (n+2) := by
  obtain ⟨G,data,covers⟩ := h
  obtain ⟨P, same⟩ := data.pairs
  have sub : univ ⊆ P.points := by
    intro v hv
    rw [← covers] at hv
    obtain ⟨e,he,mem⟩ := mem_biUnion.mp hv
    refine mem_union_right _ (mem_biUnion.mpr ⟨⟨e,he⟩,mem_univ _,?_⟩)
    rwa [same]
  simpa using (card_le_card sub).trans (pairs P)

theorem room (hn : 4 ≤ n) : 4 ≤ p (n+2) ∧ p (n+2) ≤ n ∧
    W (n+2) = p (n+2) + (n-p (n+2)+2)*(p (n+2)).choose 2 := by
  have e : n+2-p (n+2) = n-p (n+2)+2 := by unfold p; omega
  rw [W_eq (by omega), e]
  unfold p
  omega

theorem helly (hd : 3 ≤ d) :
    IsGreatest {m | halfSize d 2 m} (W (d+1+2)) ∧
    IsGreatest {m | convexSize d 2 m} (W (d+1+2)) ∧
    IsGreatest {m | edgeSize (d+1) 2 m} (W (d+1+2)) := by
  obtain ⟨hi,le,eq⟩ := room (by omega : 4 ≤ d+1)
  have hit : halfSize d 2 (W (d+1+2)) := eq.symm ▸ Tolerance.lower (by decide : 1 ≤ 2) hi le
  have more := include_half hit
  have top := convex_to_edge more
  exact ⟨⟨hit, fun _ h => edge_cap (convex_to_edge (include_half h))⟩,
    ⟨more, fun _ h => edge_cap (convex_to_edge h)⟩,
    ⟨top, fun _ h => edge_cap h⟩⟩

open Depth

/-- Count point sets and require the lower example to have distinct points. -/
def distinctCore (d b m : ℕ) : Prop :=
  ∃ (v : Fin m → Space d) (x : Space d), Function.Injective v ∧
    survives b v x univ ∧ ∀ S, S ⊂ univ → ¬survives b v x S

theorem indexed (h : distinctCore d b m) : coreSize d b m := by
  obtain ⟨v,x,_,ok⟩ := h
  exact ⟨v,x,ok⟩

theorem core_cap (hd : 1 ≤ d) (h : coreSize d 2 m) :
    m ≤ max (3*(d+1)) (W (d+2)) := by
  obtain ⟨v,x,full,need⟩ := h
  obtain ⟨w,hw⟩ := Classical.axiomOfChoice (witness full need)
  rcases dichotomy (v := v) (x := x) w (fun i => (hw i).2) with ⟨g,pos⟩ | low
  · by_cases hm : 0 < m
    · cases d with
      | zero => omega
      | succ l =>
        exact le_max_of_le_right (edge_cap (convex_to_edge (one_side full w hw pos hm)))
    · omega
  · apply le_max_of_le_left
    simpa [Nat.mul_comm] using low

/-- The tilt from the first paper loses at most 3n rows.
The exact bound for pairs replaces its old affine estimate. -/
theorem three_hits {I : Type} [Fintype I] {D : Finset (V I)}
    (h : Directions.minimal 3 D) : D.card ≤ W (Fintype.card I + 2) + 3 * Fintype.card I := by
  obtain ⟨w, t⟩ := Chart.from_set (b := 2) h
  let v := fun i : ↥D => i.val
  obtain ⟨g, Y, hg⟩ := t.normal
  let off := fun u : V I => univ.filter fun i => 0 ≤ row u (w i)
  have small : off g ⊆ Y := by
    intro i hi
    by_contra out
    have eq := le_antisymm (hg.closed i) (mem_filter.mp hi).2
    exact (t.hit i).ne' (hg.zero i eq i out)
  obtain ⟨f, half⟩ := split_ties v w t.hit g hg.closed
  have few : (off f).card ≤ 3 * Fintype.card I := by
    have less := (card_le_card small).trans hg.small
    change 2 * (off f).card ≤ (off g).card at half
    omega
  rw [← Fintype.card_coe D, ← card_univ]
  by_cases active : (Chart.region f).Nonempty
  case neg =>
    have all : univ ⊆ off f := fun i _ =>
      mem_filter.mpr ⟨mem_univ i, le_of_not_gt fun lt => active ⟨w i, lt⟩⟩
    exact (card_le_card all).trans (few.trans (Nat.le_add_left _ _))
  obtain ⟨G, data, details⟩ := Chart.select_edges_in (t.kept f) active
  obtain ⟨P, same⟩ := data.pairs
  have all : univ ⊆ P.points ∪ off f := by
    intro i _
    rcases lt_or_ge (row f (w i)) 0 with inside | outside
    · have hit : i ∈ positive v (w i) := mem_filter.mpr ⟨mem_univ _, t.hit i⟩
      have budget : ((positive v (w i)).erase i).card ≤ 2 := by
        rw [card_erase_of_mem hit]
        have := t.few i
        change (positive v (w i)).card ≤ 3 at this
        omega
      obtain ⟨E, he, dis⟩ := data.intact _ budget
      obtain ⟨j, hj, pos⟩ := (details E he).2.cover (w i) inside
      have ji : j = i := by
        by_contra ne
        exact disjoint_left.mp dis hj
          (mem_erase.mpr ⟨ne, mem_filter.mpr ⟨mem_univ _, pos⟩⟩)
      refine mem_union_left _ (mem_union_right _ (mem_biUnion.mpr ⟨⟨E,he⟩,mem_univ _,?_⟩))
      rw [same]
      exact ji ▸ hj
    · exact mem_union_right _ (mem_filter.mpr ⟨mem_univ _,outside⟩)
  exact (card_le_card all).trans ((card_union_le _ _).trans (Nat.add_le_add (pairs P) few))

theorem nine_strict {D : Finset (Fin 9 → ℝ)} (h : Directions.minimal 3 D) :
    D.card ≤ 119 := by
  have le := three_hits h
  rw [Fintype.card_fin] at le
  exact le.trans (by decide)

end Two
