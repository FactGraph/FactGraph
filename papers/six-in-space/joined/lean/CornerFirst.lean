import CornerOmit

/-!
Find a link in the first row that joins consecutive marks. Omit
that entry and one of the isolating cuts at each endpoint.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Omit

variable {b h : ℕ} {T : Params} {e : ℝ}

def edge (b h : ℕ) := (column b h 1).lo
def trio (a z e : ℝ) (p : Pt) :=
  over a z p.t (height e p) + atSite z p.t (height e p) + atSite a p.t (height e p)

theorem index (hb : 0 < b) (h : ℕ) : ∃ j, path b h 1 j = edge b h := by
  let u : Fin b := ⟨0,hb⟩
  let E := (rankAt h u).trans ((cluster h u).labels.orderIsoOfFin
    ((built h u).card.trans (built h u).size)).toEquiv
  obtain ⟨j,eq⟩ := E.surjective
    ⟨(cluster h u).lo, ((cluster h u).mem_labels _).mpr (built h u).edges.1⟩
  refine ⟨j,?_⟩
  unfold edge
  rw [show 1=u.val+1 by rfl, on_col, col]
  exact congrArg Subtype.val eq

theorem first (hb : 0 < b) (s : Sites e (cloud e T)) (le : e ≤ curve b h)
    (add : ∀ t, mark b h t → T t) :
    Less (cloud e T) (3*expected b h+b*mass h) (fun p => localCount b h p.t (height e p))
      3 (trio (west b) (edge b h) e) := by
  let R (i : Fin (b+1)) (p : Pt) := row b h i.val p.t (height e p)
  let U (i : Fin (b+1)) (j : Fin (2^h)) (p : Pt) :=
    over (path b h i.val j) (path b h (i.val+1) j) p.t (height e p)
  have upper (i j) : Pays (cloud e T) 1 (U i j) :=
    s.upper (unit hb _ j).1 (unit hb _ j).1
  have rows (i) : Pays (cloud e T) (2^h) (R i) := by
    simpa only [card_univ,Fintype.card_fin,Nat.mul_one] using
      Pays.sum (F:=U i) univ (fun j _ => upper i j)
  obtain ⟨j,hit⟩ := index hb h
  have part : Less (cloud e T) 1 (U 0 j) 1 (U 0 j) :=
    ⟨0,_,rfl,Pays.zero,fun _ => (zero_add _).symm⟩
  have front : Less (cloud e T) (2^h) (R 0) 1
      (fun p => over (west b) (edge b h) p.t (height e p)) := by
    rw [← hit]
    simpa only [Fintype.card_fin,Nat.mul_one] using Less.all j (upper 0) part
  have up := Less.all 0 rows front
  let V (u : Fin b) (p : Pt) := floorRow h u p.t (height e p)
  have marks (u : Fin b) (x : ℝ) (m : (cluster h u).has x) :
      cloud e T (onBow e x) := member (add _ (.inr (.inr ⟨u,m⟩)))
  have lower (u) : Pays (cloud e T) (2*2^h+mass h) (V u) := by
    have p := lower_paid (thinner le (placed h u)) s (marks u)
    rwa [(placed h u).size] at p
  let u : Fin b := ⟨0,hb⟩
  have l := label (thinner le (placed h u)) s (marks u)
  rw [(placed h u).size] at l
  have down := Less.all u lower l
  have w := Less.one (s.single (west b) (member (add _ (.inl rfl)))) (by positivity : 0 < 2^h)
  have z := (s.single (east b) (member (add _ (.inr (.inl rfl))))).many (2^h)
  have all := ((up.add down).add w).keep z
  rw [Fintype.card_fin,Fintype.card_fin] at all
  have same : edge b h = (cluster h u).lo := by
    rw [edge,show 1=u.val+1 by rfl,col]
  rw [same] at all ⊢
  convert all using 1
  unfold expected
  ring

end Omit

end Joined.Corner
