import JoinedPadding

/-!
Optimising the numerical lower bounds. H is half the number of labels.
Cost is the depth needed for one construction. Three times the loss is the
amount by which the one-copy score falls short of six times that depth.
We store four times the band threshold to work over the naturals.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

def H (L : ℕ) := 2^(L-1)
def cost (L b : ℕ) := H L*((L+6)*b+2*L+10)
def loss (L b : ℕ) := H L*(6*b+2*L+10)
def threshold (L : ℕ) := 3*H L*(L+5)^3

theorem H_pos (L : ℕ) : 0 < H L := by unfold H; positivity

theorem twice_H (l : 0 < L) : 2 * H L = 2^L := by
  obtain ⟨L,rfl⟩ := Nat.exists_eq_succ_of_ne_zero l.ne'
  rw [H,show L.succ-1=L by omega,pow_succ]
  ring

theorem H_step (l : 0 < L) : H (L+1) = 2*H L := by
  rw [twice_H l,H,Nat.add_sub_cancel]

theorem cost_eq (l : 0 < L) (b : ℕ) : depth b L = cost L b := by
  have m : mass L = L*H L := by
    have p := twice_mass L
    rw [← twice_H l] at p
    nlinarith
  unfold depth expected sharedN reserve cost
  rw [m,← twice_H l]
  change _ + 2 * (L*H L + H L) = _
  ring

theorem balance (l : 0 < L) (b : ℕ) : score b L + 3*loss L b = 6*cost L b := by
  have m : mass L = L*H L := by
    have p := twice_mass L
    rw [← twice_H l] at p
    nlinarith
  rw [score,cost_eq l,m,loss,cost]
  ring

theorem one_score (l : 0 < L) (hb : 2 ≤ b) :
    3*cost L b + 3*b*H L*L ≤ needed (cost L b-1) := by
  rw [← cost_eq l]
  have bound := finite_bound hb l (least_needed _).1
  unfold score at bound
  have m := twice_mass L
  rw [← twice_H l] at m
  nlinarith only [bound,congrArg (fun y => b*y) m]

theorem repeated (l : 0 < L) (hb : 2 ≤ b) (ha : 0 < a)
    (sz : K = a*cost L b+r) : a*score b L+3*r ≤ needed (K-1) := by
  rw [← cost_eq l] at sz
  obtain ⟨h,rfl⟩ := Nat.exists_eq_succ_of_ne_zero l.ne'
  have pos : 0 < b := by omega
  have s := sites pos (h+1)
  have step := three_cuts s
  have all := ((paid pos h).mul a).add (step.mul r)
  rw [mul_comm r 3] at all
  have kt : 0 < K := sz.symm ▸ Nat.add_pos_left (Nat.mul_pos ha (positive _ _)) _
  refine use_ledger s.fin s.unit all ?_ ?_ kt (least_needed _).1
  · intro p hp
    dsimp only
    rw [tight pos h p hp,mul_one,sz]
  intro p hp
  dsimp only
  rw [mul_one,sz]
  exact Nat.add_le_add_right (Nat.mul_le_mul_left a (coverage hb h p hp)) _

theorem gain_at_thirteen : 5*5828608 + 4096 ≤ needed (5828608-1) := by
  have m := one_score (show 0 < 13 by decide) (show 2 ≤ 73 by decide)
  norm_num [cost,H] at m ⊢
  exact m

def Fits (K L : ℕ) := cost L 2 ≤ K

def groups (K L : ℕ) := ((K / H L) - (2*L+10))/(L+6)
def rest (K L : ℕ) := K - cost L (groups K L)
def deficit (K L : ℕ) := loss L (groups K L) + rest K L

theorem fit_iff (p : 0 < b) : cost L b ≤ K ↔ b ≤ groups K L := by
  unfold cost groups
  rw [mul_comm (H L),← Nat.le_div_iff_mul_le (H_pos L),
    Nat.le_div_iff_mul_le (by omega : 0 < L+6),mul_comm b]
  have t : 0 < (L+6)*b := by positivity
  omega

