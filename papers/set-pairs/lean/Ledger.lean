import Parameters

/-!
Three ways a pair can be exceptional. A missing exchange costs 1/L.
A short edge costs one. Each use of a specified point from outside
the short sides costs one, except for the first use of that point.
-/

open Finset SmallCovers
open scoped Classical
noncomputable section
namespace Exchanges
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b h r f : ℕ}
namespace Family
variable (P : Family α ι n b)

/-- Exclude bad exchanges as well as the two possible costs on a long side. -/
def flawed (Y : Finset α) := univ.filter fun i =>
  P.gaps i ≠ ∅ ∨ (P.E i).card < n ∨ ¬Disjoint (P.E i \ P.U) Y

theorem intact {i : ι} {Y : Finset α} (ok : i ∉ P.flawed Y) :
    P.gaps i = ∅ ∧ (P.E i).card = n ∧ Disjoint (P.E i \ P.U) Y := by
  have h := P.small i
  simp [flawed] at ok
  exact ⟨ok.1, le_antisymm h ok.2.1, ok.2.2⟩

private theorem one_fault_count (Y : Finset α) (i : ι) :
    ((P.E i \ P.U) \ Y).card + (if i ∈ P.flawed Y then 1 else 0) ≤
      n+b-(P.S i).card + (P.gaps i).card := by
  have outside' := P.outside i
  have le := P.small i
  have c : ((P.E i \ P.U) \ Y).card ≤ (P.E i \ P.U).card := card_le_card sdiff_subset
  split
  next hi =>
    rcases (mem_filter.mp hi).2 with gap | short | hit
    · have := card_pos.mpr (nonempty_iff_ne_empty.mpr gap)
      omega
    · omega
    · have lt : ((P.E i \ P.U) \ Y).card < (P.E i \ P.U).card := by
        apply card_lt_card
        refine (ssubset_iff_of_subset sdiff_subset).mpr ?_
        obtain ⟨x,mem,live⟩ := not_disjoint_iff.mp hit
        exact ⟨x,mem,fun h => (mem_sdiff.mp h).2 live⟩
      omega
  next => omega

theorem fault_count (Y : Finset α) : P.points.card + (P.flawed Y).card ≤
    P.capacity + Y.card + ∑ i, (P.gaps i).card := by
  let T := fun i => (P.E i \ P.U) \ Y
  have sub : P.points ⊆ P.U ∪ Y ∪ univ.biUnion T := by
    intro x hx
    by_cases mem : x ∈ P.U ∪ Y
    · exact mem_union_left _ mem
    have out : x ∉ P.U := fun h => mem (mem_union_left _ h)
    obtain ⟨i,hi,h⟩ := mem_biUnion.mp ((mem_union.mp hx).resolve_left out)
    exact mem_union_right _ (mem_biUnion.mpr ⟨i,hi,mem_sdiff.mpr
      ⟨mem_sdiff.mpr ⟨h,out⟩,fun hy => mem (mem_union_right _ hy)⟩⟩)
  have a : P.points.card ≤ P.U.card + Y.card + ∑ i, (T i).card :=
    (card_le_card sub).trans ((card_union_le _ _).trans
      (Nat.add_le_add (card_union_le _ _) card_biUnion_le))
  have b' := sum_le_sum (s := univ) (fun i _ => P.one_fault_count Y i)
  rw [sum_add_distrib, sum_add_distrib, ← sum_filter, sum_const, smul_eq_mul,
    mul_one, filter_mem_eq_inter, univ_inter] at b'
  unfold capacity
  unfold T at a
  omega

variable [Fintype α]

/-- A near maximum has few flawed indices, even with an extra forbidden set Y. -/
theorem few (hb : 2 ≤ b) (hn : cutoff b ≤ n)
    (near : Growth.lower n b ≤ P.points.card + h) (Y : Finset α) :
    (P.flawed Y).card ≤ (L b+1)*h + Y.card := by
  have lo := P.deficit (prepared hb hn)
  have low := P.counted
  have pos := (prepared hb hn).positive
  have pay : P.capacity ≤ Growth.lower n b :=
    Nat.le_of_mul_le_mul_right ((Nat.le_add_right _ _).trans lo) pos
  have more := Nat.mul_le_mul_right (L b) near
  rw [Nat.add_mul] at more
  have cost := Nat.mul_le_mul_right (L b) low
  have c := P.fault_count Y
  rw [Nat.add_mul, one_mul, mul_comm (L b)]
  omega

theorem small_supports (r : ℕ) :
    (univ.filter fun i => (P.S i).card ≤ r).card ≤ r.choose b := by
  let I := univ.filter fun i => (P.S i).card ≤ r
  let M := Fintype.card (Order α)
  have pos : 0 < M := Fintype.card_pos_iff.mpr ⟨Fintype.equivFin α⟩
  apply Nat.le_of_mul_le_mul_right _ pos
  calc
    I.card * M = ∑ _ ∈ I, M := by simp
    _ ≤ ∑ i ∈ I, r.choose b * (P.wins i).card := by
      apply sum_le_sum
      intro i hi
      have h := order_bound (P.sub_B i)
      rw [P.size] at h
      exact h.trans (Nat.mul_le_mul_right _ (Nat.choose_le_choose _ (mem_filter.mp hi).2))
    _ ≤ ∑ i, r.choose b * (P.wins i).card := sum_le_sum_of_subset (subset_univ _)
    _ = r.choose b * P.taken.card := by rw [P.total_wins, mul_sum]
    _ ≤ r.choose b * M := Nat.mul_le_mul_left _ (card_le_univ _)

end Family
end Exchanges
