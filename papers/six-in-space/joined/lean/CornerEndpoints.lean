import CornerFirst

/-!
A marked point loses one hit. Elsewhere we charge only the link,
which may already miss. The two isolators cost no guaranteed hits
away from the marks.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Omit

variable {a z e : ℝ} {T : Params} {p : Pt}

theorem off (s : Sites e (cloud e T)) (w : Away (cloud e T) p) :
    trio a z e p ≤ 1 := by
  have never (t) : atSite t p.t (height e p) = 0 :=
    no (fun hit => (s.clear w).1.ne' hit.2)
  rw [trio,never,never,add_zero,add_zero]
  unfold over tick
  split <;> omega

theorem mark_hit (bend : Bend e) (valid : Valid T) (ha : 0 < a)
    (hz : z < 1) (lt : a < z) (sep : ∀ t, T t → t ≤ a ∨ z ≤ t)
    (m : cloud e T p) : trio a z e p = 1 := by
  have high (c : 0 ≤ p.c) : trio a z e p = 1 := by
    have s := frame bend valid
    have r := (s.form p m).span
    have up : over a z p.t (height e p) = 1 := by
      apply yes
      rw [above_line bend.pos,line]
      exact add_pos_of_nonneg_of_pos c
        (secant_pos bend.pos ha (lt.trans hz) (ha.trans lt) hz r.1 r.2)
    have noSite (x : ℝ) (x1 : 0 < x) (x2 : x < 1) :
        atSite x p.t (height e p) = 0 := by
      apply no
      intro h
      have eq := (site_iff bend.pos (s.unit p m)).mp h
      rw [eq] at c
      exact (on_bounds bend.pos bend.small x1 x2).2.2.2.2.1.not_ge c
    rw [trio,up,noSite z (ha.trans lt) hz,noSite a ha (lt.trans hz)]
  rcases m with (rfl|⟨t,u,rfl⟩)|(rfl'|⟨t,u,d⟩)|(rfl'|⟨t,u,d⟩)
  · exact high le_rfl
  · rw [trio,low_site,on_t]
    rcases sep t u with l|l
    · rcases l.eq_or_lt with rfl|v
      · simp [over,atSite,tick,lt.ne]
      have neg := mul_neg_of_neg_of_pos (sub_neg.mpr v) (sub_pos.mpr (v.trans lt))
      simp [over,atSite,tick,neg,v.ne,(v.trans lt).ne]
    rcases l.eq_or_lt with rfl|v
    · simp [over,atSite,tick,lt.ne']
    have neg := mul_neg_of_pos_of_neg (sub_pos.mpr (lt.trans v)) (sub_neg.mpr v)
    simp [over,atSite,tick,neg,v.ne',(lt.trans v).ne']
  · apply high
    change 0 ≤ p.rot.b
    rw [rfl']
    exact le_rfl
  · apply high
    change 0 ≤ p.rot.b
    rw [d]
    exact (on_bounds bend.pos bend.small (valid.bounds t u).1 (valid.bounds t u).2).2.2.1.le
  · apply high
    change 0 ≤ p.rot.rot.a
    rw [rfl']
    exact zero_le_one
  · apply high
    change 0 ≤ p.rot.rot.a
    rw [d]
    exact (on_bounds bend.pos bend.small (valid.bounds t u).1 (valid.bounds t u).2).1.le

end Omit

end Joined.Corner
