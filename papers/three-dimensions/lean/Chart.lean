import Diagonals

/-!
A common open hemisphere and a private form at each direction give a
cyclic order. The resulting crossing conditions refer only to finite
sets of row indices.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


def Own (A : Fin m → Row n) (i : Fin m) (e : Fin n) : Prop :=
  e ∈ A i ∧ ∀ j, j ≠ i → e ∉ A j

def Private (A : Fin m → Row n) : Prop := ∀ i, ∃ e, Own A i e

/-- No two rays project to the same place on the second axis. -/
theorem separate {p a b : Vec} {B X : Form}
    (axisX : ∀ v : Vec, B v = 0 → X v = 0 → ∃ t : ℝ, v = t • p)
    (ba : B a = 1) (bb : B b = 1)
    (oa : ∃ l : Form, 0 ≤ l a ∧ l p < 0 ∧ l b < 0)
    (ob : ∃ l : Form, 0 ≤ l b ∧ l p < 0 ∧ l a < 0) :
    X a ≠ X b := by
  intro eq
  obtain ⟨t,h⟩ := axisX (a-b) (by simp [ba,bb]) (by simp [eq])
  rcases le_total 0 t with ht|ht
  · obtain ⟨l,la,lp,lb⟩ := oa
    have v := congrArg l h
    rw [map_sub,map_smul,smul_eq_mul] at v
    linarith [mul_nonpos_of_nonneg_of_nonpos ht lp.le]
  obtain ⟨l,lb,lp,la⟩ := ob
  have v := congrArg l h
  rw [map_sub,map_smul,smul_eq_mul] at v
  linarith [mul_nonneg_of_nonpos_of_nonpos ht lp.le]

def cons {α : Type} (p : α) (y : Fin m → α) : Fin (m+1) → α :=
  Fin.cons (α := fun _ => α) p y

@[simp] theorem cons_zero {α : Type} (p : α) (y : Fin m → α) : cons p y 0 = p := by
  simp [cons]

@[simp] theorem cons_succ {α : Type} (p : α) (y : Fin m → α) (i : Fin m) :
    cons p y i.succ = y i := by simp [cons]

/-- Start the cyclic list with the pivot. -/
theorem arranged {p : Vec} {y : Fin m → Vec}
    (all : ∀ i j l, i < j → j < l → Meets p (y i) (y j) (y l))
    {f : Fin n → Form} (deep : ∀ w, k ≤ (hits f w).card)
    (tight : ∀ i, (hits f (cons p y i)).card = k) :
    Good k (fun i => hits f (cons p y i)) := by
  refine ⟨tight,fun i j l r ij jl lr => ?_⟩
  apply Meets.cross _ deep
  cases r using Fin.cases with
  | zero => exact False.elim ((Fin.zero_le _).not_gt lr)
  | succ r =>
    cases l using Fin.cases with
    | zero => exact False.elim ((Fin.zero_le _).not_gt jl)
    | succ l =>
      cases j using Fin.cases with
      | zero => exact False.elim ((Fin.zero_le _).not_gt ij)
      | succ j =>
        have last := all j l r (Fin.succ_lt_succ_iff.mp jl) (Fin.succ_lt_succ_iff.mp lr)
        cases i using Fin.cases with
        | zero => simpa only [cons_zero,cons_succ] using last
        | succ i =>
          simpa only [cons_succ] using away (all i j l (Fin.succ_lt_succ_iff.mp ij) (Fin.succ_lt_succ_iff.mp jl)) last

