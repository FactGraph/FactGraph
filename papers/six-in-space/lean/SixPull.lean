import SixWitness

/-!
Keep the actual list of shared cuts. Each internal gap must still have
a copy available after the list has been chosen.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {a z p q : ℝ} {u : Tree} {b h : ℕ}

def aboveA (r : ℝ) : Region := fun x => r < x.a

theorem rep_total (U : Region) (n : ℕ) (x : Pt) :
    total (List.replicate n U) x = n * tick (U x) := by
  simp [total]

theorem add_total (L R : List Region) (x : Pt) :
    total (L++R) x = total L x + total R x := by simp [total]

variable (F : ℝ → Region)

def Tree.gapCuts : Tree → List Region
  | .leaf _ => []
  | .fork u v => u.gapCuts ++ v.gapCuts ++ List.replicate u.n (F v.lo)

def Tree.slotCuts (u : Tree) (z : ℝ) :=
  u.gapCuts F ++ List.replicate (u.n/2) (F u.lo) ++ List.replicate (u.n/2) (F z)

theorem Tree.gap_len (u : Tree) :
    (u.gapCuts F).length = u.gaps (fun _ _ => 1) := by
  induction u <;> simp [gapCuts,gaps,add_assoc, *]

theorem Tree.gap_total (x : Pt) (u : Tree) :
    total (u.gapCuts F) x = u.gaps (fun _ r => tick (F r x)) := by
  induction u with
  | leaf => rfl
  | fork u v l r => rw [gapCuts,add_total,add_total,l,r,rep_total,gaps]

theorem Tree.in_gap {U : Region} (hi : U ∈ u.gapCuts F) :
    ∃ l r, u.gap l r ∧ U = F r := by
  induction u with
  | leaf => simp [gapCuts] at hi
  | fork u v l r =>
    simp only [gapCuts,List.mem_append,List.mem_replicate] at hi
    rcases hi with (w|w)|⟨_,w⟩
    · obtain ⟨x,y,m,t⟩ := l w
      exact ⟨x,y,.inl m,t⟩
    · obtain ⟨x,y,m,t⟩ := r w
      exact ⟨x,y,.inr (.inl m),t⟩
    exact ⟨u.hi,v.lo,.inr (.inr ⟨rfl,rfl⟩),w⟩

theorem Tree.present (g : u.gap p q) : F q ∈ u.gapCuts F := by
  induction u with
  | leaf => contradiction
  | fork u v i j =>
    simp only [gapCuts,List.mem_append,List.mem_replicate]
    rcases g with w|w|⟨rfl,rfl⟩
    · exact .inl (.inl (i w))
    · exact .inl (.inr (j w))
    exact .inr ⟨u.pos.ne',rfl⟩

theorem Tree.in_slot {U : Region} (hi : U ∈ u.slotCuts F z) :
    ∃ l r, u.slot a z l r ∧ U = F r := by
  simp only [slotCuts,List.mem_append,List.mem_replicate] at hi
  rcases hi with (w|⟨_,w⟩)|⟨_,w⟩
  · obtain ⟨x,y,m,t⟩ := in_gap F w
    exact ⟨x,y,.inl m,t⟩
  · exact ⟨a,u.lo,.inr (.inl ⟨rfl,rfl⟩),w⟩
  exact ⟨u.hi,z,.inr (.inr ⟨rfl,rfl⟩),w⟩

variable {j : Fin b}
def sharedCuts (b h : ℕ) (I : Finset (Fin b)) :=
  I.toList.flatMap fun i => (cluster h i).slotCuts
    (fun r => aboveA (edgeA (curve b h) r)) (stop i)

theorem shared_mem (g : (cluster h j).gap p q) :
    aboveA (edgeA (curve b h) q) ∈ sharedCuts b h univ := by
  apply List.mem_flatMap.mpr
  refine ⟨j,by simp,?_⟩
  exact List.mem_append_left _ (List.mem_append_left _ (Tree.present _ g))

theorem shared_used {U : Region} (w : U ∈ sharedCuts b h univ) :
    Cut U ∧ U tip := by
  obtain ⟨i,_,w⟩ := List.mem_flatMap.mp w
  obtain ⟨l,r,m,rfl⟩ := Tree.in_slot (a:=start i) _ w
  exact ⟨(Flat.const _).cut Flat.a,(price _ _ m).2⟩

theorem shared_length (b h : ℕ) :
    (sharedCuts b (h+1) univ).length = b*weight (h+1) := by
  let G := fun r => aboveA (edgeA (curve b (h+1)) r)
  have each (i : Fin b) :
      ((cluster (h+1) i).slotCuts G (stop i)).length = weight (h+1) := by
    have k := (built (h+1) i).spans 1
    simpa only [Tree.slotCuts,List.length_append,List.length_replicate,Tree.gap_len,
      Tree.spans,mul_one] using k
  have all (l : List (Fin b)) :
      (l.flatMap (fun i => (cluster (h+1) i).slotCuts G (stop i))).length =
      l.length*weight (h+1) := by
    induction l with
    | nil => simp
    | cons i l ih =>
      rw [List.flatMap_cons,List.length_append,each,ih,List.length_cons,Nat.succ_mul,add_comm]
  simpa only [sharedCuts,G,length_toList,card_univ,Fintype.card_fin] using
    all (univ : Finset (Fin b)).toList

theorem shared_total (b h : ℕ) (x : Pt) :
    total (sharedCuts b h univ) x = shared b h x.a := by
  let G := fun r => aboveA (edgeA (curve b h) r)
  have each (i : Fin b) :
      total ((cluster h i).slotCuts G (stop i)) x = atA h i x.a := by
    rw [Tree.slotCuts,add_total,add_total,Tree.gap_total,rep_total,rep_total]
    rfl
  have all (l : List (Fin b)) :
      total (l.flatMap (fun i => (cluster h i).slotCuts G (stop i))) x =
        (l.map (fun i => atA h i x.a)).sum := by
    induction l with
    | nil => rfl
    | cons i l ih =>
      rw [List.flatMap_cons,add_total,each,ih,List.map_cons,List.sum_cons]
  exact (all univ.toList).trans (Finset.sum_map_toList _ _)

end Nested
