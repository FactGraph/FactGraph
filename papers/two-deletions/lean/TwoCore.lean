import Weights

/-!
The exact Carathéodory number of the two-core in every positive dimension.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

def answer (d : ℕ) :=
  let s := (d+2)/3
  let u := d+2-s
  max (3*(d+1)) (u + s*u.choose 2)

theorem small (hd : 1 ≤ d) (hi : d < 4) : W (d+2) ≤ 3*(d+1) := by
  have cases : d = 1 ∨ d = 2 ∨ d = 3 := by omega
  rcases cases with rfl|rfl|rfl <;> decide

theorem large (hd : 4 ≤ d) : 3*(d+1) ≤ W (d+2) := by
  by_cases high : 9 ≤ d
  · rw [← lower_eq (by omega : 4 ≤ d+2), Nat.add_sub_cancel, Nat.mul_comm]
    exact Depth.coarse (b := 2) le_rfl high
  have cases : d = 4 ∨ d = 5 ∨ d = 6 ∨ d = 7 ∨ d = 8 := by omega
  rcases cases with rfl|rfl|rfl|rfl|rfl <;> decide

theorem answer_eq (hd : 1 ≤ d) : answer d = max (3*(d+1)) (W (d+2)) := by
  by_cases h : d = 1
  · subst d; decide
  have eq : d+2-p (d+2) = (d+2)/3 := by unfold p; omega
  rw [W_eq (by omega : 4 ≤ d+2),eq]
  rfl

theorem big_example (hd : 4 ≤ d) : distinctCore d 2 (W (d+2)) := by
  obtain ⟨hi,le,eq⟩ := room hd
  obtain ⟨C,_,_,hC⟩ := exists_subsuperset_card_eq (empty_subset (univ : Finset (Fin d)))
    (Nat.zero_le (p (d+2))) (by simpa)
  have h : 3+1 ≤ C.card := by omega
  have card : (Blocks.family C 3).card = W (d+2) := by
    rw [eq, Blocks.family_card h]
    simp [Blocks.size,hC]
  rw [←card]
  have a := Average.explicit (by decide : 1 ≤ 2) h
  exact from_minimal a.1 a.2

/-- Four coordinates. The reader can check the target without a limit argument. -/
theorem sixteen :
    let X := Blocks.family (univ : Finset (Fin 4)) 3
    let x := (1/20 : ℝ) • (1 : Space 4)
    X.card = 16 ∧ x ∈ core 2 X ∧ ∀ Y, Y ⊂ X → x ∉ core 2 Y := by
  have h : 3+1 ≤ (univ : Finset (Fin 4)).card := by simp
  refine ⟨?_,?_⟩
  · rw [Blocks.family_card h]
    simp [Blocks.size]
    decide
  · have eq : (1/20 : ℝ) • (1 : Space 4) = Average.target univ 3 := by
      norm_num [Average.target,Average.mass,Blocks.size]
    rw [eq]
    exact Average.explicit (by decide : 1 ≤ 2) h

theorem exact_distinct (hd : 1 ≤ d) :
    IsGreatest {m | distinctCore d 2 m} (answer d) := by
  rw [answer_eq hd]
  refine ⟨?_,fun _ h => core_cap hd (indexed h)⟩
  by_cases h : 4 ≤ d
  · rw [max_eq_right (large h)]
    exact big_example h
  rw [max_eq_left (small hd (by omega))]
  exact simplex hd 2

theorem exact_indexed (hd : 1 ≤ d) :
    IsGreatest {m | Depth.coreSize d 2 m} (answer d) :=
  ⟨indexed (exact_distinct hd).1,by rw [answer_eq hd]; exact fun _ h => core_cap hd h⟩

/-- The first question of Bárány and Kalai, Problem 7.4.
The quantified sets are finite subsets of real coordinate space. -/
theorem two_deletions (hd : 1 ≤ d) :
    let s := (d+2)/3
    let u := d+2-s
    IsLeast {k | sufficient d 2 k} (max (3*(d+1)) (u + s*u.choose 2)) :=
  least (exact_distinct hd)

end Two
