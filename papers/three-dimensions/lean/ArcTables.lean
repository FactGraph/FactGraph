import FixedArc

/-!
The three counts with a designated arc starting at zero.
The quadruples now name absolute positions. Do not rotate them.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


private def y15 : Gifts 15 :=
  [(0, 2), (1, 1), (2, 2), (3, 1), (4, 1), (5, 1), (6, 1), (7, 2), (8, 1), (9, 2), (10, 0),
   (11, 1), (12, 0), (13, 1), (14, 0)]

private def q15 : List (Spot 15) :=
  [spot 0 1 2 7 1, spot 0 1 2 8 1, spot 0 1 2 9 2, spot 0 1 4 12 1, spot 0 1 4 13 1,
   spot 0 1 7 14 1, spot 0 1 9 14 2, spot 0 2 3 7 1, spot 0 2 10 14 2, spot 0 3 4 6 1,
   spot 0 4 5 6 1, spot 0 4 8 11 1, spot 0 5 6 7 1, spot 0 6 7 8 2, spot 0 7 8 9 2,
   spot 0 8 9 10 2, spot 0 10 11 12 1, spot 0 10 12 13 2, spot 0 10 13 14 3, spot 1 2 3 7 1,
   spot 1 2 3 9 2, spot 1 2 3 11 1, spot 1 2 5 13 1, spot 1 3 4 7 2, spot 1 5 9 13 1,
   spot 1 7 8 9 1, spot 1 10 11 12 1, spot 2 3 4 9 1, spot 2 3 4 11 1, spot 2 3 5 13 1,
   spot 2 3 5 14 1, spot 2 4 5 7 1, spot 2 5 6 8 2, spot 2 6 7 8 1, spot 2 6 7 9 1,
   spot 2 6 10 14 1, spot 2 7 8 9 1, spot 2 8 9 10 1, spot 2 11 13 14 1, spot 3 4 5 9 1,
   spot 3 4 5 11 1, spot 3 4 5 12 1, spot 3 5 6 9 1, spot 3 7 10 14 1, spot 3 11 12 13 1,
   spot 4 5 6 12 1, spot 4 5 6 13 1, spot 4 6 7 10 1, spot 4 6 7 11 1, spot 4 7 8 11 1,
   spot 4 12 13 14 1, spot 5 6 7 13 1, spot 5 8 9 11 1, spot 5 8 9 12 1, spot 5 10 11 12 1,
   spot 6 7 8 13 1, spot 6 11 12 13 1, spot 7 9 10 14 2, spot 7 10 11 13 1, spot 8 12 13 14 1,
   spot 9 10 11 14 3, spot 9 11 12 14 2, spot 9 12 13 14 1]

set_option maxHeartbeats 4000000 in
theorem bills15 : Bills q15 y15 6 9 10 10 := by decide +kernel

theorem anchor15 {A : Fin 15 → Row n} (good : Good 10 A) (priv : Private A)
    (u : Fin n) (hu : u ∈ active A)
    (sz : 10 ≤ (supportAt A u).card ∧ (supportAt A u).card ≤ 10) :
    (active A).card ≤ 40 :=
  anchor good priv bills15 (by decide +kernel) u hu sz

private def y16 : Gifts 16 :=
  [(0, 17), (1, 13), (2, 9), (3, 9), (4, 9), (5, 9), (6, 13), (7, 15), (8, 7), (9, 7), (10, 1),
   (11, 7), (12, 9), (13, 11), (14, 14), (15, 0)]

