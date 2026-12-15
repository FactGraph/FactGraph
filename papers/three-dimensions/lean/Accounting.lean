import Rotations
import Neighbours

/-!
Sum the crossing counts. The extra allowance h applies only to arcs
longer than one, so a private row saves the entire allowance.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


def copies : List (Template m) → ℕ
  | [] => 0
  | t :: ts => t.copies + copies ts

def cost (s : ℕ) : List (Template m) → ℕ
  | [] => 0
  | t :: ts => t.copies * t.tally s m + cost s ts

def quad (m i j l a : ℕ) (ok : 0 < i ∧ i < j ∧ j < l ∧ l < m := by decide) :
    Template m :=
  ⟨⟨i,by omega⟩,⟨j,by omega⟩,⟨l,by omega⟩,a,ok.1,ok.2.1,ok.2.2.1⟩

abbrev Price (ts : List (Template m)) (d h : ℕ) : Prop :=
  ∀ x : Fin m, cost (x.val+1) ts + d + (if x.val+1 = 1 then h else 0) ≤ d*(x.val+1) + h

variable {A : Fin m → Row n}

theorem singletons (priv : Private A) :
    m ≤ ((active A).filter fun e => (supportAt A e).card = 1).card := by
  choose v hv using priv
  have inj : Function.Injective v := by
    intro i j eq
    by_contra ne
    exact (hv j).2 i ne (eq ▸ (hv i).1)
  have sub : univ.image v ⊆ (active A).filter fun e => (supportAt A e).card = 1 := by
    intro e he
    obtain ⟨i,_,rfl⟩ := mem_image.mp he
    refine mem_filter.mpr ⟨mem_active.mpr ⟨i,(hv i).1⟩,?_⟩
    apply card_eq_one.mpr
    refine ⟨i,?_⟩
    ext j
    rw [mem_support,mem_singleton]
    exact ⟨fun h => Classical.byContradiction fun ne => (hv i).2 j ne h,fun eq => eq.symm ▸ (hv i).1⟩
  simpa [card_image_of_injective _ inj] using card_le_card sub

variable [NeZero m]

theorem total (good : Good k A) (ts : List (Template m)) :
    copies ts * (m*k) ≤ ∑ e ∈ active A, cost (supportAt A e).card ts := by
  induction ts with
  | nil => simp [copies]
  | cons t ts ih =>
    simp only [copies,cost,add_mul,sum_add_distrib,← mul_sum]
    exact Nat.add_le_add (Nat.mul_le_mul_left _ (t.collect good)) ih

theorem account (good : Good k A) {d h : ℕ} (ts : List (Template m))
    (prices : Price ts d h) (pay : h = 0 ∨ Private A) :
    copies ts * (m*k) + d*(active A).card + h*m ≤ d*(m*k) + h*(active A).card := by
  let bonus := fun e => if (supportAt A e).card = 1 then h else 0
  let L := (active A).filter fun e => (supportAt A e).card = 1
  have high : h*m ≤ ∑ e ∈ active A, bonus e := by
    have eq : ∑ e ∈ active A, bonus e = h*L.card := by
      simp [bonus,L,← sum_filter,mul_comm]
    rw [eq]
    rcases pay with rfl|p
    · simp
    exact Nat.mul_le_mul_left _ (singletons p)
  have upper : ∑ e ∈ active A, (cost (supportAt A e).card ts + d + bonus e) ≤
      ∑ e ∈ active A, (d*(supportAt A e).card + h) := by
    apply sum_le_sum
    intro e he
    obtain ⟨r,s,hs,hm,span⟩ := arc good he
    have bill := prices ⟨s-1,by omega⟩
    simp only [Nat.sub_add_cancel hs] at bill
    unfold bonus
    rwa [one_block r hm span]
  rw [sum_add_distrib,sum_add_distrib,sum_add_distrib,sum_const,sum_const,smul_eq_mul,
    smul_eq_mul,← mul_sum,mass good,mul_comm _ d,mul_comm _ h] at upper
  exact (Nat.add_le_add (Nat.add_le_add_right (total good ts) _) high).trans upper

/-- Test the first impossible size. Larger sizes only cost more. -/
theorem certificate (good : Good k A) {d h : ℕ} (ts : List (Template m))
    (prices : Price ts d h) (pay : h = 0 ∨ Private A) (hd : h ≤ d)
    (gap : d*(m*k) + h*(4*k+1) < copies ts * (m*k) + d*(4*k+1) + h*m) :
    (active A).card ≤ 4*k := by
  have bound := account good ts prices pay
  by_contra! many
  have step := Nat.mul_le_mul_right ((active A).card-(4*k+1)) hd
  have id : (active A).card = 4*k+1+((active A).card-(4*k+1)) := by omega
  rw [id,mul_add d (4*k+1),mul_add h (4*k+1)] at bound
  omega

end ThreeD
