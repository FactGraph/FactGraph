import Blocks
import Hemisphere
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Growth of the largest minimal positive (b+1)-spanning set in dimension n.
Use integer inequalities throughout, including the error term.
-/

open Finset Directions SmallCovers

namespace Growth

def scale (b : ℕ) := (b+1)^(b+1) * b.factorial

private theorem tangent (m u v : ℕ) :
    (m+1) * u^m * v ≤ v^(m+1) + m * u^(m+1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    have h : u * v^(m+1) + v * u^(m+1) ≤ u * u^(m+1) + v * v^(m+1) := by
      rcases le_total u v with uv | vu
      · nlinarith [Nat.pow_le_pow_left uv (m+1)]
      · nlinarith [Nat.pow_le_pow_left vu (m+1)]
    have hh := Nat.mul_le_mul_left u ih
    simp only [pow_succ] at h hh ⊢
    nlinarith

private theorem optimum {b : ℕ} (hb : 1 ≤ b) (x p : ℕ) :
    (b+1)^(b+1) * x * p^b ≤ b^b * (x+p)^(b+1) := by
  have h := tangent b ((b+1)*p) (b*(x+p))
  apply Nat.le_of_mul_le_mul_left _ (show 0 < b from hb)
  simp only [mul_pow, pow_succ] at h ⊢
  nlinarith

theorem peak {b : ℕ} (hb : 1 ≤ b) (N : ℕ) :
    scale b * bound N b ≤ b^b * N^(b+1) := by
  obtain ⟨x, mem, eq⟩ := exists_mem_eq_sup (range (N+1))
    ⟨0, mem_range.mpr (by omega)⟩ (fun x => x * (N-x).choose b)
  have le : x ≤ N := Nat.le_of_lt_succ (mem_range.mp mem)
  rw [bound, eq]
  calc
    _ = (b+1)^(b+1) * x * (N-x).descFactorial b := by
      rw [scale, Nat.descFactorial_eq_factorial_mul_choose]
      ring
    _ ≤ (b+1)^(b+1) * x * (N-x)^b :=
      Nat.mul_le_mul_left _ (Nat.descFactorial_le_pow _ _)
    _ ≤ _ := by simpa only [Nat.add_sub_of_le le] using optimum hb x (N-x)

private theorem volume {b n p : ℕ}
    (hi : b * (n-(b+1)) ≤ (b+1) * (p-b)) (lo : n ≤ (b+1) * (n-p+b)) :
    b^b * (n-(b+1))^(b+1) ≤ scale b * (p + (n-p+b) * p.choose b) := by
  have h : (b * (n-(b+1)))^b ≤ (b+1)^b * p.descFactorial b := by
    refine (Nat.pow_le_pow_left hi b).trans ?_
    rw [mul_pow]
    exact Nat.mul_le_mul_left _ ((Nat.pow_le_pow_left (by omega : p-b ≤ p+1-b) b).trans
      (Nat.pow_sub_le_descFactorial p b))
  calc
    _ = (n-(b+1)) * (b * (n-(b+1)))^b := by rw [mul_pow, pow_succ]; ring
    _ ≤ ((b+1) * (n-p+b)) * ((b+1)^b * p.descFactorial b) :=
      Nat.mul_le_mul ((Nat.sub_le _ _).trans lo) h
    _ = scale b * ((n-p+b) * p.choose b) := by
      rw [scale, Nat.descFactorial_eq_factorial_mul_choose, pow_succ]
      ring
    _ ≤ _ := Nat.mul_le_mul_left _ (Nat.le_add_left _ _)

private theorem shift (x a b : ℕ) :
    (x+a)^(b+1) ≤ x^(b+1) + (b+1)*a*(x+a)^b := by
  have h := tangent b (x+a) x
  simp only [pow_succ] at h ⊢
  nlinarith

private theorem upper_error {b n : ℕ} (hb : 1 ≤ b) (hn : 1 ≤ n) :
    scale b * (bound (n+2*b) b + 2*n*(b+1)) ≤ b^b * n^(b+1) +
      (b^b * (b+1) * (2*b) * (1+2*b)^b + scale b * 2 * (b+1)) * n^b := by
  have size : n + 2*b ≤ (1+2*b)*n := by nlinarith
  have h : (n+2*b)^b ≤ (1+2*b)^b * n^b := by
    rw [← mul_pow]
    exact Nat.pow_le_pow_left size _
  have L : n ≤ n^b := by simpa using Nat.pow_le_pow_right hn hb
  calc
    _ ≤ b^b * (n+2*b)^(b+1) + scale b * (2*n*(b+1)) := by
      rw [mul_add]
      exact Nat.add_le_add_right (peak hb _) _
    _ ≤ b^b * (n^(b+1) + (b+1)*(2*b)*(n+2*b)^b) + scale b * (2*n*(b+1)) :=
      Nat.add_le_add_right (Nat.mul_le_mul_left _ (shift _ _ _)) _
    _ ≤ b^b * (n^(b+1) + (b+1)*(2*b)*((1+2*b)^b*n^b)) + scale b * (2*n^b*(b+1)) :=
      Nat.add_le_add (Nat.mul_le_mul_left _ (Nat.add_le_add_left (Nat.mul_le_mul_left _ h) _))
        (Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ L)))
    _ = _ := by ring

