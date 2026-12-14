import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
Real weights on the possible stories in the depot example. Each route
that fires must give the true order. A failed premise says nothing.
All marginal rates are percentages on the same sample space. t is the
chance of UTC and p is the chance the van arrived first. With chance z
none of the three reports quotes the guard faithfully. With chance m
at least one does and at least one does not. In Fits the two parts
have masses 100*t and 100*(100-t) to avoid dividing by zero. The Python
examples use 1,000 ticks per percentage point.
-/

namespace Depot

inductive Key
  | total | wire | herald | courier | reliable | log | utc | early | nonePass | mixed

open Key

structure Story where
  a : Bool
  b : Bool
  c : Bool
  g : Bool
  l : Bool
  u : Bool
  e : Bool

def allowed (s : Story) : Bool :=
  (!(s.g && (s.a || s.b || s.c)) || s.e) && (!s.l || (s.e != s.u))

def bit (s : Story) : Key → ℕ
  | total => 1
  | wire => s.a.toNat
  | herald => s.b.toNat
  | courier => s.c.toNat
  | reliable => s.g.toNat
  | log => s.l.toNat
  | utc => s.u.toNat
  | early => s.e.toNat
  | nonePass => (!(s.a || s.b || s.c)).toNat
  | mixed => ((s.a != s.b) || (s.a != s.c)).toNat

/-- Finite nonnegative combinations of admissible stories. One coordinate
records total mass, so asking for 100 there gives a probability law. -/
inductive Law : (Key → ℝ) → Prop
  | zero : Law (fun _ => 0)
  | one (s : Story) (h : allowed s) : Law (fun i => (bit s i : ℝ))
  | add {x y} : Law x → Law y → Law (fun i => x i + y i)
  | scale {x} (c : ℝ) : 0 ≤ c → Law x → Law (fun i => c * x i)

private theorem single : ∀ a b c g l u e : Bool,
    let s : Story := ⟨a,b,c,g,l,u,e⟩
    let x := bit s
    allowed s →
    x nonePass + x wire ≤ x total ∧ x reliable ≤ x early + x nonePass ∧
    x log ≤ x utc + x early ∧ x utc + x early + x log ≤ 2 * x total ∧
    x early ≤ x total ∧
    3 * x nonePass + x mixed + x wire + x herald + x courier ≤ 3 * x total ∧
    3 * x total ≤ 3 * x nonePass + 2 * x mixed + x wire + x herald + x courier := by
  decide +kernel

private theorem bounds {x} (h : Law x) :
    0 ≤ x utc ∧ 0 ≤ x nonePass ∧
    x nonePass + x wire ≤ x total ∧ x reliable ≤ x early + x nonePass ∧
    x log ≤ x utc + x early ∧ x utc + x early + x log ≤ 2 * x total ∧
    x early ≤ x total ∧
    3 * x nonePass + x mixed + x wire + x herald + x courier ≤ 3 * x total ∧
    3 * x total ≤ 3 * x nonePass + 2 * x mixed + x wire + x herald + x courier := by
  induction h with
  | zero => simp
  | one s ok =>
    obtain ⟨a,b,c,g,l,u,e⟩ := s
    refine ⟨by simp, by simp, ?_⟩
    dsimp only
    exact_mod_cast single a b c g l u e ok
  | add _ _ h k =>
    rcases h with ⟨h1,h2,h3,h4,h5,h6,h7,h8,h9⟩
    rcases k with ⟨k1,k2,k3,k4,k5,k6,k7,k8,k9⟩
    refine ⟨add_nonneg h1 k1, add_nonneg h2 k2, ?_, ?_, ?_, ?_, add_le_add h7 k7, ?_, ?_⟩
    all_goals linarith only [h3,h4,h5,h6,h8,h9,k3,k4,k5,k6,k8,k9]
  | scale c hc _ h =>
    rcases h with ⟨h1,h2,h3,h4,h5,h6,h7,h8,h9⟩
    refine ⟨mul_nonneg hc h1, mul_nonneg hc h2, ?_, ?_, ?_, ?_,
      mul_le_mul_of_nonneg_left h7 hc, ?_, ?_⟩
    · linarith only [mul_le_mul_of_nonneg_left h3 hc]
    · linarith only [mul_le_mul_of_nonneg_left h4 hc]
    · linarith only [mul_le_mul_of_nonneg_left h5 hc]
    · linarith only [mul_le_mul_of_nonneg_left h6 hc]
    · linarith only [mul_le_mul_of_nonneg_left h8 hc]
    · linarith only [mul_le_mul_of_nonneg_left h9 hc]

