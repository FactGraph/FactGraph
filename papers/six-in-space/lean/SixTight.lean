import SixDepth

/-!
Tightness at all tests and the finite lower bound. All entries
of the list participate in at least one tight test.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h q : ℕ} {t : ℝ} {p : Pt}

theorem tip_count (hb : 0 < b) (h : ℕ) :
    deck b (h+1) tip = depthK b (h+1) := by
  have s := placed hb (h+1)
  have head (j : Fin b) : localRow (h+1) j tip = 2*2^(h+1) := by
    have f := built (h+1) j
    rw [localRow,← f.size]
    have te : tip.t = 0 := by norm_num [tip,Pt.t]
    rw [te]
    exact f.outside (.inl (interval j).1) (by rw [height,te];simp [tip,sag])
  have last (j : Fin b) : localRow (h+1) j tip.rot.rot = 2*2^(h+1) := by
    have f := built (h+1) j
    rw [localRow,← f.size]
    have te : tip.rot.rot.t = 1 := by norm_num [tip,Pt.t,Pt.rot]
    rw [te]
    exact f.outside (.inr (interval j).2) (by rw [height,te];simp [tip,sag,Pt.rot])
  have mid := high_side b (h+1) (s.form _ (s.next _ s.head)).span zero_lt_one
  have one : tip.rot ≠ tip := by intro e; norm_num [tip,Pt.rot] at e
  have two : tip.rot.rot ≠ tip := by intro e; norm_num [tip,Pt.rot] at e
  rw [unroll,mid,count_goal,no one,no two,yes (rfl : tip = tip),
    show tip.a = 1 from rfl,show tip.b = 0 from rfl,show tip.c = 0 from rfl,
    shared_one,shared_zero b h le_rfl,yes zero_lt_one,no (lt_irrefl (0:ℝ))]
  simp only [panels,head,last,Finset.sum_const,card_univ,Fintype.card_fin,smul_eq_mul]
  ring

theorem sample_count (h : ℕ) {i : Fin b} (m : sample (h+1) i t) :
    deck b (h+1) (onBow (curve b (h+1)) t) = depthK b (h+1) := by
  let p := onBow (curve b (h+1)) t
  have s := placed (Fin.pos i) (h+1)
  have d := s.bend
  have x := sample_bounds m
  have r := on_bounds d.pos d.small x.1 x.2
  have a : 0 < p.a := r.1
  have c : 0 < p.b := r.2.2.1
  have neg : p.c < 0 := r.2.2.2.2.1
  have pa : p.a < 1 := r.2.1
  have pb : p.b < 1 := r.2.2.2.1
  have one : p ≠ tip := fun e => pa.ne (congrArg Pt.a e)
  have two : p.rot ≠ tip := fun e => pb.ne (congrArg Pt.a e)
  have three : p.rot.rot ≠ tip := fun e => (neg.trans zero_lt_one).ne (congrArg Pt.a e)
  have yesP := s.next p (marked m)
  have count : shared b (h+1) p.a + shared b (h+1) p.b = b * weight (h+1) := on_side h m
  have all : panels b (h+1) p = b*(2*2^(h+1)) := by
    simp only [p,panels,fun j => mark_row j m,Finset.sum_const,card_univ,
      Fintype.card_fin,smul_eq_mul]
  change deck _ _ p = _
  rw [unroll,count_goal,all,high_side _ _ (s.form _ yesP).span a,
    high_side _ _ (s.form _ (s.next _ yesP)).span c,count,shared_zero b h neg.le,
    no one,no two,no three,yes a,yes c,no neg.le.not_gt]
  ring

theorem tight_first (hb : 0 < b) (h : ℕ) (r : first b (h+1) p) :
    deck b (h+1) p = depthK b (h+1) := by
  rcases r with rfl|⟨_,_,m,rfl⟩
  · exact tip_count hb h
  exact sample_count h m

theorem tight (hb : 0 < b) (h : ℕ) (p : Pt) (r : tests b (h+1) p) :
    deck b (h+1) p = depthK b (h+1) := by
  rcases r with t|t|t
  · exact tight_first hb h t
  · rw [← deck_turn]
    exact tight_first hb h t
  rw [← deck_turn,← deck_turn]
  exact tight_first hb h t

theorem depth_pos (b h : ℕ) : 0 < depthK b h := by
  unfold depthK weight
  positivity

/-- At each of the specified depths, the number on the left is
necessary for finite sets of distinct points in three dimensions. -/
theorem six_finite (hb : 0 < b) (hh : 0 < h) (bound : sufficient 3 (depthK b h-1) q) :
    3*depthK b h + 3*b*mass h ≤ q := by
  obtain ⟨h,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hh.ne'
  have s := placed hb (h+1)
  exact use_ledger s.fin s.unit (deck_paid hb h) (tight hb h) (coverage hb h) (depth_pos _ _) bound

end Nested