end Joined

/-!
The loss d equals K minus the extra term abHL. The actual shortfall is 3d.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

theorem okay (f : Fits K L) :
    2 ≤ groups K L ∧ K = cost L (groups K L) + rest K L ∧ rest K L < H L * (L+6) := by
  have two := (fit_iff (by decide : 0 < 2)).mp f
  have le := (fit_iff (b := groups K L) (by omega)).mpr le_rfl
  have more : ¬cost L (groups K L+1) ≤ K := by
    rw [fit_iff (by omega)]
    omega
  rw [show cost L (groups K L+1) = cost L (groups K L)+H L*(L+6) by unfold cost; ring] at more
  unfold rest
  omega

theorem loss_identity (sz : K = a*cost L b+r) :
    (L+6)*(a*loss L b+r) = 6*K+2*a*H L*L*(L+5)+L*r := by
  rw [sz]
  unfold cost loss
  ring

theorem lower_loss (ha : 0 < a) (sz : K = a*cost L b+r) :
    6*K+2*H L*L*(L+5) ≤ (L+6)*(a*loss L b+r) := by
  rw [loss_identity sz]
  nlinarith only [Nat.mul_le_mul_right (2*H L*L*(L+5)) (show 1 ≤ a from ha),
    Nat.zero_le (L*r)]

theorem upper_loss (pl : 0 < L) (f : Fits K L) :
    (L+6)*deficit K L < 6*K+H L*L*(3*L+16) := by
  obtain ⟨_,sz,rr⟩ := okay f
  have key := loss_identity (a := 1) (by simpa using sz :
    K = 1*cost L (groups K L) + rest K L)
  rw [one_mul,mul_one] at key
  unfold deficit
  nlinarith only [key,Nat.mul_lt_mul_of_pos_left rr pl]

theorem cost_mono {j : ℕ} (jl : j ≤ L) (bc : b ≤ a) : cost j b ≤ cost L a := by
  unfold cost H
  gcongr
  norm_num

theorem H_mono {j : ℕ} (jl : j ≤ L) : H j ≤ H L := by
  unfold H
  gcongr
  norm_num

theorem threshold_mono {j : ℕ} (jl : j ≤ L) : threshold j ≤ threshold L := by
  unfold threshold H
  gcongr
  norm_num

theorem most_groups (p : 2 ≤ b) (sz : K = cost L b+r) :
    deficit K L ≤ loss L b+r := by
  have small : cost L b ≤ K := by omega
  have growing := (fit_iff (by omega : 0 < b)).mp small
  have f : Fits K L := (cost_mono le_rfl p).trans small
  have room := (okay f).2.1
  unfold deficit loss
  unfold cost at room sz
  nlinarith only [sz,room,Nat.mul_le_mul_left (H L*L) growing]

theorem consolidate (p : 2 ≤ b) (ha : 0 < a) (sz : K = a*cost L b+r) :
    deficit K L ≤ a*loss L b+r := by
  obtain ⟨c,rfl⟩ := Nat.exists_eq_succ_of_ne_zero ha.ne'
  rw [Nat.succ_eq_add_one] at sz ⊢
  have s : K = cost L ((c+1)*b+c) + (r+c*H L*(L+4)) := by
    rw [sz]
    unfold cost
    ring
  have q : 2 ≤ (c+1)*b+c := by nlinarith
  apply (most_groups q s).trans
  unfold loss
  nlinarith only [Nat.zero_le (c*H L*L)]

theorem smaller_level (jl : M ≤ L) (p : 2 ≤ b) (ha : 0 < a)
    (sz : K = a*cost L b+r) : Fits K M := by
  apply (cost_mono jl p).trans
  rw [sz]
  exact (Nat.le_mul_of_pos_left _ ha).trans (Nat.le_add_right _ _)

end Joined
