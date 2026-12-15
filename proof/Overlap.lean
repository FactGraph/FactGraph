import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Combinatorics.Hall.Finite
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith

/-!
Tight bounds on the number of people hitting every column while missing
at least one cell in each row, when only the individual cell counts are known.
-/

open Finset Function

namespace Overlap

section Colouring

variable {X Y : Type} [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]

omit [DecidableEq X] in
/-- Match every left vertex once using a positive entry in its row. -/
private theorem matching {k : ℕ} (a : X → Y → ℕ)
    (rows : ∀ x, ∑ y, a x y = k + 1) (cols : ∀ y, ∑ x, a x y ≤ k + 1) :
    ∃ f : X → Y, Injective f ∧ ∀ x, 0 < a x (f x) := by
  let edges (x : X) := univ.filter fun y => 0 < a x y
  suffices ∀ s, #s ≤ #(s.biUnion edges) by
    obtain ⟨f, hf, h⟩ := (all_card_le_biUnion_card_iff_existsInjective' edges).mp this
    exact ⟨f, hf, fun x => (mem_filter.mp (h x)).2⟩
  intro s
  apply Nat.le_of_mul_le_mul_right _ (Nat.succ_pos k)
  calc
    _ = ∑ x ∈ s, ∑ y, a x y := by simp [rows]
    _ = ∑ y ∈ s.biUnion edges, ∑ x ∈ s, a x y := by
      rw [sum_comm]
      symm
      apply sum_subset (subset_univ _)
      intro y _ hy
      apply sum_eq_zero
      intro x hx
      exact Nat.eq_zero_of_not_pos fun h =>
        hy (mem_biUnion.mpr ⟨x, hx, mem_filter.mpr ⟨mem_univ y, h⟩⟩)
    _ ≤ ∑ _y ∈ s.biUnion edges, (k + 1) := by
      apply sum_le_sum
      intro y _
      exact le_trans (sum_le_sum_of_subset (subset_univ s)) (cols y)
    _ = _ := by simp

/-- A regular bipartite multigraph splits into perfect matchings. -/
private theorem regular (k : ℕ) (a : X → X → ℕ)
    (rows : ∀ x, ∑ y, a x y = k) (cols : ∀ y, ∑ x, a x y = k) :
    ∃ f : Fin k → X → X, (∀ p, Injective (f p)) ∧
      ∀ x y, ∑ p, (if f p x = y then 1 else 0 : ℕ) ≤ a x y := by
  induction k generalizing a with
  | zero => exact ⟨Fin.elim0, fun i => Fin.elim0 i, by simp⟩
  | succ k ih =>
    obtain ⟨g, inj, pos⟩ := matching a rows (fun y => (cols y).le)
    let b (x y : X) := a x y - if g x = y then 1 else 0
    have recover (x y : X) : b x y + (if g x = y then 1 else 0) = a x y := by
      apply Nat.sub_add_cancel
      split_ifs with h
      · rw [← h]
        exact pos x
      · exact Nat.zero_le _
    have br (x : X) : ∑ y, b x y = k := by
      have h := rows x
      simp_rw [← recover x, sum_add_distrib] at h
      simpa using h
    have bc (y : X) : ∑ x, b x y = k := by
      obtain ⟨z, rfl⟩ := Finite.surjective_of_injective inj y
      have h := cols (g z)
      simp_rw [← recover, sum_add_distrib] at h
      simpa [inj.eq_iff] using h
    obtain ⟨f, distinct, budget⟩ := ih b br bc
    let next : Fin (k+1) → X → X := Fin.cons g f
    refine ⟨next, ?_, ?_⟩
    · intro p
      cases p using Fin.cases with
      | zero => exact inj
      | succ i => simpa [next] using distinct i
    · intro x y
      rw [Fin.sum_univ_succ]
      simp only [next, Fin.cons_zero, Fin.cons_succ]
      rw [add_comm, ← recover x y]
      exact Nat.add_le_add_right (budget x y) _

/-- Add the transpose and complete the spare capacity on the diagonal.
Each colour is a person assigned a distinct cell for every requirement. -/
private theorem colour (k : ℕ) (a : X → Y → ℕ) (rows : ∀ x, ∑ y, a x y = k)
    (cols : ∀ y, ∑ x, a x y ≤ k) :
    ∃ f : Fin k → X → Y, (∀ p, Injective (f p)) ∧
      ∀ x y, ∑ p, (if f p x = y then 1 else 0 : ℕ) ≤ a x y := by
  let b : X ⊕ Y → X ⊕ Y → ℕ
    | .inl _, .inl _ => 0
    | .inl x, .inr y | .inr y, .inl x => a x y
    | .inr y, .inr z => if y = z then k - ∑ x, a x y else 0
  have br (v) : ∑ w, b v w = k := by
    rw [Fintype.sum_sum_type]
    cases v with
    | inl x => simp [b, rows]
    | inr y => simpa [b] using Nat.add_sub_of_le (cols y)
  have bc (v) : ∑ w, b w v = k := by
    rw [Fintype.sum_sum_type]
    cases v with
    | inl x => simp [b, rows]
    | inr y => simpa [b] using Nat.add_sub_of_le (cols y)
  obtain ⟨g, inj, budget⟩ := regular k b br bc
  have h (p : Fin k) (x : X) : ∃ y : Y, g p (.inl x) = .inr y := by
    cases e : g p (.inl x) with
    | inr y => exact ⟨y, rfl⟩
    | inl z =>
      have claim := budget (.inl x) (.inl z)
      have o := single_le_sum (f := fun q => if g q (.inl x) = Sum.inl z then 1 else 0)
        (fun _ _ => Nat.zero_le _) (mem_univ p)
      have := le_trans o claim
      simp [b, e] at this
  choose f hf using h
  refine ⟨f, ?_, ?_⟩
  · intro p x z hxz
    exact Sum.inl.inj (inj p (show g p (.inl x) = g p (.inl z) by rw [hf, hf, hxz]))
  · intro x y
    simpa only [hf, Sum.inr.injEq, b] using budget (.inl x) (.inr y)

end Colouring

section Reservations

variable {X Y : Type} [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]

/-- Give each requirement a menu of tickets at each cell. All requirements
can reserve k distinct tickets if each subfamily has a large enough union.
We then colour them to keep even different tickets at one cell apart. -/
private theorem reserve (k : ℕ) (t : X → Y → Finset (Fin k))
    (covers : ∀ s : Finset X, #s * k ≤ ∑ y, #(s.biUnion fun x => t x y)) :
    ∃ f : Fin k → X → Y, (∀ p, Injective (f p)) ∧
      ∀ x y, ∑ p, (if f p x = y then 1 else 0 : ℕ) ≤ #(t x y) := by
  let offers (i : X × Fin k) := univ.filter fun v : Y × Fin k => v.2 ∈ t i.1 v.1
  have hall (s : Finset (X × Fin k)) : #s ≤ #(s.biUnion offers) := by
    let parents := s.image Prod.fst
    calc
      _ ≤ #(parents ×ˢ (univ : Finset (Fin k))) := by
        apply card_le_card
        intro v hv
        exact mem_product.mpr ⟨mem_image_of_mem Prod.fst hv, mem_univ _⟩
      _ = #parents * k := by simp
      _ ≤ _ := covers parents
      _ = #(s.biUnion offers) := by
        have he : s.biUnion offers = univ.filter fun v : Y × Fin k =>
            v.2 ∈ parents.biUnion (fun x => t x v.1) := by
          ext v
          simp [parents, offers]
        rw [he, card_filter, Fintype.sum_prod_type]
        apply sum_congr rfl
        intro y _
        rw [← card_filter]
        congr 1
        ext i
        simp
  obtain ⟨g, inj, valid⟩ := (all_card_le_biUnion_card_iff_existsInjective' offers).mp hall
  let f (x : X) (p : Fin k) := (g (x, p)).1
  let a (x : X) (y : Y) := ∑ p, (if f x p = y then 1 else 0 : ℕ)
  have rows (x) : ∑ y, a x y = k := by
    unfold a
    rw [sum_comm]
    simp
  have cols (y) : ∑ x, a x y ≤ k := by
    let s := univ.filter fun i : X × Fin k => (g i).1 = y
    have bound : #s ≤ #({y} ×ˢ (univ : Finset (Fin k))) := by
      apply card_le_card_of_injOn g _ inj.injOn
      intro i hi
      exact mem_product.mpr ⟨mem_singleton.mpr (mem_filter.mp hi).2, mem_univ _⟩
    unfold s at bound
    rw [card_filter, Fintype.sum_prod_type, card_product, card_singleton, card_univ, Fintype.card_fin, one_mul] at bound
    exact bound
  obtain ⟨h, unique, load⟩ := colour k a rows cols
  refine ⟨h, unique, ?_⟩
  intro x y
  refine (load x y).trans ?_
  unfold a
  rw [← card_filter]
  apply card_le_card_of_injOn (fun p => (g (x, p)).2)
  · intro p hp
    simp only [mem_coe, mem_filter, mem_univ, true_and] at hp
    rw [← hp]
    exact (mem_filter.mp (valid (x, p))).2
  · intro p hp q hq he
    simp only [mem_coe, mem_filter, mem_univ, true_and] at hp hq
    have same : (g (x, p)).1 = (g (x, q)).1 := hp.trans hq.symm
    exact (Prod.mk.inj (inj (Prod.ext same he))).2

end Reservations

section Cuts

variable {X Y : Type} [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]

/-- In every row there must be room for k misses covered elsewhere in their
columns. Apply this again with rows and columns exchanged and hits flipped. -/
def Room (p q : X → Y → ℕ) (k : ℕ) : Prop :=
  ∀ i, k ≤ ∑ j, min (p i j) (∑ h ∈ univ.erase i, q h j)

omit [DecidableEq X] [Fintype X] in
private theorem truncate {k : ℕ} {f : X → ℕ} (s : Finset X) (h : k ≤ ∑ x ∈ s, f x) :
    k ≤ ∑ x ∈ s, min k (f x) := by
  by_cases ht : ∃ x ∈ s, k ≤ f x
  · obtain ⟨x, hx, hs⟩ := ht
    exact (min_eq_left hs).symm.le.trans (single_le_sum (f := fun i => min k (f i)) (fun _ _ => Nat.zero_le _) hx)
  · have eq (x) (hx : x ∈ s) : min k (f x) = f x :=
      min_eq_right (le_of_not_ge (fun e => ht ⟨x, hx, e⟩))
    rw [sum_congr rfl eq]
    exact h

omit [DecidableEq Y] in
private theorem lines {p q w : X → Y → ℕ} {k : ℕ} (h : Room p q k) (s : Finset X)
    (paid : ∀ i ∈ s, ∀ j, min k (p i j) ≤ w i j) :
    #s * k ≤ ∑ i, ∑ j, w i j := by
  calc
    _ = ∑ _i ∈ s, k := by simp
    _ ≤ ∑ i ∈ s, ∑ j, w i j := by
      apply sum_le_sum
      intro i hi
      apply (truncate univ (h i)).trans
      apply sum_le_sum
      exact fun j _ => le_trans (min_le_min_left k (min_le_left _ _)) (paid i hi j)
    _ ≤ _ := sum_le_sum_of_subset (subset_univ s)

/-- Charge one row together with any number of columns. Each selected column
pays k for the shared cell. The remaining charges pay at least k in total. -/
private theorem star {p q w : X → Y → ℕ} {k : ℕ} (h : Room p q k)
    (i : X) (t : Finset Y)
    (left : ∀ j, min k (p i j) ≤ w i j)
    (right : ∀ a, ∀ j ∈ t, min k (q a j) ≤ w a j)
    (both : ∀ j ∈ t, k ≤ w i j) :
    (1 + #t) * k ≤ ∑ a, ∑ j, w a j := by
  let b (j : Y) := min (p i j) (∑ a ∈ univ.erase i, q a j)
  have extra : k ≤ ∑ j, min k (b j) := truncate univ (h i)
  have each (j) : min k (b j) + (if j ∈ t then k else 0) ≤ ∑ a, w a j := by
    by_cases hj : j ∈ t
    · rw [if_pos hj, ← sum_erase_add _ (fun a => w a j) (mem_univ i)]
      apply Nat.add_le_add _ (both j hj)
      apply (truncate (univ.erase i) (f := fun a => q a j)
        (le_trans (min_le_right k (b j)) (min_le_right _ _))).trans
      exact sum_le_sum fun a _ => le_trans
        (min_le_min_right (q a j) (min_le_left k (b j))) (right a j hj)
    · rw [if_neg hj, add_zero]
      exact le_trans (le_trans (min_le_min_left k (min_le_left _ _)) (left j))
        (single_le_sum (f := fun a => w a j) (fun _ _ => Nat.zero_le _) (mem_univ i))
  have total := sum_le_sum (s := univ) (fun j _ => each j)
  rw [sum_add_distrib, ← sum_filter, filter_mem_eq_inter, univ_inter] at total
  rw [sum_comm]
  rw [add_mul, one_mul]
  exact le_trans (Nat.add_le_add extra (by simp)) total

/-- These stars suffice for every cut. Two or more rows against two or more
columns have enough shared cells just by counting the rectangle. -/
private theorem all_cuts {p q w : X → Y → ℕ} {k : ℕ} (h : Room p q k)
    (g : Room (fun j i => q i j) (fun j i => p i j) k)
    (s : Finset X) (t : Finset Y)
    (left : ∀ i ∈ s, ∀ j, min k (p i j) ≤ w i j)
    (right : ∀ i, ∀ j ∈ t, min k (q i j) ≤ w i j)
    (both : ∀ i ∈ s, ∀ j ∈ t, k ≤ w i j) :
    (#s + #t) * k ≤ ∑ i, ∑ j, w i j := by
  by_cases ht : #t = 0
  · rw [ht, add_zero]
    exact lines h s left
  by_cases hs : #s = 0
  · rw [hs, zero_add, sum_comm]
    exact lines (w := fun j i => w i j) g t fun j hj i => right i j hj
  by_cases es : #s = 1
  · obtain ⟨i, hi⟩ := card_eq_one.mp es
    have sm : i ∈ s := hi.symm ▸ mem_singleton_self _
    rw [es]
    exact star h i t (left i sm) right (both i sm)
  by_cases et : #t = 1
  · obtain ⟨j, hj⟩ := card_eq_one.mp et
    have tm : j ∈ t := hj.symm ▸ mem_singleton_self _
    rw [et, add_comm, sum_comm]
    exact star (w := fun j i => w i j) g j s (fun i => right i j tm)
      (fun j' i hi => left i hi j') (fun i hi => both i hi j tm)
  have room : #s + #t ≤ #s * #t := by
    have u : 2 ≤ #s := by omega
    have v : 2 ≤ #t := by omega
    nlinarith
  calc
    _ ≤ #s * #t * k := Nat.mul_le_mul_right k room
    _ = ∑ _i ∈ s, ∑ _j ∈ t, k := by simp [Nat.mul_assoc]
    _ ≤ ∑ i ∈ s, ∑ j ∈ t, w i j := by
      exact sum_le_sum fun i hi => sum_le_sum fun j hj => both i hi j hj
    _ ≤ ∑ i ∈ s, ∑ j, w i j := sum_le_sum fun _ _ => sum_le_sum_of_subset (subset_univ t)
    _ ≤ _ := sum_le_sum_of_subset (subset_univ s)

end Cuts

section Tickets

private def early (k x : ℕ) := univ.filter fun p : Fin k => p.val < x

private theorem early_card (k x : ℕ) : #(early k x) = min k x := by
  have h : (early k x).image Fin.val = range (min k x) := by
    ext n
    simp only [early, mem_image, mem_filter, mem_univ, true_and, mem_range, lt_min_iff]
    constructor
    · rintro ⟨p, hp, rfl⟩
      exact ⟨p.isLt, hp⟩
    · rintro ⟨hk, hx⟩
      exact ⟨⟨n, hk⟩, hx, rfl⟩
  rw [← card_image_of_injective _ Fin.val_injective, h, card_range]

private def late (k x : ℕ) := (early k x).image Fin.rev

private theorem late_card (k x : ℕ) : #(late k x) = min k x := by
  have inj : Injective (@Fin.rev k) := Fin.revPerm.injective
  rw [late, card_image_of_injective _ inj, early_card]

private theorem entire {k x y : ℕ} (h : k ≤ x + y) : early k x ∪ late k y = univ := by
  apply eq_univ_of_forall
  intro p
  by_cases hp : p.val < x
  · exact mem_union_left _ (mem_filter.mpr ⟨mem_univ _, hp⟩)
  · apply mem_union_right
    exact mem_image.mpr ⟨p.rev, mem_filter.mpr ⟨mem_univ _, by rw [Fin.val_rev]; omega⟩,
      Fin.rev_rev p⟩

variable {X Y : Type} [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]

/-- A cell has k tickets. Rows claim the first tickets for misses, columns
the last for hits. If both are selected they can use the whole cell. -/
private def tickets (k : ℕ) (p q : X → Y → ℕ) : X ⊕ Y → X × Y → Finset (Fin k)
  | .inl i, (a,b) => if a = i then early k (p i b) else ∅
  | .inr j, (a,b) => if b = j then late k (q a j) else ∅

private theorem distribute {p q : X → Y → ℕ} {k : ℕ}
    (h : Room p q k) (g : Room (fun j i => q i j) (fun j i => p i j) k)
    (total : ∀ i j, k ≤ p i j + q i j) :
    ∃ f : Fin k → X ⊕ Y → X × Y, (∀ z, Injective (f z)) ∧
      ∀ v e, ∑ z, (if f z v = e then 1 else 0 : ℕ) ≤ #(tickets k p q v e) := by
  apply reserve
  intro s
  let choices (i : X) (j : Y) := s.biUnion fun v => tickets k p q v (i,j)
  have left (i) (hi : i ∈ s.toLeft) (j) : early k (p i j) ⊆ choices i j := by
    have a := subset_biUnion_of_mem (fun v => tickets k p q v (i,j)) (mem_toLeft.mp hi)
    simpa [choices, tickets] using a
  have right (i j) (hj : j ∈ s.toRight) : late k (q i j) ⊆ choices i j := by
    have a := subset_biUnion_of_mem (fun v => tickets k p q v (i,j)) (mem_toRight.mp hj)
    simpa [choices, tickets] using a
  rw [Fintype.sum_prod_type, ← card_toLeft_add_card_toRight (u := s)]
  apply all_cuts (w := fun i j => #(choices i j)) h g
  · intro i hi j
    rw [← early_card]
    exact card_le_card (left i hi j)
  · intro i j hj
    rw [← late_card]
    exact card_le_card (right i j hj)
  · intro i hi j hj
    have u := union_subset (left i hi j) (right i j hj)
    rw [entire (total i j)] at u
    simpa using card_le_card u

end Tickets

section Assignment

/-- Each chosen person has a miss in every row and a hit in every column. -/
def Extra {X Y P : Type} (cells : X → Y → Finset P) (z : P) : Prop :=
  (∀ i, ∃ j, z ∉ cells i j) ∧ (∀ j, ∃ i, z ∈ cells i j)

/-- Hitting at least k is certified by k people with that property. The
other people can be assigned arbitrarily subject to the same marginals. -/
def Attain {X Y : Type} (n : ℕ) (a : X → Y → ℕ) (k : ℕ) : Prop :=
  ∃ (cells : X → Y → Finset (Fin n)) (group : Finset (Fin n)),
    (∀ i j, #(cells i j) = a i j) ∧ #group = k ∧ ∀ z ∈ group, Extra cells z

variable {X Y : Type} [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]

private theorem complete {P : Type} [Fintype P] [DecidableEq P]
    (yes no : Finset P) (hit : ℕ) (size : hit ≤ Fintype.card P)
    (lo : #yes ≤ hit) (hi : #no ≤ Fintype.card P - hit) (apart : Disjoint yes no) :
    ∃ cell : Finset P, #cell = hit ∧ yes ⊆ cell ∧ cell ⊆ noᶜ := by
  have whole : hit ≤ #noᶜ := by rw [card_compl]; omega
  have sub : yes ⊆ noᶜ := fun _ h => mem_compl.mpr (disjoint_left.mp apart h)
  obtain ⟨s, a, b, c⟩ := exists_subsuperset_card_eq sub lo whole
  exact ⟨s, c, a, b⟩

/-- If all the numerical bounds hold, k people can simultaneously satisfy
the rule while the full population realises the exact cell counts. -/
theorem construct {n k : ℕ} (a : X → Y → ℕ) (fits : ∀ i j, a i j ≤ n)
    (size : k ≤ n) (rows : Room (fun i j => n - a i j) a k)
    (cols : Room (fun j i => a i j) (fun j i => n - a i j) k) :
    Attain n a k := by
  let p (i j) := n - a i j
  have total (i j) : k ≤ p i j + a i j := by
    simpa [p, Nat.sub_add_cancel (fits i j)] using size
  obtain ⟨f, inj, budget⟩ := distribute rows cols total
  let send := Fin.castLE size
  let taken (v : X ⊕ Y) (e : X × Y) := (univ.filter fun z => f z v = e).image send
  have under (v e) : #(taken v e) ≤ #(tickets k p a v e) := by
    apply card_image_le.trans
    rw [card_filter]
    exact budget v e
  have used (z : Fin k) (v) : send z ∈ taken v (f z v) :=
    mem_image.mpr ⟨z, mem_filter.mpr ⟨mem_univ _, rfl⟩, rfl⟩
  have valid (z : Fin k) (v) : 0 < #(tickets k p a v (f z v)) :=
    lt_of_lt_of_le (card_pos.mpr ⟨_, used z v⟩) (under v _)
  have make (i j) : ∃ cell : Finset (Fin n), #cell = a i j ∧
      taken (.inr j) (i,j) ⊆ cell ∧ cell ⊆ (taken (.inl i) (i,j))ᶜ := by
    apply complete _ _ _ (by simpa using fits i j)
    · have h := under (.inr j) (i,j)
      simp only [tickets, if_true, late_card] at h
      exact h.trans (min_le_right _ _)
    · have h := under (.inl i) (i,j)
      simp only [tickets, if_true, early_card, p] at h
      rw [Fintype.card_fin]
      exact h.trans (min_le_right _ _)
    · apply disjoint_left.mpr
      intro z hz hm
      obtain ⟨u, hu, rfl⟩ := mem_image.mp hz
      obtain ⟨v, hv, same⟩ := mem_image.mp hm
      have ev : v = u := Fin.castLE_injective size same
      subst v
      have bad : (Sum.inr j : X ⊕ Y) = Sum.inl i :=
        inj u ((mem_filter.mp hu).2.trans (mem_filter.mp hv).2.symm)
      cases bad
  choose cells counts yes no using make
  refine ⟨cells, univ.image send, counts, ?_, ?_⟩
  · rw [card_image_of_injective _ (Fin.castLE_injective size), card_univ, Fintype.card_fin]
  · intro z hz
    obtain ⟨u, _, rfl⟩ := mem_image.mp hz
    constructor
    · intro i
      generalize e : f u (.inl i) = cell
      obtain ⟨r, j⟩ := cell
      have m := valid u (.inl i)
      rw [e] at m
      have eq : r = i := by
        by_contra ne
        simp [tickets, ne] at m
      subst r
      have b := used u (.inl i)
      rw [e] at b
      exact ⟨j, fun hc => mem_compl.mp (no i j hc) b⟩
    · intro j
      generalize e : f u (.inr j) = cell
      obtain ⟨i, s⟩ := cell
      have m := valid u (.inr j)
      rw [e] at m
      have eq : s = j := by
        by_contra ne
        simp [tickets, ne] at m
      subst s
      have b := used u (.inr j)
      rw [e] at b
      exact ⟨i, yes i j b⟩

omit [DecidableEq Y] in
private theorem necessary {n : ℕ} (cells : X → Y → Finset (Fin n))
    (group : Finset (Fin n)) (good : ∀ z ∈ group, Extra cells z) :
    Room (fun i j => n - #(cells i j)) (fun i j => #(cells i j)) #group := by
  intro i
  let hits (j : Y) := (univ.erase i).biUnion fun h => cells h j
  let both (j : Y) := (cells i j)ᶜ ∩ hits j
  have cover : group ⊆ univ.biUnion both := by
    intro z hz
    obtain ⟨j, miss⟩ := (good z hz).1 i
    obtain ⟨h, hit⟩ := (good z hz).2 j
    have ne : h ≠ i := by rintro rfl; exact miss hit
    have covered : z ∈ hits j :=
      mem_biUnion.mpr ⟨h, mem_erase.mpr ⟨ne, mem_univ h⟩, hit⟩
    exact mem_biUnion.mpr ⟨j, mem_univ _, mem_inter.mpr ⟨mem_compl.mpr miss, covered⟩⟩
  apply (card_le_card cover).trans
  apply card_biUnion_le.trans
  apply sum_le_sum
  intro j _
  apply le_min
  · have le : #(both j) ≤ #(cells i j)ᶜ := card_le_card inter_subset_left
    simpa [card_compl] using le
  · have le : #(both j) ≤ #(hits j) := card_le_card inter_subset_right
    exact le.trans card_biUnion_le

/-- Exact upper endpoint. A table supports at least k extra people if and
only if k fits the population and every row and column bound. This does
not assert that exactly k is attainable. -/
theorem attainable_iff {n k : ℕ} (a : X → Y → ℕ) (fits : ∀ i j, a i j ≤ n) :
    Attain n a k ↔ k ≤ n ∧ Room (fun i j => n - a i j) a k ∧
      Room (fun j i => a i j) (fun j i => n - a i j) k := by
  constructor
  · rintro ⟨cells, group, sizes, rfl, good⟩
    refine ⟨by simpa using card_le_univ group, ?_, ?_⟩
    · simpa only [sizes] using necessary cells group good
    · let dual (j i) := (cells i j)ᶜ
      have flip (z) (hz : z ∈ group) : Extra dual z := by
        constructor
        · intro j
          obtain ⟨i, hit⟩ := (good z hz).2 j
          exact ⟨i, fun no => mem_compl.mp no hit⟩
        · intro i
          obtain ⟨j, miss⟩ := (good z hz).1 i
          exact ⟨j, mem_compl.mpr miss⟩
      simpa only [dual, card_compl, Fintype.card_fin, sizes, Nat.sub_sub_self (fits _ _)]
        using necessary dual group flip
  · rintro ⟨size, rows, cols⟩
    exact construct a fits size rows cols

end Assignment

section Margins

variable {X Y : Type} [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]

/-- Only the row and column sums matter for the maximum. No assumption
about the distribution of hits inside a row or a column is needed. -/
theorem margins_iff {n k : ℕ} (a : X → Y → ℕ) (fits : ∀ i j, a i j ≤ n) :
    Attain n a k ↔ k ≤ n ∧
      (∀ i, k + ∑ j, a i j ≤ ∑ j, min n (∑ h, a h j)) ∧
      (∀ j, k + ∑ i, ((∑ t, a i t) + n - Fintype.card Y * n) ≤ ∑ i, a i j) := by
  rw [attainable_iff a fits]
  apply and_congr_right
  intro _
  apply and_congr
  · apply forall_congr'
    intro i
    suffices (∑ j, min (n - a i j) (∑ h ∈ univ.erase i, a h j)) + (∑ j, a i j) =
        ∑ j, min n (∑ h, a h j) by rw [← this, Nat.add_le_add_iff_right]
    rw [← sum_add_distrib]
    apply sum_congr rfl
    intro j _
    have := fits i j
    have e := sum_erase_add _ (fun h => a h j) (mem_univ i)
    dsimp only at e
    omega
  · apply forall_congr'
    intro j
    suffices (∑ i, min (a i j) (∑ t ∈ univ.erase j, (n - a i t))) +
        (∑ i, ((∑ t, a i t) + n - Fintype.card Y * n)) = ∑ i, a i j by
      rw [← this, Nat.add_le_add_iff_right]
    rw [← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    have h : (∑ t ∈ univ.erase j, (n - a i t)) + (n - a i j) +
        (∑ t, a i t) = Fintype.card Y * n := by
      rw [sum_erase_add _ (fun t => n - a i t) (mem_univ j), ← sum_add_distrib]
      simp [Nat.sub_add_cancel (fits i _)]
    have := fits i j
    omega

theorem same_margins {n k : ℕ} (a b : X → Y → ℕ)
    (ha : ∀ i j, a i j ≤ n) (hb : ∀ i j, b i j ≤ n)
    (rows : ∀ i, ∑ j, a i j = ∑ j, b i j)
    (cols : ∀ j, ∑ i, a i j = ∑ i, b i j) :
    Attain n a k ↔ Attain n b k := by
  rw [margins_iff a ha, margins_iff b hb]
  simp_rw [rows, cols]

end Margins

section Minimum

/-- Assign a group of k people to mutually disjoint blocks of given capacities. -/
private theorem blocks {V : Type} [Fintype V] [DecidableEq V] (cap : V → ℕ) {n k : ℕ}
    (size : k ≤ n) (space : k ≤ ∑ v, cap v) :
    ∃ (group : Finset (Fin n)) (block : V → Finset (Fin n)),
      #group = k ∧ (∀ z ∈ group, ∃ v, z ∈ block v) ∧
      (∀ v, #(block v) ≤ cap v) ∧ (∀ x y, x ≠ y → Disjoint (block x) (block y)) := by
  have h : Fintype.card (Fin k) ≤ Fintype.card (Σ v, Fin (cap v)) := by
    simpa [Fintype.card_sigma] using space
  obtain ⟨f⟩ := Embedding.nonempty_of_card_le h
  let atV (v : V) := univ.filter fun t => (f t).1 = v
  let block (v : V) := (atV v).image (Fin.castLE size)
  refine ⟨univ.image (Fin.castLE size), block, ?_, ?_, ?_, ?_⟩
  · rw [card_image_of_injective _ (Fin.castLE_injective size), card_univ, Fintype.card_fin]
  · intro z hz
    obtain ⟨t, _, rfl⟩ := mem_image.mp hz
    exact ⟨(f t).1, mem_image.mpr ⟨t, mem_filter.mpr ⟨mem_univ _, rfl⟩, rfl⟩⟩
  · intro v
    let slots := ({v} : Finset V).sigma (fun x => (univ : Finset (Fin (cap x))))
    have fits : #(atV v) ≤ #slots := by
      apply card_le_card_of_injOn f _ f.injective.injOn
      intro t ht
      have he : (f t).1 = v := by simpa [atV] using ht
      simp [slots, he]
    have length : #slots = cap v := by simp [slots, card_sigma]
    exact card_image_le.trans (fits.trans length.le)
  · intro x y ne
    apply disjoint_left.mpr
    intro z hx hy
    obtain ⟨u, hu, rfl⟩ := mem_image.mp hx
    obtain ⟨v, hv, eq⟩ := mem_image.mp hy
    have same := Fin.castLE_injective size eq
    subst v
    have ex : (f u).1 = x := (mem_filter.mp hu).2
    have ey : (f u).1 = y := (mem_filter.mp hv).2
    exact ne (ex.symm.trans ey)

/-- At least k people can fall outside the extra group. -/
def Outside {X Y : Type} (n : ℕ) (a : X → Y → ℕ) (k : ℕ) : Prop :=
  ∃ (cells : X → Y → Finset (Fin n)) (group : Finset (Fin n)),
    (∀ i j, #(cells i j) = a i j) ∧ #group = k ∧ ∀ z ∈ group, ¬ Extra cells z

variable {X Y : Type} [Fintype X] [Fintype Y] [Nonempty X] [Nonempty Y]

/-- Add the maximum sizes of all full rows and all empty columns. -/
def allowance (n : ℕ) (a : X → Y → ℕ) : ℕ :=
  (∑ i, univ.inf' univ_nonempty (a i)) +
    ∑ j, univ.inf' univ_nonempty (fun i => n - a i j)

/-- Exact lower endpoint by counting the complement. -/
theorem outside_iff {n k : ℕ} (a : X → Y → ℕ) (fits : ∀ i j, a i j ≤ n) :
    Outside n a k ↔ k ≤ n ∧ k ≤ allowance n a := by
  classical
  constructor
  · rintro ⟨cells, group, sizes, rfl, bad⟩
    refine ⟨by simpa using card_le_univ group, ?_⟩
    let full (i : X) := univ.filter fun z => ∀ j, z ∈ cells i j
    let empty (j : Y) := univ.filter fun z => ∀ i, z ∉ cells i j
    have cover : group ⊆ univ.biUnion full ∪ univ.biUnion empty := by
      intro z hz
      by_contra outside
      apply bad z hz
      constructor
      · intro i
        by_contra! h
        exact outside (mem_union_left _ (mem_biUnion.mpr
          ⟨i, mem_univ _, mem_filter.mpr ⟨mem_univ _, h⟩⟩))
      · intro j
        by_contra! h
        exact outside (mem_union_right _ (mem_biUnion.mpr
          ⟨j, mem_univ _, mem_filter.mpr ⟨mem_univ _, h⟩⟩))
    refine (card_le_card cover).trans ((card_union_le _ _).trans ?_)
    apply Nat.add_le_add
    · apply card_biUnion_le.trans
      apply sum_le_sum
      intro i _
      apply le_inf'
      intro j _
      rw [← sizes]
      exact card_le_card fun _ h => (mem_filter.mp h).2 j
    · apply card_biUnion_le.trans
      apply sum_le_sum
      intro j _
      apply le_inf'
      intro i _
      have s : empty j ⊆ (cells i j)ᶜ :=
        fun _ h => mem_compl.mpr ((mem_filter.mp h).2 i)
      simpa [card_compl, sizes] using card_le_card s
  · rintro ⟨size, enough⟩
    let cap : X ⊕ Y → ℕ
      | .inl i => univ.inf' univ_nonempty (a i)
      | .inr j => univ.inf' univ_nonempty (fun i => n - a i j)
    have bound : k ≤ ∑ v, cap v := by
      rw [Fintype.sum_sum_type]
      exact enough
    obtain ⟨group, block, number, cover, limits, separate⟩ := blocks cap size bound
    have make (i j) : ∃ cell : Finset (Fin n), #cell = a i j ∧
        block (.inl i) ⊆ cell ∧ cell ⊆ (block (.inr j))ᶜ := by
      apply complete _ _ _ (by simpa using fits i j)
      · exact (limits (.inl i)).trans (inf'_le (a i) (mem_univ j))
      · rw [Fintype.card_fin]
        exact (limits (.inr j)).trans (inf'_le (fun r => n - a r j) (mem_univ i))
      · exact separate _ _ (by simp)
    choose cells counts yes no using make
    refine ⟨cells, group, counts, number, ?_⟩
    intro z hz ok
    obtain ⟨v, hv⟩ := cover z hz
    cases v with
    | inl i =>
      obtain ⟨j, miss⟩ := ok.1 i
      exact miss (yes i j hv)
    | inr j =>
      obtain ⟨i, hit⟩ := ok.2 j
      exact mem_compl.mp (no i j hit) hv

end Minimum

section Example

/-- Table 23, activation counts for the regions with footnote d.
The CSV test checks the order and four numerators in each row. -/
def marked (i : Fin 17) (j : Fin 4) : ℕ :=
  let data := [
    [4, 2, 3, 4],
    [1, 1, 3, 2],
    [6, 2, 3, 2],
    [5, 2, 4, 3],
    [17, 7, 10, 9],
    [9, 5, 3, 2],
    [13, 5, 9, 9],
    [21, 10, 14, 13],
    [11, 8, 12, 9],
    [6, 1, 2, 0],
    [3, 1, 0, 0],
    [5, 3, 5, 2],
    [9, 5, 3, 3],
    [5, 4, 3, 3],
    [7, 0, 0, 0],
    [17, 8, 2, 3],
    [9, 1, 1, 1]]
  (data.getD i.val []).getD j.val 0

def poleCount (j : Fin 4) : ℕ :=
  [69, 69, 67, 69].getD j.val 0

private theorem fits : ∀ i j, marked i j ≤ 73 := by decide

/-- The largest number requiring varying regions is 65 and the smallest is 0. -/
theorem endpoints :
    Attain 73 marked 65 ∧ ¬ Attain 73 marked 66 ∧ Outside 73 marked 73 := by
  rw [attainable_iff marked fits, attainable_iff marked fits, outside_iff marked fits]
  unfold Room allowance
  decide

/-- A participant has all four pole activations but misses at least one
category in each of the regions marked d. -/
def uncovered (pole : Fin 4 → Finset (Fin 73))
    (cells : Fin 17 → Fin 4 → Finset (Fin 73)) :=
  univ.filter fun z => (∀ j, z ∈ pole j) ∧ (∀ i, ∃ j, z ∉ cells i j)

private def quota : Fin 17 ⊕ Fin 4 → ℕ
  | .inl i => univ.inf' univ_nonempty (marked i)
  | .inr j => 73 - poleCount j

private theorem total_quota : ∑ v, quota v = 68 := by
  rw [Fintype.sum_sum_type]
  decide

/-- At least five people must satisfy this condition, at the printed counts. -/
theorem at_least_five (pole : Fin 4 → Finset (Fin 73))
    (cells : Fin 17 → Fin 4 → Finset (Fin 73))
    (p : ∀ j, #(pole j) = poleCount j) (a : ∀ i j, #(cells i j) = marked i j) :
    5 ≤ #(uncovered pole cells) := by
  let escapes : Fin 17 ⊕ Fin 4 → Finset (Fin 73)
    | .inl i => univ.filter fun z => ∀ j, z ∈ cells i j
    | .inr j => (pole j)ᶜ
  have le (v) : #(escapes v) ≤ quota v := by
    cases v with
    | inl i =>
      apply le_inf' univ_nonempty (marked i)
      intro j _
      rw [← a]
      exact card_le_card fun _ h => (mem_filter.mp h).2 j
    | inr j => simp [escapes, quota, card_compl, p]
  have sub : (uncovered pole cells)ᶜ ⊆ univ.biUnion escapes := by
    intro z hz
    by_contra out
    apply mem_compl.mp hz
    apply mem_filter.mpr
    refine ⟨mem_univ _, ?_, ?_⟩
    · intro j
      by_contra miss
      exact out (mem_biUnion.mpr ⟨.inr j, mem_univ _, mem_compl.mpr miss⟩)
    · intro i
      by_contra! full
      exact out (mem_biUnion.mpr ⟨.inl i, mem_univ _, mem_filter.mpr ⟨mem_univ _, full⟩⟩)
  have cap : #((uncovered pole cells)ᶜ) ≤ 68 :=
    (card_le_card sub).trans (card_biUnion_le.trans
      ((sum_le_sum fun v _ => le v).trans total_quota.le))
  rw [card_compl, Fintype.card_fin] at cap
  omega

/-- Five is attainable. Use disjoint blocks for missed pole categories
and complete rows in the other regions. -/
theorem five_attained :
    ∃ (pole : Fin 4 → Finset (Fin 73)) (cells : Fin 17 → Fin 4 → Finset (Fin 73)),
      (∀ j, #(pole j) = poleCount j) ∧ (∀ i j, #(cells i j) = marked i j) ∧
      #(uncovered pole cells) = 5 := by
  obtain ⟨group, block, number, cover, limits, _⟩ :=
    blocks quota (show 68 ≤ 73 by decide) total_quota.ge
  have make (i j) : ∃ cell : Finset (Fin 73), block (.inl i) ⊆ cell ∧
      #cell = marked i j :=
    exists_superset_card_eq ((limits (.inl i)).trans (inf'_le (marked i) (mem_univ j)))
      (by simpa using fits i j)
  have makePole (j) : ∃ cell : Finset (Fin 73),
      cell ⊆ (block (.inr j))ᶜ ∧ #cell = poleCount j := by
    apply exists_subset_card_eq
    have bound : #(block (.inr j)) ≤ 73 - poleCount j := limits _
    have possible : ∀ v : Fin 4, poleCount v ≤ 73 := by decide
    rw [card_compl, Fintype.card_fin]
    have := possible j
    omega
  choose cells full a using make
  choose pole miss p using makePole
  refine ⟨pole, cells, p, a, le_antisymm ?_ (at_least_five pole cells p a)⟩
  have sub : uncovered pole cells ⊆ groupᶜ := by
    intro z hz
    apply mem_compl.mpr
    intro h
    obtain ⟨v, hv⟩ := cover z h
    obtain ⟨allHits, someMiss⟩ := (mem_filter.mp hz).2
    cases v with
    | inl i =>
      obtain ⟨j, hj⟩ := someMiss i
      exact hj (full i j hv)
    | inr j => exact mem_compl.mp (miss j (allHits j)) hv
  exact (card_le_card sub).trans (by rw [card_compl, number, Fintype.card_fin])

/-- If the region can change between categories, the guarantee disappears.
Cover the eight people outside the selected 65 by the first two pole misses. -/
theorem varying_covers_all :
    ∃ (pole : Fin 4 → Finset (Fin 73)) (cells : Fin 17 → Fin 4 → Finset (Fin 73)),
      (∀ j, #(pole j) = poleCount j) ∧ (∀ i j, #(cells i j) = marked i j) ∧
      ∀ z, (∀ j, z ∈ pole j) → ∀ j, ∃ i, z ∈ cells i j := by
  obtain ⟨cells, group, a, number, good⟩ := endpoints.1
  have left : #groupᶜ = 8 := by rw [card_compl, Fintype.card_fin, number]
  obtain ⟨s, sub, four⟩ := exists_subset_card_eq (show 4 ≤ #groupᶜ by omega)
  let t := groupᶜ \ s
  have tfour : #t = 4 := by unfold t; rw [card_sdiff_of_subset sub, left, four]
  let pole (j : Fin 4) := if j = 1 then tᶜ else if j = 2 then early 73 67 else sᶜ
  refine ⟨pole, cells, ?_, a, ?_⟩
  · intro j
    have h : (if j = 1 then 69 else if j = 2 then 67 else 69) = poleCount j := by
      revert j
      decide
    unfold pole
    split_ifs with h1 h2 <;> simp_all only [card_compl, Fintype.card_fin,
      early_card, ↓reduceIte] <;> omega
  · intro z hits
    have hs : z ∈ sᶜ := hits 0
    have ht : z ∈ tᶜ := hits 1
    have member : z ∈ group := by
      by_contra outside
      exact mem_compl.mp ht (mem_sdiff.mpr ⟨mem_compl.mpr outside, mem_compl.mp hs⟩)
    exact (good z member).2

end Example

end Overlap

#print axioms Overlap.attainable_iff
#print axioms Overlap.margins_iff
#print axioms Overlap.same_margins
#print axioms Overlap.outside_iff
#print axioms Overlap.endpoints
#print axioms Overlap.at_least_five
#print axioms Overlap.five_attained
#print axioms Overlap.varying_covers_all
