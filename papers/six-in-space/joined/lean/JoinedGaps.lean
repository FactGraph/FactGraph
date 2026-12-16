import JoinedMarks

/-!
Only the gaps within each group and the two gaps touching the retained
endpoints carry weights. The gaps between successive groups do not.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

def fees (b h : ℕ) (F : ℝ → ℝ → ℕ) :=
  (∑ u : Fin b, (cluster h u).gaps F) +
    2^(h-1)*F (west b) (column b h 1).lo + 2^(h-1)*F (column b h b).hi (east b)

def extra (b h : ℕ) (t y : ℝ) := fees b h (crosses (curve b h) t y)

theorem within (u : Fin b) (ly : 0 < y) (uy : y ≤ 1)
    (x : before h u < t) (z : t < after h u)
    (left : (cluster h u).lo ≤ t+curve b h*y)
    (right : t ≤ (cluster h u).hi+curve b h*y) :
    expected b h ≤ localCount b h t y + extra b h t y := by
  have hb := Fin.pos u
  have bd := (curve_bound hb h).1
  have ord := outside_bounds h u
  have edge := ends hb
  have ta := edge.1.le.trans (ord.1.trans x.le)
  have tb := (z.le.trans ord.2).trans edge.2.2.le
  have near := (placed h u).near ta tb le_rfl le_rfl bd.pos bd.small ly uy left right
  rw [(placed h u).size] at near
  have both := (comparison u ly.le x z).1
  rw [virtual] at both
  have rows := out_two u ly.le x z
  have lower : floorRow h u t y ≤ floorCount b h t y :=
    single_le_sum (f:=fun j => floorRow h j t y) (fun _ _ => Nat.zero_le _) (mem_univ _)
  have cg : (cluster h u).gaps (crosses (curve b h) t y) ≤ extra b h t y := by
    let f := fun j : Fin b => (cluster h j).gaps (crosses (curve b h) t y)
    have le : f u ≤ ∑ j, f j :=
      single_le_sum (f:=f) (fun _ _ => Nat.zero_le _) (mem_univ _)
    exact (le.trans (Nat.le_add_right _ _)).trans (Nat.le_add_right _ _)
  rw [localCount]
  omega

theorem over_all (b h : ℕ)
    (high : ∀ j : Fin (b+1), ∀ i : Fin (2^h),
      (t-path b h j.val i)*(path b h (j.val+1) i-t) < y) :
    expected b h ≤ localCount b h t y + extra b h t y := by
  have f : ceilingCount b h t y = expected b h := by
    have eq (j : Fin (b+1)) := row_full b h j.val t y (high j)
    simp [ceilingCount,eq,expected]
  rw [localCount,f]
  omega

theorem too_high (hb : 0 < b) (h : ℕ) (z : t ≤ 1) (hy : 1 < y) :
    expected b h ≤ localCount b h t y + extra b h t y := by
  apply over_all b h
  intro j i
  rcases lt_or_ge t (path b h j.val i) with h₁|h₁
  · have h₂ := h₁.trans (step hb (show j.val ≤ b by omega) i)
    exact (mul_neg_of_neg_of_pos (sub_neg.mpr h₁) (sub_pos.mpr h₂)).trans
      (zero_lt_one.trans hy)
  have g := (unit hb j.val i).1
  have g' := (unit hb (j.val+1) i).2
  exact (mul_le_of_le_one_right (sub_nonneg.mpr h₁) (show path b h (j.val+1) i-t ≤ 1
    by linarith)).trans_lt (by linarith)

end Joined

