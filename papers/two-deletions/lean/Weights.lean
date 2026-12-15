import SetCore

/-!
The same point comes from each block by explicit positive integer weights.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

namespace Average
open Blocks

variable {C : Finset (Fin d)} {k : ℕ}

/-- Pick one point for each coordinate. The coordinates outside the block
use their unit vectors. Those inside use the private vectors. -/
def label (T : Block C k) (a : Fin d) : Idx C k :=
  if h : a ∈ outside C T then .inl ⟨a,(mem_sdiff.mp h).1⟩
  else .inr ⟨T,⟨a,mem_compl.mpr h⟩⟩

def weight (T : Block C k) (a : Fin d) : ℝ :=
  if a ∈ outside C T then ((size C k : ℝ)+1)^2 else 1

def mass (C : Finset (Fin d)) (k : ℕ) : ℝ :=
  ((C.card-(k-1) : ℕ) : ℝ) * ((size C k : ℝ)+1)^2 + size C k

def target (C : Finset (Fin d)) (k : ℕ) : Space d :=
  (mass C k)⁻¹ • 1

theorem positive (hp : k+1 ≤ C.card) : 0 < mass C k := by
  have h : 0 < C.card-(k-1) := by omega
  unfold mass
  positivity

theorem total (T : Block C k) : ∑ a, weight T a = mass C k := by
  obtain ⟨sub,eq⟩ := mem_powersetCard.mp T.property
  rw [← sum_add_sum_compl (outside C T) (weight T)]
  have l : ∀ a ∈ outside C T, weight T a = ((size C k : ℝ)+1)^2 :=
    fun _ h => if_pos h
  have r : ∀ a ∈ inside C T, weight T a = 1 := fun _ h => if_neg (mem_compl.mp h)
  rw [sum_congr rfl l,show (outside C T)ᶜ = inside C T from rfl,sum_congr (s₂ := inside C T) rfl r,
    sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul,mul_one,dimensions,
    outside,card_sdiff_of_subset sub,eq]
  rfl

theorem weighted (T : Block C k) :
    (∑ a, weight T a • vec (label T a)) = (1 : Space d) := by
  ext i
  simp only [sum_apply, Pi.smul_apply,smul_eq_mul,Pi.one_apply]
  have l : ∀ a ∈ outside C T, weight T a * vec (label T a) i =
      ((size C k : ℝ)+1)^2 * (if i = a then 1 else 0) := by
    intro a h
    simp only [weight,label,if_pos h,dif_pos h,vec]
  have r : ∀ a ∈ inside C T, weight T a * vec (label T a) i =
      ((size C k : ℝ)+1) * ((if i = a then 1 else 0) -
        (if i ∈ outside C T then 1 else 0)) - 1 := by
    intro a h
    have off := mem_compl.mp h
    simp only [weight,label,if_neg off,dif_neg off,vec,one_mul]
  rw [← sum_add_sum_compl (outside C T),sum_congr rfl l,show (outside C T)ᶜ = inside C T from rfl,
    sum_congr (s₂ := inside C T) rfl r,← mul_sum,sum_sub_distrib,← mul_sum,
    sum_sub_distrib,sum_const,sum_const,dimensions,nsmul_eq_mul,nsmul_eq_mul]
  by_cases h : i ∈ outside C T <;> simp [inside,h]
  ring

theorem hull (hp : k+1 ≤ C.card) (T : Block C k) {Y : Finset (Space d)}
    (keep : ∀ a, vec (label T a) ∈ Y) :
    target C k ∈ convexHull ℝ (↑Y : Set (Space d)) := by
  have h : 0 < ∑ a, weight T a := (total T).symm ▸ positive hp
  have ok := univ.centerMass_mem_convexHull (s := (↑Y : Set (Space d))) (w := weight T)
    (z := fun a => vec (label T a)) (fun a _ => by unfold weight; split <;> positivity)
    h (fun a _ => keep a)
  rw [centerMass,total,weighted] at ok
  exact ok

