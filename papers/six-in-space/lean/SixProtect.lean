import SixPull

/-!
An isolating cut is tiny but open. It could reach an unmarked point
unless we exclude it. Add the crossing and its rotations to the finite
test set when we choose the isolators, then remove them as witnesses.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {S T : Region} {e : ℝ} {X p : Pt}

theorem Sites.shape_away (s : Sites e S) (r : Away S X) : Shape e X := by
  obtain ⟨hi,span,top⟩ := s.clear r
  refine ⟨r.unit,span,?_,Or.inl top⟩
  rw [height,lt_div_iff₀ s.bend.pos,zero_mul] at hi
  exact hi.le

theorem Sites.augment (s : Sites e S) (r : Away S X) :
    ∃ T : Region, Sites e T ∧ T X ∧ (∀ x, S x → T x) ∧
      ∀ x, T x → S x ∨ Away S x := by
  let T : Region := fun x => S x ∨ x = X ∨ x = X.rot ∨ x = X.rot.rot
  have incl : ∀ x, S x → T x := fun _ h => .inl h
  have close : ∀ x, T x → S x ∨ Away S x := by
    rintro x (h|rfl|rfl|rfl)
    · exact .inl h
    · exact .inr r
    · exact .inr (r.rot s.next)
    exact .inr ((r.rot s.next).rot s.next)
  have turn : ∀ x, T x → T x.rot := by
    rintro x (h|rfl|rfl|rfl)
    · exact .inl (s.next x h)
    · exact .inr (.inr (.inl rfl))
    · exact .inr (.inr (.inr rfl))
    exact .inr (.inl rfl)
  have fin : (setOf T).Finite :=
    s.fin.union ((Set.finite_singleton X).union
      ((Set.finite_singleton X.rot).union (Set.finite_singleton X.rot.rot)))
  exact ⟨T,⟨s.bend,incl _ s.head,turn,fin,fun x h =>
    (close _ h).elim (s.form x) s.shape_away⟩,.inr (.inl rfl),incl,close⟩

theorem actual_mark (unit : ∀ x, S x → x.total = 1)
    (close : ∀ x, T x → S x ∨ Away S x) {U : Region}
    (cut : Cut U) (used : ∃ v, T v ∧ U v) : ∃ v, S v ∧ U v := by
  obtain ⟨v,g,h⟩ := used
  rcases close v g with f|f
  · exact ⟨v,f,h⟩
  obtain ⟨a,flat,yes⟩ := cut
  by_contra! no
  have t := f.weak _ ((Flat.const 0).sub flat) (fun w hw =>
    sub_nonneg.mpr (le_of_not_gt fun pos => no w hw ((yes w (unit w hw)).mpr pos)))
  exact (yes v f.unit).mp h |>.not_ge (sub_nonneg.mp t)

variable {b h : ℕ} {j : Fin b} {l r : ℝ}

theorem deck_pull (s : Sites (curve b (h+1)) T)
    (incl : ∀ x, tests b (h+1) x → T x) (gap : (cluster (h+1) j).gap l r) :
    Pull T (aboveA (edgeA (curve b (h+1)) r))
      (3*depthK b (h+1)+3*b*mass (h+1)) (deck b (h+1)) := by
  have part : Pays T (b*(6*2^(h+1)+mass (h+1))) (panels b (h+1)) := by
    have f := Pays.sum (F:=localRow (d:=b) (h+1)) univ fun i _ =>
      (built (h+1) i).paid s (interval i).1 (fun _ g => incl _ (marked (j:=i) g))
    simpa only [panels,card_univ,Fintype.card_fin] using f
  have all : Pays T (b*weight (h+1)) (fun x => shared b (h+1) x.a) := by
    have f := Pays.sum (F:=fun i : Fin b => fun x => atA (h+1) i x.a)
      univ (fun i _ => a_paid s.head h i)
    simpa only [card_univ,Fintype.card_fin,shared] using f
  have pos : Pays T 1 (fun p => tick (0 < p.a)) :=
    Pays.one ((Flat.const 0).cut Flat.a) ⟨tip,s.head,zero_lt_one⟩
  have rest := (((part.add all).add (pos.many (weight (h+1)))).add
    (s.tip_single.many (weight (h+1)))).rot s.next
  have first := (((share_pull s.head gap).after part).add
    (pos.many (weight (h+1)))).add (s.tip_single.many (weight (h+1)))
  convert (first.add rest).add (rest.rot s.next) using 1
  unfold depthK
  ring

/-- Choose the other cuts once, with exact counts at both the
original marks and X. No cut can use only X as its witness. -/
theorem list_at (rX : Away (tests b (h+1)) X)
    (gap : (cluster (h+1) j).gap l r) :
    ∃ L : List Region,
      L.length+1 = 3*depthK b (h+1)+3*b*mass (h+1) ∧
      (∀ U ∈ L, Cut U ∧ ∃ m, tests b (h+1) m ∧ U m) ∧
      (∀ m, tests b (h+1) m ∨ m = X →
        tick (edgeA (curve b (h+1)) r < m.a) + total L m = deck b (h+1) m) ∧
      ∀ m, m.total = 1 → deck b (h+1) m ≤
        tick (edgeA (curve b (h+1)) r < m.a) + total L m := by
  have s := placed (Fin.pos j) (h+1)
  obtain ⟨T,new,tx,incl,close⟩ := s.augment rX
  obtain ⟨n,g,size,ok,eq⟩ := deck_pull new incl gap
  obtain ⟨L,rfl,cut,exact_at,lower⟩ := ok
  refine ⟨L,size,fun u hu => ⟨(cut u hu).1,
    actual_mark s.unit close (cut u hu).1 (cut u hu).2⟩,?_,?_⟩
  · intro m h
    have tm := h.elim (incl _) (fun e => e.symm ▸ tx)
    rw [exact_at _ tm]
    exact eq m
  intro m hm
  exact (eq m).ge.trans (Nat.add_le_add_left (lower m hm) _)

end Nested
