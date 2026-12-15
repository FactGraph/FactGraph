import Cycle

/-!
Fix a vertex j. Travel from each of the other vertices to j until
reaching the chord through the two neighbours. A side through j can
replace a lost private side at most twice.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


def only (A : Fin m → Row n) (i : Fin m) := univ.filter fun e => Own A i e

variable {A : Fin m → Row n}

@[simp] theorem mem_only {i : Fin m} {e : Fin n} : e ∈ only A i ↔ Own A i e := by
  simp [only]

theorem only_subset (A : Fin m → Row n) (i) : only A i ⊆ A i :=
  fun _ h => (mem_only.mp h).1

variable [NeZero m]

def nextTo (A : Fin m → Row n) (i : Fin m) := (A (i-1) ∪ A (i+1)) \ A i

theorem one_val (hm : 2 ≤ m) : (1 : Fin m).val = 1 := by
  rw [Fin.val_one',Nat.mod_eq_of_lt hm]

/-- Only the positions immediately outside the arc can use this row. -/
theorem two_places (hm : 4 ≤ m) (h : Good k A) {e : Fin n} (live : e ∈ active A) :
    (univ.filter fun i => e ∈ nextTo A i).card ≤ 2 := by
  obtain ⟨u,s,hs,_,span⟩ := arc h live
  let f := fun i : Fin m => (i-u).val
  have inj : Function.Injective f := fun _ _ eq => sub_left_inj.mp (Fin.ext eq)
  rw [← card_image_of_injective _ inj]
  apply le_trans _ (card_le_two (a := s) (b := m-1))
  apply card_le_card
  intro x hx
  obtain ⟨i,hi,rfl⟩ := mem_image.mp hx
  obtain ⟨hp,no⟩ := mem_sdiff.mp (mem_filter.mp hi).2
  rw [span] at no
  rw [mem_insert,mem_singleton]
  have one : (1 : Fin m).val = 1 := one_val (by omega)
  rcases mem_union.mp hp with a|b
  · rw [span,sub_right_comm,back_val] at a
    left
    unfold f
    split at a <;> omega
  rw [span,show i+1-u = i-u+1 by abel] at b
  right
  unfold f
  have := turn_val (i-u) 1
  omega

theorem chord (hm : 4 ≤ m) (h : Good k A) {i j : Fin m} (ne : i ≠ j) :
    k ≤ (eligible (A i) (A (i+1)) (A j) (A (i-1))).card := by
  by_cases left : j = i-1
  · subst j
    rw [← h.tight (i-1)]
    exact card_le_card (subset_inter subset_union_right subset_union_right)
  by_cases right : j = i+1
  · subst j
    rw [← h.tight (i+1)]
    exact card_le_card (subset_inter subset_union_right subset_union_left)
  have a : (1 : Fin m).val = 1 := one_val (by omega)
  have z : (-1 : Fin m).val = m-1 := by
    rw [Fin.val_neg,if_neg (by intro eq; rw [eq,Fin.val_zero] at a; omega),a]
  have z0 : (0 : Fin m).val = 0 := rfl
  have p : j-i ≠ 0 := sub_ne_zero.mpr ne.symm
  have q : j-i ≠ 1 := fun eq => right (by rw [← eq]; abel)
  have r : j-i ≠ -1 := fun eq => left (by rw [sub_eq_add_neg,← eq]; abel)
  have v := ((h.rotate i).cross 0 1 (j-i) (-1) (by omega) (by omega) (by omega)).many
  simpa only [zero_add,add_comm 1 i,sub_add_cancel,add_comm (-1) i,← sub_eq_add_neg] using v

theorem replacements (hm : 4 ≤ m) (h : Good k A) {i j : Fin m} (ne : i ≠ j) :
    (only A i).card ≤ (A j ∩ nextTo A i).card := by
  have nz : (1 : Fin m) ≠ 0 := by
    have one : (1 : Fin m).val = 1 := one_val (by omega)
    intro eq
    rw [eq,Fin.val_zero] at one
    contradiction
  have left : i-1 ≠ i := fun eq => nz (sub_eq_self.mp eq)
  have right : i+1 ≠ i := fun eq => nz (add_eq_left.mp eq)
  have sub : eligible (A i) (A (i+1)) (A j) (A (i-1)) ⊆
      (A i \ only A i) ∪ (A j ∩ nextTo A i) := by
    intro e he
    obtain ⟨a,b⟩ := mem_inter.mp he
    rw [union_comm] at b
    by_cases hi : e ∈ A i
    · apply mem_union_left
      refine mem_sdiff.mpr ⟨hi,fun single => ?_⟩
      have t := (mem_only.mp single).2
      exact (mem_union.mp b).elim (t _ left) (t _ right)
    exact mem_union_right _ (mem_inter.mpr ⟨(mem_union.mp a).resolve_left hi,
      mem_sdiff.mpr ⟨b,hi⟩⟩)
  have low := (chord hm h ne).trans ((card_le_card sub).trans (card_union_le _ _))
  have sz := card_sdiff_add_card_eq_card (only_subset A i)
  rw [h.tight] at sz
  omega

/-- The total private count away from any one vertex is at most 2k. -/
theorem others (hm : 4 ≤ m) (h : Good k A) (j : Fin m) :
    ∑ i ∈ univ.erase j, (only A i).card ≤ 2*k := by
  calc
    _ ≤ ∑ i ∈ univ.erase j, (A j ∩ nextTo A i).card := by
      exact sum_le_sum fun _ hi => replacements hm h (mem_erase.mp hi).1
    _ ≤ ∑ i, (A j ∩ nextTo A i).card := by
      exact sum_le_sum_of_subset (erase_subset _ _)
    _ = ∑ e ∈ A j, (univ.filter fun i => e ∈ nextTo A i).card := by
      simp only [← filter_mem_eq_inter,card_filter]
      rw [sum_comm]
    _ ≤ ∑ _e ∈ A j, 2 := by
      exact sum_le_sum fun _ he => two_places hm h (mem_active.mpr ⟨j,he⟩)
    _ = 2*k := by simp [h.tight,mul_comm]

theorem cheap (hm : 4 ≤ m) (h : Good k A) :
    ∃ i, (m-1) * (only A i).card ≤ 2*k := by
  obtain ⟨i,_,best⟩ := exists_min_image univ (fun i => (only A i).card)
    ⟨0,mem_univ _⟩
  refine ⟨i,le_trans ?_ (others hm h i)⟩
  have le := sum_le_sum (s := univ.erase i) (fun j _ => best j (mem_univ _))
  simpa [card_erase_of_mem] using le

theorem size_cap (hm : 4 ≤ m) (h : Good k A) (priv : Private A) :
    m ≤ 2*k+1 := by
  obtain ⟨i,hi⟩ := cheap hm h
  obtain ⟨e,he⟩ := priv i
  have enough : 1 ≤ (only A i).card := card_pos.mpr ⟨e,mem_only.mpr he⟩
  have := (Nat.mul_le_mul_left (m-1) enough).trans hi
  omega

end ThreeD
