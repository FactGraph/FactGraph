import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
Two judges, with each joint probability multiplied by 400. Entries are
real numbers. No grid, independence or symmetry is assumed by Valid.

Row and column order is against (a), draw (d), for (f). The sign of the
mean is negative in just three cells. Both individual expected scores
are 1/2. The expected product is 1/4 iff the scores are uncorrelated.
This is a statement about tables, not any actual judges or program.
-/

namespace Judges

structure Table where
  aa : ℝ
  ad : ℝ
  af : ℝ
  da : ℝ
  dd : ℝ
  df : ℝ
  fa : ℝ
  fd : ℝ
  ff : ℝ

def Valid (t : Table) : Prop :=
  0 ≤ t.aa ∧ 0 ≤ t.ad ∧ 0 ≤ t.af ∧
  0 ≤ t.da ∧ 0 ≤ t.dd ∧ 0 ≤ t.df ∧
  0 ≤ t.fa ∧ 0 ≤ t.fd ∧ 0 ≤ t.ff ∧
  t.aa + t.ad + t.af = 80 ∧ t.da + t.dd + t.df = 40 ∧ t.fa + t.fd + t.ff = 280 ∧
  t.aa + t.da + t.fa = 80 ∧ t.ad + t.dd + t.fd = 40 ∧ t.af + t.df + t.ff = 280

def negative (t : Table) : ℝ := t.aa + t.ad + t.da

def Scores (t : Table) : Prop := t.aa - t.af - t.fa + t.ff = 100

def Indicators (t : Table) : Prop := 400 * t.aa = 80 * 80

def Independent (t : Table) : Prop :=
  400 * t.aa = 80 * 80 ∧ 400 * t.ad = 80 * 40 ∧ 400 * t.af = 80 * 280 ∧
  400 * t.da = 40 * 80 ∧ 400 * t.dd = 40 * 40 ∧ 400 * t.df = 40 * 280 ∧
  400 * t.fa = 280 * 80 ∧ 400 * t.fd = 280 * 40 ∧ 400 * t.ff = 280 * 280

/-- All four inequalities hold and each endpoint is attained. The two
events need not attain their respective maxima in the same table. -/
def Sharp (p : Table → Prop) (a b c d : ℝ) : Prop :=
  (∀ t, Valid t → p t → a ≤ t.aa ∧ t.aa ≤ b ∧ c ≤ negative t ∧ negative t ≤ d) ∧
  (∃ t, Valid t ∧ p t ∧ t.aa = a) ∧ (∃ t, Valid t ∧ p t ∧ t.aa = b) ∧
  (∃ t, Valid t ∧ p t ∧ negative t = c) ∧ (∃ t, Valid t ∧ p t ∧ negative t = d)

theorem fixed_mean (t : Table) (h : Valid t) :
    t.fa + t.fd + t.ff - (t.aa + t.ad + t.af) = 200 ∧
    t.af + t.df + t.ff - (t.aa + t.da + t.fa) = 200 := by
  unfold Valid at h
  constructor <;> linarith

/-- If the full denominator is known, the two diagonal counts that
    do not involve a vote against suffice, even without either test. -/
theorem visible_diagonal (t : Table) (v : Valid t) :
    negative t = t.ff - t.dd - 160 := by
  unfold Valid at v
  unfold negative
  linarith

theorem scores_identity (t : Table) (v : Valid t) (s : Scores t) :
    2 * negative t + t.dd + 2 * t.aa = 100 := by
  unfold Valid at v
  unfold Scores at s
  unfold negative
  linarith

/-- This is the missing measurement when both kinds of correlation
are known. Knowing how often both judges draw fixes the loss rate. -/
theorem draws_determine_loss (t : Table) (v : Valid t)
    (s : Scores t) (i : Indicators t) :
    2 * negative t + t.dd = 68 := by
  have eq := scores_identity t v s
  unfold Indicators at i
  linarith

theorem draw_threshold (t : Table) (v : Valid t) (s : Scores t) (i : Indicators t) :
    negative t ≤ 32 ↔ 4 ≤ t.dd := by
  have eq := draws_determine_loss t v s i
  constructor <;> intro h <;> linarith

theorem margins_only : Sharp (fun _ => True) 0 80 0 120 := by
  refine ⟨?_, ⟨⟨0,0,80, 0,0,40, 80,40,160⟩, ?_⟩, ⟨⟨80,0,0, 0,0,40, 0,40,240⟩, ?_⟩,
    ⟨⟨0,0,80, 0,0,40, 80,40,160⟩, ?_⟩, ⟨⟨40,40,0, 40,0,0, 0,0,280⟩, ?_⟩⟩
  · intro t v _
    unfold Valid at v
    unfold negative
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [Valid, negative]

theorem scores_only : Sharp Scores 0 25 15 50 := by
  refine ⟨?_, ⟨⟨0,25,55, 25,0,15, 55,15,210⟩, ?_⟩, ⟨⟨25,0,55, 0,0,40, 55,40,185⟩, ?_⟩,
    ⟨⟨15,0,65, 0,40,0, 65,0,215⟩, ?_⟩, ⟨⟨0,25,55, 25,0,15, 55,15,210⟩, ?_⟩⟩
  · intro t v s
    unfold Valid at v
    unfold Scores at s
    unfold negative
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [Valid, negative, Scores]

theorem indicators_only : Sharp Indicators 16 16 16 96 := by
  let lo : Table := ⟨16,0,64, 0,0,40, 64,40,176⟩
  let hi : Table := ⟨16,40,24, 40,0,0, 24,0,256⟩
  refine ⟨?_, ⟨lo, ?_⟩, ⟨hi, ?_⟩, ⟨lo, ?_⟩, ⟨hi, ?_⟩⟩
  · intro t v i
    unfold Valid at v
    unfold Indicators at i
    unfold negative
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [lo, hi, Valid, negative, Indicators]

