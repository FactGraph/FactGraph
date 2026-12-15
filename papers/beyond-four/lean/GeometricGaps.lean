import RepeatCover

/-!
Each block uses two reflected lists. The distances from the limiting
position decrease by a factor of four. The two lists stay far apart.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def δ (i : ℕ) : ℝ := (1/4 : ℝ)^i
def pos (i : ℕ) : ℝ := 1 - δ i
def stop (n i : ℕ) : ℝ := if i ≤ n then pos i else 1

theorem δ_pos (i) : 0 < δ i := by unfold δ; positivity
theorem δ_step (i) : δ (i+1) = δ i / 4 := by unfold δ; rw [pow_succ]; ring
theorem δ_le {i j} (le : i ≤ j) : δ j ≤ δ i :=
  pow_le_pow_of_le_one (by norm_num) (by norm_num) le
theorem δ_one (i) : δ i ≤ 1 := by simpa [δ] using δ_le (Nat.zero_le i)

@[simp] theorem pos_zero : pos 0 = 0 := by norm_num [pos, δ]
theorem pos_range (i) : 0 ≤ pos i ∧ pos i < 1 :=
  ⟨sub_nonneg.mpr (δ_one i),sub_lt_self _ (δ_pos i)⟩

theorem pos_mono : StrictMono pos := by
  apply strictMono_nat_of_lt_succ
  intro i
  unfold pos
  rw [δ_step]
  linarith [δ_pos i]

@[simp] theorem stop_zero (n) : stop n 0 = 0 := by simp [stop]
@[simp] theorem stop_end (n) : stop n (n+1) = 1 := by simp [stop]
theorem stop_range (n i) : 0 ≤ stop n i ∧ stop n i ≤ 1 := by
  unfold stop
  split
  · exact ⟨(pos_range i).1,(pos_range i).2.le⟩
  · norm_num

theorem stop_gap {i j} (lt : i < j) (le : j ≤ n+1) :
    stop n i + δ n ≤ stop n j := by
  rw [stop,if_pos (show i ≤ n by omega),stop]
  split
  next h =>
    have := δ_le h
    have := δ_le (show i+1 ≤ j by omega)
    rw [δ_step] at this
    unfold pos
    linarith [δ_le h,δ_pos i]
  next =>
    unfold pos
    linarith [δ_le (show i ≤ n by omega)]

theorem stop_lt {i j} (lt : i < j) (le : j ≤ n+1) : stop n i < stop n j :=
  lt_of_lt_of_le (lt_add_of_pos_right _ (δ_pos n)) (stop_gap lt le)

/-- Left endpoints and right endpoints of a gap on the first list. -/
def lo (i : Fin n) : ℝ := pos (i.val+1)
def hi (i : Fin n) : ℝ := stop n (i.val+2)

theorem lo_stop (i : Fin n) : lo i = stop n (i.val+1) := by
  exact (if_pos (show i.val+1 ≤ n by omega) : stop n (i.val+1) = _).symm

theorem gap (i : Fin n) : lo i + δ n ≤ hi i := by
  rw [lo_stop]
  exact stop_gap (Nat.lt_succ_self _) (by omega)

theorem bounds (i : Fin n) : 0 < lo i ∧ lo i < hi i ∧ hi i ≤ 1 := by
  refine ⟨?_,(lt_add_of_pos_right _ (δ_pos n)).trans_le (gap i),(stop_range _ _).2⟩
  exact pos_zero ▸ pos_mono (Nat.succ_pos i.val)

theorem no_gap (i : Fin n) (r : Fin (n+2)) :
    stop n r.val ≤ lo i ∨ hi i ≤ stop n r.val := by
  have step {a c} (h : a ≤ c) (hc : c ≤ n+1) : stop n a ≤ stop n c := by
    rcases h.eq_or_lt with e|l
    · rw [e]
    exact (stop_lt l hc).le
  rw [lo_stop]
  by_cases h : r.val ≤ i.val+1
  · exact Or.inl (step h (by omega))
  exact Or.inr (step (by omega : i.val+2 ≤ r.val) (by omega))

def σ (b : ℕ) : ℝ := 2 / (9 * b : ℝ)
def eps (b n : ℕ) : ℝ := σ b * δ n / 10
theorem σ_pos (hb : 0 < b) : 0 < σ b := by unfold σ; positivity
theorem scale_eq (hb : 0 < b) : σ b * (9 / 2 * b) = 1 := by
  unfold σ
  field_simp
theorem eps_bounds (hb : 0 < b) (n) : 0 < eps b n ∧ eps b n ≤ 1 / 10 := by
  have h := σ_pos hb
  have g := δ_pos n
  have : σ b ≤ 1 := by
    nlinarith [scale_eq hb, show (1:ℝ) ≤ b by exact_mod_cast hb]
  unfold eps
  exact ⟨by positivity, by nlinarith [δ_one n]⟩

def atBlock (j : Fin b) (x : ℝ) : ℝ := σ b * (9 / 2 * j.val + 1 / 4 + x)
theorem block_lt (j : Fin b) {x y} (lt : x < y) : atBlock j x < atBlock j y :=
  mul_lt_mul_of_pos_left (by linarith) (σ_pos (Fin.pos j))

theorem block_bounds (j : Fin b) {x : ℝ} (hx : 0 ≤ x) (lx : x ≤ 4) :
    0 < atBlock j x ∧ atBlock j x < 1 := by
  have h := σ_pos (Fin.pos j)
  unfold atBlock
  refine ⟨by positivity,?_⟩
  conv => rhs; rw [← scale_eq (Fin.pos j)]
  apply mul_lt_mul_of_pos_left _ h
  linarith [show (j.val:ℝ)+1 ≤ b by exact_mod_cast j.isLt]

theorem block_order {j k : Fin b} (lt : j < k) {x y} (hx : x ≤ 4) (hy : 0 ≤ y) :
    atBlock j x < atBlock k y := by
  unfold atBlock
  apply mul_lt_mul_of_pos_left _ (σ_pos (Fin.pos j))
  linarith [show (j.val:ℝ)+1 ≤ k.val by exact_mod_cast lt]

theorem reflect_t (j : Fin b) (x : ℝ) : atBlock j.rev (4-x) = 1 - atBlock j x := by
  have eq : (j.rev.val:ℝ) + 1 + j.val = b := by
    exact_mod_cast (show j.rev.val + 1 + j.val = b by rw [Fin.val_rev]; omega)
  unfold atBlock
  linear_combination scale_eq (Fin.pos j) + 9 / 2 * σ b * eq

end Bow
