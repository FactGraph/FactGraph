import Exchange

/-!
An unused order for each missing exchange, counted with bounded multiplicity.
-/

open Finset SmallCovers
open scoped Classical

noncomputable section
namespace Exchanges
variable {α ι : Type} [Fintype α] [DecidableEq α] [Fintype ι] {n b : ℕ}

def lastOrders (R T : Finset α) (v : α) : Finset (Order α) :=
  (orders R T).filter fun o => ∀ x ∈ T, o x ≤ o v

private theorem last_le {R T : Finset α} {a v : α} (ha : a ∈ T) (hv : v ∈ T) :
    (lastOrders R T a).card ≤ (lastOrders R T v).card := by
  let τ := Equiv.swap v a
  have keep : ∀ x ∈ T, τ x ∈ T := by
    intro x hx
    by_cases h : x = a
    · subst x; simpa [τ] using hv
    by_cases h' : x = v
    · subst x; simpa [τ] using ha
    rwa [show τ x = x from Equiv.swap_apply_of_ne_of_ne h' h]
  refine card_le_card_of_injOn (fun o => τ.trans o) ?_ ?_
  · intro o ho
    obtain ⟨h, last⟩ := mem_filter.mp ho
    refine mem_filter.mpr ⟨(order_mem R T _).mpr ?_, ?_⟩
    · intro x hx y hy no
      change o (τ x) < o (τ y)
      have h1 : y ≠ v := by rintro rfl; exact no hv
      have h2 : y ≠ a := by rintro rfl; exact no ha
      rw [show τ y = y from Equiv.swap_apply_of_ne_of_ne h1 h2]
      exact (order_mem R T o).mp h _ (keep x hx) y hy no
    · intro x hx
      change o (τ x) ≤ o (τ v)
      rw [show τ v = a from Equiv.swap_apply_left _ _]
      exact last _ (keep x hx)
  · intro p _ q _ eq
    apply Equiv.ext
    intro x
    obtain ⟨y, rfl⟩ := τ.surjective x
    exact congrArg (fun r : Order α => r y) eq

theorem last_bound {R T : Finset α} {v : α} (sub : T ⊆ R) (hv : v ∈ T) :
    Fintype.card (Order α) ≤ R.card.choose T.card * (T.card * (lastOrders R T v).card) := by
  apply (order_bound sub).trans
  apply Nat.mul_le_mul_left
  have cover : orders R T ⊆ T.biUnion (lastOrders R T) := by
    intro o ho
    obtain ⟨a, ha, h⟩ := exists_max_image T o ⟨v,hv⟩
    exact mem_biUnion.mpr ⟨a, ha, mem_filter.mpr ⟨ho, h⟩⟩
  apply (card_le_card cover).trans
  refine card_biUnion_le.trans ?_
  calc ∑ a ∈ T, (lastOrders R T a).card
    _ ≤ ∑ _ ∈ T, (lastOrders R T v).card := sum_le_sum fun _ ha => last_le ha hv
    _ = _ := by simp

namespace Family

variable (P : Family α ι n b) {i j : ι} {v w : α}

def wins (i : ι) := orders (P.S i) (P.B i)

/-- The last point v of B i arrives after exactly one intruder w from S i,
and no short side is complete before v. -/
def extra (i : ι) (v w : α) : Finset (Order α) :=
  univ.filter fun o =>
    (∀ x ∈ P.B i, o x ≤ o v) ∧ o w < o v ∧
    (∀ x ∈ P.S i, x ∉ P.B i → o x ≤ o v → x = w) ∧
    ∀ j, ∃ x ∈ P.B j, o v ≤ o x

/-- An upper bound on the number of coordinates involved in one extra event. -/
def width (n b : ℕ) := (1 + 2^b) * (n+b)

def price (n b : ℕ) := (width n b).choose (b+1) * (b+1)

theorem extra_bound (h : (v,w) ∈ P.gaps i) :
    Fintype.card (Order α) ≤ price n b * (P.extra i v w).card := by
  obtain ⟨hv, hw, out, gap⟩ := P.mem_gaps.mp h
  let D := replaceOne (P.B i) v w
  have dc : D.card = b := by
    have no : w ∉ (P.B i).erase v := fun hn => out (mem_of_mem_erase hn)
    rw [show D = insert w ((P.B i).erase v) from rfl,
      card_insert_of_notMem no, card_erase_add_one hv, P.size]
  have hm (j : ι) : ¬ P.B j ⊆ D := fun sub =>
    gap ⟨j, eq_of_subset_of_card_le sub (by rw [dc, P.size])⟩
  obtain ⟨F, dis, size, hit⟩ := P.blockers D hm
  rw [dc] at size
  let R := P.S i ∪ F
  have small : R.card ≤ width n b := by
    rw [width, add_mul, one_mul]
    exact (card_union_le _ _).trans (Nat.add_le_add (P.size_S i).2 size)
  let T := insert v D
  have same : T = insert w (P.B i) := by
    simp only [T, D, replaceOne, insert_comm v w, insert_erase hv]
  have vt : v ∈ T := mem_insert_self _ _
  have sub : T ⊆ R := by
    rw [same]
    exact (insert_subset hw (P.sub_B i)).trans subset_union_left
  have count : T.card = b+1 := by rw [same, card_insert_of_notMem out, P.size]
  have part : lastOrders R T v ⊆ P.extra i v w := by
    intro o ho
    obtain ⟨fst, last⟩ := mem_filter.mp ho
    have noEarly (x : α) (hx : x ∈ R) (le : o x ≤ o v) : x ∈ T := by
      by_contra no
      exact not_lt_of_ge le ((order_mem R T _).mp fst _ vt x hx no)
    refine mem_filter.mpr ⟨mem_univ _, ?_, ?_, ?_, ?_⟩
    · exact fun x hx => last _ (same.symm ▸ mem_insert_of_mem hx)
    · have ne : w ≠ v := by rintro rfl; exact out hv
      exact lt_of_le_of_ne (last _ (same.symm ▸ mem_insert_self _ _)) (o.injective.ne ne)
    · intro x hx no le
      have atT := noEarly x (mem_union_left _ hx) le
      rw [same] at atT
      exact (mem_insert.mp atT).resolve_right no
    · intro j
      obtain ⟨x, hx, hB⟩ := not_disjoint_iff.mp (hit j)
      refine ⟨x, hB, ?_⟩
      by_contra! ht
      have atT : x ∈ insert v D := noEarly x (mem_union_right _ hx) ht.le
      have eq := (mem_insert.mp atT).resolve_right (disjoint_left.mp dis hx)
      exact ht.ne (congrArg o eq)
  have low := last_bound sub vt
  rw [count, ← Nat.mul_assoc] at low
  exact low.trans (Nat.mul_le_mul (Nat.mul_le_mul_right _ (Nat.choose_le_choose _ small))
    (card_le_card part))

abbrev Ticket (α ι : Type) := Σ _ : ι, α × α

def tickets : Finset (Ticket α ι) := univ.sigma P.gaps

def assigned (t : Ticket α ι) := P.extra t.1 t.2.1 t.2.2

def marks (o : Order α) := P.tickets.filter fun t => o ∈ P.assigned t

variable {o : Order α} {t u : Ticket α ι}

theorem details (h : t ∈ P.marks o) :
    t.2.1 ∈ P.B t.1 ∧ t.2.2 ∈ P.S t.1 ∧ t.2.2 ∉ P.B t.1 ∧
    (∀ x ∈ P.B t.1, o x ≤ o t.2.1) ∧ o t.2.2 < o t.2.1 ∧
    (∀ x ∈ P.S t.1, x ∉ P.B t.1 → o x ≤ o t.2.1 → x = t.2.2) ∧
    ∀ j, ∃ x ∈ P.B j, o t.2.1 ≤ o x := by
  obtain ⟨mem, seen⟩ := mem_filter.mp h
  obtain ⟨h1,h2,h3,_⟩ := P.mem_gaps.mp (mem_sigma.mp mem).2
  exact ⟨h1,h2,h3,(mem_filter.mp seen).2⟩

/-- The displaced point is the first instant a short side is complete. -/
theorem same_last (ht : t ∈ P.marks o) (hu : u ∈ P.marks o) :
    t.2.1 = u.2.1 := by
  obtain ⟨_, _, _, le, _, _, all⟩ := P.details ht
  obtain ⟨_, _, _, le', _, _, all'⟩ := P.details hu
  obtain ⟨x,hx,h⟩ := all u.1
  obtain ⟨y,hy,h'⟩ := all' t.1
  exact o.injective (le_antisymm (h.trans (le' x hx)) (h'.trans (le y hy)))

theorem shared (ht : t ∈ P.marks o) (hu : u ∈ P.marks o)
    (ne : t.1 ≠ u.1) : t.2.2 ∈ (P.B u.1).erase u.2.1 := by
  obtain ⟨_, _, _, _, lt, only, _⟩ := P.details ht
  obtain ⟨_, _, _, le, _, _, _⟩ := P.details hu
  obtain ⟨x, hx, H, no⟩ := P.cross ne
  rw [P.same_last ht hu] at lt only
  exact mem_erase.mpr ⟨fun eq => lt.ne (congrArg o eq), only x H no (le x hx) ▸ hx⟩

/-- Distinct simultaneous tickets have distinct intruders. -/
theorem overlap (o : Order α) : (P.marks o).card ≤ b := by
  rcases eq_empty_or_nonempty (P.marks o) with h | ⟨t, ht⟩
  · simp [h]
  obtain ⟨hv, _, _, _, _, _, _⟩ := P.details ht
  let target := insert t.2.2 ((P.B t.1).erase t.2.1)
  have le : target.card ≤ b := (card_insert_le _ _).trans
    ((card_erase_add_one hv).trans (P.size t.1)).le
  have fixed {a c : Ticket α ι} (ha : a ∈ P.marks o) (hc : c ∈ P.marks o) (eq : a.1 = c.1) :
      a.2.2 = c.2.2 := by
    obtain ⟨_, hx, no, _, lt, _, _⟩ := P.details ha
    rw [eq] at hx no
    rw [P.same_last ha hc] at lt
    exact (P.details hc).2.2.2.2.2.1 _ hx no lt.le
  refine le_trans (card_le_card_of_injOn (fun a => a.2.2) ?_ ?_) le
  · intro a ha
    by_cases eq : a.1 = t.1
    · exact mem_insert.mpr (Or.inl (fixed ha ht eq))
    · exact mem_insert_of_mem (P.shared ha ht eq)
  · intro a ha c hc same
    change a.2.2 = c.2.2 at same
    have eq : a.1 = c.1 := by
      by_contra ne
      have inB := mem_of_mem_erase (P.shared ha hc ne)
      rw [same] at inB
      exact (P.details hc).2.2.1 inB
    exact Sigma.ext eq (heq_of_eq (Prod.ext (P.same_last ha hc) same))

theorem missed_win (ht : t ∈ P.marks o) (j : ι) : o ∉ P.wins j := by
  obtain ⟨h1, h2, h3, le, less, _, done⟩ := P.details ht
  intro win
  have early := (order_mem (P.S j) (P.B j) o).mp win
  by_cases eq : j = t.1
  · subst j
    exact (early _ h1 _ h2 h3).asymm less
  obtain ⟨x, hx, hs, no⟩ := P.cross eq
  obtain ⟨y, hy, late⟩ := done j
  exact (early _ hy _ hs no).not_ge ((le _ hx).trans late)

def taken := univ.biUnion P.wins

theorem total_wins : P.taken.card = ∑ i, (P.wins i).card := by
  apply card_biUnion
  intro i _ j _ ne
  obtain ⟨x, hx, h1, h2⟩ := P.cross ne
  obtain ⟨y, hy, h3, h4⟩ := P.cross ne.symm
  apply disjoint_left.mpr
  intro o ho ho'
  exact ((order_mem _ _ o).mp ho _ hy _ h1 h2).asymm
    ((order_mem _ _ o).mp ho' _ hx _ h3 h4)

theorem used_twice :
    (∑ t ∈ P.tickets, (P.assigned t).card) ≤
      (Fintype.card (Order α) - P.taken.card) * b := by
  have eq : (∑ t ∈ P.tickets, (P.assigned t).card) = ∑ o, (P.marks o).card := by
    calc
      _ = ∑ t ∈ P.tickets, ∑ o : Order α, if o ∈ P.assigned t then 1 else 0 := by
        simp
      _ = _ := by rw [sum_comm]; simp [marks]
  rw [eq]
  have bound (o : Order α) : (P.marks o).card ≤ if o ∈ P.taken then 0 else b := by
    split
    next h =>
      obtain ⟨j, _, win⟩ := mem_biUnion.mp h
      have emp : P.marks o = ∅ :=
        eq_empty_of_forall_notMem fun _ h => P.missed_win h j win
      simp [emp]
    next => exact P.overlap o
  refine (sum_le_sum (s := univ) fun o _ => bound o).trans ?_
  rw [show (∑ o, if o ∈ P.taken then 0 else b) =
      ∑ _o ∈ univ.filter (fun o => o ∉ P.taken), b by
        rw [sum_filter]
        simp]
  have h : univ.filter (fun o => o ∉ P.taken) = univ \ P.taken := by ext; simp
  rw [h, sum_const, card_sdiff_of_subset (subset_univ P.taken), card_univ, smul_eq_mul]

/-- The ordinary wins and the extra events together fit in the available orders. -/
theorem reserve :
    Fintype.card (Order α) * (∑ i, (P.gaps i).card) ≤
      price n b * ((Fintype.card (Order α) - P.taken.card) * b) := by
  have hc : P.tickets.card = ∑ i, (P.gaps i).card := card_sigma _ _
  rw [← hc, Nat.mul_comm, ← smul_eq_mul, ← sum_const]
  refine le_trans ?_ (Nat.mul_le_mul_left _ P.used_twice)
  rw [mul_sum]
  apply sum_le_sum
  intro t ht
  exact P.extra_bound (mem_sigma.mp ht).2


end Family
end Exchanges
