import Spokes

/-!
Order the witnesses around a pivot in dimension three. The positive
linear combinations below represent intersections of closed diagonals
after normalizing into an affine plane.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


/-- The two open positive cones on opposite pairs intersect. -/
def Meets (a b c d : Vec) : Prop :=
  ∃ u v w t : ℝ, 0 < u ∧ 0 < v ∧ 0 < w ∧ 0 < t ∧ u • a + v • c = w • b + t • d

theorem pivot {p a b c : Vec} {B X : Form}
    (axisX : ∀ v : Vec, B v = 0 → X v = 0 → ∃ t : ℝ, v = t • p)
    (ba : B a = 1) (bb : B b = 1) (bc : B c = 1)
    (ab : X a < X b) (cd : X b < X c)
    (own : ∃ l : Form, 0 ≤ l b ∧ l p < 0 ∧ l a < 0 ∧ l c < 0) :
    Meets p a b c := by
  let x := X c - X b
  let y := X b - X a
  let z := X c - X a
  have hx : 0 < x := sub_pos.mpr cd
  have hy : 0 < y := sub_pos.mpr ab
  have hz : 0 < z := sub_pos.mpr (ab.trans cd)
  obtain ⟨u,hu⟩ := axisX (x • a + y • c - z • b)
    (by simp [ba,bb,bc,x,y,z]) (by simp [x,y,z]; ring)
  have up : 0 < u := by
    obtain ⟨l,lb,lp,la,lc⟩ := own
    have val := congrArg l hu
    simp only [map_add,map_sub,map_smul,smul_eq_mul] at val
    by_contra! le
    linarith [mul_nonneg_of_nonpos_of_nonpos le lp.le, mul_nonneg hz.le lb,
      mul_neg_of_pos_of_neg hx la, mul_neg_of_pos_of_neg hy lc]
  exact ⟨u,z,x,y,up,hz,hx,hy,(sub_eq_iff_eq_add.mp hu).symm⟩

/-- Eliminate the pivot from two successive intersections. -/
theorem away {p a b c d : Vec} (left : Meets p a b c) (right : Meets p b c d) :
    Meets a b c d := by
  obtain ⟨u,v,w,t,hu,hv,hw,ht,l⟩ := left
  obtain ⟨U,V,W,T,hU,hV,hW,hT,r⟩ := right
  refine ⟨U*w,U*t+u*V,U*v+u*W,u*T,by positivity,by positivity,by positivity,by positivity,?_⟩
  ext i
  have ll := congrFun l i
  have rr := congrFun r i
  simp only [Pi.add_apply,Pi.smul_apply,smul_eq_mul] at ll rr ⊢
  linear_combination -U * ll + u * rr

theorem together (f : Fin n → Form) (p q : Vec) {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    hits f p ∩ hits f q ⊆ hits f (a • p + b • q) := by
  intro i hi
  rw [mem_inter,mem_hits,mem_hits] at hi
  rw [mem_hits,map_add,map_smul,map_smul,smul_eq_mul,smul_eq_mul]
  exact add_nonneg (mul_nonneg ha.le hi.1) (mul_nonneg hb.le hi.2)

abbrev Row (n : ℕ) := Finset (Fin n)

/-- A side eligible at this crossing has a hit on each diagonal. -/
def eligible (P Q R S : Row n) := (P ∪ R) ∩ (Q ∪ S)

structure Cross (k : ℕ) (P Q R S : Row n) : Prop where
  many : k ≤ (eligible P Q R S).card
  first : P ∩ R ⊆ Q ∪ S
  second : Q ∩ S ⊆ P ∪ R

theorem Meets.cross {a b c d : Vec} (meet : Meets a b c d)
    {f : Fin n → Form} (deep : ∀ w, k ≤ (hits f w).card) :
    Cross k (hits f a) (hits f b) (hits f c) (hits f d) := by
  obtain ⟨u,v,w,t,hu,hv,hw,ht,e⟩ := meet
  have l := between f a c hu hv
  have r := between f b d hw ht
  constructor
  · exact (deep _).trans (card_le_card (subset_inter l (by rwa [e])))
  · exact (together f a c hu hv).trans (by rwa [e])
  · exact (together f b d hw ht).trans (by rwa [← e])

structure Good (k : ℕ) (A : Fin m → Row n) : Prop where
  tight : ∀ i, (A i).card = k
  cross : ∀ i j l r, i < j → j < l → l < r → Cross k (A i) (A j) (A l) (A r)

end ThreeD
