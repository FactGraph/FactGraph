import SixLimit
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
The logarithmic correction from page 11. We use the bit length of K as an
upper bound on log₂ K, then transfer the two integer estimates to the real logarithm.
-/
open Filter
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

/-- One use of the construction, before adding any copies or leftover points. -/
def score (b L : ℕ) := 3*depthK b L + 3*b*mass L

private theorem depth_eq (b L : ℕ) :
    2*depthK b L = 2^L*((L+14)*b+2*L+4) := by
  unfold depthK weight
  nlinarith only [twice_mass L,congrArg (fun y => b*y) (twice_mass L)]

private theorem score_eq (b L : ℕ) :
    2*score b L + 3*2^L*(14*b+2*L+4) = 12*depthK b L := by
  unfold score
  nlinarith only [depth_eq b L,congrArg (fun y => b*y) (twice_mass L)]

theorem score_repeated {b L a r K : ℕ} (hb : 0 < b) (hL : 0 < L) (ha : 0 < a)
    (size : K = a*depthK b L+r) : a*score b L+r ≤ needed (K-1) := by
  have hk := depth_pos b L
  have big : 0 < K := size.symm ▸ Nat.add_pos_left (Nat.mul_pos ha hk) _
  have eq : K-1+1 = a*(depthK b L-1+1)+r := by
    rw [Nat.sub_add_cancel hk, Nat.sub_add_cancel big, size]
  exact le_trans
    (Nat.add_le_add_right (Nat.mul_le_mul_left a
      (six_finite hb hL (least_needed _).1)) r)
    (propagate (by decide) ha eq (least_needed _) (least_needed _).1)

/-- Any repeated score at size K falls short by at least
42K/(floor(log₂ K)+14), even if the remainder is unconstrained. -/
theorem score_floor {b L a r K : ℕ} (hb : 0 < b) (ha : 0 < a)
    (size : K = a*depthK b L+r) :
    42*K+(Nat.log 2 K+14)*(a*score b L+r) ≤ (Nat.log 2 K+14)*(6*K) := by
  have hp : 2^L ≤ K := calc
    _ ≤ depthK b L := by
      unfold depthK weight
      have := Nat.mul_le_mul_right (2^L) (show 1 ≤ 6*b by omega)
      omega
    _ ≤ K := by rw [size]; exact Nat.le_add_right_of_le (Nat.le_mul_of_pos_left _ ha)
  have h := Nat.le_log_of_pow_le (by decide : 1 < 2) hp
  have single : 42*depthK b L + (L+14)*score b L ≤ (L+14)*(6*depthK b L) := by
    nlinarith only [depth_eq b L, score_eq b L,
      congrArg (fun y => L*y) (score_eq b L),
      Nat.zero_le (2^L*(2*L+4)*L)]
  have light : score b L ≤ 6*depthK b L := by have := score_eq b L; omega
  have grow : 42*depthK b L + (Nat.log 2 K+14)*score b L ≤
      (Nat.log 2 K+14)*(6*depthK b L) := by
    obtain ⟨d,hd⟩ := Nat.exists_eq_add_of_le h
    rw [hd]
    nlinarith only [single, Nat.mul_le_mul_left d light]
  generalize Nat.log 2 K = w at grow ⊢
  rw [size]
  nlinarith only [Nat.mul_le_mul_left a grow, Nat.zero_le (w*r), Nat.zero_le r]

private theorem choose_blocks {L K : ℕ} (ok : depthK 1 L ≤ K) :
    ∃ b r : ℕ, 0 < b ∧ K = depthK b L+r ∧ 2*r < 2^L*(L+14) := by
  let P := fun b => depthK b L ≤ K
  have hk : 1 ≤ K := le_trans (depth_pos 1 L) ok
  let b := Nat.findGreatest P K
  have hb : 1 ≤ b := Nat.le_findGreatest hk (show P 1 from ok)
  have small : depthK b L ≤ K := Nat.findGreatest_spec hk (show P 1 from ok)
  have big : K < depthK (b+1) L := by
    by_contra! le
    have bnd : b+1 ≤ K := le_trans (by
      unfold depthK weight
      have := Nat.mul_le_mul_left (6*(b+1)) (show 1 ≤ 2^L from Nat.two_pow_pos L)
      omega) le
    have r : b+1 ≤ b := Nat.le_findGreatest bnd (show P (b+1) from le)
    omega
  refine ⟨b,K-depthK b L,hb,(Nat.add_sub_of_le small).symm,?_⟩
  have step : 2*depthK (b+1) L = 2*depthK b L+2^L*(L+14) := by
    rw [depth_eq, depth_eq]
    ring
  omega

