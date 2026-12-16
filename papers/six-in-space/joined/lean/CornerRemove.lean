import CornerEndpoints
import CornerPeriod

/-!
Omit the three entries from the original groups. This works for
all later extensions and leaves the reserve and the lower cuts alone.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Omit

variable {b : ℕ}

theorem one_less (hb : 2 ≤ b) (h : ℕ) :
    Possible (3*expected b (h+1)+sharedN b (h+1)-1) (b*mass (h+1)) (reserve (h+1)) := by
  have pos : 0 < b := by omega
  refine ⟨_,_,room_main pos (h+1),?_⟩
  intro e pe le T add
  have r := primary pos pe le add
  have orig := r.fit (main_estimate hb pe le add)
  have s := r.sites
  have part := first pos s (by unfold limit at le; linarith : e ≤ curve b (h+1)) add.2.1
  have both := r.panels.add r.shared
  have bc := both.rot s.next
  obtain ⟨m,g,size,pay,split⟩ := ((part.keep r.shared).keep bc).keep (bc.rot s.next)
  have eq (p) : points (fun q => localCount b (h+1) q.t (height e q))
      (fun x => fees b (h+1) (towardA e x)) p =
        g p + trio (west b) (edge b (h+1)) e p := split p
  refine ⟨g,?_,?_,?_,?_⟩
  · have enough : 0 < expected b (h+1) := by unfold expected; positivity
    convert pay using 1
    omega
  · intro p marked
    have a := orig.exactAt _ marked
    obtain ⟨left,right,order,sep⟩ := (ok_main pos pe le add).range _ _ (first_slot pos (h+1))
    have bound := (room_main pos (h+1)).1
    rw [eq,edge,mark_hit s.bend add.1 left right (by linarith) sep marked] at a
    omega
  · intro p away
    have a := orig.cover p away
    rw [eq] at a
    have := off (a:=west b) (z:=edge b (h+1)) s away
    omega
  intro p away near
  have a := orig.near p away near
  rw [eq] at a
  have := off (a:=west b) (z:=edge b (h+1)) s away
  omega

theorem short13 (hb : 2 ≤ b) : Possible (77824*b+32767) (53248*b) 57344 := by
  have q := one_less hb 12
  rw [show reserve (12+1) = 57344 by decide,mass_thirteen,Nat.mul_comm b] at q
  rw [show 3*expected b (12+1)+sharedN b (12+1) = 77824*b+32768 by
    unfold expected sharedN
    rw [mass_thirteen]
    ring,Nat.add_sub_assoc (by decide : 1 ≤ 32768)] at q
  exact q

theorem at_batch_gap : 5*7307263+81922 ≤ needed (7307263-1) := by
  exact (short13 (b:=92) (by decide)).finish (r:=0) (K:=7307263) (by decide) (by decide)

theorem at_corner_gap : 5*4800511+2050 ≤ needed (4800511-1) := by
  have q := install (short13 (b:=59) (by decide)) [12,10]
  exact q.finish (K:=4800511) (r:=0) (by decide) (by decide)

/-- Apply the move to whichever row of the period covers the next
depth. Each successful score uses a real list of extra pairs. -/
theorem earlier {K : ℕ} (lo : 4800511 ≤ K) :
    5*K+4096*((K-4800511)/77824)+10 ≤ needed (K-1) := by
  obtain ⟨b,t,hb,room,hit⟩ := make_list (K:=K+1) (by omega)
  have c := install (short13 hb) t
  unfold floorK at room
  unfold valueZ at hit
  have a := c.finish (K:=K) (r:=K+1-floorK b t) (by omega) (by unfold floorK; omega)
  omega

end Omit

end Joined.Corner
