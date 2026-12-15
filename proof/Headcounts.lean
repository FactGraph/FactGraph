import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith

/-!
An interval describes which groups can satisfy a rule. When separate
subtrees may choose their witnesses independently, a threshold gate turns
such intervals into an interval. The construction works for any named set
of the requested size. No probabilistic independence is assumed.
-/

open Finset

namespace Response

variable {I P : Type} [Fintype I] [DecidableEq P]

def hits (a : I → Finset P) (p : P) : ℕ :=
  ∑ i, if p ∈ a i then 1 else 0

/-- Assign the prescribed column totals among a group. Every person
    receives at least k places if there are enough in total. -/
private theorem deal (s : Finset P) (k : ℕ) (a : I → ℕ)
    (bounds : ∀ i, a i ≤ #s) (total : k * #s ≤ ∑ i, a i) :
    ∃ x : I → Finset P, (∀ i, x i ⊆ s ∧ #(x i) = a i) ∧
      ∀ p ∈ s, k ≤ hits x p := by
  classical
  induction s using Finset.induction_on generalizing a with
  | empty =>
    refine ⟨fun _ => ∅, ?_, by simp⟩
    intro i
    have h := bounds i
    simp only [card_empty] at h
    exact ⟨Subset.rfl, Nat.eq_zero_of_le_zero h |>.symm⟩
  | @insert p s hp ih =>
    rw [card_insert_of_notMem hp] at total
    simp only [card_insert_of_notMem hp] at bounds
    -- Give p every column full to capacity, then enough more to reach k.
    let must : Finset I := univ.filter fun i => a i = #s + 1
    let can : Finset I := univ.filter fun i => 0 < a i
    have inc : must ⊆ can := by
      intro i h
      have e : a i = #s + 1 := (mem_filter.mp h).2
      exact mem_filter.mpr ⟨mem_univ _, by omega⟩
    have enough : k ≤ #can := by
      apply Nat.le_of_mul_le_mul_right _ (Nat.succ_pos #s)
      refine total.trans ?_
      calc
        _ = ∑ i ∈ can, a i := by
          symm
          apply sum_subset (subset_univ _)
          intro i hi h
          exact Nat.eq_zero_of_not_pos (fun g => h (mem_filter.mpr ⟨hi, g⟩))
        _ ≤ _ := by
          simpa using sum_le_card_nsmul can a (#s + 1) (fun i _ => bounds i)
    obtain ⟨take, req, ok, size⟩ := exists_subsuperset_card_eq inc
      (le_max_right k #must) (max_le enough (card_le_card inc))
    let b := fun i => a i - (if i ∈ take then 1 else 0)
    have rest : ∀ i, b i ≤ #s := by
      intro i
      have h := bounds i
      have f : a i = #s + 1 → i ∈ take := fun g => req (mem_filter.mpr ⟨mem_univ _, g⟩)
      dsimp [b]
      by_cases htake : i ∈ take
      · simp only [if_pos htake]
        omega
      · have hn := mt f htake
        simp only [if_neg htake, Nat.sub_zero]
        omega
    have account (i) : b i + (if i ∈ take then 1 else 0) = a i := by
      dsimp [b]
      by_cases h : i ∈ take
      · have pos : 0 < a i := (mem_filter.mp (ok h)).2
        simp only [if_pos h]
        omega
      · simp [h]
    have cost : #take * (#s + 1) ≤ ∑ i, a i := by
      rw [size, max_mul]
      refine max_le total ?_
      calc
        _ = ∑ _i ∈ must, (#s + 1) := by simp
        _ = ∑ i ∈ must, a i := sum_congr rfl (fun _ h => (mem_filter.mp h).2.symm)
        _ ≤ _ := sum_le_univ_sum_of_nonneg (fun _ => Nat.zero_le _)
    have left : k * #s ≤ ∑ i, b i := by
      have eq := sum_congr (s₁ := univ) rfl (fun i _ => account i)
      rw [sum_add_distrib] at eq
      have h : (∑ i, if i ∈ take then 1 else 0 : ℕ) = #take := by simp
      rw [h] at eq
      rw [Nat.mul_succ] at cost
      rw [← eq] at cost
      exact (Nat.mul_le_mul_right _ (show k ≤ #take by omega)).trans (Nat.le_of_add_le_add_right cost)
    obtain ⟨x, cols, cover⟩ := ih b rest left
    let y := fun i => if i ∈ take then insert p (x i) else x i
    refine ⟨y, ?_, ?_⟩
    · intro i
      specialize cols i
      have hpx : p ∉ x i := fun h => hp (cols.1 h)
      constructor
      · dsimp [y]
        split
        · exact insert_subset_insert _ cols.1
        · exact cols.1.trans (subset_insert _ _)
      · rw [← account i, ← cols.2]
        dsimp [y]
        split <;> simp [*, card_insert_of_notMem hpx]
    · intro q hq
      rcases mem_insert.mp hq with rfl | h
      · have e : hits y q = #take := by
          have mem (i) : q ∈ y i ↔ i ∈ take := by
            have no : q ∉ x i := fun h => hp ((cols i).1 h)
            by_cases h : i ∈ take <;> simp [y, h, no]
          simp [hits, mem]
        omega
      · apply (cover q h).trans
        unfold hits
        apply sum_le_sum
        intro i _
        dsimp [y]
        by_cases htake : i ∈ take <;> by_cases m : q ∈ x i <;> simp [htake, m]

variable [Fintype P]

/-- Each child may supply any group that meets its own specification.
    The same underlying set cannot be required in two children. -/
def gate (k : ℕ) (child : I → Finset P → Prop) (s : Finset P) : Prop :=
  ∃ x : I → Finset P, (∀ i, child i (x i)) ∧ ∀ p, p ∈ s ↔ k ≤ hits x p

abbrev room (k : ℕ) (u : I → ℕ) (m : ℕ) : Prop :=
  k * m ≤ ∑ i, min m (u i)

private theorem together (x : I → Finset P) (p : P) :
    hits x p + hits (fun i => univ \ x i) p = Fintype.card I := by
  unfold hits
  rw [← sum_add_distrib]
  calc
    _ = ∑ _i : I, (1 : ℕ) := by
      apply sum_congr rfl
      intro i _
      by_cases h : p ∈ x i <;> simp [h]
    _ = _ := by simp

omit [Fintype P] in
private theorem necessary (s : Finset P) (k : ℕ) (u : I → ℕ) (x : I → Finset P)
    (fits : ∀ i, #(x i) ≤ u i) (ok : ∀ p ∈ s, k ≤ hits x p) : room k u #s := by
  unfold room
  calc
    _ = ∑ _p ∈ s, k := by simp [mul_comm]
    _ ≤ ∑ p ∈ s, hits x p := sum_le_sum ok
    _ = ∑ i, ∑ p ∈ s, (if p ∈ x i then 1 else 0 : ℕ) := sum_comm
    _ ≤ _ := by
      apply sum_le_sum
      intro i _
      rw [← card_filter]
      exact le_min (card_filter_le _ _) ((card_le_card (show s.filter (· ∈ x i) ⊆ x i
        from fun _ h => (mem_filter.mp h).2)).trans (fits i))

omit [Fintype P] in
private theorem more_hits {x y : I → Finset P} (h : ∀ i, x i ⊆ y i) (p : P) :
    hits x p ≤ hits y p := by
  unfold hits
  apply sum_le_sum
  intro i _
  by_cases mem : p ∈ x i
  · simp [mem, h i mem]
  · simp [mem]

/-- Two capacity inequalities decide whether a particular set s can be
    exactly the people meeting a threshold. -/
theorem gate_iff {child : I → Finset P → Prop} {lo hi : I → ℕ}
    (ranges : ∀ i t, child i t ↔ lo i ≤ #t ∧ #t ≤ hi i)
    (order : ∀ i, lo i ≤ hi i) (bound : ∀ i, hi i ≤ Fintype.card P)
    (k : ℕ) (valid : 1 ≤ k ∧ k ≤ Fintype.card I) (s : Finset P) :
    gate k child s ↔ room k hi #s ∧
      room (Fintype.card I + 1 - k) (fun i => Fintype.card P - lo i) (Fintype.card P - #s) := by
  let outside := univ \ s
  have size : #outside = Fintype.card P - #s := by
    simp only [outside, card_sdiff_of_subset (subset_univ _), card_univ]
  rw [← size]
  constructor
  · rintro ⟨x, spec, good⟩
    have fits (i) := (ranges i _).mp (spec i)
    refine ⟨necessary s k hi x (fun i => (fits i).2) (fun p => (good p).mp), ?_⟩
    apply necessary outside _ _ (fun i => univ \ x i)
    · intro i
      rw [card_sdiff_of_subset (subset_univ _), card_univ]
      exact Nat.sub_le_sub_left (fits i).1 _
    · intro p hp
      have fail := mt (good p).mpr (mem_sdiff.mp hp).2
      have h := together x p
      omega
  · rintro ⟨pos, neg⟩
    obtain ⟨inside, inc, enough⟩ :=
      deal s k (fun i => min #s (hi i)) (fun i => min_le_left _ _) pos
    obtain ⟨miss, exc, few⟩ := deal outside (Fintype.card I + 1 - k)
      (fun i => min #outside (Fintype.card P - lo i)) (fun i => min_le_left _ _) neg
    let x := fun i => inside i ∪ (outside \ miss i)
    have contains (i) : inside i ⊆ x i := subset_union_left
    have avoids (i) : miss i ⊆ univ \ x i := by
      intro p hp
      refine mem_sdiff.mpr ⟨mem_univ _, ?_⟩
      intro h
      rcases mem_union.mp h with yes | no
      · exact (mem_sdiff.mp ((exc i).1 hp)).2 ((inc i).1 yes)
      · exact (mem_sdiff.mp no).2 hp
    refine ⟨x, ?_, ?_⟩
    · intro i
      apply (ranges i _).mpr
      have dis : Disjoint (inside i) (outside \ miss i) := by
        apply disjoint_left.mpr
        intro p hp h
        exact (mem_sdiff.mp (mem_sdiff.mp h).1).2 ((inc i).1 hp)
      dsimp [x]
      rw [card_union_of_disjoint dis, (inc i).2, card_sdiff_of_subset (exc i).1,
          (exc i).2, size]
      have hs := card_le_univ s
      specialize order i
      specialize bound i
      omega
    · intro p
      constructor
      · exact fun hp => (enough p hp).trans (more_hits contains p)
      · intro good
        by_contra hn
        have e := (few p (mem_sdiff.mpr ⟨mem_univ _, hn⟩)).trans (more_hits avoids p)
        have h := together x p
        omega

/-- Making the target group smaller never exhausts capacity. -/
theorem smaller {k m n : ℕ} {u : I → ℕ} (h : room k u n) (le : m ≤ n) :
    room k u m := by
  by_cases zero : n = 0
  · have mz : m = 0 := by omega
    simp [room, mz]
  apply Nat.le_of_mul_le_mul_right _ (Nat.pos_of_ne_zero zero)
  calc
    k * m * n = k * n * m := by rw [mul_right_comm]
    _ ≤ (∑ i, min n (u i)) * m := Nat.mul_le_mul_right _ h
    _ ≤ (∑ i, min m (u i)) * n := by
      rw [sum_mul, sum_mul]
      apply sum_le_sum
      intro i _
      rcases le_total m (u i) with small | big
      · rw [min_eq_left small, mul_comm m]
        exact Nat.mul_le_mul_right _ (min_le_left _ _)
      · rw [min_eq_right big, min_eq_right (big.trans le)]
        exact Nat.mul_le_mul_left _ le


/-- One can omit any j < k children and require k - j hits from the rest.
    Conversely the omitted set of all capacities at least m suffices, unless
    those children already cover k hits per person. -/
theorem cuts [DecidableEq I] {k m : ℕ} {u : I → ℕ} :
    room k u m ↔ ∀ s : Finset I, #s < k → (k - #s) * m ≤ ∑ i ∈ univ \ s, u i := by
  classical
  let slots := fun i => min m (u i)
  have split (s : Finset I) :
      (∑ i ∈ univ \ s, slots i) + (∑ i ∈ s, slots i) = ∑ i, slots i :=
    sum_sdiff (subset_univ _)
  constructor
  · intro good s _
    change k * m ≤ ∑ i, slots i at good
    have left : (∑ i ∈ univ \ s, slots i) ≤ ∑ i ∈ univ \ s, u i :=
      sum_le_sum (fun i _ => min_le_right _ _)
    have right : (∑ i ∈ s, slots i) ≤ #s * m := by
      simpa using sum_le_card_nsmul s slots m (fun i _ => min_le_left _ _)
    rw [← split s] at good
    rw [Nat.sub_mul]
    omega
  · intro h
    let s := univ.filter fun i => m ≤ u i
    have full : (∑ i ∈ s, slots i) = #s * m := by
      calc
        _ = ∑ _i ∈ s, m :=
          sum_congr rfl (fun i hi => min_eq_left (mem_filter.mp hi).2)
        _ = _ := by simp
    have rest : (∑ i ∈ univ \ s, slots i) = ∑ i ∈ univ \ s, u i := by
      refine sum_congr rfl (fun i hi => min_eq_right ?_)
      exact le_of_not_ge (fun g => (mem_sdiff.mp hi).2 (mem_filter.mpr ⟨mem_univ i, g⟩))
    change k * m ≤ ∑ i, slots i
    rw [← split s, full, rest]
    rcases lt_or_ge #s k with few | many
    · specialize h s few
      rw [Nat.sub_mul] at h
      omega
    · exact (Nat.mul_le_mul_right _ many).trans (Nat.le_add_left _ _)

private theorem nonempty (n k : ℕ) (u : I → ℕ) :
    ((range (n + 1)).filter (room k u)).Nonempty :=
  ⟨0, by simp [room]⟩

def last (n k : ℕ) (u : I → ℕ) : ℕ :=
  ((range (n + 1)).filter (room k u)).max' (nonempty n k u)

theorem last_iff {n k m : ℕ} (u : I → ℕ) :
    m ≤ last n k u ↔ m ≤ n ∧ room k u m := by
  constructor
  · intro h
    obtain ⟨mem, good⟩ := mem_filter.mp (max'_mem _ (nonempty n k u))
    exact ⟨h.trans (Nat.le_of_lt_succ (mem_range.mp mem)), smaller good h⟩
  · rintro ⟨le, good⟩
    exact le_max' _ m (mem_filter.mpr ⟨mem_range.mpr (Nat.lt_succ_of_le le), good⟩)

/-- The output has the same form as each input. This is the induction step
    for nesting thresholds. Each child may use its own assignment. -/
theorem gate_range {child : I → Finset P → Prop} {lo hi : I → ℕ}
    (ranges : ∀ i t, child i t ↔ lo i ≤ #t ∧ #t ≤ hi i)
    (order : ∀ i, lo i ≤ hi i) (bound : ∀ i, hi i ≤ Fintype.card P)
    (k : ℕ) (valid : 1 ≤ k ∧ k ≤ Fintype.card I) (s : Finset P) :
    gate k child s ↔
        Fintype.card P - last (Fintype.card P) (Fintype.card I + 1 - k)
          (fun i => Fintype.card P - lo i) ≤ #s ∧
        #s ≤ last (Fintype.card P) k hi := by
  have flip : ∀ a b c : ℕ, a - b ≤ c ↔ a - c ≤ b := by omega
  rw [gate_iff ranges order bound k valid s, flip _ _ (#s), last_iff, last_iff]
  exact ⟨fun h => ⟨⟨Nat.sub_le _ _, h.2⟩, card_le_univ s, h.1⟩,
         fun h => ⟨h.2.2, h.1.2⟩⟩

/-- A proposed upper endpoint can be checked with at most two substitutions. -/
theorem stop {n k m : ℕ} {u : I → ℕ} (fits : m ≤ n) (yes : room k u m)
    (no : m = n ∨ ¬ room k u (m + 1)) : last n k u = m := by
  apply le_antisymm _ ((last_iff u).mpr ⟨fits, yes⟩)
  have h := (last_iff (n := n) (k := k) u).mp (le_refl (last n k u))
  rcases no with rfl | next
  · exact h.1
  · exact le_of_not_gt (fun lt => next (smaller h.2 lt))

/-! A finite instance. Each category has two separate response sets.
    A person needs both responses for the category to count. -/
namespace Table23

def counts : Fin 4 → Fin 2 → ℕ := ![![69, 27], ![69, 30], ![67, 23], ![69, 27]]
def paired (i : Fin 4) : Finset (Fin 73) → Prop :=
  gate 2 (fun j : Fin 2 => fun t => #t = counts i j)

def lo : Fin 4 → ℕ := ![23, 26, 17, 23]
def hi : Fin 4 → ℕ := ![27, 30, 23, 27]

theorem pair_range (i : Fin 4) (s : Finset (Fin 73)) :
    paired i s ↔ lo i ≤ #s ∧ #s ≤ hi i := by
  have ranges : ∀ (j : Fin 2) (t : Finset (Fin 73)),
      #t = counts i j ↔ counts i j ≤ #t ∧ #t ≤ counts i j := by
    intro j t
    omega
  have bound : ∀ r j, counts r j ≤ Fintype.card (Fin 73) := by decide
  have top : ∀ r, hi r ≤ 73 ∧ room 2 (counts r) (hi r) ∧
      ¬room 2 (counts r) (hi r + 1) := by decide
  have bot : ∀ r, room 1 (fun j => 73 - counts r j) (73 - lo r) ∧
      ¬room 1 (fun j => 73 - counts r j) (73 - lo r + 1) := by decide
  have small : ∀ r, lo r ≤ 73 := by decide
  unfold paired
  rw [gate_range ranges (fun j => le_refl _) (bound i) 2 (by decide) s]
  simp only [Fintype.card_fin, show 2 + 1 - 2 = 1 by decide]
  rw [stop (top i).1 (top i).2.1 (.inr (top i).2.2),
      stop (Nat.sub_le 73 (lo i)) (bot i).1 (.inr (bot i).2),
      Nat.sub_sub_self (small i)]

def lower : Fin 4 → ℕ := ![26, 6, 0, 0]
def upper : Fin 4 → ℕ := ![73, 53, 35, 23]

/-- For one through four categories, a specified set of people can meet
    the threshold exactly when its size lies in the indicated interval. -/
theorem categories (k : Fin 4) (s : Finset (Fin 73)) :
    gate (k.val + 1) paired s ↔ lower k ≤ #s ∧ #s ≤ upper k := by
  have top : ∀ r : Fin 4, upper r ≤ 73 ∧ room (r.val + 1) hi (upper r) ∧
      (upper r = 73 ∨ ¬room (r.val + 1) hi (upper r + 1)) := by decide
  have bot : ∀ r : Fin 4, room (4 + 1 - (r.val + 1)) (fun i => 73 - lo i) (73 - lower r) ∧
      (73 - lower r = 73 ∨
        ¬room (4 + 1 - (r.val + 1)) (fun i => 73 - lo i) (73 - lower r + 1)) := by decide
  have small : ∀ r, lower r ≤ 73 := by decide
  rw [gate_range pair_range (by decide) (by decide) _ (by simp; omega) s]
  simp only [Fintype.card_fin]
  rw [stop (top k).1 (top k).2.1 (top k).2.2,
      stop (Nat.sub_le 73 (lower k)) (bot k).1 (bot k).2,
      Nat.sub_sub_self (small k)]

end Table23
end Response

#print axioms Response.cuts
#print axioms Response.gate_range
#print axioms Response.Table23.categories