/-!
A shortfall at either end is repaired by the half-size outside fee.
If a point is too close to a label for this fee, use the count within
its group. The comparison is strict even at a boundary.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem low_end (u : Fin b) (ly : 0 < y)
    (x : before (h+1) u < t) (z : t < after (h+1) u)
    (low : y < (t-before (h+1) u)*(after (h+1) u-t))
    (pay : ((t+curve b (h+1)*y < (cluster (h+1) u).lo ∧ u.val = 0) ∨
      ((cluster (h+1) u).hi+curve b (h+1)*y < t ∧ u.val+1=b)))
    (rowBound : expected b (h+1) ≤ ceilingCount b (h+1) t y + 2^(h+1)) :
    expected b (h+1) ≤ localCount b (h+1) t y + extra b (h+1) t y := by
  have hb := Fin.pos u
  have edge := ends hb
  have ord := outside_bounds (h+1) u
  have lt : y < t-before (h+1) u := low.trans_le
    (mul_le_of_le_one_right (sub_nonneg.mpr x.le) (by linarith))
  have rt : y < after (h+1) u-t := low.trans_le
    (mul_le_of_le_one_left (sub_nonneg.mpr z.le) (by linarith))
  have sm := (curve_bound hb (h+1)).1.small
  have u₁ := mul_lt_of_lt_one_left ly (show curve b (h+1) < 1 by linarith)
  have enough : 2^h ≤ extra b (h+1) t y := by
    unfold extra fees
    rw [Nat.add_sub_cancel]
    rcases pay with ⟨m,j⟩|⟨m,j⟩
    · have eq : column b (h+1) 1 = cluster (h+1) u := by
        simpa only [j] using col (h+1) u
      have f : crosses (curve b (h+1)) t y (west b) (cluster (h+1) u).lo =
          1 := yes ⟨by linarith,m⟩
      rw [eq,f,mul_one]
      omega
    have eq : column b (h+1) b = cluster (h+1) u := by
      exact (congrArg (column b (h+1)) j.symm).trans (col _ _)
    have f : crosses (curve b (h+1)) t y (cluster (h+1) u).hi (east b) =
        1 := yes ⟨m, by linarith⟩
    rw [eq,f,mul_one]
    omega
  have floor : 2^h ≤ floorCount b (h+1) t y :=
    ((placed (h+1) u).minimum_lower low).trans
      (single_le_sum (f:=fun j => floorRow (h+1) j t y)
        (fun _ _ => Nat.zero_le _) (mem_univ u))
  have hm := pow_succ (2:ℕ) h
  rw [localCount]
  omega

theorem start_gap (u : Fin b) (first : u.val = 0) (ly : 0 < y) (uy : y ≤ 1)
    (a : west b < t) (l : t < (cluster (h+1) u).lo) :
    expected b (h+1) ≤ localCount b (h+1) t y + extra b (h+1) t y := by
  have hb := Fin.pos u
  have eq : before (h+1) u = west b := by rw [before,first]; rfl
  have x := eq.trans_lt a
  have space := (placed (h+1) u).space.order
  have z : t < after (h+1) u := by linarith
  have rows := out_one (h:=h+1) hb u.castSucc ly.le x
    (by change t < (column b _ (u.val+1)).lo; rwa [col])
  change _ + _ = _ + row b _ u.val _ _ at rows
  have cp := mul_pos (curve_bound hb (h+1)).1.pos ly
  rcases le_or_gt (cluster (h+1) u).lo (t+curve b (h+1)*y) with m|m
  · exact within u ly uy x z m (by linarith)
  rcases lt_or_ge y ((t-before (h+1) u)*(after (h+1) u-t)) with lo|hi
  · exact low_end u ly x z lo (.inl ⟨m,first⟩) (by omega)
  have all : row b (h+1) u.val t y = 2^(h+1) := by
    apply row_full
    intro j
    rw [on_col,first,path,← eq]
    exact (mul_lt_mul_of_pos_left
      (by have m := (placed (h+1) u).range ((enumeration _ _).label j); linarith) (sub_pos.mpr x)).trans_le hi
  rw [localCount]
  omega

theorem final_gap (u : Fin b) (last : u.val+1 = b) (ly : 0 < y) (uy : y ≤ 1)
    (r : (cluster (h+1) u).hi < t) (d : t < east b) :
    expected b (h+1) ≤ localCount b (h+1) t y + extra b (h+1) t y := by
  have hb := Fin.pos u
  have eq : after (h+1) u = east b := by rw [after,show u.val+2=b+1 by omega,last_col]; rfl
  have z := d.trans_eq eq.symm
  have space := (placed (h+1) u).space.order
  have x : before (h+1) u < t := by linarith
  have rows := out_one (h:=h+1) hb u.succ ly.le
    (by change (column b _ (u.val+1)).hi < t; rwa [col]) z
  change _ + _ = _ + row b _ (u.val+1) _ _ at rows
  have cp := mul_pos (curve_bound hb (h+1)).1.pos ly
  rcases le_or_gt t ((cluster (h+1) u).hi+curve b (h+1)*y) with m|m
  · exact within u ly uy x z (by linarith) m
  rcases lt_or_ge y ((t-before (h+1) u)*(after (h+1) u-t)) with lo|hi
  · exact low_end u ly x z lo (.inr ⟨m,last⟩) (by omega)
  have all : row b (h+1) (u.val+1) t y = 2^(h+1) := by
    apply row_full
    intro j
    rw [on_col,last,end_col,← eq]
    exact (mul_lt_mul_of_pos_right
      (sub_lt_sub_left (space.1.trans_le ((placed (h+1) u).range
        ((enumeration _ _).label j)).1) t) (sub_pos.mpr z)).trans_le hi
  rw [localCount]
  omega

