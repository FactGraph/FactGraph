import BatchSelect

/-!
Use the first two groups on one side. The marks of the other two
sides lie above all the new chords, except possibly at the corners.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h s : ℕ} {t : ℝ} {w : Pt}

theorem side_cases (hb : 0 < b) (z : dots b h w) :
    0 < w.c ∨ w = tip ∨ w = tip.rot.rot ∨ ∃ x, mark b h x ∧ w = onBow (curve b h) x := by
  have e := (sites hb h).bend
  rcases z with a|a|a
  · exact a.elim (fun r => .inr (.inl r)) (fun r => .inr (.inr (.inr r)))
  · rcases a with k|⟨x,m,k⟩
    · exact .inr (.inr (.inl (congrArg (fun p : Pt => p.rot.rot) k)))
    obtain ⟨l,u⟩ := mark_bounds hb m
    have v := (on_bounds e.pos e.small l u).2.2.1
    exact .inl (show 0 < w.rot.b from k.symm ▸ v)
  rcases a with k|⟨x,m,k⟩
  · have eq : w = tip.rot := congrArg Pt.rot k
    left
    rw [eq]
    exact zero_lt_one
  obtain ⟨l,u⟩ := mark_bounds hb m
  have v := (on_bounds e.pos e.small l u).1
  exact .inl (show 0 < w.rot.rot.a from k.symm ▸ v)

theorem locate_mark {i j : Fin b} (x : i.val = 0) (y : j.val = 1) (m : mark b h t) :
    t ≤ west b ∨ (column b h 3).lo ≤ t ∨
    (cluster h i).lo ≤ t ∧ t ≤ (cluster h j).hi := by
  have hb : 0 < b := Fin.pos i
  have lt : i < j := by change i.val < j.val; omega
  have sep := (built h i).space.order.2.2.1.trans ((ordered lt).trans (built h j).space.order.1)
  rcases m with rfl|rfl|⟨k,m⟩
  · exact .inl le_rfl
  · right; left
    rcases Nat.eq_or_lt_of_le (show 3 ≤ b+1 by omega) with eq|lt
    · rw [eq,last_col,Tree.lo]
    have v := separate hb h lt le_rfl
    rw [last_col,Tree.lo] at v
    exact (limits hb h 3).2.1.trans v.le
  obtain ⟨a,c⟩ := (built h k).range m
  by_cases f : k = i
  · subst k
    exact .inr (.inr ⟨a,c.trans (sep.le.trans (built h j).space.le)⟩)
  by_cases g : k = j
  · subst k
    exact .inr (.inr ⟨(built h i).space.le.trans (sep.le.trans a),c⟩)
  right; left
  rcases Nat.eq_or_lt_of_le (show 3 ≤ k.val+1 by omega) with eq|lt
  · rwa [eq,col]
  have v := separate hb h lt (by omega)
  rw [col] at v
  exact (limits hb h 3).2.1.trans (v.le.trans a)

def Holds (S : Region) (r c : ℕ) :=
  ∃ f, Pays S c f ∧ (∀ w, S w → f w = r) ∧ ∀ w, Away S w → r ≤ f w

theorem several (hb : 2 ≤ b) (ps : 0 < s) (sz : s ≤ 2^h) :
    Holds (dots b h) (s+1) (4*s+2) := by
  have pos : 0 < b := by omega
  let i : Fin b := ⟨0,pos⟩
  let j : Fin b := ⟨1,hb⟩
  let u := cluster h i
  let v := cluster h j
  let d := (column b h 3).lo
  let e := curve b h
  have left : Good e h (west b) v.lo u := by
    have a := placed h i
    rw [show after h i = v.lo by
      unfold after v
      rw [show i.val+2 = j.val+1 by rfl,col]] at a
    exact a
  have right : Good e h u.hi d v := by
    have a := placed h j
    rw [show before h j = u.hi by
      unfold before u
      rw [show j.val = i.val+1 by rfl,col]] at a
    exact a
  have dd : d < 1 := (limits pos h 3).2.1.trans_lt (limits pos h 3).2.2
  obtain ⟨P,Q,g,x,y,z⟩ := select left right (ends pos).1 dd ps sz
  have form := sites pos h
  have pay := g.paid form (by
    intro k hk
    obtain ⟨p,q⟩ := z k hk
    exact ⟨on_mark (.inr (.inr ⟨i,p⟩)),on_mark (.inr (.inr ⟨j,q⟩))⟩)
    ⟨v.lo,g.last.trans_lt right.space.order.1,by rw [y];linarith [right.space.order],
      on_mark (.inr (.inr ⟨j,right.edges.1⟩))⟩
  refine ⟨_,pay,?_,fun w r => g.away (form.clear r).1⟩
  intro w m
  rcases side_cases pos m with c|c|c|⟨t,mt,rfl⟩
  · exact g.above form.bend.pos (form.form _ m).span c
  · subst w
    have ta : tip.t = 0 := by norm_num [Pt.t,tip]
    have ha : height e tip = 0 := by rw [height,ta]; simp [tip,sag]
    rw [ta,ha]
    exact g.marked (.inl (g.bounds 0 ps.le).1.le)
  · subst w
    have ta : tip.rot.rot.t = 1 := by norm_num [Pt.t,tip,Pt.rot]
    have ha : height e tip.rot.rot = 0 := by rw [height,ta]; simp [tip,Pt.rot,sag]
    rw [ta,ha]
    exact g.marked (.inr (.inl (g.bounds s le_rfl).2.2.le))
  change hits P Q s u.lo v.hi (onBow e t).t (height e (onBow e t)) = _
  rw [on_t,low_site]
  apply g.marked
  rw [x,y]
  exact locate_mark (i:=i) (j:=j) rfl rfl mt

end Joined.Batch
