import JoinedOrder
import SixRate

/-!
The coefficient eighteen holds at every sufficiently large depth. The reverse comparison applies only to the numerical recipe.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

theorem scale {x n : ℕ} (w : Band K M) (xe : x = Nat.log 2 K)
    (hx : 32 ≤ x) (big : n^2 ≤ x) :
    18*K < x*short K M ∧ n*(x+1)*short K M ≤ (18*n+108)*K := by
  let z := Nat.log 2 x
  obtain ⟨p,t,s,-,-⟩ := bit_facts hx (rfl : z = Nat.log 2 x)
  obtain ⟨lo,hi⟩ := denominators w xe (rfl : z = Nat.log 2 x) hx
  have u : n*z ≤ x := by
    rcases le_total n z with h|h
    · nlinarith
    nlinarith
  have y : x*short K M < 36*K := by
    nlinarith only [hi,Nat.mul_le_mul_right (short K M) t,Nat.zero_le (short K M)]
  constructor
  · nlinarith only [lo,Nat.mul_le_mul_right (short K M) p,Nat.zero_le (short K M)]
  nlinarith only [Nat.mul_le_mul_left n hi.le,Nat.mul_le_mul_right (short K M) u,y,
    Nat.zero_le (n*short K M)]

private theorem bits {K : ℕ} (hk : 0 < K) :
    (Nat.log 2 K : ℝ) ≤ logTwo K ∧ logTwo K < (Nat.log 2 K : ℝ)+1 := by
  have pos := Real.log_pos (show (1:ℝ) < 2 by norm_num)
  unfold logTwo
  constructor
  · rw [le_div_iff₀ pos, ← Real.log_pow]
    apply Real.log_le_log (by positivity)
    exact_mod_cast Nat.pow_log_le_self 2 hk.ne'
  · rw [div_lt_iff₀ pos, ← Nat.cast_add_one, ← Real.log_pow]
    apply Real.log_lt_log (by positivity)
    exact_mod_cast Nat.lt_pow_succ_log_self (by decide : 1 < 2) K

private theorem logTwo_nonneg (K : ℕ) : 0 ≤ logTwo K :=
  div_nonneg (Real.log_natCast_nonneg _) (Real.log_pos (by norm_num : (1:ℝ) < 2)).le

theorem scores_rate {C : ℝ} (hc : 18 < C) :
    ∀ᶠ K : ℕ in atTop, ∃ M, Band K M ∧ 18*(K:ℝ) < (short K M : ℝ)*logTwo K ∧
      (short K M : ℝ)*logTwo K ≤ C*K := by
  obtain ⟨n,hn⟩ := exists_nat_gt (108/(C-18))
  have gap := sub_pos.mpr hc
  have pn : 0 < (n:ℝ) := lt_trans (by positivity) hn
  have factor : 18*(n:ℝ)+108 ≤ n*C := by linarith [(div_lt_iff₀ gap).mp hn]
  filter_upwards [eventually_ge_atTop (1536:ℕ),eventually_ge_atTop (2^32 : ℕ),
    eventually_ge_atTop (2^(n^2) : ℕ)] with K big hq h
  obtain ⟨M,w⟩ := find_band big
  have hk : 0 < K := by omega
  obtain ⟨l,u⟩ := scale w rfl (Nat.le_log_of_pow_le (by decide) hq)
    (Nat.le_log_of_pow_le (by decide) h)
  refine ⟨M,w,?_,?_⟩
  · rw [mul_comm (short K M : ℝ)]
    refine lt_of_lt_of_le ?_ (mul_le_mul_of_nonneg_right (bits hk).1
      (Nat.cast_nonneg (short K M)))
    exact_mod_cast l
  apply le_of_mul_le_mul_left _ pn
  calc
    _ = (n:ℝ)*logTwo K*short K M := by ring
    _ ≤ (n:ℝ)*(Nat.log 2 K+1)*short K M := by
      gcongr
      exact (bits hk).2.le
    _ ≤ (18*(n:ℝ)+108)*K := by exact_mod_cast u
    _ ≤ n*C*K := mul_le_mul_of_nonneg_right factor (by positivity)
    _ = n*(C*K) := by ring

/-- The lower bound for the actual geometric problem. -/
theorem joined_rate {C : ℝ} (hc : 18 < C) :
    ∀ᶠ K : ℕ in atTop, (6*K-(needed (K-1):ℝ))*logTwo K ≤ C*K := by
  filter_upwards [scores_rate hc] with K key
  obtain ⟨M,w,-,u⟩ := key
  have le := (three_levels w).2.1
  have m : 6*K ≤ short K M + needed (K-1) := by unfold short; omega
  refine le_trans (mul_le_mul_of_nonneg_right ?_ (logTwo_nonneg _)) u
  apply sub_le_iff_le_add.mpr
  exact_mod_cast m

/-- The same coefficient cannot be improved by choosing different parameters
or repeating a single example. This does not bound the geometric problem above. -/
theorem scores_only (big : 2^32 ≤ K) (l : 0 < L) (p : 2 ≤ b)
    (pa : 0 < a) (sz : K = a*cost L b+r) :
    18*(K:ℝ) < (6*K-(↑(a*Joined.score b L+3*r) : ℝ))*logTwo K := by
  have h : 1536 ≤ K := le_trans (by decide : 1536 ≤ 2^32) big
  obtain ⟨M,w⟩ := find_band h
  have m := optimal (δ := a*loss L b+r) w ⟨L,b,a,r,l,p,pa,sz,rfl⟩
  have lo := (scale w rfl (Nat.le_log_of_pow_le (by decide) big)
    (show 0^2 ≤ Nat.log 2 K by simp)).1
  have sa := sum_six l sz
  have bc : short K M + (a*Joined.score b L+3*r) ≤ 6*K := by unfold short; omega
  calc
    _ < (Nat.log 2 K:ℝ)*short K M := by exact_mod_cast lo
    _ ≤ logTwo K*short K M := mul_le_mul_of_nonneg_right (bits (by omega)).1 (by positivity)
    _ = (short K M : ℝ)*logTwo K := mul_comm _ _
    _ ≤ _ := mul_le_mul_of_nonneg_right (le_sub_iff_add_le.mpr (by exact_mod_cast bc))
      (logTwo_nonneg _)

end Joined