private theorem cube {t : ℕ} (ht : 10 ≤ t) : t^3 ≤ 2^t := by
  induction t,ht using Nat.le_induction with
  | base => decide
  | succ n hn ih =>
    rw [pow_succ (2:ℕ)]
    nlinarith only [ih,hn, Nat.mul_le_mul_right n hn,
        Nat.mul_le_mul_right (n^2) hn]

private theorem loss {b L K r : ℕ}
    (sz : K = depthK b L+r) (rem : 2*r ≤ 2^L*(L+14)) :
    2*(6*K-(score b L + r)) ≤ 42*2^L*b+2^L*(11*L+82) := by
  have s := score_eq b L
  have : 12*K ≤ 2*(score b L + r) + 42*2^L*b+2^L*(11*L+82) := by
    rw [sz]
    nlinarith only [s,rem, Nat.zero_le ((2:ℕ)^L*b)]
  omega

/-- Rounding the number of groups down to a whole number costs at most
one unit in the final coefficient after multiplying by n. -/
private theorem pay {n L t x K b r : ℕ} (p : 0 < t)
    (lev : L = n*t) (hi : x ≤ (n+2)*t) (lo : 2^L*t^3 ≤ K)
    (room : n*(n+2)*(11*n+82) ≤ t)
    (size : K = depthK b L+r) (rem : 2*r ≤ 2^L*(L+14)) :
    n*x*(6*K-(score b L+r)) ≤ (42*n+85)*K := by
  have base : 2^L*b*L ≤ 2*K := by
    rw [size]
    nlinarith only [depth_eq b L, Nat.zero_le (2^L*b), Nat.zero_le (2^L*L),
      Nat.zero_le ((2:ℕ)^L), Nat.zero_le r]
  have main : n*x*(42*2^L*b) ≤ (42*n+84)*(2*K) := calc
    _ ≤ n*((n+2)*t)*(42*2^L*b) := by gcongr
    _ = (42*n+84)*(2^L*b*L) := by rw [lev]; ring
    _ ≤ _ := Nat.mul_le_mul_left _ base
  have small : n*x*(2^L*(11*L+82)) ≤ K := calc
    _ ≤ n*((n+2)*t)*(2^L*((11*n+82)*t)) := by
      have hh : 11*L+82 ≤ (11*n+82)*t := by rw [lev]; nlinarith
      gcongr
    _ = 2^L*(n*(n+2)*(11*n+82))*t^2 := by ring
    _ ≤ 2^L*t*t^2 := by gcongr
    _ = 2^L*t^3 := by ring
    _ ≤ K := lo
  have h := Nat.mul_le_mul_left (n*x) (loss size rem)
  rw [Nat.mul_add] at h
  rw [← Nat.mul_assoc _ 2, Nat.mul_comm _ 2, Nat.mul_assoc] at h
  have last : (42*n+84)*(2*K) + K ≤ 2*((42*n+85)*K) := by nlinarith
  omega

/-- We use depth K throughout the dyadic band
(n+1)t ≤ floor(log₂ K) < (n+1)(t+1). -/
theorem by_band {n t K : ℕ} (hn : 0 < n) (hk : 0 < K)
    (low : (n+1)*t ≤ Nat.log 2 K)
    (high : Nat.log 2 K < (n+1)*(t+1))
    (ht : 10 ≤ t) (long : n+1 ≤ t)
    (room : n*(n+2)*(11*n+82) ≤ t) :
    ∃ b L r : ℕ, 0 < b ∧ 0 < L ∧ K = depthK b L+r ∧
      n*(Nat.log 2 K+1)*(6*K-(score b L+r)) ≤ (42*n+85)*K := by
  let L := n*t
  have p : 0 < t := by omega
  have pl : 0 < L := Nat.mul_pos hn p
  have hi : Nat.log 2 K+1 ≤ (n+2)*t := by nlinarith
  have lo : 2^L*t^3 ≤ K := calc
    _ ≤ 2^L*2^t := Nat.mul_le_mul_left _ (cube ht)
    _ = 2^((n+1)*t) := by rw [← pow_add]; unfold L; ring_nf
    _ ≤ 2^Nat.log 2 K := Nat.pow_le_pow_right (by decide) low
    _ ≤ K := Nat.pow_log_le_self _ hk.ne'
  have big : (L+14)*1+2*L+4 ≤ t^3 := by
    have : n*t ≤ t*t := Nat.mul_le_mul_right _ (by omega)
    unfold L
    nlinarith [Nat.mul_le_mul_right (t*t) ht]
  have fits : depthK 1 L ≤ K := by
    have e := Nat.mul_le_mul_left (2^L) big
    rw [← depth_eq] at e
    omega
  obtain ⟨b,r,hb,size,rem⟩ := choose_blocks fits
  exact ⟨b,L,r,hb,pl,size,pay p rfl hi lo room size rem.le⟩

