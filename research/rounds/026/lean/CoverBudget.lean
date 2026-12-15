import SeparateMisses

/-!
Count incidences after completing a cover. The successful subset in the
definition of sufficient may keep any of the extra points. They spend
nothing at the test vertices.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace ReturnMap
open Hemisphere Exchanges Tolerance Two Depth
variable {n d m b q : ℕ}

variable {v : Fin m → Space d} {u : Fin n → Space d}

/-- Number of vertex hits after the first. -/
def price (v : Fin m → Space d) (p : Space d) : ℕ :=
  (univ.filter fun j => 0 ≤ row (v j) p).card - 1

theorem budget {I : Type} [Fintype I] {p : I → Space d}
    (nz : ∀ i, p i ≠ 0)
    (deep : ∀ w, b+1 ≤ (univ.filter fun i => 0 ≤ row w (p i)).card)
    (bound : sufficient d b q) (v : Fin m → Space d) :
    m * (b+1) ≤ q + ∑ i, price v (p i) := by
  obtain ⟨e,sign⟩ := separate_rays p nz
  let f := (Fintype.equivFin I).symm
  let g := f.toEmbedding.trans e
  have eq (w : Space d) (S : Finset (Fin (Fintype.card I))) :
      (count g 0 S w).card = ∑ i ∈ S, if 0 ≤ row w (p (f i)) then 1 else 0 := by
    rw [count,card_filter]
    apply sum_congr rfl
    intro i _
    change (if row w 0 ≤ row w (e (f i)) then 1 else 0) = _
    simp only [map_zero,sign]
  have start : survives b g 0 univ := by
    apply depth_iff.mpr
    intro w
    rw [eq]
    have hw := deep w
    rw [card_filter] at hw
    exact hw.trans_eq (Fintype.sum_equiv f _ _ (fun _ => rfl)).symm
  obtain ⟨Y,le,yes,small⟩ := bound _ _ ((point_set g _ _).mpr start)
  obtain ⟨S,sub,rfl⟩ := pullback le
  rw [card_map] at small
  have lower := depth_iff.mp ((point_set g _ _).mp yes)
  calc
    m * (b+1) = ∑ _ : Fin m, (b+1) := by simp
    _ ≤ ∑ j : Fin m, (count g 0 S (v j)).card := sum_le_sum fun _ _ => lower _
    _ = ∑ i ∈ S, (univ.filter fun j => 0 ≤ row (v j) (p (f i))).card := by
      simp_rw [eq,card_filter]
      exact sum_comm
    _ ≤ ∑ i ∈ S, (1 + price v (p (f i))) := by
      apply sum_le_sum
      intro i _
      unfold price
      omega
    _ ≤ q + ∑ i, price v (p i) := by
      rw [sum_add_distrib,sum_const,nsmul_eq_mul,mul_one]
      apply Nat.add_le_add small
      exact (sum_le_sum_of_subset sub).trans_eq (Fintype.sum_equiv f _ _ fun _ => rfl)

abbrev Slots (n b : ℕ) := Fin n ⊕ (Loss n b × Fin (b+1))

/-- If too few originals see a direction, count all the copies of its backup. -/
theorem complete (hm : 0 < m) (yes : covers b v u) (nz : ∀ i, u i ≠ 0) :
    ∃ p : Slots n b → Space d, (∀ i, p i ≠ 0) ∧
      (∀ w, b+1 ≤ (univ.filter fun i => 0 ≤ row w (p i)).card) ∧
      ∑ i, price v (p i) = ∑ i, price v (u i) := by
  choose a ha see using backup yes
  let p : Slots n b → Space d := Sum.elim u (fun z => a z.1)
  refine ⟨p,?_,?_,?_⟩
  · rintro (i|⟨T,j⟩)
    · exact nz i
    · change a T ≠ 0
      intro h
      have bad := ha T ⟨0,hm⟩
      rw [h,map_zero] at bad
      exact lt_irrefl _ bad
  · intro w
    let T := univ.filter fun i => 0 ≤ row w (u i)
    by_cases few : T.card ≤ b
    · let t : Loss n b := ⟨T,few⟩
      have hit : 0 ≤ row w (a t) := by
        apply see
        intro i hi
        exact (lt_of_not_ge (fun pos => hi (mem_filter.mpr ⟨mem_univ i,pos⟩))).le
      let g : Fin (b+1) ↪ Slots n b := ⟨fun j => Sum.inr (t,j),by
        intro i j h
        exact congrArg Prod.snd (Sum.inr.inj h)⟩
      have sub : univ.map g ⊆ univ.filter fun i => 0 ≤ row w (p i) := by
        intro i hi
        obtain ⟨j,_,rfl⟩ := mem_map.mp hi
        exact mem_filter.mpr ⟨mem_univ _,hit⟩
      simpa only [card_map,card_univ,Fintype.card_fin] using card_le_card sub
    · let g : Fin n ↪ Slots n b := ⟨Sum.inl,Sum.inl_injective⟩
      have sub : T.map g ⊆ univ.filter fun i => 0 ≤ row w (p i) := by
        intro i hi
        obtain ⟨j,hj,rfl⟩ := mem_map.mp hi
        exact mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hj).2⟩
      have h := card_le_card sub
      rw [card_map] at h
      exact (Nat.lt_of_not_ge few).trans_le h
  · rw [Fintype.sum_sum_type]
    have zero (z : Loss n b × Fin (b+1)) : price v (p (Sum.inr z)) = 0 := by
      change price v (a z.1) = 0
      unfold price
      rw [filter_eq_empty_iff.mpr (fun j _ => (ha z.1 j).not_ge)]
      rfl
    simp only [zero,sum_const_zero,add_zero]
    rfl

theorem cover_bound (hm : 0 < m) (yes : covers b v u) (nz : ∀ i, u i ≠ 0)
    (bound : sufficient d b q) : m * (b+1) ≤ q + ∑ i, price v (u i) := by
  obtain ⟨p,nz',deep,cost⟩ := complete hm yes nz
  rw [← cost]
  exact budget nz' deep bound v

end ReturnMap
