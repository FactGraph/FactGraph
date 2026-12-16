import SixGrid

/-!
Chords across the space between two successive groups. If the two
outside chords miss below, every link between their labels hits above.
Only the two neighbouring gaps are used in the estimate.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b d e f l p q r t y : ℝ} {h : ℕ} {u v : Tree}

theorem Room.thin (s : Room e a b l r) :
    100*(r-l) ≤ l-a ∧ 100*(r-l) ≤ b-r := by
  obtain ⟨g,pg,ug,left,right,width,_⟩ := s.pad
  have sq := pow_le_of_le_one pg.le ug (show (2:ℕ) ≠ 0 by decide)
  constructor <;> linarith

private theorem join_bound {H G x z i j : ℝ}
    (px : 0 < x) (pz : 0 < z) (pH : 0 < H) (pG : 0 < G)
    (pi : 0 ≤ i) (pj : 0 ≤ j)
    (hi : 100*i ≤ H) (wi : 100*i ≤ x+z)
    (hj : 100*j ≤ G) (wj : 100*j ≤ x+z)
    (left : (x+H)*z ≤ y) (right : x*(z+G) ≤ y) :
    (x+i)*(z+j) < y := by
  have h₁ := mul_le_mul_of_nonneg_right hi pz.le
  have h₂ := mul_le_mul_of_nonneg_left hj px.le
  have pos := mul_pos px pG
  rcases le_total x z with xz|zx
  · have h₃ := mul_le_mul_of_nonneg_left (show 100*j ≤ 2*z by linarith) pi
    nlinarith only [h₁,h₂,h₃,pos,mul_pos pH pz,left,right]
  have h₃ := mul_le_mul_of_nonneg_right (show 100*i ≤ 2*x by linarith) pj
  nlinarith only [h₁,h₂,h₃,pos,mul_pos pH pz,left,right]

theorem Room.join (left : Room e a q l p) (right : Room e p d q r)
    (x : p < t) (z : t < q)
    (lmiss : (t-a)*(q-t) ≤ y) (rmiss : (t-p)*(d-t) ≤ y) :
    (t-l)*(r-t) < y := by
  have hl := left.order
  have hr := right.order
  have f := join_bound (H:=p-a) (G:=d-q) (i:=p-l) (j:=r-q)
    (sub_pos.mpr x) (sub_pos.mpr z) (by linarith) (by linarith)
    (sub_nonneg.mpr left.le) (sub_nonneg.mpr right.le)
    (by linarith [left.thin]) (by linarith [left.thin])
    (by linarith [right.thin]) (by linarith [right.thin])
    (y:=y) (by convert lmiss using 2; ring) (by convert rmiss using 2; ring)
  convert f using 1
  ring

end Nested

/-!
A leaf can be paired with any leaf of the next tree. Give each leaf
an index. Increasing either outside gap preserves all spacing estimates.
-/
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b d e f l p q r t y : ℝ} {h : ℕ} {u v : Tree}

theorem Room.wider (s : Room e a b l r) (x : A ≤ a) (z : b ≤ B) :
    Room e A B l r := by
  obtain ⟨g,p₁,p₂,i,j,nar,sm⟩ := s.pad
  exact ⟨s.le,g,p₁,p₂,by linarith,j.trans z,nar,sm⟩

theorem Good.wider (s : Good e h a b u) (x : A ≤ a) (z : b ≤ B) :
    Good e h A B u := by
  induction s generalizing A B with
  | leaf r => exact .leaf (r.wider x z)
  | fork room _ _ i j => exact .fork (room.wider x z) (i x le_rfl) (j le_rfl z)

def Tree.labels : Tree → Finset ℝ
  | .leaf x => {x}
  | .fork u v => u.labels ∪ v.labels

@[simp] theorem Tree.mem_labels (u : Tree) (t : ℝ) : t ∈ u.labels ↔ u.has t := by
  induction u <;> simp [Tree.labels,Tree.has, *]

theorem Good.disjoint (s : Good e h a v.lo u) (z : Good e h u.hi b v) :
    Disjoint u.labels v.labels := by
  rw [Finset.disjoint_left]
  simp only [Tree.mem_labels]
  intro t x y
  linarith [(s.range x).2,(z.range y).1,s.space.order.2.2.1]

theorem Good.card (s : Good e h a b u) : u.labels.card = u.n := by
  induction s with
  | leaf => simp [Tree.labels,Tree.n]
  | fork _ x z i j =>
    rw [Tree.labels,card_union_of_disjoint (x.disjoint z),i,j,Tree.n]

