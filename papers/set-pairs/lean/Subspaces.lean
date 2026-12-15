import Hemisphere

/-!
Use the rank of a subspace even when all the original rows still occur.
These versions of Hemisphere.reduce_cover and section_bound restrict
the test directions before applying Helly's theorem.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
variable {I α : Type} [Fintype I] [DecidableEq α] {n b d : ℕ}

def inside (W : Submodule ℝ (V I)) (v : α → V I) (S : Finset α) (G : Set W) : Prop :=
  ∀ w ∈ G, ∃ i ∈ S, 0 < row (v i) w

/-- Add the test region itself to the closed half-spaces. Since every closed
half-space contains zero, Helly's small obstruction must include the test region. -/
theorem reduce_in (W : Submodule ℝ (V I)) {v : α → V I} {S : Finset α} {G : Set W}
    (convex : Convex ℝ G) (all : inside W v S G) :
    ∃ T ⊆ S, T.card ≤ Module.finrank ℝ W ∧ inside W v T G := by
  classical
  let F : Option α → Set W
    | none => G
    | some i => {w | row (v i) w ≤ 0}
  have cv : ∀ i ∈ insertNone S, Convex ℝ (F i) := by
    rintro (_ | i) _
    · exact convex
    · exact convex_halfSpace_le ((row (v i)).comp W.subtype).isLinear 0
  have h : ¬(⋂ i ∈ insertNone S, F i).Nonempty := by
    rintro ⟨w,hw⟩
    have hw' := Set.mem_iInter₂.mp hw
    obtain ⟨i, hi, pos⟩ := all w (hw' none (by simp))
    exact (not_lt_of_ge (hw' (some i) (by simpa))) pos
  have small := mt (Convex.helly_theorem' cv) h
  push Not at small
  obtain ⟨T, sub, size, eq⟩ := small
  have fail : ¬(⋂ i ∈ T, F i).Nonempty := by rw [eq]; simp
  have has : none ∈ T := by
    by_contra hn
    apply fail
    refine ⟨0, Set.mem_iInter₂.mpr ?_⟩
    rintro (_ | i) hi
    · exact (hn hi).elim
    · change row (v i) ((0 : W) : V I) ≤ 0
      simp
  refine ⟨eraseNone T, ?_, ?_, ?_⟩
  · intro j hj
    simpa using sub (mem_eraseNone.mp hj)
  · rw [card_eraseNone_of_mem has]
    omega
  · intro w hw
    by_contra! bad
    apply fail
    refine ⟨w, Set.mem_iInter₂.mpr ?_⟩
    rintro (_ | i) hi
    · exact hw
    · exact bad i (mem_eraseNone.mpr hi)

variable [Fintype α]

theorem bound_in (v : α → V I) (g : V I) (W : Submodule ℝ (V I))
    (rank : Module.finrank ℝ W ≤ d)
    (full : ∀ w : W, row g w < 0 → b+1 ≤ (positive v w).card) :
    ∃ U : Finset α, U.card ≤ bound (d + 2*b) b ∧
    ∀ w : W, row g w < 0 → (positive v w).card ≤ b+1 → positive v w ⊆ U := by
  classical
  let G := {w : W | row g w < 0}
  by_cases inhabited : G.Nonempty
  case neg =>
    exact ⟨∅, Nat.zero_le _, fun w hw => (inhabited ⟨w,hw⟩).elim⟩
  let n := d
  let F := (univ : Finset (Finset α)).filter (fun e => e.card ≤ n ∧ inside W v e G)
  have small : ∀ e ∈ F, e.card ≤ n := fun _ he => (mem_filter.mp he).2.1
  have nonempty : ∀ e ∈ F, e.Nonempty := by
    obtain ⟨w, hw⟩ := inhabited
    intro e he
    obtain ⟨i,hi,_⟩ := (mem_filter.mp he).2.2 w hw
    exact ⟨i,hi⟩
  have keep : robust b F := by
    intro S le
    have all : inside W v (univ \ S) G := by
      intro w hw
      obtain ⟨i,hi,absent⟩ := exists_mem_notMem_of_card_lt_card
        ((Nat.lt_succ_of_le le).trans_le (full w hw))
      exact ⟨i, mem_sdiff.mpr ⟨mem_univ _, absent⟩, (mem_filter.mp hi).2⟩
    obtain ⟨e, sub, he, good⟩ := reduce_in W (convex_halfSpace_lt ((row g).comp W.subtype).isLinear 0) all
    exact ⟨e, mem_filter.mpr ⟨mem_univ _, he.trans rank, good⟩,
      disjoint_left.mpr (fun _ hi => (mem_sdiff.mp (sub hi)).2)⟩
  obtain ⟨U, hu, strong⟩ := compress F small nonempty keep
  refine ⟨U, hu, ?_⟩
  intro w hw le i hi
  have budget : ((positive v w).erase i).card ≤ b := by
    rw [card_erase_of_mem hi]
    omega
  obtain ⟨e, he, sub, dis⟩ := strong _ budget
  obtain ⟨j, hj, hpos⟩ := (mem_filter.mp he).2.2 w hw
  have ji : j = i := by
    by_contra hn
    exact disjoint_left.mp dis hj
      (mem_erase.mpr ⟨hn, mem_filter.mpr ⟨mem_univ _, hpos⟩⟩)
  exact ji ▸ sub hj
end Chart
end Exchanges
