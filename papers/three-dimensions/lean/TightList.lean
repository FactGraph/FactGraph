import Chart

/-!
From minimal point sets to ordered witnesses. In a smallest list of
witnesses hitting every row, each witness has a private row.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}

open Exchanges.Depth

theorem incidence {A : Fin m → Row n} (tight : ∀ i, (A i).card = k) :
    (active A).card ≤ m*k := by
  unfold active
  exact card_biUnion_le.trans (by simp [tight])

/-- Select a smallest cover of all indices by tight witnesses. -/
theorem select_min {A : Fin n → Row n} (all : ∀ i, i ∈ A i) :
    ∃ (m : ℕ) (v : Fin m → Fin n), active (A ∘ v) = univ ∧ Private (A ∘ v) := by
  let options := univ.powerset.filter fun S => S.biUnion A = univ
  have init : univ ∈ options := by
    refine mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _),?_⟩
    exact eq_univ_of_forall fun i => mem_biUnion.mpr ⟨i,mem_univ _,all i⟩
  obtain ⟨S,hS,least⟩ := exists_min_image options card ⟨_,init⟩
  have cover := (mem_filter.mp hS).2
  let e := (Fintype.equivFinOfCardEq (Fintype.card_coe S)).symm
  refine ⟨S.card,fun i => (e i).val,?_,?_⟩
  · apply eq_univ_of_forall
    intro r
    obtain ⟨j,hj,h⟩ := mem_biUnion.mp (show r ∈ S.biUnion A by simp [cover])
    obtain ⟨i,he⟩ := e.surjective ⟨j,hj⟩
    exact mem_active.mpr ⟨i,by simpa [Function.comp,he] using h⟩
  intro i
  have missed : ¬univ ⊆ (S.erase (e i).val).biUnion A := by
    intro sub
    exact (card_lt_card (erase_ssubset (e i).property)).not_ge (least _
      (mem_filter.mpr ⟨mem_powerset.mpr (subset_univ _),
        Subset.antisymm (subset_univ _) sub⟩))
  obtain ⟨r,_,no⟩ := not_subset.mp missed
  obtain ⟨j,hj,ok⟩ := mem_biUnion.mp (show r ∈ S.biUnion A by simp [cover])
  have eq : j = (e i).val := by
    by_contra neq
    exact no (mem_biUnion.mpr ⟨j,mem_erase.mpr ⟨neq,hj⟩,ok⟩)
  refine ⟨r,by simpa [eq] using ok,?_⟩
  intro l ne h
  exact no (mem_biUnion.mpr ⟨(e l).val,mem_erase.mpr
    ⟨fun a => ne (e.injective (Subtype.ext a)),(e l).property⟩,h⟩)

theorem plane {f : Fin n → Form} (deep : ∀ w, k ≤ (hits f w).card)
    (w : Fin n → Vec) (g : Form) (pos : ∀ i, 0 < g (w i))
    (tight : ∀ i, (hits f (w i)).card = k) (own : ∀ i, i ∈ hits f (w i)) :
    n ≤ 4*k ∨ ∃ (m : ℕ) (A : Fin m → Row n),
      5 ≤ m ∧ Good k A ∧ Private A ∧ active A = univ := by
  obtain ⟨m,v,all,priv⟩ := select_min own
  by_cases sm : m ≤ 4
  · have bound := incidence (A := (fun i => hits f (w i)) ∘ v) (k := k)
      (fun i => tight _)
    rw [all,card_univ,Fintype.card_fin] at bound
    exact .inl (bound.trans (Nat.mul_le_mul_right k sm))
  right
  cases m with
  | zero => omega
  | succ m =>
    obtain ⟨A,good,pa,eq⟩ := sort_chart deep (w ∘ v) g (fun i => pos _)
      (A := (fun i => hits f (w i)) ∘ v) (fun i => rfl) priv (fun i => tight _) (by omega)
    exact ⟨_,A,by omega,good,pa,eq.trans all⟩

theorem polygon (family : coreSize 3 b n) :
    n ≤ 4*(b+1) ∨ ∃ (m : ℕ) (A : Fin m → Row n),
      5 ≤ m ∧ Good (b+1) A ∧ Private A ∧ active A = univ := by
  obtain ⟨v,x,full,need⟩ := family
  choose w hw using witness full need
  rcases dichotomy w (fun i => (hw i).2) with ⟨g,pg⟩ | small
  · let f := fun i => row (v i - x)
    have eq (u : Vec) : hits f u = count v x univ u := by
      ext i
      rw [mem_hits,Hemisphere.flip (v i - x),map_sub,sub_nonneg]
      simp [count]
    have deep (u : Vec) : b+1 ≤ (hits f u).card := by
      rw [eq]
      exact depth_iff.mp full u
    apply plane deep w (row g)
    · intro i
      rw [Hemisphere.flip]
      exact pg i
    · intro i
      exact Nat.le_antisymm (by rw [eq]; exact (hw i).2) (deep _)
    intro i
    rw [eq]
    exact (hw i).1
  exact .inl small

end ThreeD