theorem project {f : Fin n → Form} {A : Fin (m+1) → Row n}
    (w : Fin (m+1) → Vec) (g : Form) (pos : ∀ i, 0 < g (w i))
    (ha : ∀ i, A i = hits f (w i)) (own : Private A)
    (hm : 0 < m) :
    ∃ (X B : Form) (y : Fin m → Vec),
      (∀ v : Vec, B v = 0 → X v = 0 → ∃ t : ℝ, v = t • w 0) ∧
      (∀ i, B (y i) = 1) ∧ (∀ i, hits f (y i) = A i.succ) := by
  obtain ⟨e,he,other⟩ := own 0
  rw [ha,mem_hits] at he
  let t := f e (w 0) / g (w 0)
  have ht : 0 ≤ t := div_nonneg he (pos _).le
  let B : Form := t • g - f e
  have b0 : B (w 0) = 0 := by
    change t * g (w 0) - f e (w 0) = 0
    rw [show t * g (w 0) = _ from div_mul_cancel₀ _ (pos _).ne',sub_self]
  have b (i : Fin m) : 0 < B (w i.succ) := by
    have hi := other i.succ (Fin.succ_ne_zero i)
    rw [ha,mem_hits,not_le] at hi
    exact sub_pos.mpr (hi.trans_le (mul_nonneg ht (pos _).le))
  have pn : w 0 ≠ 0 := by
    intro hz
    simpa [hz] using pos 0
  have bn : B ≠ 0 := by
    intro hz
    simpa [hz] using b ⟨0,hm⟩
  obtain ⟨X,hx⟩ := axis pn bn b0
  refine ⟨X,B,fun i => (B (w i.succ))⁻¹ • w i.succ,hx,?_,?_⟩
  · intro i
    rw [map_smul,smul_eq_mul,inv_mul_cancel₀ (b i).ne']
  intro i
  rw [scale_hits _ (inv_pos.mpr (b i)),ha]


theorem orderSpokes (f : Fin m → ℝ) (inj : Function.Injective f) :
    ∃ e : Fin m ≃ Fin m, StrictMono (fun i => f (e i)) := by
  let t := univ.image f
  have sz : t.card = m := by
    simp [t,card_image_of_injective _ inj]
  have source (i : Fin m) : ∃ j, f j = t.orderEmbOfFin sz i := by
    obtain ⟨j,_,hj⟩ := mem_image.mp (orderEmbOfFin_mem t sz i)
    exact ⟨j,hj⟩
  choose e he using source
  have mon : StrictMono (fun i => f (e i)) := by
    intro i j ij
    simp only [he]
    exact (t.orderEmbOfFin sz).strictMono ij
  have ei : Function.Injective e := fun i j h => mon.injective (congrArg f h)
  exact ⟨Equiv.ofBijective _ (Finite.injective_iff_bijective.mp ei),mon⟩

def active (A : Fin m → Row n) := univ.biUnion A

@[simp] theorem mem_active {A : Fin m → Row n} {e : Fin n} :
    e ∈ active A ↔ ∃ i, e ∈ A i := by simp [active]

theorem sort_chart {f : Fin n → Form} (deep : ∀ w, k ≤ (hits f w).card)
    {A : Fin (m+1) → Row n}
    (w : Fin (m+1) → Vec) (g : Form) (pos : ∀ i, 0 < g (w i))
    (ha : ∀ i, A i = hits f (w i)) (own : Private A)
    (tight : ∀ i, (A i).card = k) (hm : 0 < m) :
    ∃ D : Fin (m+1) → Row n, Good k D ∧ Private D ∧ active D = active A := by
  obtain ⟨X,B,y,axisX,level,same⟩ := project w g pos ha own hm
  have sep (i : Fin m) : ∃ l : Form, 0 ≤ l (y i) ∧ l (w 0) < 0 ∧
      ∀ j, j ≠ i → l (y j) < 0 := by
    obtain ⟨r,h,o⟩ := own i.succ
    refine ⟨f r,?_,?_,?_⟩
    · rwa [← mem_hits,same]
    · rw [← not_le,← mem_hits,← ha]
      exact o 0 (Fin.succ_ne_zero _).symm
    intro j ne
    rw [← not_le,← mem_hits,same]
    exact o _ (fun e => ne (Fin.succ_injective _ e))
  have inj : Function.Injective fun i => X (y i) := by
    intro i j eq
    by_contra ne
    obtain ⟨l,li,lp,lj⟩ := sep i
    obtain ⟨r,rj,rp,ri⟩ := sep j
    exact separate axisX (level i) (level j) ⟨l,li,lp,lj j (Ne.symm ne)⟩ ⟨r,rj,rp,ri i ne⟩ eq
  obtain ⟨e,mon⟩ := orderSpokes _ inj
  let z := fun i => y (e i)
  have all : ∀ i j l, i < j → j < l → Meets (w 0) (z i) (z j) (z l) := by
    intro i j l ij jl
    obtain ⟨r,h,h0,no⟩ := sep (e j)
    exact pivot axisX (level _) (level _) (level _) (mon ij) (mon jl)
      ⟨r,h,h0,no _ (e.injective.ne ij.ne),no _ (e.injective.ne jl.ne.symm)⟩
  let D (i) := hits f (cons (w 0) z i)
  have d0 : D 0 = A 0 := by simp [D,ha]
  have ds (i) : D i.succ = A (e i).succ := by simp [D,same,z]
  refine ⟨D,arranged all deep ?_,?_,?_⟩
  · change ∀ i, (D i).card = k
    intro i
    cases i using Fin.cases <;> simp only [d0,ds,tight]
  · intro i
    cases i using Fin.cases with
    | zero =>
      obtain ⟨r,h,no⟩ := own 0
      refine ⟨r,d0.symm ▸ h,?_⟩
      intro j ne
      cases j using Fin.cases with
      | zero => exact absurd rfl ne
      | succ j => rw [ds]; exact no _ (Fin.succ_ne_zero _)
    | succ i =>
      obtain ⟨r,h,no⟩ := own (e i).succ
      refine ⟨r,by rwa [ds],?_⟩
      intro j ne
      cases j using Fin.cases with
      | zero => rw [d0]; exact no _ (Fin.succ_ne_zero _).symm
      | succ j =>
        rw [ds]
        exact no _ (fun eq => ne (congrArg Fin.succ (e.injective (Fin.succ_injective _ eq))))
  ext r
  rw [mem_active,mem_active]
  constructor
  · rintro ⟨i,h⟩
    cases i using Fin.cases with
    | zero => exact ⟨0,by rwa [← d0]⟩
    | succ i => exact ⟨(e i).succ,by rwa [← ds]⟩
  rintro ⟨i,h⟩
  cases i using Fin.cases with
  | zero => exact ⟨0,by rwa [d0]⟩
  | succ i =>
    obtain ⟨j,rfl⟩ := e.surjective i
    exact ⟨j.succ,by rwa [ds]⟩

end ThreeD
