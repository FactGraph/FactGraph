import AtBows

/-!
For each fixed position in the block the thresholds lie near evenly
spaced midpoints. The three hit counts are integers.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

theorem decA {e : ℝ} (he : 0 < e) (le : e ≤ 1/10)
    {x y : ℝ} (hx : 0 < x) (lx : x < 1) (hy : 0 < y) (ly : y < 1) :
    edgeA e y < edgeA e x ↔ x < y := by
  have q : 1 < 2 - e*(1-x-y) := by linarith [(slope_bounds he le hx lx hy ly).2]
  have eq : (edgeA e x - edgeA e y)*2 = (2-e*(1-x-y))*(y-x) := by
    unfold edgeA sag
    ring
  rw [← sub_pos,← mul_pos_iff_of_pos_right (show (0:ℝ) < 2 by norm_num),eq,
    mul_pos_iff_of_pos_left (show 0 < 2-e*(1-x-y) by linarith),sub_pos]

def band (j : Fin b) (n : ℕ) (x : ℝ) := edgeA (eps b n) (atBlock j x)

theorem band_rev (j : Fin b) (n : ℕ) (x : ℝ) :
    band j.rev n (4-x) = edgeB (eps b n) (atBlock j x) := by
  rw [band,reflect_t,edge_rev]

theorem band_bounds (j : Fin b) (n : ℕ) {x} (lo : 0 ≤ x) (hi : x ≤ 4) :
    0 < band j n x ∧ band j n x < 1 := by
  obtain ⟨a,c⟩ := block_bounds j lo hi
  obtain ⟨e,f⟩ := eps_bounds (Fin.pos j) n
  have t := on_bounds e f a c
  exact ⟨t.1,t.2.1⟩

theorem band_scale (j : Fin b) (n : ℕ) {x} (lo : 0 ≤ x) (hi : x ≤ 4) :
    (b:ℝ) * band j n x ≤ j.rev.val + (3:ℝ)/5 := by
  obtain ⟨a,c⟩ := block_bounds j lo hi
  have e := (sag_bounds (eps_bounds (Fin.pos j) n).1 a c).2
  have t : eps b n ≤ σ b :=
    (show σ b * δ n / 10 ≤ σ b from by
      nlinarith [δ_one n,σ_pos (Fin.pos j)])
  have rev : (j.rev.val:ℝ)+1+j.val = b := by
    exact_mod_cast (show j.rev.val+1+j.val=b by rw [Fin.val_rev]; omega)
  have bs : (b:ℝ)*σ b = 1 / 100 := by linarith [scale_eq (Fin.pos j)]
  have u : (b:ℝ)*atBlock j x = (100*j.val+48+x)/100 := by
    unfold atBlock
    rw [← mul_assoc,bs]
    ring
  unfold band edgeA
  linarith [mul_le_mul_of_nonneg_left (e.trans t) (by positivity : 0 ≤ (b:ℝ))]

def streak (b n : ℕ) (x v : ℝ) := ∑ j : Fin b, tick (band j n x < v)

/-- A missed threshold at rank r implies that every prior threshold counts,
or there is an even earlier miss. Use the first miss. -/
theorem estimate (b n : ℕ) {v x : ℝ} (lv : v ≤ 1) (lo : 0 ≤ x) (hi : x ≤ 4) :
    (b:ℝ)*v ≤ streak b n x v + (3:ℝ)/5 := by
  let S := univ.filter fun j : Fin b => band j n x < v
  have card : S.card = streak b n x v := by unfold S;rw [card_filter];rfl
  by_cases h : S.card = b
  · rw [← card,h]
    linarith [mul_le_of_le_one_right (by positivity : 0 ≤ (b:ℝ)) lv]
  have prior : ∃ j : Fin b, j.rev.val ≤ S.card ∧ j ∉ S := by
    by_contra! bad
    have lt : S.card < b := lt_of_le_of_ne (by simpa using card_le_univ S) h
    let f : Fin (S.card+1) ↪ Fin b :=
      ⟨fun i => (Fin.castLE lt i).rev, fun i k hk => by
        have c := congrArg Fin.rev hk
        simp only [Fin.rev_rev] at c
        exact Fin.ext (congrArg (@Fin.val b) c)⟩
    have sub : univ.map f ⊆ S := by
      intro j hj
      obtain ⟨i,_,rfl⟩ := mem_map.mp hj
      apply bad
      change (Fin.castLE lt i).rev.rev.val ≤ S.card
      rw [Fin.rev_rev]
      exact Nat.le_of_lt_succ i.isLt
    have count := card_le_card sub
    simp at count
  obtain ⟨j,s,q⟩ := prior
  have ge : v ≤ band j n x := le_of_not_gt fun t => q (mem_filter.mpr ⟨mem_univ _,t⟩)
  rw [← card]
  apply (mul_le_mul_of_nonneg_left ge (by positivity : 0 ≤ (b:ℝ))).trans
  exact (band_scale j n lo hi).trans (by gcongr)

theorem three_streaks (b n : ℕ) {p : Pt} (unit : p.total = 1)
    (ha : p.a ≤ 1) (hb : p.b ≤ 1) (hc : p.c ≤ 1)
    {x : ℝ} (lo : 0 ≤ x) (hi : x ≤ 4) :
    b ≤ streak b n x p.a + streak b n x p.b + streak b n x p.c + 1 := by
  by_contra! h
  have v : (streak b n x p.a:ℝ) + streak b n x p.b + streak b n x p.c + 2 ≤ b := by
    exact_mod_cast (show streak b n x p.a + streak b n x p.b + streak b n x p.c + 2 ≤ b by omega)
  unfold Pt.total at unit
  linarith [estimate b n ha lo hi,estimate b n hb lo hi,estimate b n hc lo hi,
    congrArg (fun v : ℝ => (b:ℝ)*v) unit]

end Bow
