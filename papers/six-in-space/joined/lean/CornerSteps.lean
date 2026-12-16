import CornerFive

/-!
Recompute the reserve after each pair. A descending selection of levels
j through 1 can fill all multiples of 24 below 24·2^j. The last few
units use three cuts each.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {k Z D j K u b : ℕ}

/-- Cost against five times the depth, ignoring favourable contributions. -/
def penalty : ℕ → ℕ
  | 0 => 46
  | i+1 => penalty i + (24-3*(i+1))*2^(i+1)

/-- Levels are written as on paper. A zero is an empty entry. -/
def bill : List ℕ → ℕ
  | [] => 0
  | 0::t => bill t
  | (i+1)::t => ((i+1)+14)*2^(i+1) + bill t

def reward : List ℕ → ℕ
  | [] => 0
  | 0::t => reward t
  | (i+1)::t => (i+1)*2^(i+1) + reward t

def debt : ℕ → List ℕ → ℕ
  | d, [] => d
  | d, 0::t => debt d t
  | d, (i+1)::t =>
    let w := (i+3)*2^i
    debt (max (d-w) w) t

theorem concatenate (l t : List ℕ) (d : ℕ) :
    bill (l++t) = bill l + bill t ∧ reward (l++t) = reward l + reward t ∧
      debt d (l++t) = debt (debt d l) t := by
  induction l generalizing d with
  | nil => simp [bill,reward,debt]
  | cons x l ih =>
    cases x with
    | zero => exact ih d
    | succ i =>
      let w := (i+3)*2^i
      obtain ⟨b',r',d'⟩ := ih (max (d-w) w)
      rw [List.cons_append,bill,bill,reward,reward,b',r']
      exact ⟨(add_assoc _ _ _).symm,(add_assoc _ _ _).symm,d'⟩

/-- Record the levels themselves, so we can compare the recipe with
the numerical bound even at a depth where the bound fails. -/
theorem digits (wide : 2^j ≤ u) (room : phase u j ≤ D)
    (lo : k+2*D ≤ K) (hi : K < k+2*D+24*2^j) :
    ∃ t : List ℕ, k+bill t+2*debt D t ≤ K ∧
      2*K ≤ 2*(k+2*D)+3*reward t+penalty j := by
  induction j generalizing k D with
  | zero =>
    rw [pow_zero] at hi
    exact ⟨[],by simp only [bill,reward,debt,penalty]; omega⟩
  | succ j ih =>
    rw [gap] at room
    have w := enough wide
    rw [pow_succ] at wide hi
    rw [penalty]
    by_cases low : K < k+2*D+24*2^j
    · obtain ⟨t,ht,rt⟩ := ih (by omega) (by omega) lo low
      exact ⟨t,ht,by omega⟩
    let E := D - Nested.weight (j+1)
    have fit : phase u j ≤ E := by unfold E; omega
    have paid : k+pairK (j+1)+2*E = k+2*D+24*2^j := by
      have f : pairK (j+1) = 12*2^(j+1)+2*Nested.weight (j+1) := rfl
      rw [f,pow_succ]
      unfold E
      omega
    obtain ⟨t,ht,rt⟩ := ih (k:=k+pairK (j+1)) (by omega) fit (by omega) (by omega)
    have de : debt D ((j+1)::t) = debt E t := by
      rw [debt]
      have eq : max (D-(j+3)*2^j) ((j+3)*2^j) = E := by
        rw [← weight_eq]
        exact max_eq_left (w.trans fit)
      exact congrArg (fun a => debt a t) eq
    have fee := Nat.mul_le_mul_right (2^(j+1)) (show
      24 ≤ 3*(j+1)+(24-3*(j+1)) by omega)
    rw [Nat.add_mul,Nat.mul_assoc] at fee
    refine ⟨(j+1)::t,?_,?_⟩
    · rw [bill,de,← pair_depth]
      omega
    · rw [paid] at rt
      rw [reward,pow_succ]
      rw [pow_succ] at fee
      omega

/-- A larger pair before a smaller one never increases the required reserve. -/
theorem swap_debt {x y : ℕ} (h : y ≤ x) (d : ℕ) :
    max (max (d-x) x - y) y ≤ max (max (d-y) y - x) x := by
  omega

theorem install (p : Possible k Z D) (l : List ℕ) :
    Possible (k+bill l) (Z+reward l) (debt D l) := by
  induction l generalizing k Z D with
  | nil => simpa [bill,reward,debt]
  | cons x t ih =>
    cases x with
    | zero => exact ih p
    | succ i =>
      let w := (i+3)*2^i
      have q := next (j:=i) (E:=max (D-w) w) p
        (by rw [weight_eq]; unfold w; omega) (by rw [weight_eq]; exact le_max_right _ _)
      have a := ih q
      rw [pair_depth,pair_gain,Nat.add_assoc k,Nat.add_assoc Z] at a
      exact a

theorem start13 (hb : 2 ≤ b) : Possible (77824*b+32768) (53248*b) 57344 := by
  have q := main_groups hb 12
  rw [show reserve (12+1) = 57344 by decide,mass_thirteen,Nat.mul_comm b] at q
  rw [show 3*expected b (12+1)+sharedN b (12+1) = 77824*b+32768 by
    unfold expected sharedN
    rw [mass_thirteen]
    ring] at q
  exact q

end Joined.Corner
