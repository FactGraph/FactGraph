import TwoEnds

/-!
Test positions, including the two ends of each block. Distinct positions
remain distinct even when read in the reversed order.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

abbrev Place (b n : ℕ) := Fin b × Bool × Fin (n+2)
def shift (s : Bool) (x : ℝ) := if s then 4-x else x
def loc (n : ℕ) (s : Bool) (i : Fin (n+2)) := shift s (stop n i.val)
def param (v : Place b n) := atBlock v.1 (loc n v.2.1 v.2.2)
def testOn (v : Place b n) := onBow (eps b n) (param v)

theorem loc_bound (s : Bool) (i : Fin (n+2)) : 0 ≤ loc n s i ∧ loc n s i ≤ 4 := by
  obtain ⟨a,c⟩ := stop_range n i.val
  unfold loc shift
  split <;> constructor <;> linarith

theorem param_bound (v : Place b n) : 0 < param v ∧ param v < 1 :=
  block_bounds v.1 (loc_bound _ v.2.2).1 (loc_bound _ v.2.2).2

theorem stop_inj (i j : Fin (n+2)) (h : stop n i.val = stop n j.val) : i = j := by
  rcases lt_trichotomy i.val j.val with l|e|l
  · exact ((stop_lt l (by omega : j.val ≤ n+1)).ne h).elim
  · exact Fin.ext e
  exact ((stop_lt l (by omega : i.val ≤ n+1)).ne h.symm).elim

theorem param_inj : Function.Injective (param (b:=b) (n:=n)) := by
  rintro ⟨j,s,i⟩ ⟨k,t,l⟩ e
  change atBlock j (loc n s i) = atBlock k (loc n t l) at e
  obtain ⟨a,c⟩ := loc_bound s i
  obtain ⟨d,f⟩ := loc_bound t l
  rcases lt_trichotomy j k with jk|rfl|kj
  · exact ((block_order jk c d).ne e).elim
  · have eq := (show StrictMono (atBlock j) from fun _ _ h => block_lt j h).injective e
    have x := stop_range n i.val
    have y := stop_range n l.val
    cases s <;> cases t <;> simp only [loc,shift,Bool.false_eq_true,if_false,if_true] at eq
    · rw [stop_inj i l eq]
    · linarith
    · linarith
    · rw [stop_inj i l (by linarith)]
  exact ((block_order kj f a).ne e.symm).elim

def other (v : Place b n) : Place b n := (v.1.rev,!v.2.1,v.2.2)
@[simp] theorem test_other (v : Place b n) : testOn (other v) = (testOn v).rev := by
  have e : param (other v) = 1 - param v := by
    rcases v with ⟨j,s,i⟩
    change atBlock j.rev (loc n (!s) i) = 1 - atBlock j (loc n s i)
    rw [← reflect_t]
    cases s <;> simp [loc,shift]
  unfold testOn
  rw [e,bow_rev]

theorem ordered (j : Fin b) {x y : ℝ} : atBlock j x < atBlock j y ↔ x < y :=
  (show StrictMono (atBlock j) from fun _ _ h => block_lt j h).lt_iff_lt
theorem ordered_le (j : Fin b) {x y : ℝ} : atBlock j x ≤ atBlock j y ↔ x ≤ y :=
  (show StrictMono (atBlock j) from fun _ _ h => block_lt j h).le_iff_le

theorem par_gap (j : Fin b) (i : Fin n) (v : Place b n) :
    param v ≤ atBlock j (lo i) ∨ atBlock j (hi i) ≤ param v := by
  obtain ⟨a,l,c⟩ := bounds i
  obtain ⟨d,f⟩ := loc_bound v.2.1 v.2.2
  rcases lt_trichotomy v.1 j with lt|eq|lt
  · exact Or.inl (block_order lt f a.le).le
  · unfold param
    rw [eq,ordered_le,ordered_le]
    unfold loc shift
    split
    · exact Or.inr (by linarith [(stop_range n v.2.2.val).2])
    exact no_gap _ _
  exact Or.inr (block_order lt (c.trans (by norm_num)) d).le

theorem distinct_block (n : ℕ) (j : Fin b) (s : Bool) (r : Fin (n+2))
    {k : Fin b} (ne : j ≠ k) : aboveAll k n (testOn (j,s,r)) := by
  intro l u hl lu hu
  unfold testOn
  rw [on_level]
  have ep := (eps_bounds (Fin.pos j) n).1
  obtain ⟨a,c⟩ := loc_bound s r
  change 0 < eps b n * (atBlock j (loc n s r)-_) * (atBlock j (loc n s r)-_)
  rcases ne.lt_or_gt with lt|lt
  · apply mul_pos_of_neg_of_neg
    · exact mul_neg_of_pos_of_neg ep (sub_neg.mpr (block_order lt c hl))
    exact sub_neg.mpr (block_order lt c (hl.trans lu.le))
  exact mul_pos (mul_pos ep (sub_pos.mpr (block_order lt (lu.le.trans hu) a)))
    (sub_pos.mpr (block_order lt hu a))

theorem left_point (j : Fin b) (r : Fin (n+2)) :
    testOn (j,false,r) = onBow (eps b n) (atBlock j (stop n r.val)) := rfl
theorem right_point (j : Fin b) (r : Fin (n+2)) :
    testOn (j,true,r) = (testOn (j.rev,false,r)).rev := by
  rw [← test_other]
  simp [other]

end Bow
