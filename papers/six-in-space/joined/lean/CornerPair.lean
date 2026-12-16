import CornerGroup

/-!
Place one group near zero and its reflection near one. When
all three coordinates are above the agreed threshold, every low
cut on all three coordinates hits.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

def mixed (u : Tree) (a d : ℝ) (f : CostFn) :=
  u.spans a d f + u.rev.spans (1-d) (1-a) f

def duo (u : Tree) (a d e : ℝ) (p : Pt) :=
  single u a d e p + single u.rev (1-d) (1-a) e p

def priceAt (u : Tree) (a d e x : ℝ) := mixed u a d (towardA e x)

variable {T : Params} {a d e z : ℝ} {u : Tree} {h : ℕ}
variable (v : Valid T) (l : Group T e z (h+1) a d u)
  (r : Group T e z (h+1) (1-d) (1-a) u.rev)
include v l r

theorem pair_slots :
    Slots T e z (2*Nested.weight (h+1))
      (fun i j => u.slot a d i j ∨ u.rev.slot (1-d) (1-a) i j) (mixed u a d) := by
  refine ⟨l.bend,l.small,v,?_,?_,?_,?_,?_,?_⟩
  · exact fun _ _ f => f.elim l.slot r.slot
  · intro f g m
    exact Nat.add_le_add (Tree.spans_le fun i j x => m i j (.inl x))
      (Tree.spans_le fun i j x => m i j (.inr x))
  · intro f g
    rw [mixed,mixed,mixed,Tree.plus,Tree.plus]
    omega
  · intro c
    rw [mixed,l.base.spans,r.base.spans]
    ring
  · intro x
    rw [mixed,mixed,l.base.reverse,l.base.reverse]
    have flip : (fun i j => towardB e x (1-j) (1-i)) = towardA e x := by
      funext i j
      unfold towardA towardB
      rw [← edge_rev,sub_sub_cancel]
    rw [flip]
    have back : (fun i j => towardA e x (1-j) (1-i)) = towardB e x := by
      funext i j
      unfold towardA towardB
      rw [edge_rev]
    rw [back,add_comm]
  intro f ok
  have g := Tree.pay_slots (u:=u) (a:=a) (z:=d) (F:=f)
    fun i j k => ok i j (.inl k)
  have m := Tree.pay_slots (u:=u.rev) (a:=1-d) (z:=1-a) (F:=f)
    fun i j k => ok i j (.inr k)
  rw [l.base.spans,mul_one] at g
  rw [r.base.spans,mul_one] at m
  rw [two_mul]
  exact g.add m

theorem pair :
    Side T e z (4*2^(h+1)) (2*Nested.weight (h+1)) (2*mass (h+1))
      (duo u a d e) (priceAt u a d e) := by
  apply (pair_slots v l r).get_pair
  · convert (l.pay v).add (r.pay v) using 1
    omega
  · rw [duo,l.left,r.left]
    omega
  · rw [duo,l.right,r.right]
    omega
  · intro p t c
    rw [duo,l.high t c,r.high t c]
    omega
  · intro t m
    rw [duo,l.mark m,r.mark m]
    omega
  intro p m _
  have x := l.localHit m
  have y := r.localHit m
  rw [duo,mixed]
  omega

def pairK (j : ℕ) := 12*2^j + 2*Nested.weight j
def pairZ (j : ℕ) := 2*mass j

theorem surplus {b : ℝ} (small : b ≤ 1/10) (close : 2*d ≤ b) :
    ∃ f, Fit (cloud e T) (pairK (h+1)) (pairZ (h+1)) (Nested.weight (h+1)) z f ∧
      ∀ p, Away (cloud e T) p → central b p →
        pairK (h+1)+Nested.weight (h+1) ≤ f p := by
  let C := priceAt u a d e
  have sufficient {x : ℝ} (big : b ≤ x) : Nested.weight (h+1) ≤ C x := by
    unfold C priceAt mixed
    rw [r.near_one (show 2*(1-(1-d)) ≤ x by linarith)]
    omega
  have q := pair v l r
  rw [pairK,show 12*2^(h+1)=3*(4*2^(h+1)) by ring]
  refine ⟨_,q.fit ?_,?_⟩
  · intro p w _
    have unit := w.unit
    unfold Pt.total at unit
    change 2*Nested.weight (h+1) ≤ C p.a + C p.b + C p.c + Nested.weight (h+1)
    rcases le_or_gt b p.a with i|i
    · have := sufficient i; omega
    rcases le_or_gt b p.b with j|j
    · have := sufficient j; omega
    have := sufficient (show b ≤ p.c by linarith)
    omega
  intro p w m
  have pos : 0 < b := by linarith [l.pos,l.good.space.order]
  have on : inside p := ⟨pos.trans_le m.1,pos.trans_le m.2.1,pos.trans_le m.2.2⟩
  rw [q.full w on]
  have x := sufficient m.1
  have y := sufficient m.2.1
  have a := sufficient m.2.2
  dsimp only [C] at x y a
  omega

end Joined.Corner