theorem Good.numbered (s : Good e h a b u) :
    ∃ P : Fin (2^h) → ℝ, (∀ i, u.has (P i)) ∧
      ∀ f : ℝ → ℕ, (∑ i, f (P i)) = ∑ t ∈ u.labels, f t := by
  let idx : Fin (2^h) ≃ ↥u.labels := (Finset.equivFinOfCardEq (s.card.trans s.size)).symm
  refine ⟨fun i => (idx i).val,fun i => (u.mem_labels _).mp (idx i).property,?_⟩
  intro f
  rw [← Finset.sum_attach u.labels]
  exact Fintype.sum_equiv idx _ (fun j => f j.val) fun _ => rfl

end Nested

/-!
Keep the lower cuts and the two copies isolating each label. The two
old upper cuts at a label can now be accounted for separately.
-/
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b d e f l p q r t y : ℝ} {h : ℕ} {u v : Tree}

def Tree.lowerCount : Tree → ℝ → ℝ → ℝ → ℝ → ℕ
  | .leaf x, _, _, t, y => 2*atSite x t y
  | .fork u v, a, d, t, y =>
    u.lowerCount a v.lo t y + v.lowerCount u.hi d t y + u.n * under a d t y

theorem Good.parts (s : Good e h a b u) (A B t y : ℝ) :
    u.count A B a b t y =
      (∑ x ∈ u.labels, (over A x t y + over x B t y)) + u.lowerCount a b t y := by
  induction s with
  | leaf => simp [Tree.count,Tree.lowerCount,Tree.labels]
  | fork _ x z i j =>
    rw [Tree.count,Tree.labels,sum_union (x.disjoint z),Tree.lowerCount,i,j]
    omega

theorem Good.minimum_lower (s : Good e (h+1) a b u)
    (low : y < (t-a)*(b-t)) : 2^h ≤ u.lowerCount a b t y := by
  cases s with
  | fork _ x _ =>
    rw [Tree.lowerCount,under,yes low,mul_one,x.size]
    omega

theorem Good.empty_lower (s : Good e h a b u) (pos : 0 ≤ y)
    (out : t ≤ a ∨ b ≤ t) : u.lowerCount a b t y = 0 := by
  induction s with
  | @leaf a b x room =>
    have k : ¬ (t=x ∧ y=0) := by
      intro he
      have g := room.order
      rcases out with h|h <;> linarith [he.1]
    rw [Tree.lowerCount,atSite,no k,mul_zero]
  | @fork h a b u v room x z i j =>
    have g := x.space.order
    have k := z.space.order
    have far : ¬ y < (t-a)*(b-t) := by
      suffices (t-a)*(b-t) ≤ 0 from (this.trans pos).not_gt
      rcases out with h|h
      · exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
      exact mul_nonpos_of_nonneg_of_nonpos (by linarith) (by linarith)
    rw [Tree.lowerCount,under,no far,
      i (by rcases out with h|h; exact .inl h; right; linarith),
      j (by rcases out with h|h; left; linarith; exact .inr h)]
    simp

