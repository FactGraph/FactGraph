import BatchFill

/-!
Two depths where the old score ties or falls short of five times
the depth. Both now give strict improvements for ordinary point sets.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K L b r a : ℕ}

def value (L b a r : ℕ) :=
  a*score b L+3*r+gain (cap L) r

theorem equation (l : 0 < L) (sz : K = a*cost L b+r) :
    value L b a r = 3*K + 3*a*b*H L*L + gain (cap L) r := by
  have h := sum_six l sz
  unfold value
  unfold cost at sz
  unfold loss at h
  nlinarith only [h,sz]

theorem thirteen {K b r : ℕ} (p : 2 ≤ b) (sz : K = 77824*b+147456+r) :
    3*K + 159744*b + gain 8193 r ≤ needed (K-1) := by
  have m : K = 1*cost 13 b+r := by norm_num [cost,H]; omega
  have t : value 13 b 1 r ≤ needed (K-1) := improved (by decide) p (by decide) m
  rw [equation (by decide) m] at t
  norm_num [cap,H] at t
  exact le_trans (by omega) t

theorem former_tie : 5*5830656+2046 ≤ needed (5830656-1) := by
  exact le_trans (by decide) (thirteen (b:=73) (r:=2048) (by decide) (by decide))

theorem last_before : 5*8630271+69617 ≤ needed (8630271-1) := by
  have m : 8630271 = 1*cost 14 50+126975 := by decide
  have a : value 14 50 1 126975 ≤ needed (8630271-1) :=
    improved (by decide) (by decide) (by decide) m
  rw [equation (by decide) m] at a
  exact le_trans (by decide) a

end Joined.Batch
