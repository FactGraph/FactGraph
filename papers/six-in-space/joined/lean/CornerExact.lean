import CornerBoundary
import CornerPeriod

/-!
The cutoff is the same with triples or with a fourth cut for
each final unit. Only the triples are needed for the lower bound.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Gap

def winsAt (extra K : ℕ) : Prop :=
  ∃ (L b : ℕ) (t : List ℕ) (r : ℕ), 0 < L ∧ 2 ≤ b ∧
    start L b + bill t + 2*debt (initial L) t + r = K ∧
    2*K < 3*(earned L b + reward t) + extra*r

theorem cutoff (extra N : ℕ) (cap : extra ≤ 1) :
    (∀ K ≥ N, winsAt extra K) ↔ 4800512 ≤ N := by
  constructor
  · intro a
    by_contra! bad
    obtain ⟨L,b,t,r,_,hb,cost,gain⟩ := a 4800511 (by omega)
    have fee : extra*r ≤ r := by simpa using Nat.mul_le_mul_right r cap
    have miss := last_failure hb t cost.le
    omega
  intro lo K hk
  obtain ⟨b,t,hb,room,hits⟩ := make_list (lo.trans hk)
  refine ⟨13,b,t,K-floorK b t,by decide,hb,?_,?_⟩
  · change floorK b t + (K-floorK b t) = K
    omega
  · change 2*K < 3*valueZ b t + _
    omega

end Gap

end Joined.Corner
