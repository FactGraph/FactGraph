import CornerSteps

/-!
Specify which three cuts to omit, since a count of their hits
alone would not show they occur in the original list.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Omit

variable {n m a b h : ℕ} {S : Region} {F G f g : Tally}

/-- Omitting a entries of F leaves a realisable tally on the same
marks. The removed entries accounted for exactly f in F. -/
def Less (S : Region) (n : ℕ) (F : Tally) (a : ℕ) (f : Tally) : Prop :=
  ∃ z u, n=z+a ∧ Pays S z u ∧ ∀ p, F p=u p+f p

theorem Less.add (x : Less S n F a f) (y : Less S m G b g) :
    Less S (n+m) (fun p => F p+G p) (a+b) (fun p => f p+g p) := by
  obtain ⟨i,u,rfl,hu,eu⟩ := x
  obtain ⟨j,v,rfl,hv,ev⟩ := y
  exact ⟨i+j,_,by omega,hu.add hv,fun p => by dsimp only; rw [eu,ev]; omega⟩

theorem Less.keep (x : Less S n F a f) (y : Pays S m G) :
    Less S (n+m) (fun p => F p+G p) a f := by
  obtain ⟨i,u,rfl,hu,eu⟩ := x
  exact ⟨i+m,_,by omega,hu.add y,fun p => by dsimp only; rw [eu]; omega⟩

theorem Less.one (x : Pays S 1 f) (pos : 0 < n) :
    Less S n (fun p => n*f p) 1 f := by
  obtain ⟨i,rfl⟩ := Nat.exists_eq_succ_of_ne_zero pos.ne'
  exact ⟨i,_,rfl,x.many i,fun p => Nat.succ_mul i (f p)⟩

theorem Less.all {ι : Type} [Fintype ι] {A : ι → Tally} (j : ι)
    (pay : ∀ i, Pays S n (A i)) (part : Less S n (A j) a f) :
    Less S (Fintype.card ι*n) (fun p => ∑ i, A i p) a f := by
  have rest := Pays.sum (F:=A) (univ.erase j) fun i _ => pay i
  have num := card_erase_add_one (mem_univ j)
  rw [card_univ] at num
  obtain ⟨i,u,balance,hu,eu⟩ := part
  refine ⟨_,_,?_,rest.add hu,?_⟩
  · rw [← num,Nat.succ_mul,balance]
    omega
  intro p
  change (∑ i, A i p) = (∑ i ∈ univ.erase j, A i p)+u p+f p
  rw [← sum_erase_add univ (fun i => A i p) (mem_univ j),eu,add_assoc]

theorem label {u : Tree} {e l r : ℝ} (q : Good e h l r u)
    (s : Sites e S) (marks : ∀ t, u.has t → S (onBow e t)) :
    Less S (2*u.n+mass h) (fun p => u.lowerCount l r p.t (height e p))
      1 (fun p => atSite u.lo p.t (height e p)) := by
  induction q with
  | @leaf l r t a => exact Less.one (s.single t (marks t rfl)) (by decide : 0 < 2)
  | @fork j l r u v room left right i _ =>
    have ul := i fun t m => marks t (.inl m)
    have vr := lower_paid right s fun t m => marks t (.inr m)
    have bottom := s.lower room.order.1 (room.le.trans_lt room.order.2.2.1)
      (marks u.lo (.inl left.edges.1))
    have cost : 2*(u.fork v).n+mass (j+1) =
        (2*u.n+mass j+(2*v.n+mass j))+u.n := by
      rw [Tree.n,mass]
      have eq := left.size
      omega
    rw [cost]
    exact (ul.keep vr).keep (bottom.many u.n)

end Omit

end Joined.Corner
