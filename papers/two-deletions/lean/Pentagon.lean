import HalfCertificate
import Mathlib.Data.Fin.VecNotation

/-!
Proper half-spaces in every dimension. The plane uses a pentagon after
Jobson, Kézdy and Lehel, with one inequality per polygon.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

namespace Cert

def line : Data 1 6 where
  u := ![![1], ![1], ![1], ![-1], ![-1], ![-1]]
  a := ![-1,-2,-3,-1,-2,-3]
  conflicts := {{0,3},{0,4},{0,5},{1,3},{1,4},{1,5},{2,3},{2,4},{2,5}}
  witnesses := {![-3],![3]}

def pentagon : Data 2 10 where
  u := ![![-2,0], ![-1,-4], ![2,-2], ![2,2], ![-1,4],
          ![2,0], ![0,2], ![-1,2], ![-1,-2], ![0,-2]]
  a := ![-2,-2,-2,-2,-2,3,3,3,3,3]
  conflicts := {{4,1,5},{0,2,6},{1,3,7},{2,4,8},{3,0,9}}
  witnesses := {![2,0],![1,2],![-2,1],![-2,-1],![1,-2]}

theorem six : halfSize 1 2 6 := example_of line (by decide +kernel)

theorem ten : halfSize 2 2 10 := example_of pentagon (by decide +kernel)

end Cert

theorem exact_helly (hd : 1 ≤ d) :
    IsGreatest {m | halfSize d 2 m} (W (d+3)) ∧
    IsGreatest {m | convexSize d 2 m} (W (d+3)) ∧
    IsGreatest {m | edgeSize (d+1) 2 m} (W (d+3)) := by
  by_cases big : 3 ≤ d
  · exact helly big
  have hit : halfSize d 2 (W (d+3)) := by
    rcases (show d = 1 ∨ d = 2 by omega) with rfl|rfl
    · exact Cert.six
    · exact Cert.ten
  have more := include_half hit
  have top := convex_to_edge more
  exact ⟨⟨hit, fun _ h => edge_cap (convex_to_edge (include_half h))⟩,
    ⟨more, fun _ h => edge_cap (convex_to_edge h)⟩,
    ⟨top, fun _ h => edge_cap h⟩⟩

theorem exact_edges (hn : 2 ≤ n) : IsGreatest {m | edgeSize n 2 m} (W (n+2)) := by
  cases n with
  | zero => omega
  | succ d => exact (exact_helly (d := d) (by omega)).2.2

end Two
