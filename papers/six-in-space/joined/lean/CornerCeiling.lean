import CornerOrder

/-!
A numerical relaxation of the scores. Its upper bound applies even
when the final units earn four cuts each. This is not a bound on needed.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L x z K P r Q : ℕ}

/-- Q measures the contribution of the groups beyond three cuts per unit.
The relaxation gives all groups the efficiency of the largest level. -/
structure Budget (K P L Q r : ℕ) : Prop where
  pos : 0 < L
  size : (L+6)*Q + L*(8*H L+r) ≤ L*K
  price : P ≤ 3*K+3*Q+r

theorem allowed {A S : ℕ} (p : 0 < L) (sum : K = 6*A+Q+S+r)
    (rate : Q ≤ L*A) (ends : 8*H L ≤ S) (price : P ≤ 3*K+3*Q+r) :
    Budget K P L Q r := by
  refine ⟨p,?_,price⟩
  rw [sum]
  nlinarith only [rate,Nat.mul_le_mul_left L ends]

theorem Budget.small (p : Budget K P L Q r) (h : L ≤ 3) : P ≤ 4*K := by
  have a : 3*Q+r ≤ K := by
    apply Nat.le_of_mul_le_mul_left _ p.pos
    nlinarith only [p.size,Nat.mul_le_mul_right Q h,Nat.zero_le (L*H L)]
  have := p.price
  omega

theorem Budget.lower (p : Budget K P L Q r) (h : 3 ≤ L) :
    (L+6)*P+18*K+24*L*H L ≤ (L+6)*(6*K) := by
  nlinarith only [p.size,Nat.mul_le_mul_left (L+6) p.price,Nat.mul_le_mul_right r h]

private theorem square_gap {a b d : ℕ} (gap : b+d ≤ a) :
    2*a*b + d^2 ≤ a^2+b^2 := by
  obtain ⟨t,rfl⟩ := Nat.exists_eq_add_of_le gap
  nlinarith only [Nat.zero_le (t*d),Nat.zero_le (t^2)]

private theorem scaled {m n : ℕ} (lo : 2^z ≤ x) (hi : K < 2^(x+1))
    (p : 0 < L) (big : x+2+m ≤ L+2*z+n) :
    2^m*K ≤ 2^n*(x^2*H L) := calc
  _ ≤ 2^m*2^(x+1) := Nat.mul_le_mul_left _ hi.le
  _ ≤ 2^n*((2^z)^2*H L) := by
    rw [H,← pow_mul,← pow_add,← pow_add,← pow_add]
    apply Nat.pow_le_pow_right (by decide)
    omega
  _ ≤ _ := Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ (Nat.pow_le_pow_left lo _))

/-- The loss bound on every price in the relaxed class. -/
theorem ceiling (p : Budget K P L Q r) (xe : x = Nat.log 2 K)
    (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    x^2*P + (18*x+36*z)*K ≤ x^2*(6*K) + 123*K := by
  obtain ⟨z5,six,_,lo,_⟩ := bit_facts hx ze
  rcases le_or_gt L 3 with small|large
  · have num : 18*x+36*z ≤ 2*x^2 := by nlinarith
    nlinarith only [Nat.mul_le_mul_left (x^2) (p.small small),
      Nat.mul_le_mul_right K num,Nat.zero_le K]
  have square : (L+6)*(2*x) ≤ x^2+(L+6)^2 := by
    have sq := sq_nonneg ((x:ℤ)-(L+6:ℕ))
    zify
    push_cast at *
    nlinarith only [sq]
  have base := Nat.mul_le_mul_left (x^2) (p.lower large.le)
  have hi : K < 2^(x+1) := by rw [xe]; exact Nat.lt_pow_succ_log_self (by decide) _
  apply Nat.le_of_mul_le_mul_left _ (show 0 < L+6 by omega)
  rcases le_or_gt (L+2*z) x with early|later
  · nlinarith only [base,Nat.mul_le_mul_right K square,Nat.mul_le_mul_right ((L+6)*K) early,
      Nat.zero_le (x^2*L*H L),Nat.zero_le ((L+6)*K)]
  have tall : 18 ≤ L := by omega
  rcases le_or_gt (L+2*z) (x+1) with a|a
  · have t := scaled (m:=0) (n:=1) lo hi p.pos (by omega)
    nlinarith only [base,Nat.mul_le_mul_right K square,Nat.mul_le_mul_right ((L+6)*K) a,
      Nat.mul_le_mul_left L t,Nat.mul_le_mul_right K tall,Nat.zero_le K]
  rcases le_or_gt (L+2*z) (x+2) with b|b
  · have t := scaled (m:=0) (n:=0) lo hi p.pos (by omega)
    have s := square_gap (show L+6+2 ≤ x by omega)
    nlinarith only [base,Nat.mul_le_mul_right K s,Nat.mul_le_mul_right ((L+6)*K) b,
      Nat.mul_le_mul_left L t,Nat.mul_le_mul_right K tall]
  rcases le_or_gt (L+2*z) (x+3) with c|c
  · have t := scaled (m:=1) (n:=0) lo hi p.pos (by omega)
    have s := square_gap (show L+6+1 ≤ x by omega)
    nlinarith only [base,Nat.mul_le_mul_right K s,Nat.mul_le_mul_right ((L+6)*K) c,
      Nat.mul_le_mul_left L t,Nat.mul_le_mul_right K (show 24 ≤ L by omega)]
  obtain ⟨i,eq⟩ := Nat.exists_eq_add_of_le (show x+4 ≤ L+2*z by omega)
  have t : (i+4)*K ≤ x^2*H L := by
    have y := scaled (m:=i+2) (n:=0) lo hi p.pos (by omega)
    rw [pow_zero,one_mul,pow_add] at y
    exact (Nat.mul_le_mul_right _ (show i+4 ≤ 2^i*2^2 by
      have := Nat.lt_two_pow_self (n:=i)
      omega)).trans y
  nlinarith only [base,Nat.mul_le_mul_right K square,
    congrArg (fun v => (L+6)*v*K) eq,Nat.mul_le_mul_left (L+6) t,
    Nat.mul_le_mul_right (x^2*H L) tall,Nat.zero_le ((L+6)*K)]

theorem worst_integer :
    ∃ K P L Q r x z, Budget K P L Q r ∧ x = Nat.log 2 K ∧
      z = Nat.log 2 x ∧ 32 ≤ x ∧
      x^2*(6*K)+122*K < x^2*P+(18*x+36*z)*K := by
  refine ⟨8589934588,46227183264,25,6819126500,0,32,5,?_,?_,?_,?_,?_⟩
  · exact allowed (A:=272765060) (S:=134217728) (by decide) (by decide)
      (by decide) (by decide) (by decide)
  · exact (Nat.log_eq_of_pow_le_of_lt_pow (by decide) (by decide)).symm
  · exact (Nat.log_eq_of_pow_le_of_lt_pow (by decide) (by decide)).symm
  all_goals decide

end Joined.Corner