def rates (t p z m : ℝ) : Key → ℝ
  | total => 100
  | wire | herald | courier => 90
  | reliable => 60
  | log => 70
  | utc => t
  | early => p
  | nonePass => z
  | mixed => m

def Region (t p z : ℝ) : Prop :=
  0 ≤ z ∧ z ≤ 10 ∧ 0 ≤ t ∧ 60 - z ≤ p ∧ p ≤ 100 ∧ 70 ≤ t+p ∧ t+p ≤ 130

theorem necessary {t p z m : ℝ} (h : Law (rates t p z m)) :
    Region t p z ∧ m ≤ 30 - 3*z ∧ 30 - 3*z ≤ 2*m := by
  have b := bounds h
  simp only [rates] at b
  unfold Region
  refine ⟨⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩, ?_, ?_⟩ <;> linarith

/-- Aim for the largest possible chance of mixed quote fidelity. -/
def Maximal (t p z : ℝ) := Law (rates t p z (30 - 3*z))

-- A table with whole-number weights is convenient at the corners.
private def count (rows : List (ℕ × Story)) (k : Key) : ℕ :=
  rows.foldr (fun r n => r.1 * bit r.2 k + n) 0

private theorem realise (rows : List (ℕ × Story)) (ok : rows.all fun r => allowed r.2) :
    Law (fun k => (count rows k : ℝ)) := by
  induction rows with
  | nil => simpa [count] using Law.zero
  | cons row tail ih =>
    simp only [List.all_cons, Bool.and_eq_true] at ok
    simpa [count] using Law.add
      (Law.scale row.1 (Nat.cast_nonneg _) (Law.one row.2 ok.1)) (ih ok.2)

private theorem table (t p z : ℕ) (rows : List (ℕ × Story))
    (ok : rows.all fun r => allowed r.2)
    (aim : ∀ k, count rows k = match k with
      | total => 100
      | wire | herald | courier => 90
      | reliable => 60
      | log => 70
      | utc => t
      | early => p
      | nonePass => z
      | mixed => 30 - 3*z)
    (hz : 3*z ≤ 30) : Maximal t p z := by
  have eq : rates t p z (30 - 3*(z : ℝ)) = fun k => (count rows k : ℝ) := by
    funext k
    rw [aim]
    cases k <;> norm_num [rates, Nat.cast_sub hz]
  unfold Maximal
  rw [eq]
  exact realise rows ok

-- A row lists the three quote checks, guard, log, UTC, then earlier.
private def row (w a b c g l t p : ℕ) : ℕ × Story :=
  (w, ⟨a == 1,b == 1,c == 1,g == 1,l == 1,t == 1,p == 1⟩)

