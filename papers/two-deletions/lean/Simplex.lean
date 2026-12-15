import Threefold

/-!
A centred simplex with several distinct points on every ray.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

namespace Simplex

def ray : Option (Fin d) → Space d
  | none => fun _ => -1
  | some i => Pi.single i 1

def direction : Option (Fin d) → Space d
  | none => fun _ => -1
  | some i => fun j => (if j = i then (d : ℝ) + 1 else 0) - 1

theorem axis (w : Space d) (i : Fin d) : row w (ray (some i)) = w i := by
  simp [ray,row,Directions.dot,Pi.single_apply]

theorem minus (w : Space d) : row w (ray none) = -(∑ i, w i) := by
  simp [ray,row,Directions.dot]

theorem reaches (w : Space d) : ∃ t, 0 ≤ row w (ray t) := by
  by_cases pos : ∃ i, 0 ≤ w i
  · obtain ⟨i,hi⟩ := pos
    exact ⟨some i,by rwa [axis]⟩
  push Not at pos
  exact ⟨none, by rw [minus]; exact neg_nonneg.mpr (sum_nonpos fun i _ => (pos i).le)⟩

theorem separates (hd : 0 < d) (t u : Option (Fin d)) :
    if t = u then 0 < row (direction t) (ray u) else row (direction t) (ray u) < 0 := by
  have pos : (0 : ℝ) < d := by exact_mod_cast hd
  cases t <;> cases u
  · simpa [minus,direction]
  · simp [axis,direction]
  · simp [minus,direction,sum_sub_distrib]
  · next i j =>
      by_cases eq : i = j
      · subst j; simpa [axis,direction]
      · simp [axis,direction,eq,Ne.symm eq]

def point (z : Fin (b+1) × Option (Fin d)) : Space d :=
  ((z.1.val : ℝ)+1) • ray z.2

theorem point_test (w : Space d) (z : Fin (b+1) × Option (Fin d)) :
    0 ≤ row w (point z) ↔ 0 ≤ row w (ray z.2) := by
  rw [point,map_smul,smul_eq_mul]
  exact mul_nonneg_iff_of_pos_left (by positivity)

theorem test (hd : 0 < d) (t : Option (Fin d)) (z : Fin (b+1) × Option (Fin d)) :
    0 ≤ row (direction t) (point z) ↔ t = z.2 := by
  rw [point_test]
  have h := separates hd t z.2
  split at h
  · exact iff_of_true h.le ‹_›
  · exact iff_of_false (not_le.mpr h) ‹_›

theorem inject (hd : 0 < d) : Function.Injective (point (b := b) (d := d)) := by
  rintro ⟨a,t⟩ ⟨c,u⟩ eq
  have tu : t = u :=
    (test hd t (c,u)).mp (eq ▸ (test hd t (a,t)).mpr rfl)
  subst u
  have p := separates hd t t
  rw [if_pos rfl] at p
  have h := congrArg (row (direction t)) eq
  simp only [point,map_smul,smul_eq_mul] at h
  have ac := add_right_cancel (mul_right_cancel₀ p.ne' h)
  have : a.val = c.val := by exact_mod_cast ac
  rw [Fin.ext this]

end Simplex

open Simplex Depth

theorem simplex (hd : 0 < d) (b : ℕ) : distinctCore d b ((b+1)*(d+1)) := by
  let e : Fin ((b+1)*(d+1)) ≃ Fin (b+1) × Option (Fin d) :=
    Fintype.equivOfCardEq (by simp)
  let v := point ∘ e
  let group (t : Option (Fin d)) := univ.filter fun i => t = (e i).2
  have size (t : Option (Fin d)) : (group t).card = b+1 := by
    refine Eq.trans ?_ (show (univ : Finset (Fin (b+1))).card = b+1 by simp)
    refine card_bij (fun i _ => (e i).1) (fun _ _ => mem_univ _) ?_ ?_
    · intro i hi j hj eq
      exact e.injective (Prod.ext eq (((mem_filter.mp hi).2).symm.trans (mem_filter.mp hj).2))
    · intro a _
      exact ⟨e.symm (a,t),by simp [group],by simp⟩
  refine ⟨v,0,(Simplex.inject hd).comp e.injective, depth_iff.mpr ?_,?_⟩
  · intro w
    obtain ⟨t,ht⟩ := reaches w
    apply le_trans (size t).ge
    apply card_le_card
    intro i hi
    have eq := (mem_filter.mp hi).2
    apply mem_filter.mpr
    refine ⟨mem_univ _,?_⟩
    rw [map_zero]
    exact (point_test w (e i)).mpr (eq ▸ ht)
  · intro S lt valid
    obtain ⟨i,_,absent⟩ := exists_of_ssubset lt
    let t := (e i).2
    have sub : count v 0 S (direction t) ⊂ group t := by
      refine (ssubset_iff_of_subset ?_).mpr ⟨i,by simp [group,t],
        fun h => absent (mem_filter.mp h).1⟩
      intro j hj
      have yes := (mem_filter.mp hj).2
      rw [map_zero] at yes
      exact mem_filter.mpr ⟨mem_univ _,(Simplex.test hd t (e j)).mp yes⟩
    exact (not_lt_of_ge (depth_iff.mp valid (direction t)))
      ((card_lt_card sub).trans_le (size t).le)


end Two