theorem both_tests : Sharp (fun t => Scores t ∧ Indicators t) 16 16 16 34 := by
  let lo : Table := ⟨16,0,64, 0,36,4, 64,4,212⟩
  let hi : Table := ⟨16,9,55, 9,0,31, 55,31,194⟩
  refine ⟨?_, ⟨lo, ?_⟩, ⟨hi, ?_⟩, ⟨lo, ?_⟩, ⟨hi, ?_⟩⟩
  · rintro t v ⟨s, i⟩
    have eq := draws_determine_loss t v s i
    unfold Valid at v
    unfold Indicators at i
    unfold negative at eq ⊢
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [lo, hi, Valid, negative, Scores, Indicators]

theorem independent_verdicts : Sharp Independent 16 16 32 32 := by
  let t : Table := ⟨16,8,56, 8,4,28, 56,28,196⟩
  refine ⟨?_, ⟨t, ?_⟩, ⟨t, ?_⟩, ⟨t, ?_⟩, ⟨t, ?_⟩⟩
  · intro u _ i
    unfold Independent at i
    unfold negative
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [t, Valid, negative, Independent]

/-- A second single-cell measurement works under the same two tests. -/
theorem for_determines_loss (t : Table) (v : Valid t) (s : Scores t) (i : Indicators t) :
    negative t + t.ff = 228 := by
  linarith [draws_determine_loss t v s i, visible_diagonal t v]

/- A bulletin suppresses every outcome involving an against vote. The
   four cells are reported as shares of the released total. -/
def released (t : Table) : ℝ := t.dd + t.df + t.fd + t.ff

theorem released_count (t : Table) (v : Valid t) : released t = 240 + t.aa := by
  unfold Valid at v
  unfold released
  linarith

theorem indicators_recover (t : Table) (v : Valid t) (i : Indicators t) :
    released t = 256 := by
  unfold Indicators at i
  linarith [released_count t v]

/-- q is the published double-draw share and r is the published
    double-for share. The denominator is forced even without Indicators. -/
theorem scores_recover (t : Table) (v : Valid t) (s : Scores t) (q r : ℝ)
    (hq : t.dd = q * released t) (hr : t.ff = r * released t) :
    released t = 900 / (2 + 2 * r - q) := by
  have product : (2 + 2 * r - q) * released t = 900 := by
    rw [sub_mul, add_mul, mul_assoc, ← hr, ← hq]
    linarith [scores_identity t v s, released_count t v, visible_diagonal t v]
  have nz : 2 + 2 * r - q ≠ 0 := by
    intro h
    rw [h, zero_mul] at product
    norm_num at product
  exact (eq_div_iff nz).mpr ((mul_comm _ _).trans product)

def Bulletin (t : Table) : Prop :=
  64 * t.dd = released t ∧ 64 * t.df = 7 * released t ∧
  64 * t.fd = 7 * released t ∧ 64 * t.ff = 49 * released t

/-- Identical conditional shares 1:7:7:49 allow losses from 5% to 20%.
    Entries are exact real weights per 400. The low table needs quarters. -/
theorem hidden_denominator : Sharp Bulletin 0 80 20 80 := by
  let lo : Table := ⟨0,10,70, 10,15/4,105/4, 70,105/4,735/4⟩
  let hi : Table := ⟨80,0,0, 0,5,35, 0,35,245⟩
  refine ⟨?_, ⟨lo, ?_⟩, ⟨hi, ?_⟩, ⟨lo, ?_⟩, ⟨hi, ?_⟩⟩
  · intro t v b
    have cap := (margins_only.1 t v trivial)
    have total := released_count t v
    have loss := visible_diagonal t v
    unfold Bulletin at b
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [lo, hi, Valid, negative, Bulletin, released]

theorem either_recovers (t : Table) (v : Valid t) (b : Bulletin t)
    (test : Scores t ∨ Indicators t) :
    released t = 256 ∧ negative t = 32 := by
  unfold Bulletin at b
  have total := released_count t v
  have loss := visible_diagonal t v
  rcases test with s | i
  · have eq := scores_identity t v s
    constructor <;> linarith
  · have eq := indicators_recover t v i
    constructor <;> linarith

/-- At the boundary a second bulletin forces the answer unaided.
    Its conditional shares are 0:1:1:4. Include a witness of feasibility. -/
def Boundary (t : Table) : Prop :=
  t.dd = 0 ∧ 6 * t.df = released t ∧ 6 * t.fd = released t ∧ 6 * t.ff = 4 * released t

theorem boundary_pinch : Sharp Boundary 0 0 0 0 := by
  let t : Table := ⟨0,0,80, 0,0,40, 80,40,160⟩
  refine ⟨?_, ⟨t, ?_⟩, ⟨t, ?_⟩, ⟨t, ?_⟩, ⟨t, ?_⟩⟩
  · intro u v b
    have total := released_count u v
    have loss := visible_diagonal u v
    unfold Valid at v
    unfold Boundary at b
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  all_goals norm_num [t, Valid, negative, Boundary, released]

#print axioms for_determines_loss
#print axioms released_count
#print axioms indicators_recover
#print axioms scores_recover
#print axioms hidden_denominator
#print axioms either_recovers
#print axioms boundary_pinch
#print axioms fixed_mean
#print axioms visible_diagonal
#print axioms scores_identity
#print axioms draws_determine_loss
#print axioms draw_threshold
#print axioms margins_only
#print axioms scores_only
#print axioms indicators_only
#print axioms both_tests
#print axioms independent_verdicts
end Judges
