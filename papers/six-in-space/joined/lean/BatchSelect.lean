import BatchSpan

/-!
Select equally many labels from each of two groups. The count on
the bow telescopes even at omitted labels. For the extra upper chord
we always use the two outermost labels of the full groups.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {a d e : ℝ} {h s : ℕ} {u v : Tree}

theorem sorted {x y : ℝ} (z : Good e h x y u) (sz : s ≤ 2^h) :
    ∃ f : Seq, (∀ i < s, u.has (f i)) ∧ ∀ i, i+1 < s → f i < f (i+1) := by
  have count := z.card.trans z.size
  let F := u.labels.orderEmbOfFin count
  let f : Seq := fun i => if k : i < 2^h then F ⟨i,k⟩ else 0
  refine ⟨f,?_,?_⟩
  · intro i hi
    rw [show f i = F ⟨i,hi.trans_le sz⟩ from dif_pos _]
    exact (u.mem_labels _).mp (orderEmbOfFin_mem u.labels count _)
  intro i hi
  have b : i+1 < 2^h := hi.trans_le sz
  rw [show f i = F ⟨i,by omega⟩ from dif_pos _,
    show f (i+1) = F ⟨i+1,b⟩ from dif_pos _]
  exact F.strictMono (show i < i+1 by omega)

theorem select (l : Good e h a v.lo u) (r : Good e h u.hi d v)
    (aa : 0 < a) (dd : d < 1) (ps : 0 < s) (sz : s ≤ 2^h) :
    ∃ P Q, Span e u.lo u.hi v.lo v.hi s P Q ∧ P 0 = a ∧ Q s = d ∧
      ∀ i < s, u.has (P (i+1)) ∧ v.has (Q i) := by
  obtain ⟨f,k,n⟩ := sorted l sz
  obtain ⟨g,m,w⟩ := sorted r sz
  let P : Seq := fun i => if i = 0 then a else f (i-1)
  let Q : Seq := fun i => if i < s then g i else d
  have start : P 0 = a := if_pos rfl
  have stop : Q s = d := if_neg (Nat.lt_irrefl _)
  have left (i : ℕ) : P (i+1) = f i := by simp [P]
  have right (i : ℕ) (hi : i < s) : Q i = g i := if_pos hi
  have marks (i : ℕ) (hi : i < s) : u.has (P (i+1)) ∧ v.has (Q i) := by
    rw [left,right i hi]
    exact ⟨k _ hi,m _ hi⟩
  have L := l.space.order
  have R := r.space.order
  have x (i) (b : i ≤ s) : 0 < P i ∧ P i ≤ u.hi := by
    cases i with
    | zero => rw [start]; exact ⟨aa,L.1.le.trans L.2.1⟩
    | succ j =>
      obtain ⟨y,z⟩ := l.range (marks j (by omega)).1
      exact ⟨(aa.trans L.1).trans_le y,z⟩
  have y (i) (b : i ≤ s) : v.lo ≤ Q i ∧ Q i < 1 := by
    rcases b.eq_or_lt with rfl|lt
    · rw [stop]; exact ⟨by linarith,dd⟩
    obtain ⟨j,z⟩ := r.range (marks _ lt).2
    exact ⟨j,z.trans_lt (R.2.2.1.trans dd)⟩
  refine ⟨P,Q,⟨by rw [start]; exact l.space,by rw [stop]; exact r.space,?_,?_,
    (y 0 ps.le).1,(x s le_rfl).2⟩,start,stop,marks⟩
  · intro i hi
    refine ⟨?_,(x (i+1) hi).2.trans_lt (R.1.trans_le (y i hi.le).1),?_⟩
    · cases i with
      | zero => rw [start]; exact L.1.trans_le (l.range (marks 0 ps).1).1
      | succ j => rw [left,left]; exact n _ hi
    rcases Nat.eq_or_lt_of_le (show i+1 ≤ s from hi) with last|lt
    · rw [last,stop]
      exact (r.range (marks _ hi).2).2.trans_lt R.2.2.1
    rw [right i hi,right (i+1) lt]
    exact w i lt
  intro i hi
  exact ⟨(x i hi).1,(x i hi).2.trans_lt (R.1.trans_le (y i hi).1),(y i hi).2⟩

end Joined.Batch