/-- For each accuracy parameter n, all large depths have a score whose
shortfall is at most (42 + 85/n)K divided by the bit length. -/
theorem eventual_band {n : ℕ} (hn : 0 < n) :
    ∀ᶠ K : ℕ in atTop, ∃ b L r : ℕ, 0 < b ∧ 0 < L ∧ K = depthK b L+r ∧
      n*(Nat.log 2 K+1)*(6*K-(score b L+r)) ≤ (42*n+85)*K := by
  let T := 10+(n+1)+n*(n+2)*(11*n+82)
  refine eventually_atTop.mpr ⟨2^(T*(n+1)), fun K h => ?_⟩
  have hk : 0 < K := lt_of_lt_of_le (by positivity) h
  let t := Nat.log 2 K/(n+1)
  have a : T ≤ t := (Nat.le_div_iff_mul_le (by omega : 0 < n+1)).mpr
    (Nat.le_log_of_pow_le (by decide : 1 < 2) h)
  have low : (n+1)*t ≤ Nat.log 2 K := Nat.mul_div_le _ _
  have high : Nat.log 2 K < (n+1)*(t+1) := by
    have b := Nat.mod_lt (Nat.log 2 K) (by omega : 0 < n+1)
    have c := Nat.div_add_mod (Nat.log 2 K) (n+1)
    rw [Nat.mul_add, Nat.mul_one]
    unfold t
    omega
  unfold T at a
  exact by_band hn hk low high (by omega) (by omega) (by omega)

/-- Real log to base two. -/
def logTwo (K : ℕ) : ℝ := Real.log K / Real.log 2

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

