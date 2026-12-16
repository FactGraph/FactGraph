import CornerSites

/-!
The side calculation has two parts. P counts links, lower cuts
and isolators. The parallel family C is shared with the next side.
Rotate both parts before checking the total.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {e z : ℝ} {T : Params} {R V Z D : ℕ}
variable {P : Tally} {C : ℝ → ℕ} {p : Pt}

structure Side (T : Params) (e z : ℝ) (R V Z : ℕ) (P : Tally) (C : ℝ → ℕ) : Prop where
  bend : Bend e
  valid : Valid T
  panels : Pays (cloud e T) (3*R+Z) P
  shared : Pays (cloud e T) V (fun p => C p.a)
  nil : ∀ x, x ≤ 0 → C x = 0
  one : C 1 = V
  left : P tip = R
  right : P tip.rot.rot = R
  high : ∀ p, (0 ≤ p.t ∧ p.t ≤ 1) → 0 < p.c → P p = R
  exactAt : ∀ t, T t → P (onBow e t) = R ∧ C (edgeA e t)+C (edgeB e t) = V
  localDepth : ∀ p, p.total = 1 → p.t ≤ 1 → p.c ≤ 0 → 0 < height e p →
    R+V ≤ P p + (C p.a+C p.b)
  edge : ∀ a b, 1-z ≤ a+b → V ≤ C a+C b

def points (P : Tally) (C : ℝ → ℕ) (p : Pt) :=
  (P p + C p.a) + (P p.rot + C p.rot.a) + (P p.rot.rot + C p.rot.rot.a)

theorem cycle (P : Tally) (C : ℝ → ℕ) (p : Pt) :
    points P C p.rot = points P C p := by
  rw [points,points,Pt.turn]
  omega

theorem unpack (P : Tally) (C : ℝ → ℕ) (p : Pt) :
    points P C p = P p + P p.rot + P p.rot.rot + (C p.a + C p.b + C p.c) := by
  rw [points,show p.rot.a=p.b by rfl,show p.rot.rot.a=p.c by rfl]
  omega

namespace Side
variable (g : Side T e z R V Z P C)
include g

theorem sites : Sites e (cloud e T) := frame g.bend g.valid

theorem size : Pays (cloud e T) (3*(3*R+V)+3*Z) (points P C) := by
  have a := g.panels.add g.shared
  have b := a.rot g.sites.next
  convert (a.add b).add (b.rot g.sites.next) using 1
  ring

theorem seed_count (m : seed e T p) : points P C p = 3*R+V := by
  have s := g.sites
  rw [unpack]
  rcases m with rfl|⟨t,u,rfl⟩
  · have a := g.high _ (s.form _ (s.next _ s.head)).span zero_lt_one
    rw [g.left,g.right,a,show tip.a = 1 by rfl,show tip.b = 0 by rfl,
      show tip.c = 0 by rfl,g.nil _ le_rfl,g.one]
    omega
  obtain ⟨l,h⟩ := g.valid.bounds _ u
  obtain ⟨a,_,b,_,c,_⟩ := on_bounds g.bend.pos g.bend.small l h
  have v := s.next (onBow e t) (member u)
  have w := s.next _ v
  have x := g.high _ (s.form _ v).span a
  have y := g.high _ (s.form _ w).span b
  have same : C (onBow e t).a + C (onBow e t).b = V := (g.exactAt t u).2
  rw [x,y,(g.exactAt t u).1,same,g.nil _ c.le]
  omega

theorem exact_marks (m : cloud e T p) : points P C p = 3*R+V := by
  rcases m with q|q|q
  · exact g.seed_count q
  · rw [← cycle]; exact g.seed_count q
  rw [← cycle,← cycle]; exact g.seed_count q

theorem exterior (q : Away (cloud e T) p) (c : p.c ≤ 0) : 3*R+V ≤ points P C p := by
  have s := g.sites
  have a := s.clear q
  have b := s.clear (q.rot s.next)
  have d := s.clear ((q.rot s.next).rot s.next)
  have unit := q.unit
  unfold Pt.total at unit
  have x : p.a < 1 := b.2.2
  have y : p.b < 1 := d.2.2
  have u := g.localDepth p q.unit a.2.1.2 c a.1
  rw [unpack,g.high _ b.2.1 (show 0 < p.a by linarith),
    g.high _ d.2.1 (show 0 < p.b by linarith)]
  omega

theorem full (q : Away (cloud e T) p) (i : inside p) :
    points P C p = 3*R+(C p.a+C p.b+C p.c) := by
  have s := g.sites
  rw [unpack,g.high p (s.clear q).2.1 i.2.2,
    g.high _ (s.clear (q.rot s.next)).2.1 i.1,
    g.high _ (s.clear ((q.rot s.next).rot s.next)).2.1 i.2.1]
  omega

theorem outside (q : Away (cloud e T) p) (i : ¬inside p) : 3*R+V ≤ points P C p := by
  have s := g.sites
  rcases le_or_gt p.c 0 with a|a
  · exact g.exterior q a
  rcases le_or_gt p.a 0 with b|b
  · rw [← cycle]; exact g.exterior (q.rot s.next) b
  rw [← cycle,← cycle]
  exact g.exterior ((q.rot s.next).rot s.next) (not_lt.mp fun f => i ⟨b,f,a⟩)

theorem fit (est : ∀ p, Away (cloud e T) p → inside p → V ≤ C p.a + C p.b + C p.c + D) :
    Fit (cloud e T) (3*R+V) Z D z (points P C) := by
  refine ⟨g.size,fun _ m => g.exact_marks m,?_,?_⟩
  · intro p q
    by_cases w : inside p
    · rw [g.full q w]
      have := est p q w
      omega
    exact (g.outside q w).trans (Nat.le_add_right _ _)
  intro p q small
  by_cases w : inside p
  · rw [g.full q w]
    have a := q.unit
    unfold Pt.total at a
    rcases lt_or_ge p.a z with x|x
    · have := g.edge p.b p.c (by linarith)
      omega
    rcases lt_or_ge p.b z with y|y
    · have := g.edge p.a p.c (by linarith)
      omega
    have u : p.c < z := lt_of_not_ge fun h => small ⟨x,y,h⟩
    have := g.edge p.a p.b (by linarith)
    omega
  exact g.outside q w

end Side

end Joined.Corner
