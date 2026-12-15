import CutList
import ThreeMore

/-!
Put the three lists together. The first example here needs more than
four times the depth even when repeated points are forbidden.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

abbrev Three (b n : ℕ) := (Group b n ⊕ Group b n) ⊕ Group b n

def firstCuts (b n : ℕ) : Three b n → Pt → Prop :=
  Sum.elim (Sum.elim (group b n) (fun i p => group b n i p.rot))
    (fun i p => group b n i p.rot.rot)

theorem all_shapes (i : Three b n) : Cut (firstCuts b n i) := by
  rcases i with (i|i)|i
  · exact group_cut i
  · exact (group_cut i).rot
  exact (group_cut i).rot.rot

theorem all_used (i : Three b n) : ∃ v : Tests b n, firstCuts b n i (trial v) := by
  have ok : used b n (firstCuts b n i) := by
    rcases i with (i|i)|i
    · exact group_used i
    · exact (group_used i).rot
    exact (group_used i).rot.rot
  obtain ⟨p,⟨v,rfl⟩,h⟩ := ok
  exact ⟨v,h⟩

theorem all_hits (b n : ℕ) (p : Pt) : hits (firstCuts b n) p = totalHits b n p := by
  rw [hits,Fintype.sum_sum_type,Fintype.sum_sum_type]
  exact congrArg₂ (· + ·) (congrArg₂ (· + ·) (group_hits b n p) (group_hits b n p.rot))
    (group_hits b n p.rot.rot)

theorem number (b n : ℕ) : Fintype.card (Three b n) + 3*(n+b*(2*n+4)) =
    21*b*n + 6*n + 18*b := by
  simp only [Three,Group,Bundle,Fintype.card_sum,Fintype.card_prod,Fintype.card_fin,
    Fintype.card_unit]
  ring

theorem weight_eq (b n : ℕ) : weight b n = 5*b*n + 2*n + 6*b := by unfold weight; ring

/-- Each extra unit of depth earns three more points. -/
theorem layers {q r : ℕ} (hb : 0 < b) (hn : 0 < n)
    (bound : sufficient 3 (5*b*n + 2*n + 6*b + r - 1) q) :
    21*b*n + 6*n + 18*b + 3*r ≤ q := by
  rw [← weight_eq] at bound
  rw [← number]
  exact final_count hb hn (firstCuts b n) all_shapes all_used (all_hits b n) bound

/-- A family of lower bounds for finite sets of distinct points in dimension three. -/
theorem family {q : ℕ} (hb : 0 < b) (hn : 0 < n)
    (bound : sufficient 3 (5*b*n + 2*n + 6*b - 1) q) :
    21*b*n + 6*n + 18*b ≤ q := by
  simpa using layers (r:=0) hb hn (by simpa using bound :
    sufficient 3 (5*b*n + 2*n + 6*b + 0 - 1) q)

theorem after_309 {q : ℕ} (bound : sufficient 3 309 q) : 1242 ≤ q :=
  family (b:=4) (n:=13) (by decide) (by decide) bound

theorem four_rays_fail : ¬sufficient 3 309 (4*310) := by
  intro bound
  have := after_309 bound
  omega

end Bow
