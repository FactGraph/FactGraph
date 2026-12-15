import Ground
import Growth

/-!
Explicit parameters which make the counting argument sharp. The sufficient
cutoff is deliberately loose. The three tests in Ready also work below it.
-/

open Finset SmallCovers Growth
open scoped Classical
noncomputable section
namespace Exchanges
open Family

variable {α ι : Type} [Fintype α] [DecidableEq α] [Fintype ι] {n b : ℕ}

private theorem many {r : ℕ} (hb : 2 ≤ b) (hr : b < r) :
    r+1-b < r.choose b := by
  have h := Nat.choose_succ_succ (r-1) (b-1)
  simp only [Nat.succ_eq_add_one, Nat.sub_add_cancel (by omega : 1 ≤ b),
    Nat.sub_add_cancel (by omega : 1 ≤ r)] at h
  have low := choose_more (by omega : 1 ≤ b-1) (by omega : b-1 ≤ r-1)
  have pos := Nat.choose_pos (show b ≤ r-1 by omega)
  omega

private theorem decline {r N : ℕ} (hb : 2 ≤ b) (hr : b < r) (lt : r < N)
    (after : (b+1)*(N-r) ≤ N) :
    r+1 + (N-(r+1)) * (r+1).choose b < r + (N-r) * r.choose b := by
  have v : (N-(r+1))*(r+1) < (N-r)*(r+1-b) := by
    have e : N-(r+1)+1 = N-r := by omega
    have h : (N-r)*(r+1-b) + (N-r)*b = (N-(r+1))*(r+1) + (r+1) := by
      rw [← mul_add, Nat.sub_add_cancel (by omega : b ≤ r+1), ← e, add_mul, one_mul]
    rw [add_mul, one_mul, mul_comm b] at after
    omega
  have gap := Nat.mul_le_mul_right (r.choose b) (Nat.succ_le_of_lt v)
  rw [Nat.succ_mul, mul_right_comm (N-(r+1)), mul_assoc (N-(r+1)), Nat.choose_mul_succ_eq,
    ← mul_assoc, mul_right_comm (N-r)] at gap
  have h : ((N-(r+1)) * (r+1).choose b + 1) * (r+1-b) < (N-r) * r.choose b * (r+1-b) := by
    rw [add_mul, one_mul]
    exact lt_of_lt_of_le (Nat.add_lt_add_left (many hb hr) _) gap
  have := Nat.lt_of_mul_lt_mul_right h
  omega

/-- The same choice of core size maximizes both the private count
and the total, including the core. -/
theorem full_peak (hb : 2 ≤ b) (hn : (b+1)^2 ≤ n) (r : ℕ)
    (_ : b ≤ r) (hr : r ≤ n+b) :
    r + (n+b-r) * r.choose b ≤ lower n b := by
  obtain ⟨room,le,val,_⟩ := parameters (show 1 ≤ b by omega) hn
  rcases le_total r (core n b) with left | right
  · apply Nat.add_le_add left
    have t := term (b := b) (show n+b-r ≤ n+b by omega)
    rwa [Nat.sub_sub_self hr] at t
  · induction r, right using Nat.le_induction with
    | base =>
      rw [val, show n+b-core n b = n-core n b+b by omega]
    | succ r ge ih =>
      have num : n+b-r ≤ (n+b)/(b+1) := by unfold core at ge; omega
      exact (decline hb (by omega) hr ((Nat.mul_le_mul_left _ num).trans
        (Nat.mul_div_le _ _))).le.trans (ih (by omega) (by omega))

theorem unique_peak (hb : 2 ≤ b) (hn : (b+1)^2 ≤ n) {r : ℕ} (hr : r ≤ n+b)
    (eq : lower n b ≤ r + (n+b-r) * r.choose b) : r = core n b := by
  have room := (parameters (show 1 ≤ b by omega) hn).1
  rcases lt_trichotomy r (core n b) with h | h | h
  · have t := term (b := b) (show n+b-r ≤ n+b by omega)
    rw [Nat.sub_sub_self hr] at t
    exact ((not_lt_of_ge eq) (Nat.add_lt_add_of_lt_of_le h t)).elim
  · exact h
  · obtain _ | r := r
    · omega
    have num : n+b-r ≤ (n+b)/(b+1) := by unfold core at h; omega
    exact ((not_lt_of_ge eq) ((decline hb (by omega) hr ((Nat.mul_le_mul_left _ num).trans
      (Nat.mul_div_le _ _))).trans_le (full_peak hb hn r (by omega) (by omega)))).elim

private theorem cp (x b : ℕ) : x.choose b ≤ x^b :=
  calc
    _ ≤ b.factorial * x.choose b := Nat.le_mul_of_pos_left _ (Nat.factorial_pos _)
    _ ≤ _ := by rw [← Nat.descFactorial_eq_factorial_mul_choose]; exact Nat.descFactorial_le_pow _ _

def factor (b : ℕ) := 3 * (1 + 2^b)
def allowance (b : ℕ) := 1 + (factor b)^(b+1)*(b+1)*b*(b+1)*scale b
def general (b : ℕ) :=
  (b+1)^2 + (b+1) + 3 * scale b * threshold b (allowance b)

private theorem enough (h : general b ≤ n) : (b+1)^2 ≤ n := by
  unfold general at h
  omega

