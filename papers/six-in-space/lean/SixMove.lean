import SixProtect

/-!
Start from a single list for every gap. Replace just one entry at its
original position. Stop on the crossing or before the next marked coordinate.
Both minima are attained at the crossing itself.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


structure OneMove (S : Region) (n k : ℕ) (X : Pt) (u v : ℝ) (L R : List Region) : Prop where
  inside : X.vec ∈ hull S
  unmarked : ¬S X
  forward : u < X.a ∧ X.a ≤ v
  count : L.length+1+R.length = n
  valid : active S (L ++ aboveA u :: R) ∧ active S (L ++ aboveA v :: R)
  same : ∀ m, S m → ((u < m.a ↔ v < m.a) ∧
    total (L ++ aboveA u :: R) m = k ∧ total (L ++ aboveA v :: R) m = k)
  minimum : ∀ m : Pt, m.vec ∈ hull S →
    k ≤ total (L ++ aboveA u :: R) m ∧ k-1 ≤ total (L ++ aboveA v :: R) m
  atX : total (L ++ aboveA u :: R) X = k ∧ total (L ++ aboveA v :: R) X = k-1

theorem replace_total (d : ℝ) (L R : List Region) (m : Pt) :
    total (L ++ aboveA d :: R) m = tick (d < m.a) + total (L++R) m := by
  rw [add_total,add_total,add_left_comm]
  simp [total,aboveA]

theorem active.replace {S : Region} {L R : List Region} {u : ℝ}
    (a : active S (L ++ aboveA u :: R)) (h : S tip)
    {d : ℝ} (hd : d < 1) : active S (L ++ aboveA d :: R) := by
  intro U w
  rcases List.mem_append.mp w with l|r
  · exact a U (List.mem_append_left _ l)
  rcases List.mem_cons.mp r with rfl|r
  · exact ⟨(Flat.const _).cut Flat.a,tip,h,hd⟩
  exact a U (List.mem_append_right _ (List.mem_cons_of_mem _ r))

variable {b h : ℕ} {j : Fin b} {p q t y : ℝ} {L R : List Region}

theorem Inside.moves (w : Inside (h+1) j p q t y)
    (size : L.length+1+R.length = 3*depthK b (h+1)+3*b*mass (h+1))
    (ok : active (tests b (h+1)) (L ++ aboveA (edgeA (curve b (h+1)) q) :: R))
    (eq : ∀ m, tests b (h+1) m ∨ m = place (curve b (h+1)) t y →
      total (L ++ aboveA (edgeA (curve b (h+1)) q) :: R) m = deck b (h+1) m)
    (ge : ∀ m, m.total = 1 → deck b (h+1) m ≤
      total (L ++ aboveA (edgeA (curve b (h+1)) q) :: R) m) :
    let e := curve b (h+1)
    let X := place e t y
    X.a < edgeA e p ∧ ∀ v, X.a ≤ v → v < edgeA e p →
      OneMove (tests b (h+1)) (3*depthK b (h+1)+3*b*mass (h+1))
        (depthK b (h+1)) X (edgeA e q) v L R := by
  let e := curve b (h+1)
  let X := place e t y
  let u := edgeA e q
  have lo : u < X.a := w.coords.1
  have hi : X.a < edgeA e p := w.coords.2.1
  have off : ¬tests b (h+1) X := fun m => (w.clear m).elim lo.not_ge hi.not_ge
  have s := placed (Fin.pos j) (h+1)
  have z := sample_bounds w.ends.1
  have lim : edgeA e p < 1 := (on_bounds s.bend.pos s.bend.small z.1 z.2).2.1
  refine ⟨hi,fun v a c => ⟨w.mem,off,⟨lo,a⟩,size,
    ⟨ok,ok.replace s.head (c.trans lim)⟩,?_,?_,?_⟩⟩
  · intro m hm
    have both : u < m.a ↔ v < m.a :=
      ⟨fun h => c.trans_le ((w.clear hm).resolve_left h.not_ge),(lo.trans_le a).trans⟩
    have old := (eq m (.inl hm)).trans (tight (Fin.pos j) h m hm)
    refine ⟨both,old,?_⟩
    rw [replace_total,← both,← replace_total]
    exact old
  · intro m hm
    have good : depthK b (h+1) ≤ deck b (h+1) m := by
      by_cases mark : tests b (h+1) m
      · exact (tight (Fin.pos j) h m mark).ge
      exact coverage (Fin.pos j) h m (away s.unit hm mark)
    have old := good.trans (ge m (units s.unit hm))
    refine ⟨old,?_⟩
    rw [replace_total] at old ⊢
    have := tick_max (edgeA (curve b (h+1)) q < m.a)
    omega
  have atX : total (L ++ aboveA u :: R) X = depthK b (h+1) :=
    (eq X (.inr rfl)).trans w.at_cross
  refine ⟨atX,?_⟩
  change total (L ++ aboveA v :: R) X = _
  rw [replace_total,no a.not_gt]
  rw [replace_total,yes lo] at atX
  omega

theorem Good.has_gap {e a z : ℝ} {u : Tree} (s : Good e (h+1) a z u) :
    ∃ p q, u.gap p q := by
  cases s with
  | @fork _ _ _ l r _ _ _ => exact ⟨l.hi,r.lo,.inr (.inr ⟨rfl,rfl⟩)⟩

theorem gap_exists (h : ℕ) (j : Fin b) :
    ∃ p q, (cluster (h+1) j).gap p q := (built (h+1) j).has_gap

/-- The best possible interval for preserving the marked answers.
Below u the right endpoint changes. At z the left endpoint changes. -/
theorem marked_range (g : (cluster h j).gap p q) (v : ℝ) :
    let e := curve b h
    (∀ m, tests b h m → (edgeA e q < m.a ↔ v < m.a)) ↔
      edgeA e q ≤ v ∧ v < edgeA e p := by
  have w := inside_gap g
  have lt := w.coords.1.trans w.coords.2.1
  constructor
  · intro keep
    have hi := (keep _ (marked w.ends.1)).mp lt
    have same := keep _ (marked w.ends.2)
    exact ⟨le_of_not_gt (fun z => lt_irrefl _ (same.mpr z)),hi⟩
  rintro ⟨lo,hi⟩ m hm
  exact ⟨fun z => hi.trans_le ((w.clear hm).resolve_left z.not_ge),lo.trans_lt⟩

/-- Choose the starting list M before the gap. For any internal
gap find one entry of M to move to X or strictly past it. -/
theorem move_one (hb : 0 < b) (h : ℕ) :
    ∃ M : List Region, ∀ (i : Fin b) p q, (cluster (h+1) i).gap p q →
      let X := crossing (h+1) i p q
      let u := edgeA (curve b (h+1)) q
      let z := edgeA (curve b (h+1)) p
      ∃ L R, M = L ++ aboveA u :: R ∧ X.a < z ∧
        ∀ v, X.a ≤ v → v < z →
          OneMove (tests b (h+1)) (3*depthK b (h+1)+3*b*mass (h+1))
            (depthK b (h+1)) X u v L R := by
  obtain ⟨M,size,ok,all,eq,ge⟩ := list_at hb h
  refine ⟨M,fun i p q g => ?_⟩
  obtain ⟨L,R,rfl⟩ := List.mem_iff_append.mp (all i p q g)
  rw [List.length_append,List.length_cons] at size
  refine ⟨L,R,rfl,(inside_gap g).moves (by omega) ok ?_ ge⟩
  intro m hm
  rcases hm with mark|rfl
  · exact eq m (.inl mark)
  exact eq _ (.inr ⟨i,p,q,g,rfl⟩)

end Nested
