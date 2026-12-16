import JoinedPaths

/-!
Keep the one or two rows affected by the location of the query.
All other rows contribute the same number of hits.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem one_row (f : Fin b → ℕ) (i : Fin b) (c : ℕ)
    (other : ∀ j, j ≠ i → f j = c) :
    (∑ j, f j)+c = b*c+f i := by
  have same : ∑ j ∈ univ.erase i, f j = ∑ _j ∈ univ.erase i, c :=
    sum_congr rfl fun j hj => other j (mem_erase.mp hj).1
  have a := sum_erase_add _ f (mem_univ i)
  rw [same] at a
  have d := sum_erase_add _ (fun _ => c) (mem_univ i)
  simp only [sum_const,card_univ,Fintype.card_fin,smul_eq_mul] at d
  rw [sum_const,smul_eq_mul] at a
  omega

theorem two_rows (f : Fin b → ℕ) (i j : Fin b) (ne : i ≠ j) (c : ℕ)
    (other : ∀ k, k ≠ i → k ≠ j → f k = c) :
    (∑ k, f k)+2*c = b*c+f i+f j := by
  let g := fun k => if k = j then c else f k
  have a := one_row g i c (by
    intro k hki
    by_cases h : k = j
    · simp [g,h]
    simp [g,h,other k hki h])
  have sg : g i = f i := if_neg ne
  have gj : g j = c := if_pos rfl
  rw [sg] at a
  have same : ∑ k ∈ univ.erase j, g k = ∑ k ∈ univ.erase j, f k :=
    sum_congr rfl fun _ h => if_neg (mem_erase.mp h).1
  have ax := sum_erase_add _ g (mem_univ j)
  rw [same,gj] at ax
  have ay := sum_erase_add _ f (mem_univ j)
  omega

def ceilingCount (b h : ℕ) (t y : ℝ) :=
  ∑ i : Fin (b+1), row b h i.val t y

def floorRow (h : ℕ) (u : Fin b) (t y : ℝ) :=
  (cluster h u).lowerCount (before h u) (after h u) t y

def floorCount (b h : ℕ) (t y : ℝ) :=
  ∑ u : Fin b, floorRow h u t y

def localCount (b h : ℕ) (t y : ℝ) :=
  ceilingCount b h t y + floorCount b h t y +
    2^h*atSite (west b) t y + 2^h*atSite (east b) t y

def expected (b h : ℕ) := (b+1)*2^h

theorem out_one (hb : 0 < b) (i : Fin (b+1)) (pos : 0 ≤ y)
    (x : (column b h i.val).hi < t) (z : t < (column b h (i.val+1)).lo) :
    ceilingCount b h t y + 2^h = expected b h + row b h i.val t y := by
  apply one_row (fun k : Fin (b+1) => row b h k.val t y) i
  intro j ne
  apply clear hb (by omega) pos
  rcases lt_or_gt_of_ne ne with lt|lt
  · right
    have q : j.val+1 ≤ i.val := lt
    rcases q.eq_or_lt with l|l
    · rwa [l]
    exact ((separate hb h l (by omega)).trans_le (limits hb h _).2.1).trans x
  left
  have q : i.val+1 ≤ j.val := lt
  rcases q.eq_or_lt with l|l
  · rwa [← l]
  exact z.trans ((limits hb h _).2.1.trans_lt (separate hb h l (by omega)))

theorem out_two (u : Fin b) (pos : 0 ≤ y)
    (x : before h u < t) (z : t < after h u) :
    ceilingCount b h t y + 2*2^h = expected b h + row b h u.val t y +
      row b h (u.val+1) t y := by
  have hb := Fin.pos u
  apply two_rows (fun k : Fin (b+1) => row b h k.val t y) u.castSucc u.succ
    (show u.castSucc ≠ u.succ by simp [Fin.ext_iff])
  intro j ne nd
  apply clear hb (by omega) pos
  change (column b h u.val).hi < t at x
  change t < (column b h (u.val+2)).lo at z
  replace ne : j.val ≠ u.val := fun e => ne (Fin.ext e)
  replace nd : j.val ≠ u.val+1 := fun e => nd (Fin.ext e)
  rcases lt_or_gt_of_ne ne with lt|lt
  · right
    rcases (show j.val+1 ≤ u.val from lt).eq_or_lt with l|l
    · rwa [l]
    exact ((separate hb h l (by omega)).trans_le (limits hb h _).2.1).trans x
  left
  rcases (show u.val+2 ≤ j.val by omega).eq_or_lt with l|l
  · rwa [← l]
  exact z.trans ((limits hb h _).2.1.trans_lt (separate hb h l (by omega)))

end Joined