theorem Good.high_lower (s : Good e h a b u) (pos : 0 < y)
    (high : ∀ i j : ℝ, a ≤ i → i < j → j ≤ b → (t-i)*(j-t) < y) :
    u.lowerCount a b t y = 0 := by
  induction s with
  | leaf =>
    rw [Tree.lowerCount,atSite,no (fun e => pos.ne' e.2),mul_zero]
  | fork _ x z i j =>
    have g := x.space.order
    have k := z.space.order
    rw [Tree.lowerCount,under,no (high _ _ le_rfl (by linarith) le_rfl).not_gt,
      i (fun _ _ a h b => high _ _ a h (by linarith)),
      j (fun _ _ a h b => high _ _ (by linarith) h b)]
    simp

end Nested

/-!
If the full chord on the right misses, follow the intervals ending at
the last label on the left. Reverse the roles for a miss on the left.
These counts allow any bijection of labels across the gap.
-/
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b d e f l p q r t y : ℝ} {h : ℕ} {u v : Tree}

theorem Good.final_interval (s : Good e h a q u)
    (right : Room e u.hi d q r) (x : u.hi < t) (z : t < q)
    (low : (t-u.hi)*(d-t) ≤ y) :
    u.n ≤ (∑ w ∈ u.labels, over w r t y) + u.lowerCount a q t y := by
  induction s with
  | @leaf a q w room =>
    change w < t at x
    change (t-w)*(d-t) ≤ y at low
    have h := (mul_lt_mul_of_pos_left (show r-t < d-t by linarith [right.order])
      (sub_pos.mpr x)).trans_le low
    simp [Tree.n,Tree.labels,over,yes h]
  | @fork h a q u v room left rest _ ih =>
    rcases lt_or_ge y ((t-a)*(q-t)) with hit|miss
    · have recu := ih right x z low
      rw [Tree.n,Tree.lowerCount,under,yes hit,mul_one,
        Tree.labels,sum_union (left.disjoint rest)]
      omega
    have s := Good.fork room left rest
    have h := room.join right x z miss low
    have all : (∑ w ∈ (Tree.fork u v).labels, over w r t y) =
        ∑ _w ∈ (Tree.fork u v).labels, 1 := by
      apply sum_congr rfl
      intro w hw
      have m := s.range ((Tree.mem_labels _ _).mp hw)
      exact yes ((mul_le_mul_of_nonneg_right (show t-w ≤ t-u.lo by
        exact sub_le_sub_left m.1 _) (show 0 ≤ r-t by linarith [right.le])).trans_lt h)
    rw [all,sum_const,smul_eq_mul,mul_one,s.card]
    omega

theorem Good.first_interval (s : Good e h p d v)
    (left : Room e a v.lo l p) (x : p < t) (z : t < v.lo)
    (low : (t-a)*(v.lo-t) ≤ y) :
    v.n ≤ (∑ w ∈ v.labels, over l w t y) + v.lowerCount p d t y := by
  induction s with
  | @leaf p d w room =>
    change t < w at z
    change (t-a)*(w-t) ≤ y at low
    have h := (mul_lt_mul_of_pos_right (show t-l < t-a by linarith [left.order])
      (sub_pos.mpr z)).trans_le low
    simp [Tree.n,Tree.labels,over,yes h]
  | @fork h p d u v room first right ih _ =>
    rcases lt_or_ge y ((t-p)*(d-t)) with hit|miss
    · have recu := ih left x z low
      have eq := first.size.trans right.size.symm
      rw [Tree.n,Tree.lowerCount,under,yes hit,mul_one,
        Tree.labels,sum_union (first.disjoint right)]
      omega
    have s := Good.fork room first right
    have h := left.join room x z low miss
    have all : (∑ w ∈ (Tree.fork u v).labels, over l w t y) =
        ∑ _w ∈ (Tree.fork u v).labels, 1 := by
      apply sum_congr rfl
      intro w hw
      have m := s.range ((Tree.mem_labels _ _).mp hw)
      exact yes ((mul_le_mul_of_nonneg_left (show w-t ≤ v.hi-t by
        exact sub_le_sub m.2 le_rfl) (show 0 ≤ t-l by linarith [left.le])).trans_lt h)
    rw [all,sum_const,smul_eq_mul,mul_one,s.card]
    omega

end Nested

/-!
Every label occurs exactly once on each side of a join. The two
interval arguments combine to cover a gap with no shared payment.
-/
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b d e f l p q r t y : ℝ} {h : ℕ} {u v : Tree}

structure Lists (u : Tree) (P : Fin (2^h) → ℝ) : Prop where
  label : ∀ i, u.has (P i)
  total : ∀ f : ℝ → ℕ, (∑ i, f (P i)) = ∑ t ∈ u.labels, f t

theorem Good.junction (left : Good e (h+1) a v.lo u) (right : Good e (h+1) u.hi d v)
    {P R : Fin (2^(h+1)) → ℝ} (I : Lists u P) (J : Lists v R)
    (x : u.hi < t) (z : t < v.lo) (y : ℝ) :
    2^(h+1) ≤ (∑ j, over (P j) (R j) t y) +
        u.lowerCount a v.lo t y + v.lowerCount u.hi d t y := by
  rcases lt_or_ge y ((t-a)*(v.lo-t)) with hl|hl
  · rcases lt_or_ge y ((t-u.hi)*(d-t)) with hr|hr
    · have hl' := left.minimum_lower hl
      have hr' := right.minimum_lower hr
      have hpow := pow_succ (2:ℕ) h
      omega
    have total := left.final_interval right.space x z hr
    rw [left.size, ← I.total (fun w => over w v.hi t y)] at total
    have m : (∑ j, over (P j) v.hi t y) ≤ ∑ j, over (P j) (R j) t y := by
      apply sum_le_sum
      intro j _
      have pos := (left.range (I.label j)).2.trans x.le
      have le := (right.range (J.label j)).2
      have ht := mul_le_mul_of_nonneg_left (sub_le_sub le (le_refl t)) (sub_nonneg.mpr pos)
      rcases lt_or_ge ((t-P j)*(v.hi-t)) y with k|k
      · rw [over,over,yes k,yes (ht.trans_lt k)]
      rw [over,no k.not_gt]; omega
    omega
  have total := right.first_interval left.space x z hl
  rw [right.size, ← J.total (fun w => over u.lo w t y)] at total
  have m : (∑ j, over u.lo (R j) t y) ≤ ∑ j, over (P j) (R j) t y := by
    apply sum_le_sum
    intro j _
    have pos := z.le.trans (right.range (J.label j)).1
    have le := (left.range (I.label j)).1
    have ht := mul_le_mul_of_nonneg_right (sub_le_sub (le_refl t) le) (sub_nonneg.mpr pos)
    rcases lt_or_ge ((t-u.lo)*(R j-t)) y with k|k
    · rw [over,over,yes k,yes (ht.trans_lt k)]
    rw [over,no k.not_gt]; omega
  omega

end Nested
