import JoinedProof
import SixLimit

/-!
Three open half-planes cover the chart. At each mark exactly one of
them hits. Each half-plane has a different corner as a witness.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {S : Region} {e : ℝ}

private theorem small_step (s : Sites e S) :
    ∃ u : ℝ, 0 < u ∧ ∀ p, S p → p ≠ tip →
      u ≤ 1-p.a ∧ (0 < p.b → u*(1-p.a) ≤ p.b) := by
  letI : Fintype (testSet S) := s.fin.fintype
  have below (p : Pt) (q : S p) (ne : p ≠ tip) : 0 < 1-p.a := by
    rcases (s.form _ (s.next _ q)).top with yes|eq
    · exact sub_pos.mpr yes
    exact False.elim (ne (Pt.rot_inj eq))
  let step (i : testSet S) := if i.val = tip then 1 else
    if 0 < i.val.b then min (1-i.val.a) (i.val.b/(1-i.val.a)) else 1-i.val.a
  have pos (i : testSet S) : 0 < step i := by
    unfold step
    split
    · exact zero_lt_one
    next ne =>
      have m := below _ i.property ne
      split
      · exact lt_min m (div_pos (by assumption) m)
      exact m
  obtain ⟨i,_,least⟩ := exists_min_image univ step ⟨⟨tip,s.head⟩,mem_univ _⟩
  refine ⟨_,pos i,fun p hp ne => ?_⟩
  have m := least ⟨p,hp⟩ (mem_univ _)
  by_cases g : 0 < p.b
  · have h : step i ≤ min (1-p.a) (p.b/(1-p.a)) := by simpa [step,ne,g] using m
    exact ⟨(le_min_iff.mp h).1,fun _ => (le_div_iff₀ (below _ hp ne)).mp (le_min_iff.mp h).2⟩
  exact ⟨by simpa [step,ne,g] using m,fun t => False.elim (g t)⟩

theorem three_cuts (s : Sites e S) : Pays S 3 (fun _ => 1) := by
  obtain ⟨u,pos,h⟩ := small_step s
  let U (p : Pt) := 1-p.a < u
  let V (p : Pt) := u^2/2 < p.b
  let W (p : Pt) := p.b < u*(1-p.a)
  have a : Cut U := ((Flat.const 1).sub Flat.a).cut (Flat.const u)
  have b : Cut V := (Flat.const (u^2/2)).cut Flat.second
  have c : Cut W := Flat.second.cut (Flat.scale u ((Flat.const 1).sub Flat.a))
  have h1 : S tip.rot := s.next _ s.head
  have h2 : S tip.rot.rot := s.next _ h1
  have ut : U tip := by simpa [U,tip] using pos
  have vt : V tip.rot.rot := by
    have r := (h _ h1 (by norm_num [tip,Pt.rot])).1
    norm_num [tip,Pt.rot] at r
    norm_num [V,tip,Pt.rot]
    nlinarith
  have wt : W tip.rot := by simpa [W,tip,Pt.rot] using pos
  have t := ((Pays.one a ⟨_,s.head,ut⟩).add (Pays.one b ⟨_,h2,vt⟩)).add (Pays.one c ⟨_,h1,wt⟩)
  have all (p : Pt) : 1 ≤ tick (U p)+tick (V p)+tick (W p) := by
    by_cases g : U p
    · rw [yes g]; omega
    by_cases d : V p
    · rw [yes d]; omega
    have r : u ≤ 1-p.a := le_of_not_gt g
    have v : p.b ≤ u^2/2 := le_of_not_gt d
    have w : W p := by
      unfold W
      nlinarith [mul_le_mul_of_nonneg_left r pos.le]
    rw [yes w]; omega
  obtain ⟨L,sz,hit,x,y⟩ := t
  refine ⟨L,sz,hit,fun p hp => ?_,fun p q => (all p).trans (y p q)⟩
  rw [x p hp]
  dsimp only
  by_cases same : p = tip
  · subst p
    have nv : ¬ V tip := by unfold V tip; simp; positivity
    have nw : ¬ W tip := by simp [W,tip]
    rw [yes ut,no nv,no nw]
  have z := h p hp same
  have nu : ¬ U p := z.1.not_gt
  rw [no nu]
  by_cases good : 0 < p.b
  · have m := z.2 good
    have r : V p := by unfold V; nlinarith [mul_le_mul_of_nonneg_left z.1 pos.le]
    have w : ¬ W p := m.not_gt
    rw [yes r,no w]
  have le : p.b ≤ 0 := le_of_not_gt good
  have bad : ¬ V p := (le.trans (by positivity : 0 ≤ u^2/2)).not_gt
  have w : W p := lt_of_le_of_lt le (mul_pos pos (pos.trans_le z.1))
  rw [no bad,yes w]

end Joined
