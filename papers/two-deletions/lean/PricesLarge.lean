import Prices

/-!
For N at least 64 the same price pays for a gap at either endpoint.
The estimates here use only integer inequalities until the last division.
-/

noncomputable section
namespace Two
variable {N r a : ℕ}

private theorem chord {u q x c A B L : ℕ}
    (gt : u < q) (lo : u ≤ x) (hi : x ≤ q)
    (left : L*(c+u)^3 + A ≤ u*B)
    (right : L*(c+q)^3 + A ≤ q*B) :
    L*(c+x)^3 + A ≤ x*B := by
  obtain ⟨s,rfl⟩ := Nat.exists_eq_add_of_le lo
  obtain ⟨t,rfl⟩ := Nat.exists_eq_add_of_le hi
  apply Nat.le_of_mul_le_mul_left _ (show 0 < s+t by omega)
  have h := Nat.add_le_add (Nat.mul_le_mul_left t left) (Nat.mul_le_mul_left s right)
  have pad : 0 ≤ L*s*t*(s+t)*(3*c+u+(u+s)+(u+s+t)) := by positivity
  linarith only [h,pad]

private theorem common_size (hn : 64 ≤ N) (hr : 17 ≤ r) (ha : 1 ≤ a) (hi : a < N) :
    D (N+a-2) ≤ a * (r-1) * W N := by
  have h : (N-2+a)^3 ≤ a*N^3 := by
    rw [← one_mul ((N-2+a)^3), ← Nat.add_zero (1 * (N-2+a)^3)]
    apply chord (show 1 < N by omega) ha hi.le
    · simpa using Nat.pow_le_pow_left (show N-2+1 ≤ N by omega) 3
    · have s := Nat.pow_le_pow_left (show N-2+N ≤ 2*N by omega) 3
      nlinarith only [s, Nat.mul_le_mul_right (N^3) (show 8 ≤ N by omega)]
  have low : D (N+a-2) ≤ (N-2+a)^3 := by
    unfold D
    rw [pow_succ, pow_two]
    exact Nat.mul_le_mul (Nat.mul_le_mul (by omega) (by omega)) (by omega)
  calc
    _ ≤ a*N^3 := low.trans h
    _ ≤ a*(15*W N) := Nat.mul_le_mul_left _ (cubic hn)
    _ ≤ _ := by rw [←mul_assoc]; exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (by omega))

private theorem single_size (hn : 64 ≤ N) (hr : 17 ≤ r) (hi : r < N) :
    D (r+M N) ≤ (r-1)*2*W N := by
  have h : 15*(N+r)^3 + 2*N^3 ≤ r*(2*N^3) := by
    apply chord (show 17 < N by omega) hr hi.le
    · have s := Nat.pow_le_pow_left (show 64*(N+17) ≤ 81*N by omega) 3
      nlinarith only [s, show 0 ≤ N^3 by positivity]
    · nlinarith only [Nat.mul_le_mul_right (N^3) hn, show 0 ≤ N^3 by positivity]
  have eq : (r-1+1)*(2*N^3) = r*(2*N^3) := by rw [Nat.sub_add_cancel (by omega : 1 ≤ r)]
  have le : 15*(N+r)^3 ≤ (r-1)*2*N^3 := by linarith only [h,eq]
  have low : D (r+M N) ≤ (N+r)^3 := by
    unfold D M
    rw [pow_succ, pow_two]
    exact Nat.mul_le_mul (Nat.mul_le_mul (by omega) (by omega)) (by omega)
  apply low.trans
  have := le.trans (Nat.mul_le_mul_left _ (cubic hn))
  linarith only [this]

private theorem buys_gap (hn : 64 ≤ N) (hr : 17 ≤ r) (hi : r < N)
    (ha : 1 ≤ a) (lt : a < r) :
    1 ≤ (W N : ℝ) * a * ((r-1 : ℕ) : ℝ) * pay N r a := by
  have h1 := common_size hn hr ha (lt.trans hi)
  have h2 := (single_size hn hr hi).trans
    (Nat.le_mul_of_pos_left ((r-1)*2*W N) ha)
  unfold pay H
  rcases le_total (1/(D (N+a-2) : ℝ)) (2 * (1/(D (r+M N) : ℝ))) with l|l
  · rw [min_eq_left l, ← mul_div_assoc, one_le_div (by exact_mod_cast posD (by omega : 3 ≤ N+a-2))]
    rw [mul_one, mul_comm (W N : ℝ) _,mul_right_comm]
    exact_mod_cast h1
  · rw [min_eq_right l, ←mul_assoc, ←mul_div_assoc,
      one_le_div (by exact_mod_cast posD (by omega : 3 ≤ r+M N))]
    rw [mul_one]
    have h3 : D (r+M N) ≤ W N * a * (r-1) * 2 := by nlinarith only [h2]
    exact_mod_cast h3