theorem intact (hp : k+1 ≤ C.card) (D : Finset (Idx C k)) (few : D.card < k) :
    ∃ T : Block C k, ∀ i, label T i ∉ D := by
  let P := D.toLeft.image Subtype.val
  let B := D.toRight.image (fun u => u.1.val)
  have bound : P.card + B.card < k :=
    lt_of_le_of_lt ((Nat.add_le_add card_image_le card_image_le).trans
      (show D.toLeft.card + D.toRight.card ≤ D.card from card_toLeft_add_card_toRight.le)) few
  have sub : P ⊆ C := by
    intro a mem
    obtain ⟨i,_,rfl⟩ := mem_image.mp mem
    exact i.property
  obtain ⟨W,contains,within,hw⟩ := exists_subsuperset_card_eq sub
    (show P.card ≤ k by omega) (by omega)
  have more : B.card < (W \ P).card := by rw [card_sdiff_of_subset contains]; omega
  have inj : Set.InjOn (fun a => W.erase a) (↑(W \ P) : Set (Fin d)) := by
    intro a ha b _ eq
    change W.erase a = W.erase b at eq
    by_contra ne
    have mem : a ∈ W.erase b := mem_erase.mpr ⟨ne,(mem_sdiff.mp ha).1⟩
    rw [←eq] at mem
    exact notMem_erase _ _ mem
  rw [← card_image_of_injOn inj] at more
  obtain ⟨_,hit,off⟩ := exists_mem_notMem_of_card_lt_card more
  obtain ⟨a,ha,rfl⟩ := mem_image.mp hit
  obtain ⟨mem,out⟩ := mem_sdiff.mp ha
  let T : Block C k := ⟨W.erase a,mem_powersetCard.mpr
    ⟨(erase_subset _ _).trans within,by rw [card_erase_of_mem mem,hw]⟩⟩
  refine ⟨T,?_⟩
  intro i hi
  unfold label at hi
  split at hi
  next h =>
    have ip : i ∈ P := mem_image.mpr ⟨_,mem_toLeft.mpr hi,rfl⟩
    exact (mem_sdiff.mp h).2 (mem_erase.mpr ⟨fun e => out (e ▸ ip),contains ip⟩)
  exact off (mem_image.mpr ⟨_,mem_toRight.mpr hi,rfl⟩)

theorem explicit (hb : 1 ≤ b) (hp : b+2 ≤ C.card) :
    target C (b+1) ∈ core b (family C (b+1)) ∧
    ∀ Y, Y ⊂ family C (b+1) → target C (b+1) ∉ core b Y := by
  have h : b+1+1 ≤ C.card := hp
  constructor
  · intro Y _ few
    let D := univ.filter fun i : Idx C (b+1) => vec i ∉ Y
    have lt : D.card < b+1 := by
      have sub : D.image vec ⊆ family C (b+1) \ Y := by
        intro v mem
        obtain ⟨i,hi,rfl⟩ := mem_image.mp mem
        exact mem_sdiff.mpr ⟨mem_image_of_mem vec (mem_univ _),(mem_filter.mp hi).2⟩
      have le := (card_le_card sub).trans few
      rw [card_image_of_injective D (vec_injective h)] at le
      exact Nat.lt_succ_of_le le
    obtain ⟨T,keep⟩ := intact h D lt
    refine hull h T ?_
    intro i
    by_contra no
    exact keep i (mem_filter.mpr ⟨mem_univ _,no⟩)
  · intro Y lt yes
    obtain ⟨w,sum,few⟩ := failure_on_slice (by omega : 2 ≤ b+1) h lt
    have sub : Y \ Directions.hits Y w ⊆ Y := sdiff_subset
    have ok : (Y \ (Y \ Directions.hits Y w)).card ≤ b := by
      refine le_trans (card_le_card ?_) (Nat.le_of_lt_succ few)
      intro i hi
      by_contra no
      exact (mem_sdiff.mp hi).2 (mem_sdiff.mpr ⟨(mem_sdiff.mp hi).1,no⟩)
    have bound : (↑(Y \ Directions.hits Y w) : Set (Space d)) ⊆ {v | row w v ≤ 0} := by
      intro v hv
      obtain ⟨a,off⟩ := mem_sdiff.mp hv
      change row w v ≤ 0
      rw [Hemisphere.flip]
      exact le_of_not_gt fun gt => off (mem_filter.mpr ⟨a,gt⟩)
    have nonpos : row w (target C (b+1)) ≤ 0 :=
      convexHull_min bound (convex_halfSpace_le (row w).isLinear _) (yes _ sub ok)
    have row_sum : row w 1 = (size C (b+1) : ℝ) + 1 := by
      simpa [row,Directions.dot] using sum
    rw [target,map_smul,smul_eq_mul,row_sum] at nonpos
    exact (not_lt_of_ge nonpos) (mul_pos (inv_pos.mpr (positive h)) (by positivity))

end Average

end Two
