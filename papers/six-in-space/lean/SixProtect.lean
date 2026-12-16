import SixPull

/-!
An isolating cut is tiny but open. It could reach an unmarked point
unless we exclude it. Add all crossings and their rotations to the finite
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

theorem Sites.augment (s : Sites e S) {C : Region} (f : (setOf C).Finite)
    (r : ∀ x, C x → Away S x) :
    ∃ T : Region, Sites e T ∧ (∀ x, C x → T x) ∧ (∀ x, S x → T x) ∧
      ∀ x, T x → S x ∨ Away S x := by
  let T : Region := fun x => S x ∨ C x ∨ x ∈ Pt.rot '' setOf C ∨
    x ∈ (fun p : Pt => p.rot.rot) '' setOf C
  have incl : ∀ x, S x → T x := fun _ h => .inl h
  have close : ∀ x, T x → S x ∨ Away S x := by
    rintro x (h|h|⟨y,g,rfl⟩|⟨y,g,rfl⟩)
    · exact .inl h
    · exact .inr (r x h)
    · exact .inr ((r y g).rot s.next)
    exact .inr (((r y g).rot s.next).rot s.next)
  have turn : ∀ x, T x → T x.rot := by
    rintro x (h|h|⟨y,g,rfl⟩|⟨y,g,rfl⟩)
    · exact .inl (s.next x h)
    · exact .inr (.inr (.inl ⟨x,h,rfl⟩))
    · exact .inr (.inr (.inr ⟨y,g,rfl⟩))
    exact .inr (.inl g)
  have fin : (setOf T).Finite :=
    s.fin.union (f.union ((f.image Pt.rot).union (f.image (fun y => y.rot.rot))))
  exact ⟨T,⟨s.bend,incl _ s.head,turn,fin,fun x h =>
    (close _ h).elim (s.form x) s.shape_away⟩,fun _ h => .inr (.inl h),incl,close⟩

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

def crossing (h : ℕ) (j : Fin b) (p q : ℝ) : Pt :=
  let t := meet (start j) (stop j) p q
  place (curve b h) t ((t-start j)*(q-t))

def crossings (b h : ℕ) : Region := fun x =>
  ∃ (i : Fin b) (p q : ℝ), (cluster h i).gap p q ∧ crossing h i p q = x

theorem inside_gap (g : (cluster h j).gap l r) :
    let t := meet (start j) (stop j) l r
    Inside h j l r t ((t-start j)*(r-t)) := by
  have s := built h j
  obtain ⟨low,high,wide,_⟩ := s.gap g
  have ord := s.space.order
  have pe := (curve_bound (Fin.pos j) h).1.pos
  exact ⟨g,meet_cross (interval j).1.le (interval j).2.le (ord.1.trans_le low)
    (by linarith : l < r) (high.trans_lt ord.2.2.1)⟩

theorem crossings_fin (b h : ℕ) : (setOf (crossings b h)).Finite := by
  have f := Set.finite_iUnion fun i : Fin b =>
    ((cluster h i).fin.prod (cluster h i).fin).image
      (fun x : ℝ × ℝ => crossing h i x.1 x.2)
  apply f.subset
  rintro x ⟨i,p,q,g,rfl⟩
  obtain ⟨a,z⟩ := (built h i).gap_ends g
  exact Set.mem_iUnion.mpr ⟨i,(p,q),⟨a,z⟩,rfl⟩

def active (S : Region) (L : List Region) :=
  ∀ U ∈ L, Cut U ∧ ∃ m, S m ∧ U m

/-- Mark every crossing before choosing the tiny isolators. Preserve
the explicit shared cuts in the first part of the list. -/
theorem list_at (hb : 0 < b) (h : ℕ) :
    ∃ R : List Region,
      R.length = 3*depthK b (h+1)+3*b*mass (h+1) ∧
      active (tests b (h+1)) R ∧
      (∀ (i : Fin b) p q, (cluster (h+1) i).gap p q →
        aboveA (edgeA (curve b (h+1)) q) ∈ R) ∧
      (∀ m, tests b (h+1) m ∨ crossings b (h+1) m →
        total R m = deck b (h+1) m) ∧
      ∀ m, m.total = 1 → deck b (h+1) m ≤ total R m := by
  have d := placed hb (h+1)
  have away_all : ∀ x, crossings b (h+1) x → Away (tests b (h+1)) x := by
    rintro x ⟨i,p,q,g,rfl⟩
    exact (inside_gap g).away_cross
  obtain ⟨T,s,tx,incl,close⟩ := d.augment (crossings_fin b (h+1)) away_all
  have part : Pays T (b*(6*2^(h+1)+mass (h+1))) (panels b (h+1)) := by
    have f := Pays.sum (F:=localRow (d:=b) (h+1)) univ fun i _ =>
      (built (h+1) i).paid s (interval i).1 (fun _ g => incl _ (marked (j:=i) g))
    simpa only [panels,card_univ,Fintype.card_fin] using f
  let A := sharedCuts b (h+1) univ
  have useA : active T A := fun u hu =>
    ⟨(shared_used hu).1,tip,s.head,(shared_used hu).2⟩
  have all : Pays T (b*weight (h+1)) (fun x => shared b (h+1) x.a) :=
    ⟨A,shared_length b h,useA,fun x _ => shared_total b _ x,fun x _ => (shared_total b _ x).ge⟩
  have pos : Pays T 1 (fun p => tick (0 < p.a)) :=
    Pays.one ((Flat.const 0).cut Flat.a) ⟨tip,s.head,zero_lt_one⟩
  have rest := (((part.add all).add (pos.many (weight (h+1)))).add
    (s.tip_single.many (weight (h+1)))).rot s.next
  have first := (part.add (pos.many (weight (h+1)))).add (s.tip_single.many (weight (h+1)))
  obtain ⟨L,size,ok,eq,ge⟩ := (first.add rest).add (rest.rot s.next)
  have good : active T (A++L) := fun u hu =>
    (List.mem_append.mp hu).elim (useA u) (ok u)
  refine ⟨A++L,?_,fun u hu => ⟨(good u hu).1,
    actual_mark d.unit close (good u hu).1 (good u hu).2⟩,
    fun i _ _ g => List.mem_append_left L (shared_mem g),?_,?_⟩
  · rw [List.length_append,size,show A.length = _ from shared_length b h]
    unfold depthK
    ring
  · intro m hm
    rw [add_total,eq m (hm.elim (incl _) (tx _)),show total A m = _ from shared_total b _ m]
    unfold deck sideSum
    ring
  intro m hm
  rw [add_total,show total A m = _ from shared_total b _ m]
  unfold deck sideSum
  refine le_trans ?_ (Nat.add_le_add_left (ge m hm) _)
  exact le_of_eq (by ring)

end Nested