/-!
Off the span of the labels and high above the bow all links hit.
At a label only the two incident rows can lose hits.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem top (hb : 0 < b) (h : ℕ) (pos : 0 < y)
    (high : ∀ a b : ℝ, 0 < a → a < b → b < 1 → (t-a)*(b-t) < y) :
    localCount b h t y = expected b h := by
  have hit (u : Fin (b+1)) : row b h u.val t y = 2^h :=
    row_full _ _ _ _ _ fun j => high _ _ (unit hb _ j).1
      (step hb (by omega) j) (unit hb _ j).2
  have floor (u : Fin b) : floorRow h u t y = 0 := by
    have left : 0 < before h u := (limits hb h _).1.trans_le (limits hb h _).2.1
    have right : after h u < 1 := (limits hb h _).2.1.trans_lt (limits hb h _).2.2
    exact (placed h u).high_lower pos fun a d i j k =>
      high _ _ (left.trans_le i) j (k.trans_lt right)
  have never (z : ℝ) : atSite z t y = 0 := no (fun m => pos.ne' m.2)
  simp [localCount,ceilingCount,floorCount,hit,floor,never,expected]

theorem outside (hb : 0 < b) (h : ℕ) (pos : 0 ≤ y)
    (out : t < west b ∨ east b < t) :
    localCount b h t y = expected b h := by
  have x (i : ℕ) : west b ≤ (column b h i).lo := by
    cases i with
    | zero => exact le_rfl
    | succ i =>
      by_cases hi : i < b
      · exact (separate hb h (show 0 < i+1 by omega) (by omega)).le
      simp only [column,dif_neg hi,Tree.lo]
      exact (ends hb).2.1.le
  have z (i : ℕ) : (column b h i).hi ≤ east b := by
    rcases lt_or_ge i (b+1) with p|p
    · have m := separate hb h p le_rfl
      rw [last_col] at m
      exact m.le
    cases i with
    | zero => omega
    | succ i =>
      simp only [column,dif_neg (show ¬i<b by omega),Tree.hi,le_refl]
  have hit (u : Fin (b+1)) : row b h u.val t y = 2^h :=
    clear hb (by omega) pos (out.imp (fun g => g.trans_le (x _))
      (fun g => (z _).trans_lt g))
  have floor (u : Fin b) : floorRow h u t y = 0 :=
    (placed h u).empty_lower pos (out.imp
      (fun g => g.le.trans ((x _).trans (limits hb h _).2.1))
      (fun g => ((limits hb h _).2.1.trans (z _)).trans g.le))
  have e := ends hb
  have n : t ≠ west b ∧ t ≠ east b := by
    rcases out with o|o <;> constructor <;> linarith
  have w : atSite (west b) t y = 0 := no fun m => n.1 m.1
  have d : atSite (east b) t y = 0 := no fun m => n.2 m.1
  simp [localCount,ceilingCount,floorCount,hit,floor,w,d,expected]

end Joined

/-!
A group has one incoming and one outgoing row. Inside the span
between the two outside neighbours, replacing every incoming endpoint
by 0 and every outgoing endpoint by 1 can only lose upper hits.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

private theorem incoming {v x : ℝ} (lx : 0 < x) (xt : x < t) (pos : 0 ≤ y) :
    over 0 v t y ≤ over x v t y ∧ (y = 0 → over 0 v t y = over x v t y) := by
  rcases lt_or_ge v t with h|h
  · have a := (mul_neg_of_pos_of_neg (sub_pos.mpr xt) (sub_neg.mpr h)).trans_le pos
    have c := (mul_neg_of_pos_of_neg (sub_pos.mpr (lx.trans xt)) (sub_neg.mpr h)).trans_le pos
    rw [over,over,yes a,yes c]
    simp
  have nn := mul_nonneg (sub_nonneg.mpr xt.le) (sub_nonneg.mpr h)
  have cmp := mul_le_mul_of_nonneg_right (show t-x ≤ t-0 by linarith) (sub_nonneg.mpr h)
  unfold over
  rcases lt_or_ge ((t-0)*(v-t)) y with k|k
  · rw [yes k,yes (cmp.trans_lt k)]
    simp
  rw [no k.not_gt]
  exact ⟨Nat.zero_le _,fun eq => (no (eq.le.trans nn).not_gt).symm⟩

private theorem outgoing {v x : ℝ} (ux : x < 1) (tx : t < x) (pos : 0 ≤ y) :
    over v 1 t y ≤ over v x t y ∧ (y = 0 → over v 1 t y = over v x t y) := by
  rcases lt_or_ge t v with h|h
  · have a := (mul_neg_of_neg_of_pos (sub_neg.mpr h) (sub_pos.mpr tx)).trans_le pos
    have c := (mul_neg_of_neg_of_pos (sub_neg.mpr h) (sub_pos.mpr (tx.trans ux))).trans_le pos
    rw [over,over,yes a,yes c]
    simp
  have nn := mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr tx.le)
  have cmp := mul_le_mul_of_nonneg_left (show x-t ≤ 1-t by linarith) (sub_nonneg.mpr h)
  unfold over
  rcases lt_or_ge ((t-v)*(1-t)) y with k|k
  · rw [yes k,yes (cmp.trans_lt k)]
    simp
  rw [no k.not_gt]
  exact ⟨Nat.zero_le _,fun eq => (no (eq.le.trans nn).not_gt).symm⟩

def virtual (h : ℕ) (u : Fin b) (t y : ℝ) :=
  (cluster h u).count 0 1 (before h u) (after h u) t y

theorem comparison (u : Fin b) (pos : 0 ≤ y)
    (x : before h u < t) (z : t < after h u) :
    let realCount := row b h u.val t y + row b h (u.val+1) t y + floorRow h u t y
    virtual h u t y ≤ realCount ∧ (y = 0 → virtual h u t y = realCount) := by
  have hb := Fin.pos u
  have one (j : Fin (2^h)) := incoming (v:=num h u j) (unit hb u.val j).1
    ((bounds b u.val j).2.trans_lt x) pos
  have two (j : Fin (2^h)) := outgoing (v:=num h u j) (unit hb (u.val+2) j).2
    (z.trans_le (bounds b (u.val+2) j).1) pos
  dsimp only
  rw [virtual,(placed h u).parts,← (enumeration h u).total
    (fun v => over 0 v t y + over v 1 t y),sum_add_distrib]
  simp only [row,on_col,floorRow]
  exact ⟨Nat.add_le_add_right (Nat.add_le_add (sum_le_sum fun j _ => (one j).1)
    (sum_le_sum fun j _ => (two j).1)) _,fun eq =>
    congrArg (· + _) (congrArg₂ (· + ·)
      (sum_congr rfl fun j _ => (one j).2 eq) (sum_congr rfl fun j _ => (two j).2 eq))⟩

end Joined
