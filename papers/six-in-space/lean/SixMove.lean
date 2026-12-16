import SixProtect

/-!
One head cut changes. The same tail works for every new threshold
from the crossing up to, but excluding, the next marked coordinate.
Both minima are attained at the crossing itself.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


def active (S : Region) (L : List Region) :=
  ∀ U ∈ L, Cut U ∧ ∃ m, S m ∧ U m

structure OneMove (S : Region) (n k : ℕ) (X : Pt) (u v : ℝ) (L : List Region) : Prop where
  inside : X.vec ∈ hull S
  unmarked : ¬S X
  forward : u < X.a ∧ X.a ≤ v
  count : L.length+1 = n
  valid : active S (aboveA u :: L) ∧ active S (aboveA v :: L)
  same : ∀ m, S m → ((u < m.a ↔ v < m.a) ∧
    total (aboveA u :: L) m = k ∧ total (aboveA v :: L) m = k)
  minimum : ∀ m : Pt, m.vec ∈ hull S →
    k ≤ total (aboveA u :: L) m ∧ k-1 ≤ total (aboveA v :: L) m
  atX : total (aboveA u :: L) X = k ∧ total (aboveA v :: L) X = k-1

theorem front (d : ℝ) (L : List Region) (m : Pt) :
    total (aboveA d :: L) m = tick (d < m.a) + total L m := by
  simp [total,aboveA]

theorem active.front {S : Region} {L : List Region} (a : active S L) (h : S tip)
    {d : ℝ} (hd : d < 1) : active S (aboveA d :: L) := by
  intro U u
  rcases List.mem_cons.mp u with rfl|r
  · exact ⟨(Flat.const _).cut Flat.a,tip,h,hd⟩
  exact a U r

variable {b h : ℕ} {j : Fin b} {p q t y : ℝ}

theorem Inside.moves (w : Inside (h+1) j p q t y) :
    let e := curve b (h+1)
    let X := place e t y
    ∃ L, X.a < edgeA e p ∧ ∀ v, X.a ≤ v → v < edgeA e p →
      OneMove (tests b (h+1)) (3*depthK b (h+1)+3*b*mass (h+1))
        (depthK b (h+1)) X (edgeA e q) v L := by
  let e := curve b (h+1)
  let X := place e t y
  let u := edgeA e q
  have lo : u < X.a := w.coords.1
  have hi : X.a < edgeA e p := w.coords.2.1
  have off : ¬tests b (h+1) X := fun m => (w.clear m).elim lo.not_ge hi.not_ge
  have s := placed (Fin.pos j) (h+1)
  have z := sample_bounds w.ends.1
  have lim : edgeA e p < 1 := (on_bounds s.bend.pos s.bend.small z.1 z.2).2.1
  obtain ⟨L,size,ok,eq,ge⟩ := list_at w.away_cross w.gap
  refine ⟨L,hi,fun v a c => ?_⟩
  have tail : active (tests b (h+1)) L := ok
  refine ⟨w.mem,off,⟨lo,a⟩,size,
    ⟨tail.front s.head (lo.trans (hi.trans lim)),tail.front s.head (c.trans lim)⟩,?_,?_,?_⟩
  · intro m hm
    have both : u < m.a ↔ v < m.a :=
      ⟨fun h => c.trans_le ((w.clear hm).resolve_left h.not_ge),(lo.trans_le a).trans⟩
    refine ⟨both,?_,?_⟩
    · rw [front,eq m (.inl hm),tight (Fin.pos j) h m hm]
    rw [front,← both]
    exact (eq m (.inl hm)).trans (tight (Fin.pos j) h m hm)
  · intro m hm
    have good : depthK b (h+1) ≤ deck b (h+1) m := by
      by_cases mark : tests b (h+1) m
      · exact (tight (Fin.pos j) h m mark).ge
      exact coverage (Fin.pos j) h m (away s.unit hm mark)
    have old := good.trans (ge m (units s.unit hm))
    rw [front,front]
    exact ⟨old,by have := tick_max (edgeA (curve b (h+1)) q < m.a); omega⟩
  have atX : tick (u < X.a) + total L X = depthK b (h+1) :=
    (eq X (.inr rfl)).trans w.at_cross
  change total (aboveA u :: L) X = _ ∧ total (aboveA v :: L) X = _
  rw [front,front,no a.not_gt]
  exact ⟨atX,by rw [yes lo] at atX; omega⟩

theorem Good.has_gap {e a z : ℝ} {u : Tree} (s : Good e (h+1) a z u) :
    ∃ p q, u.gap p q := by
  cases s with
  | @fork _ _ _ l r _ _ _ => exact ⟨l.hi,r.lo,.inr (.inr ⟨rfl,rfl⟩)⟩

theorem gap_exists (h : ℕ) (j : Fin b) :
    ∃ p q, (cluster (h+1) j).gap p q := (built (h+1) j).has_gap

/-- For every internal gap, form the intersection and choose the list once.
The shift can end on X or strictly past X without changing a marked hit. -/
theorem move_one (g : (cluster (h+1) j).gap p q) :
    let t := meet (start j) (stop j) p q
    let e := curve b (h+1)
    let X := place e t ((t-start j)*(q-t))
    ∃ L, X.a < edgeA e p ∧ ∀ v, X.a ≤ v → v < edgeA e p →
      OneMove (tests b (h+1)) (3*depthK b (h+1)+3*b*mass (h+1))
        (depthK b (h+1)) X (edgeA e q) v L := by
  have s := built (h+1) j
  obtain ⟨l,r,wide,_⟩ := s.gap g
  have ord := s.space.order
  have pe := (curve_bound (Fin.pos j) (h+1)).1.pos
  have c := meet_cross (interval j).1.le (interval j).2.le (ord.1.trans_le l)
    (by linarith : p < q) (r.trans_lt ord.2.2.1)
  exact Inside.moves ⟨g,c⟩

end Nested