end Joined

/-!
Locate the first column whose first label lies strictly to the right
of the query. This chooses a gap or a group, even at exact equality.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem crossed (hb : 0 < b) (h : ℕ) (i : Fin (b+1)) (ly : 0 < y) (uy : y ≤ 1)
    (x : (column b (h+1) i.val).hi < t)
    (z : t < (column b (h+1) (i.val+1)).lo) :
    expected b (h+1) ≤ localCount b (h+1) t y + extra b (h+1) t y := by
  by_cases first : i.val = 0
  · rw [first] at x z
    let v : Fin b := ⟨0,hb⟩
    rw [show column b (h+1) (0+1) = cluster (h+1) v from col _ v] at z
    exact start_gap v rfl ly uy x z
  let u : Fin b := ⟨i.val-1,by omega⟩
  have e : u.val+1=i.val := by change i.val-1+1=i.val; omega
  rw [← e,col] at x
  rcases Nat.eq_or_lt_of_le (show i.val ≤ b by omega) with last|ib
  · rw [last,last_col] at z
    exact final_gap u (e.trans last) ly uy x z
  let v : Fin b := ⟨i.val,ib⟩
  rw [show column b (h+1) (i.val+1) = cluster (h+1) v from col _ v] at z
  exact (between u v e ly.le x z).trans (Nat.le_add_right _ _)

theorem local_depth (hb : 0 < b) (h : ℕ) (ly : 0 < y) (ut : t ≤ 1) :
    expected b (h+1) ≤ localCount b (h+1) t y + extra b (h+1) t y := by
  rcases lt_or_ge 1 y with high|uy
  · exact too_high hb _ ut high
  rcases lt_or_ge (west b) t with x|x
  case inr =>
    apply over_all
    intro j i
    have g := ordered_columns hb (h+1) (Nat.zero_le j.val) j.isLt.le
    have le : t ≤ path b (h+1) j.val i :=
      x.trans (g.1.trans (bounds b _ i).1)
    have lt := le.trans (step hb (by omega : j.val ≤ b) i).le
    exact (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr le)
      (sub_nonneg.mpr lt)).trans_lt ly
  rcases lt_or_ge t (east b) with z|z
  case inr =>
    apply over_all
    intro j i
    have g := ordered_columns hb (h+1) (show j.val+1 ≤ b+1 by omega) le_rfl
    rw [last_col] at g
    have le : path b (h+1) (j.val+1) i ≤ t :=
      (bounds b _ i).2.trans (g.2.trans z)
    have lt := (step hb (by omega : j.val ≤ b) i).le.trans le
    exact (mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr lt)
      (sub_nonpos.mpr le)).trans_lt ly
  have ex : ∃ j : ℕ, t < (column b (h+1) (j+1)).lo :=
    ⟨b,by rw [last_col]; exact z⟩
  let k := Nat.find ex
  have le : k ≤ b := Nat.find_min' ex (by rw [last_col]; exact z)
  have next : t < (column b (h+1) (k+1)).lo := Nat.find_spec ex
  rcases lt_or_ge (column b (h+1) k).hi t with out|inside
  · exact crossed hb h ⟨k,by omega⟩ ly uy out next
  have kp : 0 < k := by
    by_contra! bad
    rw [show k = 0 by omega] at inside
    exact x.not_ge inside
  let u : Fin b := ⟨k-1,by omega⟩
  have eq : u.val+1=k := by change k-1+1=k; omega
  have g : (column b (h+1) k).lo ≤ t := by
    have m : ¬ t < (column b (h+1) (u.val+1)).lo := Nat.find_min ex
      (show u.val < k by omega)
    rwa [eq,not_lt] at m
  rw [← eq,col] at g inside
  have edge := (placed (h+1) u).space.order
  have cp := mul_pos (curve_bound hb (h+1)).1.pos ly
  exact within u ly uy (by linarith) (by linarith) (by linarith) (by linarith)

end Joined