private theorem ready_large (hb : 2 ≤ b) (hn : general b ≤ n) :
    Ready n b (allowance b) (lower n b) := by
  have start := enough hn
  have big := (parameters (show 1 ≤ b by omega) start).2.2.2
  let d := n-(b+1)
  have high : d^(b+1) ≤ scale b * lower n b :=
    (Nat.le_mul_of_pos_left _ (by positivity : 0 < b^b)).trans big
  have size : 1 ≤ d ∧ n+b ≤ 3*d := by
    dsimp [d]
    have : 3*(b+1) ≤ n := by nlinarith
    omega
  have sc : 0 < scale b := by
    unfold scale
    exact Nat.mul_pos (by positivity) (Nat.factorial_pos _)
  refine ⟨hb, by unfold allowance; omega, full_peak (by omega) start, ?_, ?_⟩
  · let R := threshold b (allowance b)
    let c := 3 * scale b
    have large : c * R ≤ d := by
      dsimp [c,R,d]
      unfold general at hn
      omega
    have lower_power : c ≤ c^b := by
      simpa using Nat.pow_le_pow_right (by dsimp [c]; omega : 1 ≤ c) (show 1 ≤ b by omega)
    apply Nat.le_of_mul_le_mul_left _ sc
    calc
      _ ≤ scale b * ((3*d) * R^b) := Nat.mul_le_mul_left _ (Nat.mul_le_mul size.2 (cp _ _))
      _ = d * (c * R^b) := by unfold c; ring
      _ ≤ d * (c^b * R^b) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ lower_power)
      _ ≤ d * d^b := by rw [← mul_pow]; exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_left large _)
      _ = d^(b+1) := by rw [pow_succ, mul_comm]
      _ ≤ _ := high
  · have width_le : width n b ≤ factor b * d := by
      rw [width, factor, mul_comm 3, mul_assoc]
      exact Nat.mul_le_mul_left _ size.2
    have coef := (cp (width n b) (b+1)).trans (Nat.pow_le_pow_left width_le _)
    rw [mul_pow] at coef
    calc
      _ ≤ (factor b)^(b+1)*d^(b+1)*(b+1)*b*(b+1) :=
        Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ coef))
      _ ≤ (factor b)^(b+1)*(scale b * lower n b)*(b+1)*b*(b+1) :=
        Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _
          (Nat.mul_le_mul_left _ high)))
      _ = lower n b * ((factor b)^(b+1)*(b+1)*b*(b+1)*scale b) := by ring
      _ ≤ _ := Nat.mul_le_mul_left _ (Nat.le_add_left _ _)

/-- With b = 2 we can use the numerical tests directly. -/
theorem two (hn : 40000 ≤ n) : Ready n 2 5100 (lower n 2) := by
  have start : (2+1)^2 ≤ n := by omega
  have h : 4 * (n-3)^3 ≤ 54 * lower n 2 := by
    simpa [scale] using (parameters (by decide : 1 ≤ 2) start).2.2.2
  have calc1 : 54 * ((n+2) * (15302^2)) ≤ 2 * (4*(n-3)^3) := by
    obtain ⟨m,rfl⟩ := Nat.exists_eq_add_of_le hn
    rw [show 40000+m-3 = m+39997 by omega]
    nlinarith [Nat.zero_le (m^2),Nat.zero_le (m^3)]
  have calc2 : 54 * (375 * (n+2)^3) ≤ (4*(n-3)^3) * 5100 := by
    obtain ⟨m,rfl⟩ := Nat.exists_eq_add_of_le hn
    rw [show 40000+m-3 = m+39997 by omega]
    nlinarith [Nat.zero_le (m^2),Nat.zero_le (m^3)]
  refine ⟨le_rfl,by decide,full_peak le_rfl start,?_,?_⟩
  · have aux (x : ℕ) (t : 54 * ((n+2) * (x^2)) ≤ 2 * (4*(n-3)^3)) :
        (n+2) * x.choose 2 ≤ lower n 2 := by
      have z := Nat.descFactorial_le_pow x 2
      rw [Nat.descFactorial_eq_factorial_mul_choose,show Nat.factorial 2 = 2 by decide] at z
      nlinarith [Nat.mul_le_mul_left (n+2) z]
    rw [show threshold 2 5100 = 15302 by decide]
    exact aux _ calc1
  · have z := Nat.descFactorial_le_pow (5*(n+2)) 3
    rw [Nat.descFactorial_eq_factorial_mul_choose] at z
    change 6 * Nat.choose (5*(n+2)) 3 ≤ _ at z
    change Nat.choose (5*(n+2)) 3 * 3 * 2 * 3 ≤ _
    nlinarith

def cutoff (b : ℕ) := if b = 2 then 40000 else general b
def L (b : ℕ) := if b = 2 then 5100 else allowance b

theorem initial (h : cutoff b ≤ n) : (b+1)^2 ≤ n := by
  unfold cutoff at h
  split at h
  · subst b; omega
  · exact enough h

theorem prepared (hb : 2 ≤ b) (hn : cutoff b ≤ n) :
    Ready n b (L b) (lower n b) := by
  unfold cutoff at hn
  unfold L
  split at hn
  · subst b; exact two hn
  · rw [if_neg (by assumption)]
    exact ready_large hb hn

/-- Fixed short side, sufficiently large long side. -/
theorem exact_bound (P : Family α ι n b) (hb : 2 ≤ b) (hn : cutoff b ≤ n) :
    (univ.biUnion P.B ∪ univ.biUnion P.E).card ≤ lower n b :=
  P.ground (prepared hb hn)

end Exchanges