/-- For any replacement C for the coefficient 42 with C > 42, the finite
construction with a remainder works at every sufficiently large depth. -/
theorem scores_near {C : ℝ} (hc : 42 < C) :
    ∀ᶠ K : ℕ in atTop, ∃ b L r : ℕ, 0 < b ∧ 0 < L ∧ K = depthK b L+r ∧
      (6*K-(↑(score b L+r) : ℝ))*logTwo K ≤ C*K := by
  obtain ⟨n,hn⟩ := exists_nat_gt (85/(C-42))
  have gap := sub_pos.mpr hc
  have real_n : 0 < (n:ℝ) := lt_trans (by positivity) hn
  have hn' : 0 < n := by exact_mod_cast real_n
  have factor : 42*(n:ℝ)+85 ≤ n*C := by linarith [(div_lt_iff₀ gap).mp hn]
  filter_upwards [eventual_band hn',eventually_gt_atTop (0:ℕ)] with K band hk
  obtain ⟨b,L,r,hb,hl,eq,h⟩ := band
  refine ⟨b,L,r,hb,hl,eq,?_⟩
  have light : score b L ≤ 6*depthK b L := by have := score_eq b L; omega
  have le : score b L+r ≤ 6*K := by omega
  have em : 0 ≤ (6*K-(↑(score b L+r) : ℝ)) := sub_nonneg.mpr (by exact_mod_cast le)
  have cast : (n:ℝ)*(Nat.log 2 K+1)*(6*K-(↑(score b L+r) : ℝ)) ≤ (42*n+85)*K := by
    exact_mod_cast h
  apply le_of_mul_le_mul_left _ real_n
  calc
    _ = (n:ℝ)*logTwo K*(6*K-(↑(score b L+r) : ℝ)) := by ring
    _ ≤ (n:ℝ)*(Nat.log 2 K+1)*(6*K-(↑(score b L+r) : ℝ)) := by
      gcongr
      exact (bits hk).2.le
    _ ≤ (42*(n:ℝ)+85)*K := cast
    _ ≤ n*C*K := mul_le_mul_of_nonneg_right factor (by positivity)
    _ = n*(C*K) := by ring

/-- The approach rate of the lower bound, with K one greater than the
number of allowed deletions. -/
theorem six_rate {C : ℝ} (hc : 42 < C) :
    ∀ᶠ K : ℕ in atTop, (6*K-(needed (K-1):ℝ))*logTwo K ≤ C*K := by
  filter_upwards [scores_near hc] with K h
  obtain ⟨b,L,r,hb,hL,eq,h⟩ := h
  have e := score_repeated hb hL (by decide : 0 < 1) (r:=r) (K:=K) (by simpa using eq)
  rw [one_mul] at e
  refine le_trans (mul_le_mul_of_nonneg_right (sub_le_sub_left ?_ _) (logTwo_nonneg _)) h
  exact_mod_cast e

/-- No choice of the parameters or the number of copies can make the
coefficient of the deficit for these scores less than 42 in the limit. -/
theorem rate_barrier {b L a r K : ℕ} (hb : 0 < b) (ha : 0 < a)
    (size : K = a*depthK b L+r) :
    42*(K:ℝ) ≤ (6*K-(↑(a*score b L+r) : ℝ))*(logTwo K+14) := by
  have hk : 0 < K := size.symm ▸ Nat.add_pos_left (Nat.mul_pos ha (depth_pos _ _)) _
  have h := score_floor hb ha size
  have nat : a*score b L+r ≤ 6*K := by
    apply Nat.le_of_mul_le_mul_left _ (show 0 < Nat.log 2 K+14 by omega)
    omega
  have em : 0 ≤ 6*K-(↑(a*score b L+r) : ℝ) := sub_nonneg.mpr (by exact_mod_cast nat)
  calc
    _ ≤ (6*K-(↑(a*score b L+r) : ℝ))*((Nat.log 2 K:ℝ)+14) := by
      have f : 42*(K:ℝ)+((Nat.log 2 K:ℝ)+14)*↑(a*score b L+r) ≤
          ((Nat.log 2 K:ℝ)+14)*(6*K) := by exact_mod_cast h
      linarith
    _ ≤ _ := mul_le_mul_of_nonneg_left (add_le_add_right (bits hk).1 _) em

/-- Unlike six_rate, this is about the numerical recipe alone. -/
theorem scores_far {C : ℝ} (hc : C < 42) :
    ∀ᶠ K : ℕ in atTop, ∀ b L a r : ℕ, 0 < b → 0 < a → K = a*depthK b L+r →
      C*K < (6*K-(↑(a*score b L+r) : ℝ))*logTwo K := by
  obtain ⟨n,hn⟩ := exists_nat_gt (14*C/(42-C))
  have pos : 0 < 42-C := sub_pos.mpr hc
  refine eventually_atTop.mpr ⟨2^n,fun K hi b L a r hb ha hk => ?_⟩
  have kpos : 0 < K := lt_of_lt_of_le (by positivity) hi
  have bound : (n:ℝ) ≤ logTwo K :=
    le_trans (by exact_mod_cast Nat.le_log_of_pow_le (by decide : 1 < 2) hi) (bits kpos).1
  have gap := (div_lt_iff₀ pos).mp (hn.trans_le bound)
  have m : C*(logTwo K+14) < 42*logTwo K := by linarith
  have l := logTwo_nonneg K
  apply lt_of_mul_lt_mul_right _ (show 0 ≤ logTwo K+14 by positivity)
  calc
    _ = C*(logTwo K+14)*K := by ring
    _ < 42*logTwo K*K := mul_lt_mul_of_pos_right m (by exact_mod_cast kpos)
    _ = 42*(K:ℝ)*logTwo K := by ring
    _ ≤ (6*K-(↑(a*score b L+r) : ℝ))*(logTwo K+14)*logTwo K :=
      mul_le_mul_of_nonneg_right (rate_barrier hb ha hk) l
    _ = _ := by ring

end Nested