/-- Exact location of an integer maximum. Consecutive terms are ordered
according to whether (b+1)·(x+1) is at most N+1. -/
private theorem adjacent {x N b : ℕ} (hx : x < N) :
    ((b+1)*(x+1) ≤ N+1 → x * (N-x).choose b ≤ (x+1) * (N-(x+1)).choose b) ∧
    (N+1 ≤ (b+1)*(x+1) → (x+1) * (N-(x+1)).choose b ≤ x * (N-x).choose b) := by
  let p := N-(x+1)
  have hp : p + 1 = N-x := by unfold p; omega
  have sum : N+1 = (p+1) + x + 1 := by omega
  have eq := Nat.choose_mul_succ_eq p b
  have q : 0 < p+1 := by omega
  rw [←hp]
  change (_ → _ ≤ (x+1)*p.choose b) ∧ (_ → (x+1)*p.choose b ≤ _)
  have al : (x+1)*p.choose b*(p+1) = ((x+1)*(p+1-b))*(p+1).choose b := by
    rw [mul_assoc, eq]
    ring
  constructor
  · intro low
    have coef : x*(p+1) ≤ (x+1)*(p+1-b) := by
      have : b ≤ p+1 := by nlinarith
      nlinarith [Nat.sub_add_cancel this]
    apply Nat.le_of_mul_le_mul_right _ q
    rw [al, mul_right_comm x]
    exact Nat.mul_le_mul_right _ coef
  · intro hi
    have coef : (x+1)*(p+1-b) ≤ x*(p+1) := by
      rcases le_total b (p+1) with h | h
      · nlinarith [Nat.sub_add_cancel h]
      · simp [Nat.sub_eq_zero_of_le h]
    apply Nat.le_of_mul_le_mul_right _ q
    rw [al, mul_right_comm x]
    exact Nat.mul_le_mul_right _ coef

theorem floor_max (N b : ℕ) :
    bound N b = N/(b+1) * (N-N/(b+1)).choose b := by
  let s := N/(b+1)
  have le : s ≤ N := Nat.div_le_self _ _
  have l : (b+1)*s ≤ N := Nat.mul_div_le _ _
  have r : N+1 ≤ (b+1)*(s+1) := by
    have h : N % (b+1) + (b+1)*s = N := Nat.mod_add_div _ _
    have rem := Nat.mod_lt N (by omega : 0 < b+1)
    rw [mul_add, mul_one]
    omega
  let f := fun x : ℕ => x * (N-x).choose b
  apply le_antisymm _ (term le)
  unfold bound
  apply Finset.sup_le
  intro x hx
  have leN := Nat.le_of_lt_succ (mem_range.mp hx)
  clear hx
  change f x ≤ f s
  rcases le_total x s with left | right
  · have cl : ∀ t : ℕ, t ≤ s → x ≤ t → f x ≤ f t := by
      intro t lt ge
      induction t, ge using Nat.le_induction with
      | base => exact le_rfl
      | succ u _ ih =>
        exact (ih (by omega)).trans ((adjacent (b := b) (x := u) (N := N)
          (by omega)).1 ((Nat.mul_le_mul_left (b+1) lt).trans (by omega)))
    exact cl s le_rfl left
  · induction x, right using Nat.le_induction with
    | base => exact le_rfl
    | succ u ge ih =>
      have st := (adjacent (b := b) (x := u) (N := N) (by omega)).2
        (r.trans (Nat.mul_le_mul_left (b+1) (by omega)))
      exact st.trans (ih (by omega))

/-- A finite lower bound, optimized for the private vectors. -/
def core (n b : ℕ) := n+b - (n+b)/(b+1)
def lower (n b : ℕ) := core n b + bound (n+b) b
def high (n b : ℕ) := bound (n+2*b) b + 2*n*(b+1)

