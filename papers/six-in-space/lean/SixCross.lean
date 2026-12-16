import SixTight

/-!
At the crossing of Aq and pB, no lower cut can help unless its
interval contains both labels p and q. Count the missing hits by
charging the unique split containing the gap.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {A B a b e p q t y : ℝ} {h : ℕ} {u v : Tree}

structure Cross (A B p q t y : ℝ) : Prop where
  left : A < p
  low : p < t
  high : t < q
  right : q < B
  zero : 0 ≤ A
  one : B ≤ 1
  first : y = (t-A)*(q-t)
  second : y = (t-p)*(B-t)

def straddles (t l r : ℝ) := tick (l < t ∧ t < r)

theorem Cross.pos (s : Cross A B p q t y) : 0 < y := by
  rw [s.first]
  exact mul_pos (sub_pos.mpr (s.left.trans s.low)) (sub_pos.mpr s.high)

theorem Cross.tiny (s : Cross A B p q t y) : y < q-p := by
  have lt := s.left.trans s.low
  have gt := s.high.trans s.right
  rw [s.first]
  exact lt_of_le_of_lt
    (mul_le_of_le_one_left (sub_nonneg.mpr s.high.le) (by linarith [s.zero,s.one]))
    (by linarith [s.low])

theorem Cross.single (s : Cross A B p q t y) {x : ℝ} (side : x ≤ p ∨ q ≤ x) :
    over A x t y + over x B t y + 2*atSite x t y = 1 := by
  have at' := s.left.trans s.low
  have tb := s.high.trans s.right
  rw [over,over,atSite,no (fun c : t = x ∧ y = 0 => s.pos.ne' c.2)]
  rcases side with l|r
  · have f := mul_le_mul_of_nonneg_right (sub_le_sub_left l t) (sub_nonneg.mpr tb.le)
    have g := mul_neg_of_pos_of_neg (sub_pos.mpr at') (sub_neg.mpr (l.trans_lt s.low))
    rw [yes (g.trans s.pos),no (show y ≤ (t-x)*(B-t) by linarith [s.second]).not_gt]
  have f := mul_le_mul_of_nonneg_left (sub_le_sub_right r t) (sub_nonneg.mpr at'.le)
  have g := mul_neg_of_neg_of_pos (sub_neg.mpr (s.high.trans_le r)) (sub_pos.mpr tb)
  rw [no (show y ≤ (t-A)*(x-t) by linarith [s.first]).not_gt,yes (g.trans s.pos)]

theorem Cross.out (s : Cross A B p q t y) (lo : A ≤ a) (hi : b ≤ B) (ab : a < b)
    (miss : p ≤ a ∨ b ≤ q) : under a b t y = 0 := by
  apply no
  intro bad
  have z := s.pos.trans bad
  have w : a < t ∧ t < b := by
    rcases mul_pos_iff.mp z with r|r
    · exact ⟨sub_pos.mp r.1,sub_pos.mp r.2⟩
    linarith
  rcases miss with l|r
  · have e₁ := mul_le_mul (sub_le_sub_left l t) (sub_le_sub_right hi t)
      (sub_nonneg.mpr w.2.le) (sub_nonneg.mpr s.low.le)
    linarith [s.second]
  have e₁ := mul_le_mul (sub_le_sub_left lo t) (sub_le_sub_right r t)
    (sub_nonneg.mpr w.2.le) (sub_nonneg.mpr (s.left.trans s.low).le)
  linarith [s.first]

theorem Cross.inside (s : Cross A B p q t y) {l r : ℝ} (room : Room e a b l r)
    (left : l ≤ p) (right : q ≤ r) : under a b t y = 1 := by
  obtain ⟨g,pg,_,la,rb,wide,_⟩ := room.pad
  apply yes
  have f : g*g ≤ (t-a)*(b-t) :=
    mul_le_mul (by linarith [s.low]) (by linarith [s.high]) pg.le (by linarith [s.low])
  linarith [s.tiny,s.low,s.high]

private theorem stop_tick {i j : ℝ} (ht : j ≤ t) : straddles t i j = 0 :=
  no (fun k => ht.not_gt k.2)

private theorem start_tick {i j : ℝ} (ht : t ≤ i) : straddles t i j = 0 :=
  no (fun k => ht.not_gt k.1)

/-- A whole subtree lies to one side of the gap. Its neighbours stop
at the opposite label at the latest. -/
theorem Good.aside (f : Good e h a b u) (s : Cross A B p q t y)
    (lo : A ≤ a) (hi : b ≤ B)
    (out : (u.hi ≤ p ∧ b ≤ q) ∨ (q ≤ u.lo ∧ p ≤ a)) :
    u.count A B a b t y = u.n ∧ u.gaps (straddles t) = 0 := by
  induction f with
  | leaf =>
    rw [Tree.count,Tree.gaps,Tree.n]
    exact ⟨s.single (out.imp And.left And.left),rfl⟩
  | @fork h a b u v room left right ih il =>
    have sep := right.space.order.1
    have ord := room.order
    have uv := left.space.le
    have vz := right.space.le
    have z := s.out lo hi (by linarith : a < b) (out.symm.imp And.right And.right)
    simp only [Tree.lo,Tree.hi] at out
    have f := ih lo (by linarith) (by
      rcases out with d|d
      · exact .inl ⟨by linarith, by linarith [s.low,s.high]⟩
      exact .inr d)
    have g := il (by linarith) hi (by
      rcases out with d|d
      · exact .inl d
      exact .inr ⟨by linarith,by linarith [s.low,s.high]⟩)
    have gap : straddles t u.hi v.lo = 0 := by
      rcases out with d|d
      · exact stop_tick (by linarith [s.low])
      exact start_tick (by linarith [s.high])
    simp [Tree.count,Tree.gaps,Tree.n,f.1,f.2,g.1,g.2,z,gap]

/-- Count the hits plus the gap weight. This is exact, even though
the general coverage proof only needs a lower bound. -/
theorem Good.split_at (f : Good e h a b u) (s : Cross A B p q t y)
    (lo : A ≤ a) (hi : b ≤ B) (gap : u.gap p q) :
    u.count A B a b t y + u.gaps (straddles t) = 2*u.n := by
  induction f with
  | leaf => contradiction
  | @fork h a b u v room left right ih il =>
    have sep := right.space.order.1
    have ord := room.order
    have uv := left.space.le
    have vz := right.space.le
    have n := left.size.trans right.size.symm
    have x : v.lo ≤ B := by linarith
    have z : A ≤ u.hi := by linarith
    rw [Tree.count,Tree.gaps,Tree.n]
    rcases gap with g|g|⟨rfl,rfl⟩
    · obtain ⟨l,r,_⟩ := left.gap g
      have f := ih lo x g
      obtain ⟨j,k⟩ := right.aside s z hi (.inr ⟨by linarith,by linarith [s.low,s.high]⟩)
      rw [s.inside room l (by linarith), start_tick (by linarith [s.high] : t ≤ u.hi),j,k]
      omega
    · obtain ⟨l,r,_⟩ := right.gap g
      have f := il z hi g
      obtain ⟨j,k⟩ := left.aside s lo x (.inl ⟨by linarith,by linarith [s.low,s.high]⟩)
      rw [s.inside room (by linarith) r,stop_tick (by linarith [s.low] : v.lo ≤ t),j,k]
      omega
    · obtain ⟨f,g⟩ := left.aside s lo x (.inl ⟨le_rfl,le_rfl⟩)
      obtain ⟨j,k⟩ := right.aside s z hi (.inr ⟨le_rfl,le_rfl⟩)
      rw [s.inside room uv vz,straddles,yes (And.intro s.low s.high),f,g,j,k]
      omega

theorem Good.panel_cross (f : Good e h A B u) (s : Cross A B p q t y)
    (gap : u.gap p q) :
    u.panel A B t y + u.spans A B (straddles t) = 2*u.n := by
  obtain ⟨l,r,_⟩ := f.gap gap
  have eq := f.split_at s le_rfl le_rfl gap
  rw [Tree.panel,Tree.spans,atSite,atSite,no (fun k => s.pos.ne' k.2),
    no (fun k => s.pos.ne' k.2),stop_tick (l.trans s.low.le),start_tick (s.high.le.trans r)]
  omega

end Nested
