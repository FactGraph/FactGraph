import ArcTables

/-!
Rotating counts for depth ten. At 15, 16 or 17 vertices the inequality
has exceptions. An exceptional arc allows us to apply the fixed count.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


private def rot13 : List (Template 13) :=
  [quad 13 1 2 5 1, quad 13 1 2 6 3, quad 13 1 2 7 2, quad 13 1 3 8 1, quad 13 1 3 11 2,
   quad 13 1 4 10 1, quad 13 2 5 10 1]

theorem depth10_13 {A : Fin 13 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact certificate (d := 16) (h := 0) good rot13 (by decide +kernel)
    (.inr priv) (by decide) (by decide +kernel)

private def rot14 : List (Template 14) :=
  [quad 14 1 2 7 5, quad 14 1 2 8 3, quad 14 1 3 10 2, quad 14 1 3 11 6, quad 14 3 6 10 1]

theorem depth10_14 {A : Fin 14 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact certificate (d := 24) (h := 0) good rot14 (by decide +kernel)
    (.inr priv) (by decide) (by decide +kernel)

private def rot15 : List (Template 15) :=
  [quad 15 1 2 6 5, quad 15 1 2 7 8, quad 15 1 2 8 9, quad 15 1 3 11 2, quad 15 1 3 12 8,
   quad 15 1 3 13 1, quad 15 2 5 12 1, quad 15 3 6 10 1]

theorem depth10_15 {A : Fin 15 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact unless_size (k := 10) (d := 46) (h := 9) good rot15 (lo := 10) (hi := 10) (by decide +kernel)
    (anchor15 good priv) (.inr priv) (by decide) (by decide +kernel)

private def rot16 : List (Template 16) :=
  [quad 16 1 2 9 4, quad 16 1 3 13 4, quad 16 4 8 12 1]

theorem depth10_16 {A : Fin 16 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact unless_size (k := 10) (d := 12) (h := 0) good rot16 (lo := 8) (hi := 9) (by decide +kernel)
    (anchor16 good priv) (.inr priv) (by decide) (by decide +kernel)

private def rot17 : List (Template 17) :=
  [quad 17 1 2 5 2, quad 17 1 2 6 2, quad 17 1 2 7 2, quad 17 1 2 8 2, quad 17 1 2 9 2,
   quad 17 1 3 15 1]

theorem depth10_17 {A : Fin 17 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact unless_size (k := 10) (d := 13) (h := 8) good rot17 (lo := 13) (hi := 13) (by decide +kernel)
    (anchor17 good priv) (.inr priv) (by decide) (by decide +kernel)

private def rot18 : List (Template 18) :=
  [quad 18 1 2 4 2, quad 18 1 2 5 2, quad 18 1 2 6 2, quad 18 1 2 7 2, quad 18 1 2 8 2,
   quad 18 1 2 9 2, quad 18 1 2 10 1]

theorem depth10_18 {A : Fin 18 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact certificate (d := 15) (h := 11) good rot18 (by decide +kernel)
    (.inr priv) (by decide) (by decide +kernel)

private def rot19 : List (Template 19) :=
  [quad 19 1 2 4 1, quad 19 1 2 5 1, quad 19 1 2 6 1, quad 19 1 2 7 1, quad 19 1 2 8 1,
   quad 19 1 2 9 1, quad 19 1 2 10 1]

theorem depth10_19 {A : Fin 19 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact certificate (d := 8) (h := 6) good rot19 (by decide +kernel)
    (.inr priv) (by decide) (by decide +kernel)

private def rot20 : List (Template 20) :=
  [quad 20 1 2 4 2, quad 20 1 2 5 2, quad 20 1 2 6 2, quad 20 1 2 7 2, quad 20 1 2 8 2,
   quad 20 1 2 9 2, quad 20 1 2 10 2, quad 20 1 2 11 1]

theorem depth10_20 {A : Fin 20 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact certificate (d := 17) (h := 13) good rot20 (by decide +kernel)
    (.inr priv) (by decide) (by decide +kernel)

private def rot21 : List (Template 21) :=
  [quad 21 1 2 4 2, quad 21 1 2 5 2, quad 21 1 2 6 2, quad 21 1 2 7 2, quad 21 1 2 8 2,
   quad 21 1 2 9 2, quad 21 1 2 10 2, quad 21 1 2 11 2]

theorem depth10_21 {A : Fin 21 → Row n} (good : Good 10 A)
    (priv : Private A) : (active A).card ≤ 40 := by
  exact certificate (d := 18) (h := 14) good rot21 (by decide +kernel)
    (.inr priv) (by decide) (by decide +kernel)

end ThreeD
