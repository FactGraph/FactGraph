import CornerProfile
import CornerThree

/-!
The preceding depth defeats every untrimmed score with one
starting configuration, any list of corner pairs and up to four
cuts per final unit. The geometric trimming move is outside this test.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Gap

private theorem cases_left {L b r : ℕ} {t : List ℕ}
    (choice : (L=13 ∧ (b=58 ∨ b=59)) ∨ (L=14 ∧ b=26))
    (sm : ∀ i ∈ t, i < L) (win : Wins L b t r) : False := by
  obtain ⟨x,y,z,w,hw,hu,hr,h11,h12,h13⟩ := profile (by omega : L ≤ 14) t sm
  obtain ⟨cost,gain⟩ := win
  have c11 : 0 < y → start L b + 12*units t + 26624*(y+1) +
      57344*z + 122880*w + r ≤ 4800511 := by
    intro hy
    have a := tail 11 (initial L) t (by omega)
    norm_num at a
    omega
  have c12 : 0 < z → start L b + 12*units t +
      57344*(z+1) + 122880*w + r ≤ 4800511 := by
    intro hz
    have a := tail 12 (initial L) t (by omega)
    norm_num at a
    omega
  have c13 : 0 < w → start L b + 12*units t +
      122880*(w+1) + r ≤ 4800511 := by
    intro h
    have a := tail 13 (initial L) t (by omega)
    norm_num at a
    omega
  have raw : start L b + 14*units t + reward t + r ≤ 4800511 := by
    rw [split_bill] at cost
    omega
  have total : start L b + 12*units t + 2*initial L + r ≤ 4800511 := by
    have a := minimum (initial L) t
    omega
  clear sm h11 h12 h13 cost
  rcases choice with ⟨rfl, rfl|rfl⟩|⟨rfl,rfl⟩
  · norm_num [start,earned,h] at raw gain c11 c12 hw
    have one : z = 1 := by omega
    by_cases p : 2 ≤ y
    · specialize c11 (by omega)
      omega
    omega
  · norm_num [start,earned,initial,h] at total gain hw
    have one : z = 1 := by omega
    omega
  · norm_num [start,earned,h] at raw gain c11 c12 c13
    have one : w = 1 := by omega
    have next : z = 1 := by omega
    by_cases p : 2 ≤ y
    · specialize c11 (by omega)
      omega
    omega

theorem last_failure {L b r : ℕ} (hb : 2 ≤ b) (t : List ℕ)
    (cost : start L b + bill t + 2*debt (initial L) t + r ≤ 4800511) :
    3*4800511 + 3*(earned L b + reward t) + r ≤ 5*4800511 := by
  by_contra! better
  have w : Wins L b t r := ⟨cost,by omega⟩
  obtain ⟨lo,hi⟩ := between hb w
  obtain ⟨_,_,_,_,sm,win⟩ := fewer lo w
  exact cases_left (three lo hi sm win) sm win

end Gap

end Joined.Corner
