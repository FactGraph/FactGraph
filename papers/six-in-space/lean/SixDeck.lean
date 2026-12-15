import SixPairs

/-!
Take the three cyclic copies. The positive coordinate tests supply
an extra copy of the common weight inside the triangle.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h : ℕ} {p : Pt} {t : ℝ}

def depthK (b h : ℕ) := 6*b*2^h + (b+2)*weight h
def sideSum (b h : ℕ) (p : Pt) :=
  panels b h p + shared b h p.a + weight h * tick (0 < p.a) + weight h * tick (p = tip)
def deck (b h : ℕ) (p : Pt) :=
  sideSum b h p + sideSum b h p.rot + sideSum b h p.rot.rot

theorem deck_turn (b h : ℕ) (p : Pt) : deck b h p.rot = deck b h p := by
  rw [deck,deck,Pt.turn]
  omega

theorem deck_paid (hb : 0 < b) (h : ℕ) :
    Pays (tests b (h+1)) (3*depthK b (h+1) + 3*b*mass (h+1)) (deck b (h+1)) := by
  have s := placed hb (h+1)
  have positive : Pays (tests b (h+1)) 1 (fun p => tick (0 < p.a)) :=
    Pays.one ((Flat.const 0).cut Flat.a) ⟨tip,s.head,zero_lt_one⟩
  have r := (((panels_paid hb (h+1)).add (shared_paid b h)).add
    (positive.many (weight (h+1)))).add (s.tip_single.many (weight (h+1)))
  have n := r.rot s.next
  have all := (r.add n).add (n.rot s.next)
  convert all using 1
  unfold depthK
  ring

theorem high_side (b h : ℕ) (r : 0 ≤ p.t ∧ p.t ≤ 1)
    (c : 0 < p.c) : panels b h p = b*(2*2^h) := by
  have f (j : Fin b) : localRow h j p = 2*2^h := by
    have d := (curve_bound (Fin.pos j) h).1
    apply high_row j h r c.le
    exact div_pos (add_pos_of_pos_of_nonneg c (mul_nonneg (mul_nonneg d.pos.le r.1)
      (sub_nonneg.mpr r.2))) d.pos
  simp [panels,f]

theorem side_depth (b h : ℕ) (unit : p.total = 1)
    (c : p.c ≤ 0) (deep : 0 < height (curve b (h+1)) p) :
    b*(2*2^(h+1)) + b * weight (h+1) ≤
    panels b (h+1) p + (shared b (h+1) p.a + shared b (h+1) p.b) := by
  have q := sum_le_sum (s:=univ) fun j _ => block_depth h j unit c deep
  rw [from_B b (h+1) p.b]
  simpa only [panels,shared,Finset.sum_add_distrib,Finset.sum_const,card_univ,
    Fintype.card_fin,smul_eq_mul,mul_add] using q

theorem on_side (h : ℕ) {i : Fin b} (m : sample (h+1) i t) :
    let e := curve b (h+1)
    shared b (h+1) (edgeA e t) + shared b (h+1) (edgeB e t) = b * weight (h+1) := by
  dsimp only
  rw [from_B b (h+1) (edgeB _ t),shared,← Finset.sum_add_distrib]
  have q (j : Fin b) := at_sample h j m
  simp only [q,Finset.sum_const,card_univ,Fintype.card_fin,smul_eq_mul]

theorem count_goal (b h : ℕ) :
    depthK b h = 3*(b*(2*2^h)) + b*weight h + 2*weight h := by
  unfold depthK
  ring

end Nested
