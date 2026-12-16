import CornerPair

/-!
A new pair fits in the two intervals left free by all earlier
marks. It repays at least W wherever the earlier layers fall short.
Where the new pair can run short, the earlier layers already suffice.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {T U : Params} {S : Region} {e z y : ℝ}
variable {f g : Tally} {k Z D w m Y E : ℕ}

theorem append (a : Fit S k Z D z f) (b : Fit S m Y w y g)
    (gain : ∀ p, Away S p → central z p → m+w ≤ g p)
    (closer : y ≤ z) (pay : D ≤ E+w) (risk : w ≤ E) :
    Fit S (k+m) (Z+Y) E y (fun p => f p + g p) := by
  refine ⟨?_,fun p h => by rw [a.exactAt _ h,b.exactAt _ h],?_,?_⟩
  · convert a.pay.add b.pay using 1
    ring
  · intro p h
    change k+m ≤ f p + g p + E
    by_cases c : central z p
    · have x := a.cover p h
      have q := gain p h c
      omega
    have x := a.near p h c
    have q := b.cover p h
    omega
  intro p h r
  have old : ¬central z p := fun c => r ⟨closer.trans c.1,closer.trans c.2.1,
    closer.trans c.2.2⟩
  exact Nat.add_le_add (a.near _ h old) (b.near _ h r)

theorem site_fin (u : Tree) (a d : ℝ) : (setOf (u.site a d)).Finite :=
  ((u.fin.insert d).insert a).subset (fun _ h => h)

theorem next {j : ℕ} (old : Possible k Z D)
    (pay : D ≤ E+Nested.weight (j+1)) (risk : Nested.weight (j+1) ≤ E) :
    Possible (k+pairK (j+1)) (Z+pairZ (j+1)) E := by
  obtain ⟨T,z,space,main⟩ := old
  obtain ⟨pz,qz,v,bound⟩ := space
  let a := 5*z/16
  let d := 7*z/16
  let c := 3*z/8
  let u := make (j+1) c (z/32)
  let y := min (z/8) (radius (j+1) (z/32)/2)
  have pe : 0 < z/32 := by positivity
  have le : z/32 ≤ 1 := by linarith
  have small : 2*y ≤ radius (j+1) (z/32) := by
    have : y ≤ radius (j+1) (z/32)/2 := min_le_right _ _
    linarith
  have py : 0 < y := lt_min (by positivity) (by have := (radial (j+1) pe le).1; positivity)
  have y8 : y ≤ z/8 := min_le_left _ _
  have yz : y ≤ z := by linarith
  have dy : y < a := by unfold a; linarith
  have dz : 2*d ≤ z := by unfold d; linarith
  have lo : Good (2*y) (j+1) a d u :=
    grow _ pe le small (by unfold a c; linarith) (by unfold d c; linarith)
  have hi : Good (2*y) (j+1) (1-d) (1-a) u.rev := by
    rw [show u.rev = make (j+1) (1-c) (z/32) from make_rev _ _ _]
    exact grow _ pe le small (by unfold d c; linarith) (by unfold a c; linarith)
  let Q : Params := fun t => T t ∨ u.site a d t ∨ u.rev.site (1-d) (1-a) t
  have sep (t) (m : Q t) : y < t ∧ t < 1-y := by
    rcases m with h|h|h
    · have := bound _ h
      constructor <;> linarith
    · have := lo.site_range h
      constructor <;> linarith
    have := hi.site_range h
    constructor <;> linarith
  have va : Valid Q := by
    refine ⟨v.fin.union ((site_fin u a d).union (site_fin u.rev (1-d) (1-a))),?_⟩
    intro t h
    have := sep t h
    constructor <;> linarith
  refine ⟨Q,y,⟨py,yz.trans qz,va,sep⟩,?_⟩
  intro e ep ey U ext
  have oldExt : Extends U T z := by
    refine ⟨ext.1,fun t h => ext.2.1 t (.inl h),?_⟩
    intro t h
    rcases ext.2.2 t h with (r|r|r)|r|r
    · exact .inl r
    · exact .inr (.inl ((lo.site_range r).2.trans_lt (by linarith)))
    · exact .inr (.inr ((show 1-z < 1-d by linarith).trans_le (hi.site_range r).1))
    · exact .inr (.inl (r.trans_le yz))
    exact .inr (.inr (by linarith))
  have bend : Bend e := ⟨ep,ey.trans (yz.trans qz)⟩
  have l : Group U e y (j+1) a d u := by
    refine ⟨by linarith,by linarith,lo,bend,ey,fun t h => ext.2.1 t (.inr (.inl h)),?_⟩
    intro t h
    rcases ext.2.2 t h with (r|r|r)|r|r
    · exact .inr (.inr (by linarith [bound t r]))
    · exact .inl r
    · exact .inr (.inr (by linarith [hi.site_range r]))
    · exact .inr (.inl (r.trans dy))
    exact .inr (.inr (by linarith))
  have r : Group U e y (j+1) (1-d) (1-a) u.rev := by
    refine ⟨by linarith,by linarith,hi,bend,ey,fun t h => ext.2.1 t (.inr (.inr h)),?_⟩
    intro t h
    rcases ext.2.2 t h with (x|x|x)|x|x
    · exact .inr (.inl (by linarith [bound t x]))
    · exact .inr (.inl (by linarith [lo.site_range x]))
    · exact .inl x
    · exact .inr (.inl (by linarith))
    exact .inr (.inr (by linarith))
  obtain ⟨f,fits⟩ := main e ep (ey.trans yz) U oldExt
  obtain ⟨g,m,n⟩ := surplus ext.1 l r qz dz
  exact ⟨_,append fits m n yz pay risk⟩

end Joined.Corner