theorem pay_nn (N r a : ℕ) : 0 ≤ pay N r a := by
  unfold pay H
  exact le_min (by positivity) (by positivity)

private theorem short (hn : 64 ≤ N) (hr : 3 ≤ r) (le : r ≤ 16) (ha : 1 ≤ a) :
    ((N-r : ℕ) : ℝ) + 2 * share a ≤ (W N : ℝ)*win r := by
  have a1 : 1 ≤ (a : ℝ) := by exact_mod_cast ha
  have a2 : share a ≤ 1 := by exact one_div_le_one_div_of_le zero_lt_one a1 |>.trans (by norm_num)
  have small : N*C r ≤ W N := by
    have low : C r ≤ 120 := by
      rw [C_eq]
      exact (Nat.choose_le_choose 2 le).trans (by decide : Nat.choose 16 2 ≤ 120)
    have h := Nat.mul_le_mul_left N (Nat.pow_le_pow_left hn 2)
    nlinarith only [cubic hn,h,Nat.mul_le_mul_left N low]
  have f : ((N-r : ℕ) : ℝ) + 2 ≤ N := by exact_mod_cast (show N-r+2 ≤ N by omega)
  refine le_trans (b := (N : ℝ)) (by linarith) ?_
  rw [win, ←mul_div_assoc, mul_one, le_div_iff₀ (by exact_mod_cast posC (by omega : 2 ≤ r))]
  exact_mod_cast small

private theorem long (hn : 64 ≤ N) (hr : 17 ≤ r) (hi : r < N) (ha : 1 ≤ a) (lt : a < r) :
    ((N-r : ℕ) : ℝ) + 2*share a ≤
      (W N : ℝ)*(win r + 2*((r-1-a : ℕ) : ℝ)*pay N r a) := by
  have c := posC (show 2 ≤ r by omega)
  have h : ((N-r : ℕ) : ℝ)+r*win r ≤ (W N : ℝ)*win r := by
    have x : (r : ℝ)+(N-r : ℕ)* (C r : ℝ) ≤ W N := by
      exact_mod_cast peak hn (by omega) hi.le
    unfold win
    field_simp
    linarith only [x]
  have f : (r : ℝ)*win r*((r-1 : ℕ) : ℝ) = 2 := by
    have x : 2*(C r : ℝ) = (r : ℝ)*(r-1 : ℕ) := by exact_mod_cast C_dbl r
    unfold win
    field_simp
    linarith only [x]
  have g := buys_gap hn hr hi ha lt
  have s : (a : ℝ) * share a = 1 := by unfold share; field_simp
  have sub : ((r-1-a : ℕ) : ℝ)+a = (r-1 : ℕ) := by
    exact_mod_cast Nat.sub_add_cancel (by omega : a ≤ r-1)
  have f1 : 2*share a ≤ (r : ℝ)*win r + (W N : ℝ)*2*((r-1-a : ℕ) : ℝ)*pay N r a := by
    have positive : 0 < (a : ℝ) * ((r-1 : ℕ) : ℝ) := by
      have : 0 < r-1 := by omega
      positivity
    apply le_of_mul_le_mul_right _ positive
    linarith only [mul_le_mul_of_nonneg_right g (Nat.cast_nonneg (α := ℝ) (r-1-a)),
      congrArg (fun x => x * (a : ℝ)) f, congrArg (fun x => x*((r-1 : ℕ) : ℝ)) s, sub]
  linarith only [h,f1]

theorem large_side (hn : 64 ≤ N) (hr : 3 ≤ r) (hi : r < N) (ha : 1 ≤ a) (lt : a < r) :
    Side N r a := by
  have pos : 0 < win r := by
    have := posC (show 2 ≤ r by omega)
    unfold win
    positivity
  have nn := mul_nonneg (show 0 ≤ 2*((r-1-a : ℕ) : ℝ) by positivity) (pay_nn N r a)
  unfold Side
  apply lt_of_le_of_lt _ (mul_lt_mul_of_pos_right
    (show (W N : ℝ) < T N by unfold T; push_cast; linarith) (add_pos_of_pos_of_nonneg pos nn))
  rcases le_or_gt r 16 with small|big
  · exact (short hn hr small ha).trans (mul_le_mul_of_nonneg_left (le_add_of_nonneg_right nn)
      (Nat.cast_nonneg _))
  exact long hn big hi ha lt

end Two
