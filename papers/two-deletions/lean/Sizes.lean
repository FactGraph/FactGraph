import Arithmetic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination

/-!
Sizes and the polynomial estimates used beyond the finite check.
-/

namespace Two
variable {N r d : ℕ}

theorem C_eq (r : ℕ) : C r = r.choose 2 := by
  rw [C, Nat.choose_two_right]

theorem W_eq (hn : 4 ≤ N) :
    W N = p N + (N-p N)*(p N).choose 2 := by
  rw [W, if_neg (by omega : N ≠ 3), Nat.choose_two_right]

theorem lower_eq (hn : 4 ≤ N) : Growth.lower (N-2) 2 = W N := by
  rw [Growth.lower, Growth.core, Growth.floor_max, Nat.sub_add_cancel (by omega : 2 ≤ N), W_eq hn]
  have eq : N - p N = N/3 := by unfold p; omega
  rw [eq]
  rfl

theorem peak (hn : 64 ≤ N) (lo : 2 ≤ r) (hi : r ≤ N) :
    r + (N-r)*C r ≤ W N := by
  have h := Exchanges.full_peak (n := N-2) (b := 2) le_rfl (by omega) r lo (by omega)
  rw [Nat.sub_add_cancel (by omega : 2 ≤ N), lower_eq (by omega)] at h
  rwa [C_eq]

theorem incr (hn : 3 ≤ N) : W (N-1) + 2 ≤ W N := by
  by_cases h : N = 3
  · subst N; decide
  by_cases small : N < 64
  · have ok := small_check (by omega) small
    rw [atSize, Bool.and_eq_true] at ok
    exact of_decide_eq_true ok.1
  have hp : 3 ≤ p (N-1) := by unfold p; omega
  have hh : p (N-1) ≤ N-1 := by unfold p; omega
  have a : 2 ≤ (p (N-1)).choose 2 :=
    le_trans (by decide : 2 ≤ Nat.choose 3 2) (Nat.choose_le_choose _ hp)
  have b := peak (by omega : 64 ≤ N) (by omega : 2 ≤ p (N-1)) (by omega)
  rw [C_eq, show N-p (N-1) = (N-1-p (N-1))+1 by omega, add_mul, one_mul] at b
  rw [W_eq (by omega : 4 ≤ N-1)]
  omega

theorem size_le (hn : 2 ≤ N) : N ≤ W N := by
  induction N, hn using Nat.le_induction with
  | base => decide
  | succ m hm ih =>
    have := incr (show 3 ≤ m+1 by omega)
    rw [Nat.add_sub_cancel] at this
    omega

theorem M_bound {z : ℕ} (h : z ≤ N-4 ∨ 2*z ≤ N-1) : z ≤ M N := by unfold M; omega

theorem posC (h : 2 ≤ r) : 0 < C r := by rw [C_eq]; exact Nat.choose_pos h

theorem posD (h : 3 ≤ r) : 0 < D r := by
  have a : 0 < r-1 := by omega
  have b : 0 < r-2 := by omega
  unfold D
  positivity

theorem monoD {s : ℕ} (h : r ≤ s) : D r ≤ D s :=
  Nat.mul_le_mul (Nat.mul_le_mul h (by omega)) (by omega)

theorem C_dbl (r : ℕ) : 2 * C r = r*(r-1) := by
  rw [C_eq, Nat.choose_two_right]
  rcases Nat.even_or_odd r with h|h
  · obtain ⟨a,ha⟩ := h
    rw [show r = 2*a by omega, mul_assoc, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
  · obtain ⟨a,ha⟩ := h
    rw [show r-1 = 2*a by omega, mul_left_comm, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]

theorem cubic (hn : 64 ≤ N) : N^3 ≤ 15 * W N := by
  have hp : 2*N ≤ 3*p N := by unfold p; omega
  have hq : 2*N-3 ≤ 3*(p N-1) := by omega
  have hs : N-2 ≤ 3*(N-p N) := by unfold p; omega
  have h := Nat.mul_le_mul hs (Nat.mul_le_mul hp hq)
  have e := congrArg (fun x => (N-p N)*x) (C_dbl (p N))
  dsimp at e
  have l : N^3 ≤ 15 * ((N-p N) * C (p N)) := by
    have e1 : N-2+2 = N := by omega
    have e2 : 2*N-3+3 = 2*N := by omega
    have main : 18*N^3 ≤ 5*((N-2)*(2*N*(2*N-3))) := by
      nlinarith [congrArg (fun x => x * (2*N*(2*N-3))) e1,
        congrArg (fun x => x*N*N) e2, congrArg (fun x => x*N) e2,
        Nat.mul_le_mul_right (N*N) hn]
    nlinarith
  rw [W_eq (by omega), ← C_eq]
  omega

end Two
