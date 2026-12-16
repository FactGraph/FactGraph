import CornerStart

/-!
A group has two ends. Foreign marks may be placed anywhere
outside those ends. When a group is close to 1, every coordinate
away from zero receives the full Nested.weight of its parallel family.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

structure Group (T : Params) (e z : ℝ) (h : ℕ) (a d : ℝ) (u : Tree) : Prop where
  pos : 0 < a
  last : d < 1
  good : Good (2*z) h a d u
  bend : Bend e
  small : e ≤ z
  all : ∀ t, u.site a d t → T t
  only : ∀ t, T t → u.site a d t ∨ t < a ∨ d < t

variable {a d e z : ℝ} {u : Tree} {T : Params} {h : ℕ}

def single (u : Tree) (a d e : ℝ) (p : Pt) := u.panel a d p.t (height e p)

namespace Group

variable (s : Group T e z h a d u)
include s

theorem base : Good e h a d u := thinner (by linarith [s.bend.pos,s.small]) s.good

theorem pay (v : Valid T) :
    Pays (cloud e T) (6*2^h+mass h) (single u a d e) :=
  s.base.paid (frame s.bend v) s.pos (fun t m => member (s.all t m))

theorem slot {l r : ℝ} (m : u.slot a d l r) :
    0 < l ∧ r < 1 ∧ l+2*z < r ∧ ∀ t, T t → t ≤ l ∨ r ≤ t := by
  obtain ⟨x,y,g,q⟩ := s.good.slot m
  refine ⟨s.pos.trans_le x, y.trans_lt s.last, g,?_⟩
  intro t ht
  rcases s.only t ht with b|b|b
  · exact q t b
  · exact .inl (b.le.trans x)
  exact .inr (y.trans b.le)

theorem left : single u a d e tip = 2*2^h := by
  have r : tip.t = 0 := by norm_num [Pt.t,tip]
  rw [single,← s.base.size,r]
  apply s.base.outside (.inl s.pos)
  rw [height,r]
  simp [tip,sag]

theorem right : single u a d e tip.rot.rot = 2*2^h := by
  have r : tip.rot.rot.t = 1 := by norm_num [Pt.t,tip,Pt.rot]
  rw [single,← s.base.size,r]
  apply s.base.outside (.inr s.last)
  rw [height,r]
  simp [tip,sag,Pt.rot]

theorem high {p : Pt} (r : 0 ≤ p.t ∧ p.t ≤ 1) (c : 0 < p.c) :
    single u a d e p = 2*2^h := by
  have pe := s.bend.pos
  rw [single,← s.base.size]
  apply s.base.above
  · exact div_pos (add_pos_of_pos_of_nonneg c (mul_nonneg (mul_nonneg pe.le r.1)
      (sub_nonneg.mpr r.2))) pe
  intro i j x y w
  rw [above_line pe,line]
  exact add_pos_of_nonneg_of_pos c.le
    (secant_pos pe (s.pos.trans_le x) (y.trans_le w |>.trans s.last)
      (s.pos.trans (x.trans_lt y)) (w.trans_lt s.last) r.1 r.2)

theorem mark {t : ℝ} (m : T t) : single u a d e (onBow e t) = 2*2^h := by
  rw [single,on_t,low_site,← s.base.size]
  rcases s.only _ m with b|b
  · exact s.base.exact_site b
  exact s.base.outside b le_rfl

omit s in
theorem localHit (g : Group T e z (h+1) a d u) {p : Pt} (deep : 0 < height e p) :
    2*2^(h+1) ≤ single u a d e p + u.spans a d (crosses e p.t (height e p)) := by
  rw [← g.base.size]
  exact g.base.bonus g.pos.le g.last.le g.bend.pos g.bend.small deep

omit s in
theorem near_one (g : Group T e z (h+1) a d u) {x : ℝ} (big : 2*(1-a) ≤ x) :
    u.spans a d (towardA e x) = Nested.weight (h+1) := by
  rw [← mul_one (Nested.weight _),← g.base.spans]
  apply Tree.spans_eq
  intro l r m
  have ar := (g.good.slot m).1.trans_lt
    (show l < r by linarith [(g.good.slot m).2.2.1,g.bend.pos,g.small])
  have hi := (g.slot m).2.1
  apply yes
  have est : sag e r ≤ 1-r := by
    have u1 : e*r ≤ 1 := (mul_le_of_le_one_right g.bend.pos.le hi.le).trans (by linarith [g.bend.small])
    simpa only [sag,one_mul] using mul_le_mul_of_nonneg_right u1 (sub_nonneg.mpr hi.le)
  unfold edgeA
  linarith

end Group

end Joined.Corner