private def q16 : List (Spot 16) :=
  [spot 0 1 2 6 6, spot 0 1 2 7 7, spot 0 1 2 8 4, spot 0 1 2 9 2, spot 0 1 3 12 1,
   spot 0 1 3 13 4, spot 0 1 6 14 4, spot 0 1 7 14 2, spot 0 1 8 15 19, spot 0 2 3 5 5,
   spot 0 2 5 12 1, spot 0 3 4 5 4, spot 0 3 4 6 3, spot 0 3 5 9 2, spot 0 3 6 10 1,
   spot 0 4 5 6 6, spot 0 5 6 7 10, spot 0 6 7 8 10, spot 0 8 9 10 4, spot 0 9 12 13 6,
   spot 0 9 13 14 11, spot 0 9 14 15 12, spot 0 10 11 12 5, spot 0 11 12 13 1,
   spot 0 11 14 15 5, spot 1 2 3 6 3, spot 1 2 3 7 5, spot 1 2 3 8 4, spot 1 2 3 9 2,
   spot 1 2 3 14 4, spot 1 2 4 14 3, spot 1 2 5 14 1, spot 1 3 4 6 4, spot 1 4 5 6 1,
   spot 1 4 5 7 4, spot 1 4 7 13 3, spot 1 5 6 7 3, spot 1 5 7 11 2, spot 1 6 7 8 5,
   spot 1 9 10 11 2, spot 1 10 11 12 2, spot 1 11 12 13 1, spot 1 11 14 15 1,
   spot 1 12 14 15 1, spot 2 3 4 7 1, spot 2 3 4 8 4, spot 2 3 4 12 1, spot 2 3 4 13 1,
   spot 2 3 4 14 7, spot 2 4 5 7 1, spot 2 5 6 7 5, spot 2 6 7 9 2, spot 2 12 13 14 1,
   spot 3 4 5 8 3, spot 3 4 5 12 1, spot 3 4 5 13 1, spot 3 4 5 14 7, spot 3 6 7 9 2,
   spot 3 6 7 10 1, spot 4 5 6 13 1, spot 4 5 6 14 8, spot 5 6 7 14 7, spot 5 7 8 12 5,
   spot 5 8 9 10 1, spot 5 9 10 11 1, spot 5 11 12 13 4, spot 6 7 8 14 2, spot 6 8 9 11 2,
   spot 6 9 10 12 4, spot 6 10 11 12 6, spot 6 11 12 13 4, spot 6 12 13 14 6,
   spot 6 13 14 15 5, spot 7 8 9 15 19, spot 7 9 10 12 2, spot 7 9 10 13 5, spot 7 9 10 14 1,
   spot 7 10 11 12 1, spot 7 10 11 13 5, spot 7 10 12 15 1, spot 7 11 12 13 4,
   spot 7 12 13 14 10, spot 7 13 14 15 7, spot 8 9 10 15 7, spot 8 10 11 14 1,
   spot 8 10 11 15 4, spot 8 11 12 14 7, spot 8 12 13 14 2, spot 8 13 14 15 2]

set_option maxHeartbeats 4000000 in
theorem bills16 : Bills q16 y16 19 32 8 9 := by decide +kernel

theorem anchor16 {A : Fin 16 → Row n} (good : Good 10 A) (priv : Private A)
    (u : Fin n) (hu : u ∈ active A)
    (sz : 8 ≤ (supportAt A u).card ∧ (supportAt A u).card ≤ 9) :
    (active A).card ≤ 40 :=
  anchor good priv bills16 (by decide +kernel) u hu sz

private def y17 : Gifts 17 :=
  [(0, 19), (1, 14), (2, 17), (3, 16), (4, 17), (5, 13), (6, 16), (7, 13), (8, 17), (9, 16),
   (10, 17), (11, 14), (12, 19), (13, 0), (14, 10), (15, 10), (16, 0)]

