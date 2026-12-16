import JoinedCuts

/-!
At a numbered mark, all lower cuts away from its group miss.
The count in the two incident rows agrees with the old count.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem ordered_columns (hb : 0 < b) (h : ℕ) (ij : i ≤ j) (endpt : j ≤ b+1) :
    (column b h i).lo ≤ (column b h j).lo ∧
    (column b h i).hi ≤ (column b h j).hi := by
  rcases ij.eq_or_lt with rfl|lt
  · exact ⟨le_rfl,le_rfl⟩
  have sep := (separate hb h lt endpt).le
  exact ⟨(limits hb h i).2.1.trans sep,sep.trans (limits hb h j).2.1⟩

theorem remote (u : Fin b) (lt : (cluster h u).lo ≤ t)
    (rt : t ≤ (cluster h u).hi) (pos : 0 ≤ y) :
    floorCount b h t y = floorRow h u t y := by
  apply sum_eq_single u
  · intro v _ ne
    apply (placed h v).empty_lower pos
    rcases lt_or_gt_of_ne ne with k|k
    · right
      have s := (ordered_columns (Fin.pos u) h (i:=v.val+2) (j:=u.val+1)
        (by omega) (by omega)).1
      rw [col] at s
      exact s.trans lt
    left
    have s := (ordered_columns (Fin.pos u) h (i:=u.val+1) (j:=v.val)
      (by omega) (by omega)).2
    rw [col] at s
    exact rt.trans s
  simp

theorem outside_bounds (h : ℕ) (u : Fin b) :
    west b ≤ before h u ∧ after h u ≤ east b := by
  have i := ordered_columns (Fin.pos u) h (Nat.zero_le u.val) (by omega)
  have j := ordered_columns (Fin.pos u) h (show u.val+2 ≤ b+1 by omega) le_rfl
  rw [last_col] at j
  exact ⟨i.2,j.1⟩

theorem label (u : Fin b) (m : (cluster h u).has t) :
    localCount b h t 0 = expected b h := by
  obtain ⟨lt,rt⟩ := (placed h u).range m
  have x := (placed h u).space.order.1.trans_le lt
  have z := rt.trans_lt (placed h u).space.order.2.2.1
  have r := outside_bounds h u
  have edge := ends (Fin.pos u)
  have count := (placed h u).at_label ((edge.1.le).trans r.1) (r.2.trans edge.2.2.le) m
  rw [(placed h u).size] at count
  have eq := (comparison u (le_refl 0) x z).2 rfl
  rw [virtual,count] at eq
  have top' := out_two u (le_refl 0) x z
  have w : atSite (west b) t 0 = 0 := no fun j => (r.1.trans_lt x).ne' j.1
  have d : atSite (east b) t 0 = 0 := no fun j => (z.trans_le r.2).ne j.1
  rw [localCount,remote u lt rt (le_refl 0),w,d]
  omega

end Joined

/-!
At the two retained endpoints the n incident links all miss.
Exactly n isolating cuts replace them.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem end_floors (b h : ℕ) (pos : 0 ≤ y)
    (out : t ≤ west b ∨ east b ≤ t) : floorCount b h t y = 0 := by
  apply sum_eq_zero
  intro u _
  exact (placed h u).empty_lower pos (out.imp
    (fun m => m.trans (outside_bounds h u).1) (fun m => (outside_bounds h u).2.trans m))

theorem at_west (hb : 0 < b) (h : ℕ) : localCount b h (west b) 0 = expected b h := by
  have one := one_row (fun k : Fin (b+1) => row b h k.val (west b) 0)
    ⟨0,by omega⟩ (2^h) (by
    intro j ne
    apply clear hb (by omega) (le_refl _)
    exact .inl (separate hb h (show 0 < j.val from Nat.pos_of_ne_zero
      (fun e => ne (Fin.ext e))) (by omega)))
  have first : row b h 0 (west b) 0 = 0 := by simp [row,over,path,tick]
  change ceilingCount b h (west b) 0 + _ = expected b h + row b h 0 _ _ at one
  rw [first] at one
  rw [localCount,end_floors _ _ (le_refl _) (.inl le_rfl)]
  have n : atSite (east b) (west b) 0 = 0 := no fun j => (ends hb).2.1.ne j.1
  rw [n,atSite,yes ⟨rfl,rfl⟩]
  omega

theorem at_east (hb : 0 < b) (h : ℕ) : localCount b h (east b) 0 = expected b h := by
  have one := one_row (fun k : Fin (b+1) => row b h k.val (east b) 0)
    ⟨b,by omega⟩ (2^h) (by
    intro j ne
    apply clear hb (by omega) (le_refl _)
    right
    have neq : j.val ≠ b := fun e => ne (Fin.ext e)
    have le := separate hb h (show j.val+1 < b+1 by omega) le_rfl
    rw [last_col] at le
    exact le)
  have last : row b h b (east b) 0 = 0 := by simp [row,over,end_col,tick]
  change ceilingCount b h (east b) 0 + _ = expected b h + row b h b _ _ at one
  rw [last] at one
  rw [localCount,end_floors _ _ (le_refl _) (.inr le_rfl)]
  have n : atSite (west b) (east b) 0 = 0 := no fun j => (ends hb).2.1.ne' j.1
  rw [n,atSite,yes ⟨rfl,rfl⟩]
  omega

end Joined

/-!
Only one row can be short between successive groups. Both adjacent
groups are present in the floor count, so no extra payment is required.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem between (u v : Fin b) (succ : u.val+1=v.val) (pos : 0 ≤ y)
    (x : (cluster (h+1) u).hi < t) (z : t < (cluster (h+1) v).lo) :
    expected b (h+1) ≤ localCount b (h+1) t y := by
  have a : after (h+1) u = (cluster (h+1) v).lo := by
    rw [after,show u.val+2=v.val+1 by omega,col]
  have d : before (h+1) v = (cluster (h+1) u).hi := by rw [before,← succ,col]
  have left := placed (h+1) u
  have right := placed (h+1) v
  rw [a] at left
  rw [d] at right
  have c := left.junction right (enumeration _ u) (enumeration _ v) x z y
  have rows := out_one (h:=h+1) (Fin.pos u) v.castSucc pos
    (by change (column b _ v.val).hi < t; rw [← succ,col]; exact x)
    (by change t < (column b _ (v.val+1)).lo; rw [col]; exact z)
  have row_eq : row b (h+1) v.val t y = ∑ i, over (num (h+1) u i) (num (h+1) v i) t y := by
    rw [row,on_col,← succ,on_col]
  change ceilingCount b (h+1) t y + _ = _ + row b _ v.val t y at rows
  rw [row_eq] at rows
  have both : floorRow (h+1) u t y + floorRow (h+1) v t y ≤ floorCount b (h+1) t y := by
    have ne : u ≠ v := fun m => by subst v; omega
    let f := fun i : Fin b => floorRow (h+1) i t y
    have sub : ({u,v} : Finset (Fin b)) ⊆ univ := subset_univ _
    have bound := sum_le_sum_of_subset (f:=f) sub
    simpa [f,ne,floorCount] using bound
  rw [floorRow,floorRow,a,d] at both
  rw [localCount]
  omega

end Joined
