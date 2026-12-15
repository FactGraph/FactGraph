import Threefold

/-!
A finite certificate for proper half-spaces. Sums certify infeasibility.
Integer points certify necessity of every constraint.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

namespace Cert

structure Data (d m : ℕ) where
  u : Fin m → Fin d → ℤ
  a : Fin m → ℤ
  conflicts : Finset (Finset (Fin m))
  witnesses : Finset (Fin d → ℤ)

variable (D : Data d m)

def bad (z : Fin d → ℤ) : Finset (Fin m) :=
  univ.filter fun i => D.a i < ∑ j, D.u i j * z j

def valid : Prop :=
  2 ≤ m ∧ (∀ i, ∃ j, D.u i j ≠ 0) ∧
  (∀ C ∈ D.conflicts, (∀ j, ∑ i ∈ C, D.u i j = 0) ∧ ∑ i ∈ C, D.a i < 0) ∧
  (∀ i j, ∃ C ∈ D.conflicts, i ∉ C ∧ j ∉ C) ∧
  (∀ i, ∃ z ∈ D.witnesses, i ∈ bad D z ∧ (bad D z).card ≤ 3)

instance : Decidable (valid D) := by unfold valid; infer_instance

def normal (i : Fin m) : Space d := fun j => D.u i j

def F (i : Fin m) : Set (Space d) := {x | row (normal D i) x ≤ (D.a i : ℝ)}

theorem contradiction (h : valid D) {C : Finset (Fin m)} (hc : C ∈ D.conflicts)
    (x : Space d) (ok : ∀ i ∈ C, x ∈ F D i) : False := by
  obtain ⟨zeros,lt⟩ := h.2.2.1 C hc
  have total := sum_le_sum (s := C) (show ∀ i ∈ C, row (normal D i) x ≤ (D.a i : ℝ) from ok)
  have zero : ∑ i ∈ C, row (normal D i) x = 0 := by
    change (∑ i ∈ C, ∑ j, (D.u i j : ℝ)*x j) = 0
    rw [sum_comm]
    apply sum_eq_zero
    intro j _
    rw [← sum_mul,← Int.cast_sum,zeros,Int.cast_zero,zero_mul]
  rw [zero,← Int.cast_sum] at total
  exact (not_le.mpr lt) (by exact_mod_cast total)

theorem hit (h : valid D) (x : Space d) : 3 ≤ (misses (F D) univ x).card := by
  by_contra! few
  obtain ⟨A,sub,_,size⟩ := exists_subsuperset_card_eq (subset_univ (misses (F D) univ x))
    (show (misses (F D) univ x).card ≤ 2 by omega)
    (show 2 ≤ (univ : Finset (Fin m)).card by simpa using h.1)
  obtain ⟨i,j,_,rfl⟩ := card_eq_two.mp size
  obtain ⟨C,hc,a,b⟩ := h.2.2.2.1 i j
  apply contradiction D h hc x
  intro k hk
  by_contra no
  have mem := sub (miss.mpr ⟨mem_univ _,no⟩)
  rcases mem_insert.mp mem with rfl|eq
  · exact a hk
  · exact b ((mem_singleton.mp eq) ▸ hk)

theorem example_of (h : valid D) : halfSize d 2 m := by
  refine ⟨normal D, fun i => D.a i, ?_,hit D h,?_⟩
  · intro i zero
    obtain ⟨j,off⟩ := h.2.1 i
    have nope : (D.u i j : ℝ) = 0 := congrFun zero j
    exact off (by exact_mod_cast nope)
  · intro S lt kept
    obtain ⟨i,_,off⟩ := exists_of_ssubset lt
    obtain ⟨z,_,mem,low⟩ := h.2.2.2.2 i
    let x : Space d := fun j => z j
    have sub : misses (F D) S x ⊂ bad D z := by
      refine (ssubset_iff_of_subset ?_).mpr ⟨i,mem, fun t => off (miss.mp t).1⟩
      intro r hr
      apply mem_filter.mpr
      refine ⟨mem_univ _,?_⟩
      have no : ¬(∑ j, (D.u r j : ℝ)*(z j : ℝ)) ≤ (D.a r : ℝ) := (miss.mp hr).2
      exact_mod_cast (lt_of_not_ge no)
    exact (not_lt_of_ge (kept x)) ((card_lt_card sub).trans_le low)

end Cert

end Two
