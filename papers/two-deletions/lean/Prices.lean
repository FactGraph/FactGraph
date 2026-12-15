import Sizes

/-!
Turn the integer checks into prices paid by probabilities. A common
neighbour gets half the order probability because two edges can finish.
-/

noncomputable section
namespace Two

variable {N r a b m k : ℕ}

def H (l : ℕ) : ℝ := 1 / (D l : ℝ)
def win (r : ℕ) : ℝ := 1 / (C r : ℝ)
def share (a : ℕ) : ℝ := 1 / (a : ℝ)
def pay (N r a : ℕ) : ℝ := min (H (N+a-2)) (2 * H (r+M N))

/-- Price for one non-leaf endpoint, doubled. -/
def Side (N r a : ℕ) : Prop :=
  ((N-r : ℕ) : ℝ) + 2 * share a <
    (T N : ℝ) * (win r + 2 * ((r-1-a : ℕ) : ℝ) * pay N r a)

def leafCredit (N r b : ℕ) : ℝ :=
  (tie N r b : ℝ)*H r + ((b-1-tie N r b : ℕ) : ℝ)*H (N-1) +
    4*((r-b-1 : ℕ) : ℝ)*H (r+M N)

def Leaf (N r b : ℕ) : Prop :=
  ((N-r : ℕ) : ℝ) + 1 + share b < (T N : ℝ) * (win r + leafCredit N r b)

theorem H_anti {l s : ℕ} (low : 3 ≤ l) (sub : l ≤ s) : H s ≤ H l := by
  exact one_div_le_one_div_of_le (by exact_mod_cast posD low) (by exact_mod_cast monoD sub)

theorem tie_le (hb : 1 ≤ b)
    (step : W N ≤ W (N-1) + b*(N-r+1)) : tie N r b ≤ b-1 := by
  unfold tie
  split
  · by_cases h : b = 1
    · subst b
      simp only [one_mul] at *
      omega
    omega
  omega

private theorem side_real (hr : 3 ≤ r) (ha : 1 ≤ a) (hm : 1 ≤ m)
    (h : sideTest N r a m k = true) :
    ((N-r : ℕ) : ℝ) + 2*share a <
    (T N : ℝ)*(win r + 2*((r-1-a : ℕ) : ℝ)*((k : ℝ)/m)) := by
  unfold sideTest at h
  have eq := of_decide_eq_true h
  have hp : 0 < C r := posC (by omega)
  have ht : (((N-r : ℕ) : ℝ)*a+2)*C r*m <
      (T N : ℝ)*a*(m+2*((r-1-a : ℕ) : ℝ)*k*C r) := by exact_mod_cast eq
  unfold share win
  field_simp
  linarith only [ht]

private theorem leaf_real (hn : 4 ≤ N) (hr : 3 ≤ r) (hb : 1 ≤ b)
    (h : leafTest N r b = true) : Leaf N r b := by
  dsimp [leafTest] at h
  have eq := of_decide_eq_true h
  have hp := posC (show 2 ≤ r by omega)
  have he := posD hr
  have hf := posD (show 3 ≤ N-1 by omega)
  have hg := posD (show 3 ≤ r+M N by omega)
  have ht : ((((N-r : ℕ) : ℝ)+1)*b+1)*C r*D r*D (N-1)*D (r+M N) <
    (T N : ℝ)*b*(D r*(D (N-1) : ℝ)*D (r+M N) + C r*((tie N r b : ℝ)*D (N-1)*D (r+M N)+
      ((b-1-tie N r b : ℕ) : ℝ)*D r*D (r+M N) + 4*((r-b-1 : ℕ) : ℝ)*D r*D (N-1))) := by
    exact_mod_cast eq
  unfold Leaf share win leafCredit H
  field_simp
  linarith only [ht]

theorem small_side (hn : 4 ≤ N) (hu : N < 64) (hr : 3 ≤ r) (lt : r < N)
    (ha : 2 ≤ a) (le : a < r) : Side N r a := by
  have ok := small_check hn hu
  rw [atSize, Bool.and_eq_true] at ok
  have row := get ok.2 lt
  rw [if_pos hr] at row
  have test := get row le
  rw [Bool.and_eq_true, if_pos ha, Bool.and_eq_true] at test
  unfold Side pay H
  rcases le_total (1 / (D (N+a-2) : ℝ)) (2 * (1 / (D (r+M N) : ℝ))) with low|low
  · rw [min_eq_left low]
    simpa using side_real hr (by omega) (posD (by omega)) test.1.1
  · rw [min_eq_right low]
    simpa [div_eq_mul_inv] using side_real hr (by omega) (posD (by omega)) test.1.2

theorem small_leaf (hn : 4 ≤ N) (hu : N < 64) (hr : 3 ≤ r) (lt : r < N)
    (hb : 1 ≤ b) (le : b < r) (deg : b ≤ N-r+1)
    (step : W N ≤ W (N-1) + b*(N-r+1)) : Leaf N r b := by
  have ok := small_check hn hu
  rw [atSize, Bool.and_eq_true] at ok
  have row := get ok.2 lt
  rw [if_pos hr] at row
  have test := get row le
  rw [Bool.and_eq_true] at test
  have h := test.2
  rw [if_pos (And.intro hb (And.intro deg step))] at h
  exact leaf_real hn hr hb h

end Two
