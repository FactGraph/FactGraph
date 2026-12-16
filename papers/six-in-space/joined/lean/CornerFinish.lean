import CornerNest

/-!
Each unit of reserve adds two hits at every mark and a third
in the open triangle. Fill any unused depth with the three-cut cover.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {T : Params} {S : Region} {e z : ℝ} {p : Pt}
variable {k Z D r K : ℕ}

def patch (p : Pt) := points (fun q => tick (q = tip)) (fun t => tick (0 < t)) p

theorem patch_paid (s : Sites e S) : Pays S 6 patch := by
  have a : Pays S 1 (fun p => tick (0 < p.a)) :=
    Pays.one ((Flat.const 0).cut Flat.a) ⟨tip,s.head,zero_lt_one⟩
  have c := s.tip_single.add a
  have b := c.rot s.next
  exact (c.add b).add (b.rot s.next)

theorem patch_seed (d : Bend e) (v : Valid T) (m : seed e T p) : patch p = 2 := by
  rw [patch,unpack]
  rcases m with rfl|⟨t,u,rfl⟩
  · have one : tip.rot ≠ tip := by intro eq; norm_num [tip,Pt.rot] at eq
    have two : tip.rot.rot ≠ tip := by intro eq; norm_num [tip,Pt.rot] at eq
    rw [no one,no two,yes (rfl : tip = tip),show tip.a = 1 from rfl,show tip.b = 0 from rfl,
      show tip.c = 0 from rfl,yes zero_lt_one,no (lt_irrefl (0:ℝ))]
  obtain ⟨l,h⟩ := v.bounds _ u
  obtain ⟨a,aa,b,bb,c,_⟩ := on_bounds d.pos d.small l h
  have one : onBow e t ≠ tip := fun eq => aa.ne (congrArg Pt.a eq)
  have two : (onBow e t).rot ≠ tip := fun eq => bb.ne (congrArg Pt.a eq)
  have three : (onBow e t).rot.rot ≠ tip :=
    fun eq => (c.trans zero_lt_one).ne (congrArg Pt.a eq)
  rw [no one,no two,no three,yes a,yes b,no c.le.not_gt]

theorem patch_exact (d : Bend e) (v : Valid T) (m : cloud e T p) : patch p = 2 := by
  have rot (q : Pt) : patch q.rot = patch q := cycle _ _ _
  rcases m with h|h|h
  · exact patch_seed d v h
  · rw [← rot]; exact patch_seed d v h
  rw [← rot,← rot]; exact patch_seed d v h

theorem patch_min (s : Sites e S) (q : Away S p) : 2 ≤ patch p := by
  have a : p.a < 1 := (s.clear (q.rot s.next)).2.2
  have b : p.b < 1 := (s.clear ((q.rot s.next).rot s.next)).2.2
  have c := (s.clear q).2.2
  have one : p.a+p.b+p.c = 1 := q.unit
  rw [patch,unpack]
  by_cases ap : 0 < p.a
  · rw [yes ap]
    rcases lt_or_ge 0 p.b with bp|bp
    · rw [yes bp]; omega
    rw [yes (show 0 < p.c by linarith)]
    omega
  rw [yes (show 0 < p.b by linarith),yes (show 0 < p.c by linarith)]
  omega

theorem patch_full (pz : 0 < z) (c : central z p) : 3 ≤ patch p := by
  rw [patch,unpack,yes (pz.trans_le c.1),yes (pz.trans_le c.2.1),yes (pz.trans_le c.2.2)]
  omega

theorem Possible.finish (h : Possible k Z D) (pos : 0 < K) (sz : K = k+2*D+r) :
    3*K+3*Z ≤ needed (K-1) := by
  obtain ⟨T,z,⟨pz,uz,v,_⟩,build⟩ := h
  have bend : Bend z := ⟨pz,uz⟩
  have s := frame bend v
  obtain ⟨f,g⟩ := build z pz le_rfl T ⟨v,fun _ a => a,fun _ a => .inl a⟩
  have all := (g.pay.add ((patch_paid s).mul D)).add ((three_cuts s).mul r)
  rw [show 3*K+3*Z = 3*k+3*Z + D*6 + r*3 by omega]
  refine use_ledger s.fin s.unit all ?_ ?_ pos (least_needed _).1
  · intro p m
    dsimp only
    rw [g.exactAt p m,patch_exact bend v m,mul_one,sz,Nat.mul_comm D]
  intro p q
  dsimp only
  rw [mul_one]
  by_cases c : central z p
  · have short := g.cover _ q
    have t := Nat.mul_le_mul_left D (patch_full pz c)
    omega
  have near := g.near _ q c
  have t := Nat.mul_le_mul_left D (patch_min s q)
  omega

end Joined.Corner
