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

theorem attain {b n : ℕ} (hb : 1 ≤ b) (hn : 2 * (b+2) ≤ n) :
    ∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧
      b^b * (n-(b+1))^(b+1) ≤ scale b * D.card := by
  let p := n - n/(b+1)
  have hp : b+2 ≤ p := by
    have : n/(b+1) ≤ n/2 := Nat.div_le_div_left (by omega) (by omega)
    unfold p
    omega
  have le : p ≤ n := Nat.sub_le _ _
  have np : p + n/(b+1) = n := Nat.sub_add_cancel (Nat.div_le_self _ _)
  obtain ⟨D, card, h⟩ := Blocks.construction (k := b+1) (n := n) (p := p)
    (by omega) hp le
  refine ⟨D, h, ?_⟩
  rw [card, Nat.add_sub_cancel]
  apply volume
  · have hp' := Nat.sub_add_cancel (show b ≤ p from by omega)
    have hn' := Nat.sub_add_cancel (show b+1 ≤ n from by omega)
    nlinarith [Nat.mul_div_le n (b+1)]
  · have m := Nat.mod_add_div n (b+1)
    have r := Nat.mod_lt n (by omega : b+1 > 0)
    have eq : n-p = n/(b+1) := by
      conv_lhs => rw [← np]
      exact Nat.add_sub_cancel_left _ _
    rw [eq]
    nlinarith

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

/-- The coefficient of n^(b+1) is b^b / ((b+1)^(b+1) b!).
The two inequalities give an additive O_b(n^b) error after clearing denominators. -/
theorem growth {b : ℕ} (hb : 1 ≤ b) :
    ∃ A : ℕ, ∀ n : ℕ, 2 * (b+2) ≤ n →
      ∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧
        (∀ E : Finset (Fin n → ℝ), minimal (b+1) E → E.card ≤ D.card) ∧
        b^b * n^(b+1) ≤ scale b * D.card + A * n^b ∧
        scale b * D.card ≤ b^b * n^(b+1) + A * n^b := by
  classical
  let L := b^b * (b+1) * (b+1)
  let R := b^b * (b+1) * (2*b) * (1+2*b)^b + scale b * 2 * (b+1)
  refine ⟨L + R, fun n hn => ?_⟩
  let high := bound (n+2*b) b + 2*n*(b+1)
  let candidates := (range (high+1)).filter
    (fun m => ∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧ D.card = m)
  have top (E : Finset (Fin n → ℝ)) (h : minimal (b+1) E) : E.card ≤ high := by
    simpa only [Fintype.card_fin, high] using Hemisphere.upper h
  have member (E : Finset (Fin n → ℝ)) (h : minimal (b+1) E) : E.card ∈ candidates :=
    mem_filter.mpr ⟨mem_range.mpr (Nat.lt_succ_of_le (top _ h)), E, h, rfl⟩
  obtain ⟨F, f, small⟩ := attain hb hn
  obtain ⟨m, hm, large⟩ := exists_max_image candidates id ⟨_, member _ f⟩
  obtain ⟨D, d, eq⟩ := (mem_filter.mp hm).2
  have maxD (E : Finset (Fin n → ℝ)) (h : minimal (b+1) E) : E.card ≤ D.card :=
    (show E.card ≤ m from large _ (member _ h)).trans eq.ge
  refine ⟨D, d, maxD, ?_, ?_⟩
  · have s := shift (n-(b+1)) (b+1) b
    rw [Nat.sub_add_cancel (by omega : b+1 ≤ n)] at s
    calc
      _ ≤ b^b * (n-(b+1))^(b+1) + L * n^b := by
        apply (Nat.mul_le_mul_left (b^b) s).trans
        unfold L
        exact le_of_eq (by ring)
      _ ≤ _ := Nat.add_le_add (small.trans (Nat.mul_le_mul_left _ (maxD _ f)))
        (Nat.mul_le_mul_right _ (Nat.le_add_right L R))
  · exact (Nat.mul_le_mul_left _ (top _ d)).trans
      ((upper_error hb (by omega : 1 ≤ n)).trans
        (Nat.add_le_add_left (Nat.mul_le_mul_right _ (Nat.le_add_left R L)) _))

end Growth
