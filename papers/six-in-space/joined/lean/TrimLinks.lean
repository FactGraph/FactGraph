import TrimSites

/-!
At a gap, take a suffix of the left group and a prefix of
the right group. Their links have no retained mark in their spans.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Trim
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h u i : ℕ} {t : ℝ} {p : Pt}

theorem reverse {l r : Fin b} (adj : l.val+1 = r.val) (j : Fin (2^h)) :
    rankAt h r j = (rankAt h l j).rev := by
  unfold rankAt
  by_cases e : l.val % 2 = 0
  · rw [if_neg (show ¬ r.val % 2 = 0 by omega),if_pos e]
    rfl
  rw [if_pos (show r.val % 2 = 0 by omega),if_neg e]
  exact (Fin.rev_rev j).symm

theorem apart {l r : Fin b} (adj : l.val+1 = r.val)
    {j : Fin (2^h)} (tail : (rankAt h l j).rev.val < u) (m : middle b h u t) :
    t < num h l j ∨ num h r j < t := by
  have hb := Fin.pos l
  have before : west b < num h l j := by
    have sep := separate hb h (show 0 < l.val+1 by omega) (by omega)
    rw [col,column,Tree.hi] at sep
    exact sep.trans_le ((built h l).range ((enumeration h l).label j)).1
  have after : num h r j < east b := by
    have sep := separate hb h (show r.val+1 < b+1 by omega) le_rfl
    rw [col,last_col,Tree.lo] at sep
    exact ((built h r).range ((enumeration h r).label j)).2.trans_lt sep
  rcases m with rfl|rfl|⟨k,i,left,right,rfl⟩
  · exact .inl before
  · exact .inr after
  by_cases a : k = l
  · subst k
    left
    apply (byRank h l).strictMono
    rw [Fin.val_rev] at tail right
    exact Fin.lt_iff_val_lt_val.mpr (by omega)
  by_cases d : k = r
  · subst k
    right
    apply (byRank h r).strictMono
    rw [reverse adj]
    exact (show (rankAt h l j).rev.val < i.val by omega)
  have x := (built h k).range (byRank_mem h k i)
  have ne : k.val ≠ r.val := fun eq => d (Fin.ext eq)
  have nk : k.val ≠ l.val := fun eq => a (Fin.ext eq)
  rcases lt_or_ge k.val l.val with lt|lt
  · have sep := separate hb h (show k.val+1 < l.val+1 by omega) (by omega)
    rw [col,col] at sep
    exact .inl (x.2.trans_lt (sep.trans_le ((built h l).range ((enumeration h l).label j)).1))
  have sep := separate hb h (show r.val+1 < k.val+1 by omega) (by omega)
  rw [col,col] at sep
  exact .inr (((built h r).range ((enumeration h r).label j)).2.trans_lt (sep.trans_le x.1))

theorem side_cases (hb : 0 < b) (z : kept b h u p) :
    0 ≤ p.c ∨ ∃ x, middle b h u x ∧ p = onBow (curve b h) x := by
  have e := (sites hb h).bend
  rcases z with a|a|a
  · rcases a with rfl|a
    · exact .inl le_rfl
    exact .inr a
  · rcases a with k|⟨x,m,k⟩
    · left
      change 0 ≤ p.rot.b
      rw [k]
      exact le_rfl
    obtain ⟨l,w⟩ := mark_bounds hb (old_mark m)
    have v := (on_bounds e.pos e.small l w).2.2.1
    exact .inl (show 0 ≤ p.rot.b from k.symm ▸ v.le)
  rcases a with k|⟨x,m,k⟩
  · left
    change 0 ≤ p.rot.rot.a
    rw [k]
    exact zero_le_one
  obtain ⟨l,w⟩ := mark_bounds hb (old_mark m)
  have v := (on_bounds e.pos e.small l w).1
  exact .inl (show 0 ≤ p.rot.rot.a from k.symm ▸ v.le)

theorem covers (hb : 0 < b) (ib : i ≤ b) (j : Fin (2^h))
    (none : ∀ t, middle b h u t → t < path b h i j ∨ path b h (i+1) j < t)
    (m : kept b h u p) :
    over (path b h i j) (path b h (i+1) j) p.t (height (curve b h) p) = 1 := by
  have s := shape hb h u
  have a := unit hb i j
  have d := unit hb (i+1) j
  apply yes
  rcases side_cases hb m with c|⟨x,f,rfl⟩
  · have r := (s.form p m).span
    rw [above_line s.bend.pos,line]
    exact add_pos_of_nonneg_of_pos c (secant_pos s.bend.pos a.1 a.2 d.1 d.2 r.1 r.2)
  rw [low_site,on_t]
  have k := step hb ib j
  rcases none x f with l|l
  · exact mul_neg_of_neg_of_pos (by linarith) (by linarith)
  exact mul_neg_of_pos_of_neg (by linarith) (by linarith)

def eligible (b h u i : ℕ) (j : Fin (2^h)) :=
  ∀ t, middle b h u t → t < path b h i j ∨ path b h (i+1) j < t

theorem count {l r : Fin b} (adj : l.val+1 = r.val) (size : u ≤ 2^h) :
    u ≤ ∑ j : Fin (2^h), tick (eligible b h u (l.val+1) j) := by
  let insert (a : Fin u) := (rankAt h l).symm (Fin.castLE size a).rev
  have inj : Function.Injective insert := by
    intro i j e
    have w := (rankAt h l).symm.injective e
    have g := congrArg Fin.rev w
    simp only [Fin.rev_rev] at g
    exact Fin.ext (congrArg (fun a : Fin (2^h) => a.val) g)
  have pay (a : Fin u) : tick (eligible b h u (l.val+1) (insert a)) = 1 := by
    apply yes
    intro t m
    rw [on_col,show l.val+1+1=r.val+1 by omega,on_col]
    apply apart adj _ m
    simp [insert]
  have le := sum_le_sum_of_subset (subset_univ (univ.image insert))
    (f:=fun j => tick (eligible b h u (l.val+1) j))
  rw [sum_image inj.injOn] at le
  simpa only [pay,sum_const,card_univ,Fintype.card_fin,smul_eq_mul,mul_one] using le

end Joined.Trim
