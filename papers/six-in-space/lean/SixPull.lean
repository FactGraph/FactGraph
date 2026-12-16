import SixWitness

/-!
Take out exactly one specified parallel cut. Keep its other copies
and the length and tally of the remaining list.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {S U : Region} {n m : ℕ} {f g : Tally}

def Pull (S U : Region) (n : ℕ) (f : Tally) :=
  ∃ m g, m+1=n ∧ Pays S m g ∧ ∀ w : Pt, tick (U w) + g w = f w

theorem Pull.add (F : Pull S U n f) (G : Pays S m g) :
    Pull S U (n+m) (fun w => f w + g w) := by
  obtain ⟨i,h,a,b,c⟩ := F
  refine ⟨i+m,_,by omega,b.add G,fun w => ?_⟩
  change tick (U w) + (h w + g w) = _
  rw [← add_assoc,c]

theorem Pull.after (F : Pull S U n f) (G : Pays S m g) :
    Pull S U (m+n) (fun w => g w + f w) := by
  rw [add_comm,show (fun w => g w+f w) = (fun w => f w+g w) by funext;exact add_comm _ _]
  exact F.add G

theorem Pull.many (hit : Pays S 1 (fun w => tick (U w))) (hn : 0 < n) :
    Pull S U n (fun w => n*tick (U w)) := by
  cases n with
  | zero => contradiction
  | succ n =>
    refine ⟨n,_,rfl,hit.many n,fun w => ?_⟩
    simp only [Nat.succ_mul]
    omega

variable {u v : Tree} {p q a z : ℝ} {L : ℝ → ℝ → Region}

theorem Tree.pull_gap (inside : u.gap p q)
    (w : ∀ l r, u.gap l r → Pays S 1 (fun x => tick (L l r x))) :
    Pull S (L p q) (u.gaps (fun _ _ => 1))
      (fun x => u.gaps (fun l r => tick (L l r x))) := by
  induction u with
  | leaf => contradiction
  | fork u v i j =>
    have a (l r) (t : u.gap l r) := w l r (.inl t)
    have b (l r) (t : v.gap l r) := w l r (.inr (.inl t))
    have c := w _ _ (.inr (.inr ⟨rfl,rfl⟩))
    have f := u.pay_gaps (F:=fun x l r => tick (L l r x)) a
    have g := v.pay_gaps (F:=fun x l r => tick (L l r x)) b
    simp only [Tree.gaps]
    rcases inside with t|t|⟨rfl,rfl⟩
    · exact ((i t a).add g).add (c.mul u.n)
    · exact ((j t b).after f).add (c.mul u.n)
    rw [mul_one]
    exact (Pull.many c u.pos).after (f.add g)

theorem Tree.pull_slot (inside : u.gap p q)
    (w : ∀ l r, u.slot a z l r → Pays S 1 (fun x => tick (L l r x))) :
    Pull S (L p q) (u.spans a z (fun _ _ => 1))
      (fun x => u.spans a z (fun l r => tick (L l r x))) := by
  have x := Tree.pull_gap (L:=L) inside fun l r f => w l r (.inl f)
  have y := (w _ _ (.inr (.inl ⟨rfl,rfl⟩))).mul (u.n/2)
  have t := (w _ _ (.inr (.inr ⟨rfl,rfl⟩))).mul (u.n/2)
  exact (x.add y).add t

variable {b h : ℕ} {j : Fin b}

def aboveA (r : ℝ) : Region := fun x => r < x.a

theorem a_paid (head : S tip) (h : ℕ) (j : Fin b) :
    Pays S (weight (h+1)) (fun x => atA (h+1) j x.a) := by
  rw [← mul_one (weight (h+1)),← (built (h+1) j).spans]
  apply Tree.pay_slots (F:=fun x => towardA (curve b (h+1)) x.a)
  intro u v f
  exact Pays.one ((Flat.const _).cut Flat.a) ⟨tip,head,(price _ _ f).2⟩

theorem a_pull (head : S tip) (f : (cluster (h+1) j).gap p q) :
    Pull S (aboveA (edgeA (curve b (h+1)) q)) (weight (h+1)) (fun x => atA (h+1) j x.a) := by
  rw [← mul_one (weight (h+1)),← (built (h+1) j).spans]
  apply Tree.pull_slot (a:=start j) (z:=stop j)
    (L:=fun _ r => aboveA (edgeA (curve b (h+1)) r)) f
  intro l r w
  exact Pays.one ((Flat.const _).cut Flat.a) ⟨tip,head,(price _ _ w).2⟩

theorem share_pull (head : S tip) (f : (cluster (h+1) j).gap p q) :
    Pull S (aboveA (edgeA (curve b (h+1)) q)) (b*weight (h+1))
      (fun x => shared b (h+1) x.a) := by
  have rest := Pays.sum (F:=fun i : Fin b => fun x => atA (h+1) i x.a)
    (univ.erase j) (fun i _ => a_paid head h i)
  have put := (a_pull head f).after rest
  have len : (univ.erase j).card*weight (h+1)+weight (h+1) = b*weight (h+1) := by
    rw [← Nat.succ_mul,Nat.succ_eq_add_one,card_erase_add_one (mem_univ j),card_univ,Fintype.card_fin]
  rw [len] at put
  have sum : (fun x : Pt => shared b (h+1) x.a) =
      fun x => (∑ i ∈ univ.erase j, atA (h+1) i x.a) + atA (h+1) j x.a := by
    funext x
    exact (sum_erase_add _ _ (mem_univ j)).symm
  rw [sum]
  exact put

end Nested
