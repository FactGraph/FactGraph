import Every
import Tuza
import Core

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

theorem big_example (hd : 4 ≤ d) : distinctCore d 2 (W (d+2)) := by
  obtain ⟨hi,le,eq⟩ := room hd
  rw [eq]
  exact block_example (by decide : 1 ≤ 2) hi le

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

end Two