private def q17 : List (Spot 17) :=
  [spot 0 1 2 5 1, spot 0 1 2 6 5, spot 0 1 2 7 1, spot 0 1 2 8 6, spot 0 1 2 10 5,
   spot 0 1 2 11 3, spot 0 1 2 12 3, spot 0 1 3 12 4, spot 0 1 3 15 2, spot 0 1 4 16 6,
   spot 0 1 5 15 2, spot 0 1 5 16 2, spot 0 1 7 15 2, spot 0 1 10 16 4, spot 0 1 12 16 9,
   spot 0 2 3 6 2, spot 0 2 13 16 8, spot 0 3 8 12 2, spot 0 3 11 15 5, spot 0 3 13 16 1,
   spot 0 4 9 12 2, spot 0 5 6 7 7, spot 0 6 7 8 8, spot 0 7 8 9 10, spot 0 8 9 10 13,
   spot 0 9 10 11 9, spot 0 9 11 12 4, spot 0 10 11 12 3, spot 0 11 12 13 9,
   spot 0 13 15 16 11, spot 1 2 3 7 3, spot 1 2 3 8 4, spot 1 2 3 9 3, spot 1 2 3 10 5,
   spot 1 2 3 11 2, spot 1 2 3 12 9, spot 1 2 4 14 3, spot 1 3 4 6 3, spot 1 6 7 8 2,
   spot 1 7 8 9 1, spot 1 8 9 10 4, spot 1 9 10 11 2, spot 1 9 12 14 5, spot 1 10 11 12 3,
   spot 1 13 14 15 8, spot 2 3 4 8 6, spot 2 3 4 10 4, spot 2 3 4 11 4, spot 2 3 4 12 13,
   spot 2 4 5 7 3, spot 2 4 5 8 3, spot 2 4 7 15 2, spot 2 5 6 7 2, spot 2 6 7 8 2,
   spot 2 7 8 9 6, spot 2 8 9 10 4, spot 2 9 10 11 5, spot 2 9 13 16 2, spot 2 10 11 12 5,
   spot 2 11 12 13 4, spot 2 13 14 15 4, spot 2 14 15 16 7, spot 3 4 5 8 3, spot 3 4 5 10 6,
   spot 3 4 5 11 1, spot 3 4 5 12 10, spot 3 4 5 14 4, spot 3 4 5 15 1, spot 3 5 6 8 5,
   spot 3 5 6 9 3, spot 3 6 7 9 3, spot 3 6 9 14 3, spot 3 6 9 15 3, spot 3 9 10 11 3,
   spot 3 10 13 16 2, spot 4 5 6 10 2, spot 4 5 6 11 2, spot 4 5 6 12 8, spot 4 5 6 14 4,
   spot 4 5 6 15 5, spot 4 6 7 9 5, spot 4 7 8 9 3, spot 4 7 8 10 3, spot 4 8 9 10 6,
   spot 4 9 10 11 4, spot 4 10 11 12 6, spot 4 13 14 15 2, spot 5 6 7 10 2, spot 5 6 7 12 7,
   spot 5 6 7 14 2, spot 5 6 7 15 2, spot 5 7 8 10 3, spot 5 8 10 14 2, spot 5 9 10 11 3,
   spot 5 10 11 12 1, spot 5 11 12 14 2, spot 6 7 8 14 5, spot 6 7 8 15 4, spot 6 8 9 11 3,
   spot 6 9 10 12 2, spot 6 10 11 12 5, spot 7 8 9 14 1, spot 7 8 9 15 4, spot 7 10 11 12 1,
   spot 7 11 12 13 2, spot 7 11 12 14 2, spot 8 10 11 15 3, spot 8 11 12 13 6,
   spot 8 14 15 16 2, spot 9 11 12 14 2, spot 9 12 13 16 1, spot 10 12 13 16 8,
   spot 10 13 14 15 7, spot 10 14 15 16 4, spot 11 14 15 16 8, spot 12 13 14 16 11]

set_option maxHeartbeats 4000000 in
theorem bills17 : Bills q17 y17 22 51 13 13 := by decide +kernel

theorem anchor17 {A : Fin 17 → Row n} (good : Good 10 A) (priv : Private A)
    (u : Fin n) (hu : u ∈ active A)
    (sz : 13 ≤ (supportAt A u).card ∧ (supportAt A u).card ≤ 13) :
    (active A).card ≤ 40 :=
  anchor good priv bills17 (by decide +kernel) u hu sz

end ThreeD