-- Fix z at 0 or 10. At either value the possible pairs (t,p) occupy
-- a pentagon with vertices (0,70), (0,100), (30,100), (70+z,60-z),
-- and (10+z,60-z). These are ten explicit forecasts.
private theorem corners :
    Maximal 0 70 0 ∧ Maximal 0 100 0 ∧ Maximal 30 100 0 ∧
    Maximal 70 60 0 ∧ Maximal 10 60 0 ∧ Maximal 0 70 10 ∧
    Maximal 0 100 10 ∧ Maximal 30 100 10 ∧ Maximal 80 50 10 ∧
    Maximal 20 50 10 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · have ok := table 0 70 0 [
      row 10 0 1 1 1 1 0 1, row 10 1 0 1 1 1 0 1, row 10 1 1 0 1 1 0 1,
      row 30 1 1 1 0 0 0 0, row 10 1 1 1 0 1 0 1, row 30 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 0 100 0 [
      row 10 0 1 1 1 1 0 1, row 10 1 0 1 1 1 0 1, row 10 1 1 0 1 1 0 1,
      row 30 1 1 1 0 0 0 1, row 10 1 1 1 0 1 0 1, row 30 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 30 100 0 [
      row 10 0 1 1 1 1 0 1, row 10 1 0 1 1 1 0 1, row 10 1 1 0 1 1 0 1,
      row 30 1 1 1 0 0 1 1, row 10 1 1 1 0 1 0 1, row 30 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 70 60 0 [
      row 10 0 1 1 1 1 0 1, row 10 1 0 1 1 1 0 1, row 10 1 1 0 1 1 0 1,
      row 40 1 1 1 0 1 1 0, row 30 1 1 1 1 0 1 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 10 60 0 [
      row 10 0 1 1 1 1 0 1, row 10 1 0 1 1 1 0 1, row 10 1 1 0 1 1 0 1,
      row 30 1 1 1 0 0 0 0, row 10 1 1 1 0 1 1 0, row 30 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 0 70 10 [
      row 10 0 0 0 1 0 0 0, row 20 1 1 1 0 0 0 0, row 20 1 1 1 0 1 0 1,
      row 50 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 0 100 10 [
      row 10 0 0 0 1 0 0 1, row 20 1 1 1 0 0 0 1, row 20 1 1 1 0 1 0 1,
      row 50 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 30 100 10 [
      row 10 0 0 0 1 0 1 1, row 20 1 1 1 0 0 1 1, row 20 1 1 1 0 1 0 1,
      row 50 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 80 50 10 [
      row 10 0 0 0 1 1 1 0, row 40 1 1 1 0 1 1 0, row 30 1 1 1 1 0 1 1,
      row 20 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok
  · have ok := table 20 50 10 [
      row 10 0 0 0 1 1 1 0, row 30 1 1 1 0 0 0 0, row 10 1 1 1 0 1 1 0,
      row 50 1 1 1 1 1 0 1]
      (by decide) (by intro k; cases k <;> decide) (by decide)
    simpa using ok

-- Interpolate on a segment. For each coordinate we check that the
-- displacement is the same fraction of the way to the other end.
private theorem segment {a b x t₁ t₂ t p₁ p₂ p z₁ z₂ z : ℝ}
    (left : Maximal t₁ p₁ z₁) (right : Maximal t₂ p₂ z₂)
    (lo : a ≤ x) (hi : x ≤ b) (lt : a < b)
    (line : ∀ r : ℝ, x - a = r * (b - a) →
      t - t₁ = r * (t₂ - t₁) ∧ p - p₁ = r * (p₂ - p₁) ∧ z - z₁ = r * (z₂ - z₁)) :
    Maximal t p z := by
  let r := (x-a)/(b-a)
  have pos : 0 < b-a := by linarith
  have h0 : 0 ≤ r := div_nonneg (by linarith) pos.le
  have h1 : r ≤ 1 := (div_le_iff₀ pos).mpr (by linarith)
  obtain ⟨ht,hp,hz⟩ := line r (div_mul_cancel₀ _ pos.ne').symm
  unfold Maximal at *
  convert Law.add (Law.scale (1-r) (sub_nonneg.mpr h1) left) (Law.scale r h0 right) using 1
  funext k
  cases k <;> simp only [rates] <;> linarith only [ht,hp,hz]

/-- Every point in the region has a witness attaining the upper bound on
    mixed quote flags. Interpolate first in z, then in p, then in t. -/
theorem attain {t p z : ℝ} (h : Region t p z) : Maximal t p z := by
  rcases h with ⟨zl,zu,tl,pl,pu,sl,su⟩
  rcases corners with ⟨a,b,c,d,e,f,g,i,j,k⟩
  have A : Maximal 0 70 z := by
    apply segment a f zl zu (by norm_num)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  have B : Maximal 0 100 z := by
    apply segment b g zl zu (by norm_num)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  have C : Maximal 30 100 z := by
    apply segment c i zl zu (by norm_num)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  have D : Maximal (70+z) (60-z) z := by
    apply segment d j zl zu (by norm_num)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  have E : Maximal (10+z) (60-z) z := by
    apply segment e k zl zu (by norm_num)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  have right : Maximal (130-p) p z := by
    apply segment D C pl pu (by linarith)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  rcases le_total p 70 with hp | hp
  · have left : Maximal (70-p) p z := by
      apply segment E A pl hp (by linarith)
      intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
    apply segment (b := 130-p) left right (show 70-p ≤ t by linarith)
      (by linarith) (by linarith)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
  · have left : Maximal 0 p z := by
      apply segment A B hp pu (by norm_num)
      intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith
    apply segment (b := 130-p) left right tl (by linarith) (by linarith)
    intro r hr; refine ⟨?_, ?_, ?_⟩ <;> linarith

theorem exact_region (t p z : ℝ) : (∃ m, Law (rates t p z m)) ↔ Region t p z :=
  ⟨fun ⟨_,h⟩ => (necessary h).1, fun h => ⟨_, attain h⟩⟩

theorem limits {t p z m : ℝ} (h : Law (rates t p z m)) :
    t ≤ 80 ∧ 50 ≤ p ∧ p ≤ 130-t ∧ m ≤ 3*(80-t) := by
  obtain ⟨r,hm⟩ := necessary h
  unfold Region at r
  refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith

-- Replace a mixed row by half all-pass and half with exactly one
-- paper passing (picked uniformly). Keep the other four bits fixed.
-- The rows with zero or three faithful papers stay as they are.
-- This can change individual rates. In joint we apply it to the law at
-- maximum m, where it preserves all three 90% rates.
private noncomputable def thin (x : Key → ℝ) : Key → ℝ
  | wire | herald | courier => x total - x nonePass - x mixed / 3
  | mixed => x mixed / 2
  | k => x k

private theorem thin_one (s : Story) (ok : allowed s) :
    Law (thin fun i => (bit s i : ℝ)) := by
  by_cases diff : ((s.a != s.b) || (s.a != s.c)) = true
  · have somePass : (s.a || s.b || s.c) = true := by
      revert diff
      cases s.a <;> cases s.b <;> cases s.c <;> decide
    simp only [allowed,somePass,Bool.and_true] at ok
    let change := fun a b c => {s with a := a, b := b, c := c}
    have combo := Law.add
      (Law.scale (1/2) (by norm_num) (Law.one (change true true true) (by simpa [change,allowed] using ok)))
      (Law.scale (1/6) (by norm_num) (Law.add
        (Law.one (change true false false) (by simpa [change,allowed] using ok))
        (Law.add (Law.one (change false true false) (by simpa [change,allowed] using ok))
                 (Law.one (change false false true) (by simpa [change,allowed] using ok)))))
    convert combo using 1
    funext k
    cases k <;> norm_num [thin,bit,change,diff,somePass] <;> linarith
  · have same : s.b = s.a ∧ s.c = s.a := by
      revert diff
      cases s.a <;> cases s.b <;> cases s.c <;> decide
    convert Law.one s ok using 1
    funext k
    cases k <;> simp [thin,bit,same.1,same.2]
    all_goals cases s.a <;> norm_num [Bool.toNat]

private theorem thin_law {x} (h : Law x) : Law (thin x) := by
  induction h with
  | zero =>
    convert Law.zero using 1
    funext k; cases k <;> norm_num [thin]
  | one s ok => exact thin_one s ok
  | add _ _ hi hj =>
    convert Law.add hi hj using 1
    funext k; cases k <;> simp [thin] <;> linarith
  | scale r hr _ hi =>
    convert Law.scale r hr hi using 1
    funext k; cases k <;> simp [thin] <;> linarith

/-- The full region, including both endpoints for mixed quote flags. -/
theorem joint (t p z m : ℝ) : Law (rates t p z m) ↔
    Region t p z ∧ m ≤ 30 - 3*z ∧ 30 - 3*z ≤ 2*m := by
  refine ⟨necessary, fun ⟨h,hi,lo⟩ => ?_⟩
  have top := attain h
  unfold Maximal at top
  rcases hi.eq_or_lt with eq | strict
  · rw [eq]; exact top
  let r := 2 * (30-3*z-m)/(30-3*z)
  have pos : 0 < 30-3*z := by linarith
  have nonneg : 0 ≤ r := div_nonneg (by linarith) pos.le
  have small : r ≤ 1 := (div_le_iff₀ pos).mpr (by linarith)
  have mass : r * (30-3*z) = 2 * (30-3*z-m) := div_mul_cancel₀ _ pos.ne'
  convert Law.add (Law.scale r nonneg (thin_law top))
    (Law.scale (1-r) (by linarith) top) using 1
  funext k
  cases k <;> simp [rates,thin] <;> linarith only [mass]


/-- An individual rate may move by at most e points when the clock
setting becomes known. Use unnormalised weights so a zero-mass setting
places no conditions on a hypothetical answer. -/
def Shift (e t base u v : ℝ) : Prop :=
  u + v = 100 * base ∧
  (base-e)*t ≤ u ∧ u ≤ (base+e)*t ∧
  (base-e)*(100-t) ≤ v ∧ v ≤ (base+e)*(100-t)

def Split (e t : ℝ) (u v : Key → ℝ) : Prop :=
    Law u ∧ Law v ∧
    u total = 100*t ∧ u utc = 100*t ∧ v total = 100*(100-t) ∧ v utc = 0 ∧
    Shift e t 90 (u wire) (v wire) ∧ Shift e t 90 (u herald) (v herald) ∧
    Shift e t 90 (u courier) (v courier) ∧ Shift e t 60 (u reliable) (v reliable) ∧
    Shift e t 70 (u log) (v log)

def Fits (e t : ℝ) : Prop := ∃ u v, Split e t u v

def room (e : ℝ) := min e 10 + min e 40 + min e 30

private theorem cap {x} (h : Law x) (k : Key) : x k ≤ x total := by
  induction h with
  | zero => exact le_rfl
  | one s _ =>
    change (bit s k : ℝ) ≤ (bit s total : ℝ)
    have le (b : Bool) : b.toNat ≤ 1 := by cases b <;> decide
    norm_cast
    cases k <;> first | exact Nat.le_refl _ | exact le _
  | add _ _ hi hj => exact add_le_add hi hj
  | scale _ hc _ hi => exact mul_le_mul_of_nonneg_left hi hc

private theorem local_cap {u v e t b c : ℝ} (h : Shift e t b u v)
    (limit : v ≤ 100*(100-t)) (sum : b+c = 100) :
    v ≤ (b+min e c)*(100-t) := by
  unfold Shift at h
  rcases le_total e c with he | hc
  · rw [min_eq_left he]; exact h.2.2.2.2
  · rw [min_eq_right hc, sum]; exact limit

private theorem required {e t : ℝ} (h : Fits e t) :
    20*t ≤ 3*e*t ∧ 20*t ≤ room e * (100-t) := by
  rcases h with ⟨u,v,hu,hv,wu,uu,wv,_,r,_,_,g,l⟩
  have sum : u wire + u reliable + u log ≤ 200*t := by
    have b := bounds hu
    linarith
  have rc := local_cap r ((cap hv wire).trans_eq wv) (c := 10) (by norm_num)
  have gc := local_cap g ((cap hv reliable).trans_eq wv) (c := 40) (by norm_num)
  have lc := local_cap l ((cap hv log).trans_eq wv) (c := 30) (by norm_num)
  unfold room
  constructor
  · linarith only [sum,r.2.1,g.2.1,l.2.1]
  · linarith only [sum,r.1,g.1,l.1,rc,gc,lc]

-- Put the extra 20 points of failure inside UTC in proportion to
-- each flag's room to rise in the local slice.
private theorem factor {e t : ℝ} (ht : 0 ≤ t) (h : 20*t ≤ 3*e*t)
    (k : 20*t ≤ room e * (100-t)) :
    ∃ r : ℝ, 0 ≤ r ∧ r ≤ t ∧ r ≤ 100-t ∧ r * room e = 20*t := by
  rcases ht.eq_or_lt with eq | pos
  · exact ⟨0, le_rfl, ht, by linarith, by simp [← eq]⟩
  have lo := le_of_mul_le_mul_right h pos
  have enough : 20 ≤ room e := by
    have step (c : ℝ) (hc : 20/3 ≤ c) : 20/3 ≤ min e c := le_min (by linarith) hc
    unfold room
    linarith only [step 10 (by norm_num),step 40 (by norm_num),step 30 (by norm_num)]
  have hr : 0 < room e := by linarith
  refine ⟨20*t / room e, div_nonneg (by linarith) hr.le, ?_, ?_, div_mul_cancel₀ _ hr.ne'⟩
  · apply (div_le_iff₀ hr).mpr
    linarith only [mul_le_mul_of_nonneg_right enough ht]
  · exact (div_le_iff₀ hr).mpr (by linarith)

private def Budget (e t c x : ℝ) : Prop :=
  0 ≤ x ∧ x ≤ e*t ∧ x ≤ e*(100-t) ∧ x ≤ c*(100-t)

private theorem allocate {e t r : ℝ} (he : 0 ≤ e) (hr : 0 ≤ r)
    (hu : r ≤ t) (hv : r ≤ 100-t) (c : ℝ) (hc : 0 ≤ c) :
    Budget e t c (r * min e c) := by
  have pos := le_min he hc
  exact ⟨mul_nonneg hr pos,
    mul_comm e t ▸ mul_le_mul hu (min_le_left _ _) pos (hr.trans hu),
    mul_comm e (100-t) ▸ mul_le_mul hv (min_le_left _ _) pos (hr.trans hv),
    mul_comm c (100-t) ▸ mul_le_mul hv (min_le_right _ _) pos (hr.trans hv)⟩

private def piece (n : ℝ) (s : Story) : Key → ℝ := fun k => n * bit s k

private theorem weight (n : ℝ) (s : Story) (hn : 0 ≤ n) (ok : allowed s) :
    Law (piece n s) := Law.scale n hn (Law.one s ok)

-- Within each clock setting use disjoint failures of all three quotes
-- together, the guard, and the log. No story with all five flags true
-- gets any UTC mass. Give it the remaining 20% on local time.
private theorem build {e t x y z : ℝ} (ht : 0 ≤ t) (sum : x+y+z = 20*t)
    (a : Budget e t 10 x) (b : Budget e t 40 y) (c : Budget e t 30 z) : Fits e t := by
  unfold Budget at a b c
  have u := Law.add
    (weight (10*t+x) ⟨false,false,false,true,true,true,false⟩ (by linarith) (by decide))
    (Law.add
      (weight (40*t+y) ⟨true,true,true,false,true,true,false⟩ (by linarith) (by decide))
      (weight (30*t+z) ⟨true,true,true,true,false,true,true⟩ (by linarith) (by decide)))
  have v := Law.add
    (weight (10*(100-t)-x) ⟨false,false,false,true,true,false,true⟩ (by linarith) (by decide))
    (Law.add
      (weight (40*(100-t)-y) ⟨true,true,true,false,true,false,true⟩ (by linarith) (by decide))
      (Law.add
        (weight (30*(100-t)-z) ⟨true,true,true,true,false,false,true⟩ (by linarith) (by decide))
        (weight 2000 ⟨true,true,true,true,true,false,true⟩ (by norm_num) (by decide))))
  refine ⟨_,_,u,v,?_⟩
  norm_num [Shift,piece,bit,Bool.toNat]
  repeat' apply And.intro
  all_goals linarith only [sum,a,b,c]

/-- Exact feasibility for any bound on changes in the five rates.
    No independence is needed in either direction. -/
theorem conditional {e t : ℝ} (he : 0 ≤ e) (ht : 0 ≤ t) :
    Fits e t ↔ 20*t ≤ 3*e*t ∧ 20*t ≤ room e * (100-t) := by
  refine ⟨required, fun ⟨h,k⟩ => ?_⟩
  obtain ⟨r,hr,hu,hv,eq⟩ := factor ht h k
  refine build ht ?_ (allocate he hr hu hv 10 (by norm_num))
    (allocate he hr hu hv 40 (by norm_num)) (allocate he hr hu hv 30 (by norm_num))
  unfold room at eq
  linarith only [eq]

/-- With a tolerance strictly below 20/3, no positive chance of UTC
    fits. At 20/3 a forecast of 50% already fits. -/
theorem jump : (∀ e t : ℝ, 3*e < 20 → 0 < t → ¬ Fits e t) ∧
    (∀ t : ℝ, 0 ≤ t → (Fits (20/3) t ↔ t ≤ 50)) := by
  constructor
  · intro e t small pos ok
    exact (mul_lt_mul_of_pos_right small pos).not_ge (required ok).1
  · intro t ht
    rw [conditional (by norm_num) ht]
    have hr : room (20/3) = 20 := by norm_num [room, min_def]
    rw [hr]
    constructor
    · intro h; linarith
    · intro h; constructor <;> linarith


/-- At the largest possible t, if the tolerance is at least 10 points,
    not even one of the three reports can differ in fidelity with
    positive probability. Both slices have zero mass on mixed flags. -/
theorem at_limit {e t : ℝ} {u v} (h : Split e t u v)
    (he : 10 ≤ e) (tight : 20*t = room e * (100-t)) :
    u mixed + v mixed = 0 := by
  rcases h with ⟨hu,hv,wu,uu,wv,_,r,s,c,g,l⟩
  have gc := local_cap g ((cap hv reliable).trans_eq wv) (c := 40) (by norm_num)
  have lc := local_cap l ((cap hv log).trans_eq wv) (c := 30) (by norm_num)
  unfold room at tight
  rw [min_eq_right he] at tight
  have bu := bounds hu
  have bv := bounds hv
  have z : 1000 ≤ u nonePass := by
    linarith only [gc,lc,wu,uu,g.1,l.1,bu,tight]
  apply le_antisymm
  · linarith only [z,bu,bv,r.1,s.1,c.1,wu,wv]
  · linarith only [bu,bv,r.1,s.1,c.1,wu,wv]

#print axioms necessary
#print axioms joint
#print axioms attain
#print axioms exact_region
#print axioms limits
#print axioms conditional
#print axioms jump
#print axioms at_limit
end Depot
