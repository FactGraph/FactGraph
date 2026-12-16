import CornerSteps

/-!
Cover one interval of 77,824 depths. Adding one original group per
side advances every interval by exactly that width. The new group
increases the margin above five by 4,096.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K t v : ℕ}

def floorK (b : ℕ) (l : List ℕ) := 77824*b+32768+bill l+2*debt 57344 l

def valueZ (b : ℕ) (l : List ℕ) := 53248*b + reward l

/-- The upper endpoint is excluded. Choose either triples alone
or a binary selection followed by at most 23 triples. -/
def CheckRow (b : ℕ) (l : List ℕ) (j lo hi : ℕ) : Prop :=
  2 ≤ b ∧ floorK b l = lo ∧
    (2*(hi-1)+8 ≤ 3*valueZ b l ∨
     (phase (2^j) j ≤ debt 57344 l ∧ hi ≤ lo+24*2^j ∧
      2*lo+penalty j+8 ≤ 3*valueZ b l))

instance (b : ℕ) (l : List ℕ) (j lo hi : ℕ) : Decidable (CheckRow b l j lo hi) := by
  unfold CheckRow
  infer_instance

theorem interval (b : ℕ) (l : List ℕ) (j lo hi : ℕ) (row : CheckRow b l j lo hi)
    (a : lo ≤ v) (z : v < hi) (eq : K = v+77824*t) :
    5*K+4096*t+8 ≤ needed (K-1) := by
  obtain ⟨hb,e,test⟩ := row
  have base := install (start13 (b:=b+t) (by omega)) l
  have ep : 77824*(b+t)+32768+bill l+2*debt 57344 l = lo+77824*t := by
    unfold floorK at e
    omega
  have extra : 53248*(b+t)+reward l = valueZ b l + 53248*t := by
    unfold valueZ
    omega
  rw [extra] at base
  rcases test with fromBelow|⟨wide,top,fee⟩
  · have h := base.finish (r:=v-lo) (by omega : 0 < K) (by omega)
    omega
  have h := digits base le_rfl wide (by omega : 0 < K) (by omega) (by omega)
  omega

theorem period (start : 4800512 ≤ v) (stop : v < 4878336) (eq : K = v+77824*t) :
    5*K+4096*t+8 ≤ needed (K-1) := by
  by_cases h0 : v < 4812800
  · exact interval 59 [12,10] 9 4800512 4812800 (by decide)
      (by omega) (by omega) eq
  by_cases h1 : v < 4825088
  · exact interval 59 [12,11] 9 4812800 4825088 (by decide)
      (by omega) (by omega) eq
  by_cases h2 : v < 4837376
  · exact interval 59 [12,11,10] 9 4825088 4837376 (by decide)
      (by omega) (by omega) eq
  by_cases h3 : v < 4848768
  · exact interval 59 [12,11,10,9,9] 0 4837376 4848768 (by decide)
      (by omega) (by omega) eq
  by_cases h4 : v < 4858368
  · exact interval 59 [12,11,10,9,9,8,8,7,7,6] 0 4848768 4858368 (by decide)
      (by omega) (by omega) eq
  by_cases h5 : v < 4865024
  · exact interval 59 [12,11,10,10,9,8,8,7] 0 4858368 4865024 (by decide)
      (by omega) (by omega) eq
  by_cases h6 : v < 4868864
  · exact interval 59 [12,11,10,10,9,9,8,7] 0 4865024 4868864 (by decide)
      (by omega) (by omega) eq
  by_cases h7 : v < 4870912
  · exact interval 59 [12,11,10,10,9,9,8,7,7,6,6] 0 4868864 4870912 (by decide)
      (by omega) (by omega) eq
  by_cases h8 : v < 4872192
  · exact interval 59 [12,11,10,10,9,9,8,8,7,6] 0 4870912 4872192 (by decide)
      (by omega) (by omega) eq
  exact interval 60 [12,9] 8 4872192 4878336 (by decide)
      (by omega) (by omega) eq

theorem onward (start : 4800512 ≤ K) :
    5*K+4096*((K-4800512)/77824)+8 ≤ needed (K-1) := by
  let v := 4800512+(K-4800512)%77824
  exact period (v:=v) (by unfold v; omega) (by unfold v; omega) (by unfold v; omega)

end Joined.Corner
