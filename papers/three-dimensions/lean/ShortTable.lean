import Accounting

/-!
Crossing certificates for 5 through 12 positions. Each quad lists the
size, three offsets from zero and the multiplicity of each rotation.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


private def t5 : List (Template 5) :=
  [quad 5 1 2 3 1]

theorem price5 : Price t5 3 0 := by decide +kernel

theorem bounds5 {A : Fin 5 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t5 price5 (.inl rfl) (by decide)
  rw [show copies t5 = 1 by rfl]
  omega

private def t6 : List (Template 6) :=
  [quad 6 1 2 3 1]

theorem price6 : Price t6 3 0 := by decide +kernel

theorem bounds6 {A : Fin 6 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t6 price6 (.inl rfl) (by decide)
  rw [show copies t6 = 1 by rfl]
  omega

private def t7 : List (Template 7) :=
  [quad 7 1 2 4 1]

theorem price7 : Price t7 2 0 := by decide +kernel

theorem bounds7 {A : Fin 7 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t7 price7 (.inl rfl) (by decide)
  rw [show copies t7 = 1 by rfl]
  omega

private def t8 : List (Template 8) :=
  [quad 8 1 2 4 1]

theorem price8 : Price t8 2 0 := by decide +kernel

theorem bounds8 {A : Fin 8 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t8 price8 (.inl rfl) (by decide)
  rw [show copies t8 = 1 by rfl]
  omega

private def t9 : List (Template 9) :=
  [quad 9 1 2 4 1, quad 9 1 2 5 1, quad 9 1 3 6 1,
   quad 9 1 3 7 1]

theorem price9 : Price t9 7 0 := by decide +kernel

theorem bounds9 {A : Fin 9 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t9 price9 (.inl rfl) (by decide)
  rw [show copies t9 = 4 by rfl]
  omega

private def t10 : List (Template 10) :=
  [quad 10 1 2 6 2, quad 10 1 3 8 1]

theorem price10 : Price t10 5 0 := by decide +kernel

theorem bounds10 {A : Fin 10 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t10 price10 (.inl rfl) (by decide)
  rw [show copies t10 = 3 by rfl]
  omega

private def t11 : List (Template 11) :=
  [quad 11 1 2 4 2, quad 11 1 2 6 2, quad 11 1 3 8 2,
   quad 11 1 4 8 1]

theorem price11 : Price t11 11 0 := by decide +kernel

theorem bounds11 {A : Fin 11 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t11 price11 (.inl rfl) (by decide)
  rw [show copies t11 = 7 by rfl]
  omega

private def t12 : List (Template 12) :=
  [quad 12 1 2 5 1, quad 12 1 3 8 1]

theorem price12 : Price t12 3 0 := by decide +kernel

theorem bounds12 {A : Fin 12 → Row n} (good : Good k A) :
    (active A).card ≤ 4*k := by
  apply certificate good t12 price12 (.inl rfl) (by decide)
  rw [show copies t12 = 2 by rfl]
  omega

end ThreeD
