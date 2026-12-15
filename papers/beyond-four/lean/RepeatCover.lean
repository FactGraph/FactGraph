import ReturnTest

/-!
Repeat an optimal cover t times and fill any remainder with full sides.
This propagates every strict improvement on the simplex example.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace ReturnMap
open Hemisphere Exchanges Tolerance Two Depth
variable {n d m b q : ℕ}

variable {B r t : ℕ} {v : Fin m → Space d} {u : Fin n → Space d} {g : Space d}

theorem depth (b : ℕ) (v : Fin m → Space d) (u : Fin n → Space d) :
    covers b v u ↔ ∀ w ∈ convexHull ℝ (Set.range v),
      b+1 ≤ ∑ i, if 0 < row w (u i) then 1 else 0 := by
  constructor
  · intro h w hw
    rw [← card_filter]
    by_contra! small
    obtain ⟨i,out,pos⟩ := h w hw _ (Nat.le_of_lt_succ small)
    exact out (mem_filter.mpr ⟨mem_univ _,pos⟩)
  intro h w hw T small
  have count := h w hw
  rw [← card_filter] at count
  obtain ⟨i,hi,out⟩ := exists_mem_notMem_of_card_lt_card
    ((Nat.lt_succ_of_le small).trans_le count)
  exact ⟨i,out,(mem_filter.mp hi).2⟩

theorem repeat_sum {I : Type} [Fintype I] (f : I → Space d)
    (c : Space d → ℕ) :
    ∑ i, c (f ((Fintype.equivFin I).symm i)) = ∑ z, c (f z) :=
  Fintype.sum_equiv (Fintype.equivFin I).symm _ _ fun _ => rfl

/-- A full side costs m-1. It raises the guaranteed number of retained
points by one, however many test vertices there are. -/
theorem replicate (size : B+1 = t*(b+1)+r) (pos : ∀ j, 0 < row (v j) g)
    (yes : covers b v u) (hm : 0 < m) (test : Test d B q) :
    t * (m*(b+1)) + r ≤ q + t * ∑ i, cost v (u i) := by
  let I := (Fin t × Fin n) ⊕ Fin r
  let f : I → Space d := Sum.elim (fun z => u z.2) (fun _ => g)
  let p := f ∘ (Fintype.equivFin I).symm
  have val (c : Space d → ℕ) : ∑ i, c (p i) = t * ∑ i, c (u i) + r * c g := by
    unfold p
    simp only [Function.comp_apply]
    rw [repeat_sum f c,Fintype.sum_sum_type,Fintype.sum_prod_type]
    simp [f]
  have enough : covers B v p := by
    rw [depth]
    intro w hw
    have sub : Set.range v ⊆ {y | 0 < row g y} := by
      rintro _ ⟨j,rfl⟩
      rw [Set.mem_setOf_eq,Hemisphere.flip]
      exact pos j
    have hg : 0 < row w g := by
      rw [Hemisphere.flip]
      exact convexHull_min sub (convex_halfSpace_gt (row g).isLinear _) hw
    rw [size,val (fun z => if 0 < row w z then 1 else 0),if_pos hg,mul_one]
    exact Nat.add_le_add_right (Nat.mul_le_mul_left _ ((depth _ _ _).mp yes w hw)) _
  have bound := test pos enough
  have extra : cost v g = m - 1 := by
    rw [cost,filter_true_of_mem (fun j _ => pos j),card_univ,Fintype.card_fin]
  rw [val (cost v),extra,size,mul_add,← add_assoc] at bound
  have eq : m * r = r * (m-1) + r := by
    rw [mul_comm m,← Nat.mul_succ]
    congr 1
    omega
  rw [eq,show m * (t * (b+1)) = t * (m * (b+1)) by ring] at bound
  omega

theorem divide (dim : 0 < d) (ht : 0 < t) (size : B+1 = t*(b+1)+r)
    (bound : sufficient d B q) : sufficient d b ((q-r)/t) := by
  obtain ⟨base,test⟩ := (test_iff dim).mp bound
  rw [size,mul_add,show (d+1)*(t*(b+1)) = t*((d+1)*(b+1)) by ring] at base
  have hr : r ≤ (d+1)*r := by rw [add_mul,one_mul]; omega
  rw [test_iff dim]
  constructor
  · rw [Nat.le_div_iff_mul_le ht,mul_comm]
    omega
  intro m n v u g pos yes
  by_cases hm : 0 < m
  · have h := replicate size pos yes hm test
    rw [← Nat.sub_le_iff_le_add,Nat.le_div_iff_mul_le ht,mul_comm, Nat.mul_sub]
    omega
  simp [Nat.eq_zero_of_not_pos hm]

/-- With F(k) the least sufficient size for k-1 deletions, this says
F(tk+r) ≥ t F(k) + r, for t ≥ 1. -/
theorem propagate {p : ℕ} (dim : 0 < d) (ht : 0 < t)
    (size : B+1 = t*(b+1)+r)
    (small : IsLeast {l | sufficient d b l} p) (big : sufficient d B q) :
    t*p+r ≤ q := by
  have h := small.2 (divide dim ht size big)
  rw [Nat.le_div_iff_mul_le ht,mul_comm] at h
  have hq := ((test_iff dim).mp big).1
  have : r ≤ (d+1)*(B+1) := by rw [add_mul,one_mul]; omega
  omega

/-- Even a single extra point at one deletion count rules out the simplex
answer at every sufficiently large count. This gives an explicit cutoff. -/
theorem eventually_larger (dim : 0 < d)
    (fails : ¬sufficient d b ((d+1)*(b+1)))
    (large : (d*b+1)*(b+1) ≤ B+1) : ¬sufficient d B ((d+1)*(B+1)) := by
  intro bound
  let t := (B+1)/(b+1)
  let r := (B+1)%(b+1)
  have ht : d*b+1 ≤ t := (Nat.le_div_iff_mul_le (by omega : 0 < b+1)).mpr large
  have hr : r < b+1 := Nat.mod_lt _ (by omega)
  have size : B+1 = t*(b+1)+r := (Nat.div_add_mod' _ _).symm
  have gap : d*r < t := lt_of_le_of_lt (Nat.mul_le_mul_left d (Nat.le_of_lt_succ hr)) ht
  have limit : ((d+1)*(B+1)-r)/t ≤ (d+1)*(b+1) := by
    apply Nat.le_of_lt_succ
    rw [Nat.div_lt_iff_lt_mul (by omega : 0 < t)]
    have eq : (d+1)*(B+1) = (d+1)*(b+1)*t + d*r + r := by rw [size]; ring
    rw [eq,Nat.succ_mul ((d+1)*(b+1)) t]
    omega
  apply fails
  intro X x good
  obtain ⟨Y,le,ok,small⟩ := divide dim (by omega : 0 < t) size bound X x good
  exact ⟨Y,le,ok,small.trans limit⟩

end ReturnMap
