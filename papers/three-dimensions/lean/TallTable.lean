import Accounting

/-!
Crossing certificates for 13 through 19 positions. Each quad lists the
size, three offsets from zero and the multiplicity of each rotation.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


private def t13 : List (Template 13) :=
  [quad 13 1 2 5 2, quad 13 1 2 7 1, quad 13 1 3 9 2]

theorem price13 : Price t13 7 1 := by decide +kernel

theorem bounds13 {A : Fin 13 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t13 price13 (.inr priv) (by decide)
  rw [show copies t13 = 5 by rfl]
  omega

private def t14 : List (Template 14) :=
  [quad 14 1 2 5 1, quad 14 1 2 6 2, quad 14 1 2 7 4,
   quad 14 1 2 8 2, quad 14 1 3 11 3, quad 14 1 3 12 1,
   quad 14 2 5 10 1]

theorem price14 : Price t14 19 3 := by decide +kernel

theorem bounds14 {A : Fin 14 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t14 price14 (.inr priv) (by decide)
  rw [show copies t14 = 14 by rfl]
  omega

private def t15 : List (Template 15) :=
  [quad 15 1 2 5 1, quad 15 1 2 6 2, quad 15 1 2 7 3,
   quad 15 1 2 8 3, quad 15 1 3 12 2, quad 15 1 3 13 1,
   quad 15 2 5 11 1]

theorem price15 : Price t15 17 4 := by decide +kernel

theorem bounds15 {A : Fin 15 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t15 price15 (.inr priv) (by decide)
  rw [show copies t15 = 13 by rfl]
  omega

private def t16 : List (Template 16) :=
  [quad 16 1 2 4 2, quad 16 1 2 5 2, quad 16 1 2 6 2,
   quad 16 1 2 7 2, quad 16 1 2 8 2, quad 16 1 2 9 1]

theorem price16 : Price t16 13 9 := by decide +kernel

theorem bounds16 {A : Fin 16 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t16 price16 (.inr priv) (by decide)
  rw [show copies t16 = 11 by rfl]
  omega

private def t17 : List (Template 17) :=
  [quad 17 1 2 4 1, quad 17 1 2 5 1, quad 17 1 2 6 1,
   quad 17 1 2 7 1, quad 17 1 2 8 1, quad 17 1 2 9 1]

theorem price17 : Price t17 7 5 := by decide +kernel

theorem bounds17 {A : Fin 17 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t17 price17 (.inr priv) (by decide)
  rw [show copies t17 = 6 by rfl]
  omega

private def t18 : List (Template 18) :=
  [quad 18 1 2 5 1, quad 18 1 2 6 1, quad 18 1 2 9 2,
   quad 18 1 3 13 1]

theorem price18 : Price t18 6 3 := by decide +kernel

theorem bounds18 {A : Fin 18 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t18 price18 (.inr priv) (by decide)
  rw [show copies t18 = 5 by rfl]
  omega

private def t19 : List (Template 19) :=
  [quad 19 1 2 4 1, quad 19 1 2 5 1, quad 19 1 2 6 1,
   quad 19 1 2 7 1, quad 19 1 2 8 1, quad 19 1 2 9 1,
   quad 19 1 2 10 1]

theorem price19 : Price t19 8 6 := by decide +kernel

theorem bounds19 {A : Fin 19 → Row n} (good : Good k A)
    (priv : Private A) (cap : k ≤ 9) :
    (active A).card ≤ 4*k := by
  apply certificate good t19 price19 (.inr priv) (by decide)
  rw [show copies t19 = 7 by rfl]
  omega

end ThreeD
