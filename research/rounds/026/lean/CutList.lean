import TightCount

/-!
Index every cut before the last corrections. The same index is used
for its half-space, its contribution and the test that it hits.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

abbrev Bundle (n : ℕ) := (Unit ⊕ Fin n ⊕ Fin n) ⊕ (Unit ⊕ Fin n)
abbrev Group (b n : ℕ) :=
  ((Fin n × (Fin b ⊕ Fin b)) ⊕ Fin (2*n)) ⊕ (Fin b × Bundle n)

def lateral (j : Fin b) (n : ℕ) : Bundle n → Pt → Prop :=
  Sum.elim
    (Sum.elim (fun _ p => ¬endHit j n p)
      (Sum.elim (payment j) (fun i p => ¬middle j i p)))
    (Sum.elim (fun _ p => ¬endHit j.rev n p.rev) (fun i p => payment j.rev i p.rev))

def group (b n : ℕ) : Group b n → Pt → Prop :=
  Sum.elim
    (Sum.elim (fun z => Sum.elim (fun j p => band j n (hi z.1) < p.a)
      (fun j p => band j n (4-lo z.1) < p.a) z.2) (fun _ p => 0 < p.a))
    (fun z => lateral z.1 n z.2)

theorem lateral_hits (j : Fin b) (n : ℕ) (p : Pt) :
    hits (lateral j n) p = block j n p := by
  simp [hits,lateral,Fintype.sum_sum_type,block,yieldAt,central,returns,unused,add_assoc]

theorem group_hits (b n : ℕ) (p : Pt) : hits (group b n) p = part b n p := by
  rw [hits,Fintype.sum_sum_type,Fintype.sum_sum_type,Fintype.sum_prod_type,
    Fintype.sum_prod_type]
  simp only [group,Sum.elim_inl,Sum.elim_inr,Fintype.sum_sum_type,sum_const,card_univ,
    Fintype.card_fin,smul_eq_mul]
  unfold part rows streak field
  simp_rw [← lateral_hits]
  simp only [hits,Fintype.sum_sum_type]

theorem Cut.rev {F} (h : Cut F) : Cut (fun p => F p.rev) := by
  obtain ⟨f,⟨u,hu⟩,eq⟩ := h
  refine ⟨fun p => f p.rev,⟨u.rev,fun p hp => ?_⟩,fun p hp => eq _ (p.total_rev.trans hp)⟩
  dsimp only
  rw [hu _ (p.total_rev.trans hp)]
  simp only [Pt.rev]
  ring

theorem complement_cut (j : Fin b) (n : ℕ) (l r : ℝ) :
    Cut (fun p => ¬level j n l r p ≤ 0) := by
  simp only [not_le]
  exact (Flat.const 0).cut (level_flat _ _ _ _)

theorem pay (j : Fin b) (i : Fin n) : Cut (payment j i) :=
  (level_flat _ _ _ _).cut (Flat.const 0)

theorem lateral_cut (j : Fin b) (n : ℕ) (z : Bundle n) : Cut (lateral j n z) := by
  rcases z with (u|i|i)|(u|i)
  · exact complement_cut j n 0 1
  · exact pay j i
  · exact complement_cut j n (lo i) (4-lo i)
  · exact (complement_cut j.rev n 0 1).rev
  exact (pay j.rev i).rev

theorem group_cut (z : Group b n) : Cut (group b n z) := by
  rcases z with (⟨i,j|j⟩|u)|⟨j,z⟩
  · exact (Flat.const (band j n (hi i))).cut Flat.a
  · exact (Flat.const (band j n (4-lo i))).cut Flat.a
  · exact (Flat.const 0).cut Flat.a
  exact lateral_cut j n z

def used (b n : ℕ) (F : Pt → Prop) := ∃ p, listed b n p ∧ F p

theorem used.rot {F} (h : used b n F) : used b n (fun p => F p.rot) := by
  obtain ⟨p,hp,g⟩ := h
  exact ⟨p.rot.rot,hp.next.next,g⟩

theorem apex_listed (b n : ℕ) : listed b n apex := listed.first none

theorem apex_high (j : Fin b) (n : ℕ) : aboveAll j n apex := by
  intro l r hl lt hr
  exact outside_level j n (apex_listed b n).range.1 (apex_listed b n).range.2
    le_rfl hl (lt.le.trans hr) (hl.trans lt.le) hr

theorem lateral_used (j : Fin b) (n : ℕ) (z : Bundle n) : used b n (lateral j n z) := by
  have e (j : Fin b) (i : Fin n) :
      payment j i (testOn (j,false,Fin.last (n+1))) := (payment_at j i _).mpr
    (by rw [Fin.val_last]; omega)
  rcases z with (u|i|i)|(u|i)
  · exact ⟨_,apex_listed _ _,(apex_high j n 0 1 le_rfl zero_lt_one (by norm_num)).not_ge⟩
  · exact ⟨_,listed.first (some (j,false,Fin.last (n+1))),e j i⟩
  · obtain ⟨a,l,c⟩ := bounds i
    exact ⟨_,apex_listed _ _,(apex_high j n (lo i) (4-lo i) a.le (by linarith)
      (by linarith)).not_ge⟩
  · exact ⟨_,apex_listed _ _,(above_rev (apex_high j n) 0 1 le_rfl zero_lt_one (by norm_num)).not_ge⟩
  let v : Place b n := (j.rev,false,Fin.last (n+1))
  refine ⟨_,listed.first (some (other v)),?_⟩
  change payment j.rev i (testOn (other v)).rev
  rw [test_other,Pt.twice]
  exact e j.rev i

theorem group_used (z : Group b n) : used b n (group b n z) := by
  rcases z with (⟨i,j|j⟩|u)|⟨j,z⟩
  · obtain ⟨a,l,c⟩ := bounds i
    exact ⟨_,apex_listed _ _,(band_bounds j n (a.trans l).le (c.trans (by norm_num))).2⟩
  · obtain ⟨a,l,c⟩ := bounds i
    exact ⟨_,apex_listed _ _,(band_bounds j n (x:=4-lo i) (by linarith) (by linarith)).2⟩
  · exact ⟨_,apex_listed _ _,zero_lt_one⟩
  exact lateral_used j n z

end Bow
