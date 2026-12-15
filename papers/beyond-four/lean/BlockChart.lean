import BowLines

/-!
The affine change of coordinates for one block. Its cap tests inherit
strict inequalities at the two ends even for a closed threshold.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def localX (j : Fin b) (p : Pt) : ℝ := p.t/σ b - (9/2*j.val+1/4)
def localZ (j : Fin b) (n : ℕ) (p : Pt) : ℝ :=
  localX j p * (4 - localX j p) - (p.c + sag (eps b n) p.t)/(eps b n * σ b^2)
def clearOf (b n : ℕ) (p : Pt) := 0 < p.c + sag (eps b n) p.t

variable {p : Pt} {j : Fin b} {l r : ℝ}

theorem locate (j : Fin b) (p : Pt) : atBlock j (localX j p) = p.t := by
  have nz := (σ_pos (Fin.pos j)).ne'
  unfold localX atBlock
  field_simp
  ring
theorem x_rev (j : Fin b) (p : Pt) : localX j.rev p.rev = 4 - localX j p := by
  apply (show Function.Injective (atBlock j.rev) from
    (show StrictMono (atBlock j.rev) from fun _ _ h => block_lt j.rev h).injective)
  rw [locate,reflect_t,locate,Pt.rev_t]

theorem clear_rev (b n : ℕ) (p : Pt) : clearOf b n p.rev ↔ clearOf b n p := by
  unfold clearOf
  rw [Pt.rev_t,sag_rev]
  rfl

theorem level_eq (j : Fin b) (n : ℕ) (l r : ℝ) (p : Pt) :
    level j n l r p = eps b n * σ b^2 *
      ((4-l-r) * localX j p + l*r - localZ j n p) := by
  have h := σ_pos (Fin.pos j)
  have he := (eps_bounds (Fin.pos j) n).1
  have A (u) : p.t-atBlock j u = σ b * (localX j p - u) := by
    calc
      _ = atBlock j (localX j p) - atBlock j u := by rw [locate]
      _ = _ := by unfold atBlock; ring
  have E := secant_diff (eps b n) (atBlock j l) (atBlock j r) p.t
  rw [A,A] at E
  unfold level localZ
  have fac : eps b n * σ b^2 ≠ 0 := by positivity
  have cancel := mul_div_cancel₀ (p.c + sag (eps b n) p.t) fac
  linear_combination E - cancel

theorem z_lt (j : Fin b) (h : clearOf b n p) :
    localZ j n p < localX j p * (4 - localX j p) := by
  have hσ := σ_pos (Fin.pos j)
  have he := (eps_bounds (Fin.pos j) n).1
  exact sub_lt_self _ (div_pos h (by positivity))

theorem closed_iff :
    level j n l r p ≤ 0 ↔ (4-l-r)*localX j p + l*r ≤ localZ j n p := by
  have hσ := σ_pos (Fin.pos j)
  have he := (eps_bounds (Fin.pos j) n).1
  rw [level_eq,← not_lt,mul_pos_iff_of_pos_left (by positivity : 0 < eps b n * σ b^2),not_lt,sub_nonpos]

theorem open_iff :
    level j n l r p < 0 ↔ (4-l-r)*localX j p + l*r < localZ j n p := by
  have hσ := σ_pos (Fin.pos j)
  have he := (eps_bounds (Fin.pos j) n).1
  rw [level_eq,← not_le,mul_nonneg_iff_of_pos_left (by positivity : 0 < eps b n * σ b^2),not_le,sub_neg]

theorem between (h : clearOf b n p) (lr : l ≤ r) (hit : level j n l r p ≤ 0) :
    l < localX j p ∧ localX j p < r := by
  have e := (closed_iff.mp hit).trans_lt (z_lt j h)
  have neg : (localX j p - l)*(localX j p - r) < 0 := by linarith
  rcases mul_neg_iff.mp neg with a|a <;> constructor <;> linarith

theorem outside_level (j : Fin b) (n : ℕ) (ht : 0 ≤ p.t) (lt : p.t ≤ 1)
    (hc : 0 ≤ p.c) (hl : 0 ≤ l) (tl : l ≤ 4) (hr : 0 ≤ r) (tr : r ≤ 4) :
    0 < level j n l r p := by
  obtain ⟨a,aa⟩ := block_bounds j hl tl
  obtain ⟨c,cc⟩ := block_bounds j hr tr
  exact add_pos_of_nonneg_of_pos hc
    (secant_pos (eps_bounds (Fin.pos j) n).1 a aa c cc ht lt)

def bonus (j : Fin b) (i : Fin n) (p : Pt) :=
  edgeA (eps b n) (atBlock j (hi i)) < p.a ∧ edgeB (eps b n) (atBlock j (lo i)) < p.b

theorem withB (unit : p.total = 1) (h : clearOf b n p) (i : Fin n)
    (hit : level j n (lo i) (4-lo i) p ≤ 0) :
    edgeB (eps b n) (atBlock j (lo i)) < p.b := by
  obtain ⟨e,f⟩ := eps_bounds (Fin.pos j) n
  obtain ⟨a,l,v⟩ := bounds i
  obtain ⟨u,uu⟩ := block_bounds j a.le (by linarith)
  obtain ⟨w,ww⟩ := block_bounds j (show 0 ≤ 4-lo i by linarith) (by linarith)
  apply gainB unit e f u uu w ww hit
  simpa only [locate] using block_lt j (between h (by linarith) hit).1

theorem withA (unit : p.total = 1) (h : clearOf b n p)
    (hit : level j n 0 1 p ≤ 0) :
    edgeA (eps b n) (atBlock j 1) < p.a := by
  obtain ⟨e,f⟩ := eps_bounds (Fin.pos j) n
  obtain ⟨u,uu⟩ := block_bounds j (show (0:ℝ) ≤ 0 by norm_num) (by norm_num)
  obtain ⟨w,ww⟩ := block_bounds j (show (0:ℝ) ≤ 1 by norm_num) (by norm_num)
  apply gainA unit e f u uu w ww hit
  simpa only [locate] using block_lt j (between h (by norm_num) hit).2

end Bow
