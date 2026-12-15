import TightList
import Peel
import ShortTable
import TallTable
import LastSizes

/-!
The three-dimensional problem for finite point sets. The upper bounds
also apply to indexed families, which may contain repetitions.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}

open Two

theorem twelve (k : ℕ) : Base k := by
  intro m n A le good
  by_cases small : m ≤ 4
  · exact (incidence good.tight).trans (Nat.mul_le_mul_right _ small)
  have cases : m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega
  rcases cases with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact bounds5 good
  · exact bounds6 good
  · exact bounds7 good
  · exact bounds8 good
  · exact bounds9 good
  · exact bounds10 good
  · exact bounds11 good
  · exact bounds12 good

theorem nine {A : Fin m → Row n} (hm : 5 ≤ m) (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) : (active A).card ≤ 4*k := by
  by_cases small : m ≤ 12
  · exact twelve k small good
  letI : NeZero m := ⟨by omega⟩
  have := size_cap (by omega) good priv
  have cases : m = 13 ∨ m = 14 ∨ m = 15 ∨ m = 16 ∨ m = 17 ∨ m = 18 ∨ m = 19 := by omega
  rcases cases with rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact bounds13 good priv cap
  · exact bounds14 good priv cap
  · exact bounds15 good priv cap
  · exact bounds16 good priv cap
  · exact bounds17 good priv cap
  · exact bounds18 good priv cap
  · exact bounds19 good priv cap

theorem indexed_upper (family : Depth.coreSize 3 b n) :
    n ≤ 4*(b+1) + loss (b+1) (2*(b+1)+1) := by
  rcases polygon family with small | ⟨m,A,hm,good,priv,full⟩
  · omega
  letI : NeZero m := ⟨by omega⟩
  have bound := peel (twelve _) good
  rw [full,card_univ,Fintype.card_fin] at bound
  exact bound.trans (Nat.add_le_add_left (grow _ (size_cap (by omega) good priv)) _)

theorem indexed_eight (cap : b ≤ 8) (family : Depth.coreSize 3 b n) : n ≤ 4*(b+1) := by
  rcases polygon family with small | ⟨m,A,hm,good,priv,full⟩
  · exact small
  have bound := nine hm good priv (by omega)
  rwa [full,card_univ,Fintype.card_fin] at bound

/-- For all b the extra term sums the floors of 2(b+1)/t from t=12 to 2(b+1). -/
theorem upper (b : ℕ) :
    sufficient 3 b (4*(b+1) + ∑ t ∈ Ico 12 (2*(b+1)+1), 2*(b+1)/t) := by
  intro X x yes
  let options := X.powerset.filter fun Y => x ∈ core b Y
  have start : X ∈ options := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _),yes⟩
  obtain ⟨Y,hy,lower⟩ := exists_min_image options card ⟨_,start⟩
  obtain ⟨sub,keep⟩ := mem_filter.mp hy
  have le := mem_powerset.mp sub
  refine ⟨Y,le,keep,indexed_upper (indexed (from_minimal keep ?_))⟩
  intro Z lt ok
  exact (card_lt_card lt).not_ge (lower Z (mem_filter.mpr
    ⟨mem_powerset.mpr (lt.1.trans le),ok⟩))

theorem tetrahedron (b : ℕ) : distinctCore 3 b (4*(b+1)) := by
  rw [mul_comm]
  exact simplex (by decide) b

/-- Exact answer to the three-dimensional question for up to eight deletions. -/
theorem eight (cap : b ≤ 8) :
    IsLeast {q | sufficient 3 b q} (4*(b+1)) :=
  least ⟨tetrahedron b,fun _ h => indexed_eight cap (indexed h)⟩

/-- The ten-hit table needs the fixed-start tests at three polygon sizes. -/
theorem ten {A : Fin m → Row n} (hm : 5 ≤ m) (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  by_cases small : m ≤ 12
  · exact twelve 10 small good
  letI : NeZero m := ⟨by omega⟩
  have := size_cap (by omega) good priv
  have cases : m = 13 ∨ m = 14 ∨ m = 15 ∨ m = 16 ∨ m = 17 ∨ m = 18 ∨
      m = 19 ∨ m = 20 ∨ m = 21 := by omega
  rcases cases with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact depth10_13 good priv
  · exact depth10_14 good priv
  · exact depth10_15 good priv
  · exact depth10_16 good priv
  · exact depth10_17 good priv
  · exact depth10_18 good priv
  · exact depth10_19 good priv
  · exact depth10_20 good priv
  · exact depth10_21 good priv

theorem indexed_nine (family : Depth.coreSize 3 9 n) : n ≤ 40 := by
  rcases polygon family with small | ⟨m,A,hm,good,priv,full⟩
  · exact small
  have bound := ten hm good priv
  rwa [full,card_univ,Fintype.card_fin] at bound

/-- Nine deletions. The statement concerns ordinary finite sets of points. -/
theorem forty : IsLeast {q | sufficient 3 9 q} 40 :=
  least ⟨tetrahedron 9,fun _ h => indexed_nine (indexed h)⟩

theorem through_nine (cap : b ≤ 9) :
    IsLeast {q | sufficient 3 b q} (4*(b+1)) := by
  rcases cap.eq_or_lt with rfl|lt
  · exact forty
  exact eight (by omega)

end ThreeD
