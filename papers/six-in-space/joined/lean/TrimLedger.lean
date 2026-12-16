import JoinedBridge

/-!
Taking cuts away. On a smaller set of marks, c counts a possible
loss of cuts having no witness left. Up to r further cuts may be
removed, each costing exactly one hit at all the retained marks.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Trim
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {S : Region} {n m c d r s : ℕ} {f g : Tally}

/-- The inequality away from the marks ignores the small isolating cuts. -/
def Can (S : Region) (n c r : ℕ) (f : Tally) : Prop :=
  ∀ i ≤ r, ∃ z F, n ≤ z+c+i ∧ Pays S z F ∧
    (∀ p, S p → F p+i = f p) ∧ ∀ p, Away S p → f p ≤ F p+i

theorem Can.keep (h : Pays S n f) : Can S n 0 0 f := by
  intro i hi
  obtain rfl : i = 0 := by omega
  exact ⟨n,f,by omega,h,fun _ _ => rfl,fun _ _ => le_rfl⟩

theorem Can.weaken (h : Can S n c r f) (cost : c ≤ d) (free : s ≤ r) :
    Can S n d s f := by
  intro i hi
  obtain ⟨z,F,k,v⟩ := h i (hi.trans free)
  exact ⟨z,F,by omega,v⟩

theorem Can.add (h : Can S n c r f) (l : Can S m d s g) :
    Can S (n+m) (c+d) (r+s) (fun p => f p + g p) := by
  intro i hi
  obtain ⟨z,F,k,x,y,t⟩ := h (min r i) (min_le_left _ _)
  obtain ⟨w,G,a,u,v,e⟩ := l (i-r) (by omega)
  refine ⟨z+w,_,by omega,x.add u,?_,?_⟩
  · intro p hp
    specialize y p hp
    specialize v p hp
    change F p + G p + i = f p + g p
    omega
  intro p hp
  specialize t p hp
  specialize e p hp
  change f p + g p ≤ F p + G p + i
  omega

theorem Can.rot (h : Can S n c r f) (next : ∀ p, S p → S p.rot) :
    Can S n c r (fun p => f p.rot) := by
  intro i hi
  obtain ⟨z,F,k,x,y,t⟩ := h i hi
  exact ⟨z,_,k,x.rot next,fun p a => y _ (next p a),fun p a => t _ (a.rot next)⟩

theorem Can.many (h : Can S 1 c r f) (i : ℕ) :
    Can S i (i*c) (i*r) (fun p => i*f p) := by
  induction i with
  | zero => simpa using (Can.keep (Pays.zero (S:=S)))
  | succ i ih => simpa only [Nat.succ_mul] using ih.add h

theorem Can.sum {ι : Type} (I : Finset ι) {F : ι → Tally} {q : ι → ℕ}
    (pay : ∀ i ∈ I, Can S n c (q i) (F i)) :
    Can S (I.card*n) (I.card*c) (∑ i ∈ I, q i) (fun p => ∑ i ∈ I, F i p) := by
  induction I using Finset.induction_on with
  | empty => simpa using (Can.keep (Pays.zero (S:=S)))
  | @insert a I H ih =>
    simp only [card_insert_of_notMem H,add_mul,one_mul,sum_insert H]
    simpa only [add_comm] using
      (ih fun i m => pay i (mem_insert_of_mem m)).add (pay a (mem_insert_self _ _))

theorem Can.free (h : Pays S 1 f) (hit : ∀ p, S p → f p = 1)
    (cap : ∀ p, f p ≤ 1) : Can S 1 0 1 f := by
  intro i hi
  rcases Nat.eq_zero_or_pos i with k|k
  · exact (Can.keep h) i (by omega)
  refine ⟨0,_,by omega,Pays.zero,?_,?_⟩
  · intro p hp
    rw [hit p hp]
    omega
  intro p _
  have := cap p
  omega

theorem Can.void (none : ∀ p, S p → f p = 0) (off : ∀ p, Away S p → f p = 0) :
    Can S 1 1 0 f := by
  intro i hi
  refine ⟨0,_,by omega,Pays.zero,?_,?_⟩
  · intro p hp
    rw [none p hp]
    omega
  intro p hp
  rw [off p hp]
  omega

theorem Can.cut {U : Region} (test : Cut U) (unit : ∀ p, S p → p.total = 1) :
    Can S 1 1 0 (fun p => tick (U p)) := by
  by_cases ok : ∃ p, S p ∧ U p
  · exact (Can.keep (Pays.one test ok)).weaken (by decide) le_rfl
  obtain ⟨f,a,s⟩ := test
  have nohit (p) (h : S p) : ¬U p := fun e => ok ⟨p,h,e⟩
  apply Can.void (fun p h => no (nohit p h))
  intro p h
  have b := h.weak _ ((Flat.const 0).sub a) (fun q k =>
    sub_nonneg.mpr (not_lt.mp (fun z => nohit q k ((s q (unit q k)).mpr z))))
  exact no fun hit => not_lt.mpr (sub_nonneg.mp b) ((s p h.unit).mp hit)

end Joined.Trim