theorem parameters {b n : ℕ} (hb : 1 ≤ b) (hn : (b+1)^2 ≤ n) :
    b+2 ≤ core n b ∧ core n b ≤ n ∧
    lower n b = core n b + (n-core n b+b)*(core n b).choose b ∧
    b^b * (n-(b+1))^(b+1) ≤ scale b * lower n b := by
  let s := (n+b)/(b+1)
  let p := core n b
  have sum : p + s = n+b := Nat.sub_add_cancel (Nat.div_le_self _ _)
  have low : n ≤ (b+1)*s := by
    have r : (n+b)%(b+1) + (b+1)*s = n+b := Nat.mod_add_div _ _
    have m := Nat.mod_lt (n+b) (by omega : b+1 > 0)
    omega
  have hi : (b+1)*s ≤ n+b := Nat.mul_div_le _ _
  have ready : b+1 ≤ s := Nat.le_of_mul_le_mul_left
    ((show (b+1)*(b+1) ≤ n from by simpa only [pow_two] using hn).trans low) (by omega)
  have sn : s+2 ≤ n := by nlinarith
  have room : b+2 ≤ p := by omega
  have le : p ≤ n := by omega
  have eq : n-p+b = s := by omega
  have form : lower n b = p + (n-p+b)*p.choose b := by
    rw [eq, lower, floor_max]
    rfl
  refine ⟨room,le,form,?_⟩
  rw [form]
  apply volume
  · have hp := Nat.sub_add_cancel (show b ≤ p from by omega)
    have h := Nat.sub_add_cancel (show b+1 ≤ n from by omega)
    nlinarith
  · rwa [eq]

theorem example_lower {b n : ℕ} (hb : 1 ≤ b) (hn : (b+1)^2 ≤ n) :
    ∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧ D.card = lower n b := by
  obtain ⟨hp,le,eq,_⟩ := parameters hb hn
  obtain ⟨D,card,h⟩ := Blocks.construction (k := b+1) (by omega) hp le
  exact ⟨D,h,by rw [eq,card,Nat.add_sub_cancel]⟩

/-- One explicit constant suffices for every integer in the finite interval. -/
theorem squeeze {b : ℕ} (hb : 1 ≤ b) :
    ∃ A : ℕ, ∀ n : ℕ, (b+1)^2 ≤ n → ∀ m : ℕ, lower n b ≤ m → m ≤ high n b →
        b^b * n^(b+1) ≤ scale b * m + A * n^b ∧
        scale b * m ≤ b^b * n^(b+1) + A * n^b := by
  let L := b^b * (b+1) * (b+1)
  let R := b^b * (b+1) * (2*b) * (1+2*b)^b + scale b * 2 * (b+1)
  refine ⟨L + R, fun n hn m lo hi => ?_⟩
  have big : b+1 ≤ n := by nlinarith
  obtain ⟨_,_,_,small⟩ := parameters hb hn
  constructor
  · have s := shift (n-(b+1)) (b+1) b
    rw [Nat.sub_add_cancel big] at s
    calc
      _ ≤ b^b * (n-(b+1))^(b+1) + L * n^b := by
        apply (Nat.mul_le_mul_left (b^b) s).trans
        unfold L
        exact le_of_eq (by ring)
      _ ≤ _ := Nat.add_le_add (small.trans (Nat.mul_le_mul_left _ lo))
        (Nat.mul_le_mul_right _ (Nat.le_add_right L R))
  · exact (Nat.mul_le_mul_left _ hi).trans
      ((upper_error hb (by omega : 1 ≤ n)).trans
        (Nat.add_le_add_left (Nat.mul_le_mul_right _ (Nat.le_add_left R L)) _))

theorem largest {P : ℕ → Prop} {l h : ℕ} (exampleP : P l) (cap : ∀ m, P m → m ≤ h) :
    ∃ m, P m ∧ (∀ r, P r → r ≤ m) ∧ l ≤ m ∧ m ≤ h := by
  classical
  let candidates := (range (h+1)).filter P
  have member (r : ℕ) (p : P r) : r ∈ candidates :=
    mem_filter.mpr ⟨mem_range.mpr (Nat.lt_succ_of_le (cap _ p)), p⟩
  obtain ⟨m, hm, large⟩ := exists_max_image candidates id ⟨_, member _ exampleP⟩
  have p := (mem_filter.mp hm).2
  exact ⟨m, p, fun _ u => large _ (member _ u), large l (member _ exampleP), cap _ p⟩

/-- The coefficient of n^(b+1) is b^b / ((b+1)^(b+1) b!).
The two inequalities give an additive O_b(n^b) error after clearing denominators. -/
theorem growth {b : ℕ} (hb : 1 ≤ b) :
    ∃ A : ℕ, ∀ n : ℕ, (b+1)^2 ≤ n →
      ∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧
        (∀ E : Finset (Fin n → ℝ), minimal (b+1) E → E.card ≤ D.card) ∧
        b^b * n^(b+1) ≤ scale b * D.card + A * n^b ∧
        scale b * D.card ≤ b^b * n^(b+1) + A * n^b := by
  obtain ⟨A, error⟩ := squeeze hb
  refine ⟨A, fun n hn => ?_⟩
  let P := fun m => ∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧ D.card = m
  have cap : ∀ m, P m → m ≤ high n b := by
    rintro _ ⟨E,h,rfl⟩
    simpa only [Fintype.card_fin, high] using Hemisphere.upper h
  obtain ⟨_, ⟨D, h, rfl⟩, best, lo, hi⟩ := largest (P := P) (example_lower hb hn) cap
  exact ⟨D, h, fun E e => best _ ⟨E,e,rfl⟩, error n hn _ lo hi⟩

end Growth
