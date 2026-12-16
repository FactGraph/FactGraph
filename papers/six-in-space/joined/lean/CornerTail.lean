import CornerSteps

/-!
The last entry at or above level j leaves a shortage of at least
W_j. Only the later, smaller pairs can reimburse it. This gives a
bound on the cost of the large entries in any order.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Gap

def units : List ℕ → ℕ
  | [] => 0
  | 0::t => units t
  | (i+1)::t => 2^(i+1) + units t

def large (j : ℕ) : List ℕ → ℕ
  | [] => 0
  | 0::t => large j t
  | (i+1)::t => (if j ≤ i+1 then (i+3)*2^(i+1) else 0) + large j t

theorem split_bill (l : List ℕ) : bill l = 14*units l + reward l := by
  induction l with
  | nil => rfl
  | cons i t ih =>
    cases i with
    | zero => exact ih
    | succ i =>
      rw [bill,units,reward,ih]
      ring

theorem bounded_reward (L : ℕ) (l : List ℕ) (h : ∀ i ∈ l, i ≤ L) :
    reward l ≤ L*units l := by
  induction l with
  | nil => simp [reward,units]
  | cons i t ih =>
    have it := ih (fun a ha => h a (List.mem_cons_of_mem _ ha))
    cases i with
    | zero => exact it
    | succ i =>
      rw [reward,units,Nat.mul_add]
      exact Nat.add_le_add (Nat.mul_le_mul_right _ (h _ List.mem_cons_self)) it

theorem minimum (d : ℕ) (l : List ℕ) :
    2*d+12*units l ≤ bill l + 2*debt d l := by
  induction l generalizing d with
  | nil => simp [bill,units,debt]
  | cons i t ih =>
    cases i with
    | zero => exact ih d
    | succ i =>
      let w := (i+3)*2^i
      have ht := ih (max (d-w) w)
      have e : (i+1+14)*2^(i+1) = 12*2^(i+1)+2*w := by
        rw [pow_succ]
        unfold w
        ring
      rw [bill,units,e]
      change 2*d+12*(2^(i+1)+units t) ≤ _ + 2*debt (max (d-w) w) t
      omega

theorem tail (j d : ℕ) (l : List ℕ) (some : 0 < large j l) :
    12*units l + large j l + (j+2)*2^j ≤ bill l + 2*debt d l := by
  induction l generalizing d with
  | nil => simp [large] at some
  | cons i t ih =>
    cases i with
    | zero => exact ih d some
    | succ i =>
      let w := (i+3)*2^i
      let e := max (d-w) w
      have h : (i+3)*2^(i+1) = 2*w := by
        unfold w
        rw [pow_succ]
        ring
      have a : (i+1+14)*2^(i+1) = 12*2^(i+1)+2*w := by rw [← h]; ring
      rw [large,h] at some
      rw [units,bill,large,h,a]
      change _ ≤ _ + 2*debt e t
      by_cases p : 0 < large j t
      · have ht := ih e p
        split <;> omega
      split
      next hji =>
        have p1 : (j+2)*2^j ≤ (i+3)*2^(i+1) :=
          Nat.mul_le_mul (by omega) (Nat.pow_le_pow_right (by decide) hji)
        rw [h] at p1
        have ht := minimum e t
        have ew : w ≤ e := le_max_right _ _
        omega
      next hji => rw [if_neg hji] at some; omega

end Gap

end Joined.Corner
