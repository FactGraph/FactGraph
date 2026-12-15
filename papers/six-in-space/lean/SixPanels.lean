import SixSites

/-!
Realise the block count by affine cuts. Every cut hits a test.
The length includes two isolated copies per numbered test and
one per label at each of the two ends.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {A B a b e l r t y : ℝ} {h : ℕ} {u v : Tree}

variable {S : Region}

theorem Sites.upper (s : Sites e S) (la : 0 < a) (lb : 0 < b) :
    Pays S 1 (fun p => over a b p.t (height e p)) := by
  apply Pays.one (U:=fun p => (p.t-a)*(b-p.t) < height e p)
  · exact ⟨_,line_flat e a b,fun _ _ => above_line s.bend.pos⟩
  refine ⟨tip,s.head,?_⟩
  have r : tip.t = 0 := by norm_num [Pt.t,tip]
  have q : height e tip = 0 := by rw [height,r]; simp [tip,sag]
  rw [r,q]
  exact mul_neg_of_neg_of_pos (by linarith) (by linarith)

theorem Sites.lower (s : Sites e S) (lx : a < t) (rx : t < b) (m : S (onBow e t)) :
    Pays S 1 (fun p => under a b p.t (height e p)) := by
  apply Pays.one (U:=fun p => height e p < (p.t-a)*(b-p.t))
  · refine ⟨_,(Flat.const 0).sub (line_flat e a b),fun p _ => ?_⟩
    exact (below_line s.bend.pos).trans sub_pos.symm
  refine ⟨_,m,?_⟩
  rw [low_site,on_t]
  exact mul_pos (sub_pos.mpr lx) (sub_pos.mpr rx)

theorem Good.cuts (s : Good e h a b u) (form : Sites e S)
    (la : 0 < A) (lb : 0 < B) (left : A ≤ a)
    (mark : ∀ t, u.has t → S (onBow e t)) :
    Pays S (4*u.n+mass h) (fun p => u.count A B a b p.t (height e p)) := by
  induction s with
  | @leaf a b x room =>
    have pos := lt_trans (la.trans_le left) room.order.1
    exact ((form.upper la pos).add (form.upper pos lb)).add
      ((form.single x (mark x rfl)).many 2)
  | @fork h a b u v space first second i j =>
    have l := i left fun t h => mark t (.inl h)
    have r := j (by linarith [first.space.order]) fun t h => mark t (.inr h)
    have low := form.lower space.order.1
      (space.le.trans_lt space.order.2.2.1) (mark u.lo (.inl first.edges.1))
    have cost : 4*(u.fork v).n + mass (h+1) =
        (4*u.n + mass h + (4*v.n + mass h)) + u.n := by
      rw [Tree.n,mass]
      have := first.size
      omega
    rw [cost]
    exact (l.add r).add (low.many u.n)

theorem Good.paid (s : Good e h a b u) (form : Sites e S)
    (la : 0 < a) (mark : ∀ t, u.site a b t → S (onBow e t)) :
    Pays S (6*2^h + mass h) (fun p => u.panel a b p.t (height e p)) := by
  have lb : 0 < b := by linarith [s.space.order]
  have l := s.cuts form la lb le_rfl (fun t h => mark t (.inr (.inr h)))
  have x := (form.single a (mark a (.inl rfl))).many u.n
  have y := (form.single b (mark b (.inr (.inl rfl)))).many u.n
  rw [show 6*2^h+mass h = 4*u.n+mass h+u.n+u.n by rw [s.size]; omega]
  exact (l.add x).add y

variable {d : ℕ}
def localRow (h : ℕ) (j : Fin d) (p : Pt) :=
  (cluster h j).panel (start j) (stop j) p.t (height (curve d h) p)

def panels (d h : ℕ) (p : Pt) := ∑ j : Fin d, localRow h j p

theorem panels_paid (hd : 0 < d) (h : ℕ) :
    Pays (tests d h) (d*(6*2^h+mass h)) (panels d h) := by
  have F := Pays.sum (F:=localRow (d:=d) h) univ fun j _ =>
    (built h j).paid (placed hd h) (interval j).1 (fun _ ht => marked (j:=j) ht)
  simpa only [panels,card_univ,Fintype.card_fin] using F

theorem high_row (j : Fin d) (h : ℕ) {p : Pt} (r : 0 ≤ p.t ∧ p.t ≤ 1)
    (c : 0 ≤ p.c) (clear : 0 < height (curve d h) p) :
    localRow h j p = 2*2^h := by
  have form := built h j
  have pe := (curve_bound (Fin.pos j) h).1.pos
  rw [localRow,← form.size]
  apply form.above clear
  intro x y hx hy hz
  have ends := interval j
  rw [above_line pe,line]
  exact add_pos_of_nonneg_of_pos c
    (secant_pos pe (by linarith) (by linarith) (by linarith) (by linarith) r.1 r.2)

theorem mark_row (j : Fin d) {i : Fin d} (hx : sample h i t) :
    localRow h j (onBow (curve d h) t) = 2*2^h := by
  have s := built h j
  rw [localRow,low_site,on_t,← s.size]
  rcases separate j hx with q|q|q
  · exact s.outside (.inl q) le_rfl
  · exact s.outside (.inr q) le_rfl
  exact s.exact_site q

end Nested
