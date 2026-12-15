import TestDepth

/-!
Keep all three copies of a side, each with one corner. Nonpositive C
and strictly positive A distinguish successive orientations.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {p : Pt}

theorem seed_sign (v : Side b n) : 0 < (seed v).a ∧ (seed v).c ≤ 0 := by
  cases v with
  | none => norm_num [seed,apex]
  | some v => exact ⟨(test_bounds v).1,(test_bounds v).2.2.2.2.1.le⟩

theorem seed_inj : Function.Injective (seed (b:=b) (n:=n)) := by
  rintro (_|v) (_|u) h
  · rfl
  · have : (testOn u).c = 0 := congrArg Pt.c h.symm
    exact ((test_bounds u).2.2.2.2.1.ne this).elim
  · have : (testOn v).c = 0 := congrArg Pt.c h
    exact ((test_bounds v).2.2.2.2.1.ne this).elim
  have t := congrArg Pt.t h
  simp only [seed,testOn,on_t] at t
  rw [param_inj t]

theorem seed_ne (u v : Side b n) : seed u ≠ (seed v).rot :=
  fun h => ((seed_sign v).1.trans_le ((congrArg Pt.c h.symm).le.trans (seed_sign u).2)).false

theorem Pt.rot_inj {p q : Pt} (e : p.rot = q.rot) : p = q :=
  congrArg (fun z => z.rot.rot) e

theorem seed_ne' (u v : Side b n) : seed u ≠ (seed v).rot.rot :=
  fun h => seed_ne v u (congrArg Pt.rot h.symm)

theorem trial_inj : Function.Injective (trial (b:=b) (n:=n)) := by
  rintro ⟨i,u⟩ ⟨j,v⟩ h
  fin_cases i <;> fin_cases j <;> simp only [trial,turn] at h
  · rw [seed_inj h]
  · exact (seed_ne u v h).elim
  · exact (seed_ne' u v h).elim
  · exact (seed_ne v u h.symm).elim
  · rw [seed_inj (Pt.rot_inj h)]
  · exact (seed_ne u v (Pt.rot_inj h)).elim
  · exact (seed_ne' v u h.symm).elim
  · exact (seed_ne v u (Pt.rot_inj h.symm)).elim
  rw [seed_inj (Pt.rot_inj (Pt.rot_inj h))]

def listed (b n : ℕ) (p : Pt) := ∃ v : Tests b n, trial v = p

theorem listed.first (u : Side b n) : listed b n (seed u) := ⟨(0,u),rfl⟩

theorem listed.next (h : listed b n p) : listed b n p.rot := by
  obtain ⟨⟨i,v⟩,rfl⟩ := h
  fin_cases i
  · exact ⟨(1,v),rfl⟩
  · exact ⟨(2,v),rfl⟩
  exact ⟨(0,v),rfl⟩

theorem cases_three {P : Pt → Prop}
    (corner : P apex ∧ P apex.rot ∧ P apex.rot.rot)
    (edges : ∀ v : Place b n, P (testOn v) ∧ P (testOn v).rot ∧ P (testOn v).rot.rot)
    (h : listed b n p) : P p := by
  obtain ⟨⟨i,_|v⟩,rfl⟩ := h
  · fin_cases i
    · exact corner.1
    · exact corner.2.1
    exact corner.2.2
  fin_cases i
  · exact (edges v).1
  · exact (edges v).2.1
  exact (edges v).2.2

theorem listed.unit (h : listed b n p) : p.total = 1 := by
  refine cases_three (P:=fun w => w.total = 1) ?_ ?_ h
  · norm_num [apex,Pt.total,Pt.rot]
  intro v
  simp [testOn,on_unit]

theorem listed.range (h : listed b n p) : 0 ≤ p.t ∧ p.t ≤ 1 :=
  cases_three (P:=fun w => 0 ≤ w.t ∧ w.t ≤ 1)
    (by norm_num [Pt.t,Pt.rot,apex]) test_range h

theorem listed.top (h : listed b n p) : p.c < 1 ∨ p = apex.rot := by
  refine cases_three (P:=fun w => w.c < 1 ∨ w = apex.rot) ?_ ?_ h
  · norm_num [Pt.rot,apex]
  intro v
  obtain ⟨_,a,_,d,c,_,_⟩ := test_bounds v
  exact ⟨Or.inl (c.trans zero_lt_one),Or.inl a,Or.inl d⟩

theorem listed.slack (h : listed b n p) : 0 ≤ p.c + sag (eps b n) p.t := by
  refine cases_three (P:=fun w => 0 ≤ w.c + sag (eps b n) w.t) ?_ ?_ h
  · have g : 0 ≤ eps b n := by unfold eps σ δ; positivity
    norm_num [apex,Pt.rot,Pt.t,sag]
    linarith
  intro v
  have ep := (eps_bounds (Fin.pos v.1) n).1
  have aux (w : Pt) (c : 0 < w.c) (ht : 0 ≤ w.t ∧ w.t ≤ 1) :
      0 ≤ w.c + sag (eps b n) w.t :=
    add_nonneg c.le (mul_nonneg (mul_nonneg ep.le ht.1) (sub_nonneg.mpr ht.2))
  obtain ⟨a,_,d,_,_,_,_⟩ := test_bounds v
  exact ⟨by simp only [testOn,on_t]; simp [onBow],
    aux _ a (test_range v).2.1,aux _ d (test_range v).2.2⟩

end Bow
