import AcrossTriangle

/-!
The incidence count at a test. The three corners lose a complete
family of inward cuts. Every other test loses exactly one hit.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def apex : Pt := ⟨1,0,0⟩

theorem test_bounds (v : Place b n) :
    let w := testOn v
    0 < w.a ∧ w.a < 1 ∧ 0 < w.b ∧ w.b < 1 ∧ w.c < 0 ∧
    w.a - w.c < 1 ∧ w.b - w.c < 1 :=
  on_bounds (eps_bounds (Fin.pos v.1) n).1 (eps_bounds (Fin.pos v.1) n).2
    (param_bound v).1 (param_bound v).2

theorem test_range (v : Place b n) :
    let w := testOn v
    (0 ≤ w.t ∧ w.t ≤ 1) ∧ (0 ≤ w.rot.t ∧ w.rot.t ≤ 1) ∧
      (0 ≤ w.rot.rot.t ∧ w.rot.rot.t ≤ 1) := by
  obtain ⟨a,_,d,_,c,l,r⟩ := test_bounds v
  refine ⟨?_,?_,?_⟩
  · simp only [testOn,on_t]
    exact ⟨(param_bound v).1.le,(param_bound v).2.le⟩
  · simp only [Pt.rot,Pt.t]
    constructor <;> linarith
  simp only [Pt.rot,Pt.t]
  constructor <;> linarith

theorem at_corner (b n : ℕ) : totalHits b n apex + 2*n = weight b n := by
  rw [total_eq,off_field b n (p:=apex) (by norm_num [apex]) (by norm_num [apex,Pt.t]),
    off_field b n (p:=apex.rot) (by norm_num [apex,Pt.rot]) (by norm_num [apex,Pt.rot,Pt.t]),
    off_field b n (p:=apex.rot.rot) (by norm_num [apex,Pt.rot]) (by norm_num [apex,Pt.rot,Pt.t])]
  simp [apex,one_rows,zero_rows b n le_rfl,weight,tick]
  ring

theorem at_edge (v : Place b n) : totalHits b n (testOn v) + 1 = weight b n := by
  obtain ⟨a,_,d,_,c,_,_⟩ := test_bounds v
  obtain ⟨_,l,r⟩ := test_range v
  rw [total_eq,pairs_at,yes a,yes d,no c.le.not_gt,zero_rows b n c.le,
    off_field b n (p:=(testOn v).rot) a.le l,off_field b n (p:=(testOn v).rot.rot) d.le r]
  have f : field b n (testOn v) + 1 = b*(n+2) := all_blocks v
  unfold weight
  linarith

abbrev Side (b n : ℕ) := Option (Place b n)
def seed : Side b n → Pt
  | none => apex
  | some v => testOn v
def shortage : Side b n → ℕ
  | none => 2*n
  | some _ => 1
abbrev Tests (b n : ℕ) := Fin 3 × Side b n
def turn (i : Fin 3) (p : Pt) := ![p,p.rot,p.rot.rot] i
def trial (v : Tests b n) := turn v.1 (seed v.2)

theorem at_trial (v : Tests b n) :
    totalHits b n (trial v) + shortage v.2 = weight b n := by
  rcases v with ⟨i,_|s⟩ <;> fin_cases i <;>
    simp [trial,seed,turn,shortage,at_corner,at_edge]

end Bow
