import Every

/-!
A list may fail under *some* small withdrawals. Keep exactly the same
yes and no answers, even then. Each entry is a set of required leaves.
-/

open Finset SmallCovers Exchanges
open scoped Classical
noncomputable section

namespace Pruning

variable {α : Type} [DecidableEq α] {b d : ℕ}
variable {F G : Finset (Finset α)}

def holds (F : Finset (Finset α)) (X : Finset α) : Prop :=
  ∃ e ∈ F, Disjoint e X

def agrees (b : ℕ) (F G : Finset (Finset α)) : Prop :=
  ∀ X : Finset α, X.card ≤ b → (holds F X ↔ holds G X)

def essential (b : ℕ) (G : Finset (Finset α)) : Prop :=
  ∀ e ∈ G, ∃ X : Finset α, X.card ≤ b ∧ Disjoint e X ∧
    ∀ f ∈ G, f ≠ e → ¬ Disjoint f X

theorem trim (b : ℕ) (F : Finset (Finset α)) :
    ∃ G ⊆ F, agrees b F G ∧ essential b G := by
  classical
  let choices := F.powerset.filter (agrees b F)
  have start : F ∈ choices := mem_filter.mpr
    ⟨mem_powerset.mpr (Subset.refl _), fun _ _ => Iff.rfl⟩
  obtain ⟨G, good, least⟩ := exists_min_image choices card ⟨F, start⟩
  have sub := mem_powerset.mp (mem_filter.mp good).1
  have saved : agrees b F G := (mem_filter.mp good).2
  refine ⟨G, sub, saved, ?_⟩
  intro e he
  by_contra no
  have keep : agrees b F (G.erase e) := by
    intro X small
    rw [saved X small]
    constructor
    · rintro ⟨f,hf,ok⟩
      by_cases eq : f = e
      · subst f
        by_contra lost
        exact no ⟨X, small, ok, fun g hg ne dis =>
          lost ⟨g, mem_erase.mpr ⟨ne,hg⟩, dis⟩⟩
      exact ⟨f, mem_erase.mpr ⟨eq,hf⟩, ok⟩
    · rintro ⟨f,hf,ok⟩
      exact ⟨f, (mem_erase.mp hf).2, ok⟩
  exact (not_lt_of_ge (least _ (mem_filter.mpr
    ⟨mem_powerset.mpr ((erase_subset _ _).trans sub), keep⟩))) (card_erase_lt_of_mem he)

/-- Add b unused names so every witness can have exactly b entries. -/
theorem padded (small : ∀ e ∈ G, e.card ≤ d) (needed : essential b G) :
    ∃ P : Family (α ⊕ Fin b) ↥G d b, ∀ i, P.E i = i.val.image Sum.inl := by
  let add : Finset α → Finset (α ⊕ Fin b) := fun s => s.image Sum.inl
  have pad (i : ↥G) : ∃ Y : Finset (α ⊕ Fin b), Y.card = b ∧
      Disjoint (add i.val) Y ∧ ∀ j : ↥G, j ≠ i → ¬Disjoint (add j.val) Y := by
    obtain ⟨X,le,miss,meet⟩ := needed _ i.property
    obtain ⟨Z,_,sz⟩ := exists_subset_card_eq
      (show b-X.card ≤ (univ : Finset (Fin b)).card by simp)
    let extra : Finset (α ⊕ Fin b) := Z.image Sum.inr
    have fresh (s : Finset α) : Disjoint (add s) extra := by
      apply disjoint_left.mpr
      intro a ha hb
      obtain ⟨x,_,rfl⟩ := mem_image.mp ha
      obtain ⟨y,_,h⟩ := mem_image.mp hb
      cases h
    refine ⟨add X ∪ extra, ?_, disjoint_union_right.mpr
      ⟨(disjoint_image Sum.inl_injective).mpr miss, fresh _⟩, ?_⟩
    · rw [card_union_of_disjoint (fresh X)]
      unfold add extra
      rw [card_image_of_injective _ Sum.inl_injective, card_image_of_injective _
        Sum.inr_injective, sz]
      omega
    · intro j ne dis
      exact meet _ j.property (fun h => ne (Subtype.ext h))
        ((disjoint_image Sum.inl_injective).mp (disjoint_union_right.mp dis).1)
  choose B size apart cross using pad
  exact ⟨⟨fun i => add i.val, B, fun i => by
      simpa only [add, card_image_of_injective _ Sum.inl_injective] using small i.val i.property,
    size, apart, fun i j => cross j i⟩, fun _ => rfl⟩

/-- Alternative evidence. -/
theorem either {H K : Finset (Finset α)} (a : agrees b F G) (c : agrees b H K) :
    agrees b (F ∪ H) (G ∪ K) := by
  have split (P Q : Finset (Finset α)) (X : Finset α) :
      holds (P ∪ Q) X ↔ holds P X ∨ holds Q X := by
    simp only [holds, mem_union, or_and_right, exists_or]
  intro X le
  rw [split, split, a X le, c X le]

/-- One argument from each side must survive the same withdrawal. -/
def both (F H : Finset (Finset α)) : Finset (Finset α) :=
  F.biUnion fun e => H.image (fun f => e ∪ f)

theorem together {H K : Finset (Finset α)} (a : agrees b F G) (c : agrees b H K) :
    agrees b (both F H) (both G K) := by
  have split (P Q : Finset (Finset α)) (X : Finset α) :
      holds (both P Q) X ↔ holds P X ∧ holds Q X := by
    constructor
    · rintro ⟨s,hs,dis⟩
      obtain ⟨e,he,hs⟩ := mem_biUnion.mp hs
      obtain ⟨f,hf,rfl⟩ := mem_image.mp hs
      exact ⟨⟨e,he,(disjoint_union_left.mp dis).1⟩,
        ⟨f,hf,(disjoint_union_left.mp dis).2⟩⟩
    · rintro ⟨⟨e,he,de⟩,⟨f,hf,df⟩⟩
      exact ⟨e ∪ f, mem_biUnion.mpr ⟨e,he,mem_image_of_mem _ hf⟩,
        disjoint_union_left.mpr ⟨de,df⟩⟩
  intro X le
  rw [split, split, a X le, c X le]

/-- If every size of withdrawal is allowed, no distinct minimal reason can go. -/
theorem no_loss [Fintype α] (sub : G ⊆ F)
    (minimal : ∀ e ∈ F, ∀ f ∈ F, f ⊆ e → f = e)
    (same : agrees (Fintype.card α) F G) : G = F := by
  apply Subset.antisymm sub
  intro e he
  have keep := (same (univ \ e) (card_le_univ _)).mp
    ⟨e, he, disjoint_left.mpr fun _ hx hu => (mem_sdiff.mp hu).2 hx⟩
  obtain ⟨f,hf,dis⟩ := keep
  have le : f ⊆ e := by
    intro x hx
    by_contra no
    exact disjoint_left.mp dis hx (mem_sdiff.mpr ⟨mem_univ _,no⟩)
  rwa [← minimal e he f (sub hf) le]

/-- Require the premise only when at least one proof is still alive. -/
def needed (F : Finset (Finset α)) (X : Finset α) (x : α) : Prop :=
  holds F X ∧ ¬ holds F (insert x X)

private theorem after (F : Finset (Finset α)) (X : Finset α) (x : α) :
    holds F (insert x X) ↔ holds F X ∧ ¬ needed F X x := by
  constructor
  · intro keep
    obtain ⟨e, he, dis⟩ := keep
    exact ⟨⟨e, he, dis.mono_right (subset_insert _ _)⟩, fun h => h.2 ⟨e,he,dis⟩⟩
  · rintro ⟨live, no⟩
    by_contra dead
    exact no ⟨live,dead⟩

/-- After b withdrawals, asking which premises are indispensable costs
one more withdrawal in the guarantee. -/
theorem one_more :
    agrees (b+1) F G ↔ agrees b F G ∧
      ∀ X : Finset α, X.card ≤ b → ∀ x, (needed F X x ↔ needed G X x) := by
  constructor
  · intro a
    refine ⟨fun X le => a X (by omega), ?_⟩
    intro X le x
    unfold needed
    rw [a X (by omega), a (insert x X) ((card_insert_le _ _).trans (by omega))]
  · rintro ⟨a, h⟩ X le
    by_cases small : X.card ≤ b
    · exact a X small
    obtain ⟨x,hx⟩ := card_pos.mp (show 0 < X.card by omega)
    have rest : (X.erase x).card ≤ b := by
      have := card_erase_lt_of_mem hx
      omega
    rw [← insert_erase hx, after, after G, a _ rest, h _ rest]


/-- A single currently live argument contains every indispensable name.
The retest still uses the original family F. -/
theorem candidates {X e : Finset α} {x : α} (he : e ∈ F) (live : Disjoint e X) :
    needed F X x ↔ x ∈ e ∧ ¬ holds F (insert x X) := by
  constructor
  · rintro ⟨_, no⟩
    refine ⟨?_,no⟩
    by_contra miss
    apply no
    refine ⟨e,he,disjoint_left.mpr ?_⟩
    intro y hy hx
    rcases mem_insert.mp hx with rfl | old
    · exact miss hy
    · exact disjoint_left.mp live hy old
  · exact fun h => ⟨⟨e,he,live⟩, h.2⟩


/-- Bollobás's bound on the number of retained arguments. -/
theorem count {ι : Type} [Fintype ι] [Fintype α] (P : Family α ι d b) :
    Fintype.card ι ≤ (d+b).choose b := by
  have pos : 0 < Fintype.card (Order α) := Fintype.card_pos_iff.mpr ⟨Fintype.equivFin α⟩
  apply Nat.le_of_mul_le_mul_right _ pos
  calc
    _ = ∑ _i : ι, Fintype.card (Order α) := by simp
    _ ≤ ∑ i, (d+b).choose b * (P.wins i).card := by
      apply sum_le_sum
      intro i _
      have price := order_bound (P.sub_B i)
      rw [P.size] at price
      exact price.trans (Nat.mul_le_mul_right _ (Nat.choose_le_choose b (P.size_S i).2))
    _ ≤ _ := by
      rw [← mul_sum, ← P.total_wins]
      exact Nat.mul_le_mul_left _ (card_le_univ _)

variable [Fintype α]

/-- Both a bound on the number of arguments and one on all leaves used. -/
theorem limits (small : ∀ e ∈ G, e.card ≤ d) (need : essential b G) :
    G.card ≤ (d+b).choose b ∧ (G.biUnion id).card ≤ bound (d+2*b) b ∧
    (b = 2 → (G.biUnion id).card ≤ Two.W (d+2)) := by
  obtain ⟨P,same⟩ := padded small need
  have sub : (G.biUnion id).image (Sum.inl : α → α ⊕ Fin b) ⊆ univ.biUnion P.E := by
    intro a ha
    obtain ⟨x,hx,rfl⟩ := mem_image.mp ha
    obtain ⟨e,he,mem⟩ := mem_biUnion.mp hx
    refine mem_biUnion.mpr ⟨⟨e,he⟩,mem_univ _,?_⟩
    rw [same]
    exact mem_image_of_mem Sum.inl mem
  have le := card_le_card sub
  rw [card_image_of_injective _ Sum.inl_injective] at le
  refine ⟨by simpa using count P,
    le.trans (SmallCovers.ground P.E P.B P.small P.size P.apart P.meet), ?_⟩
  intro two
  subst b
  exact le.trans ((card_le_card subset_union_right).trans (Two.pairs P))

theorem two (F : Finset (Finset α)) (small : ∀ e ∈ F, e.card ≤ d) :
    ∃ G ⊆ F, agrees 2 F G ∧ G.card ≤ (d+2).choose 2 ∧
      (G.biUnion id).card ≤ Two.W (d+2) := by
  obtain ⟨G,sub,ok,need⟩ := trim 2 F
  obtain ⟨size,_,le⟩ := limits (fun e he => small e (sub he)) need
  exact ⟨G,sub,ok,size,le rfl⟩

end Pruning

/-- info: 'Pruning.trim' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.trim

/-- info: 'Pruning.either' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.either

/-- info: 'Pruning.together' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.together

/-- info: 'Pruning.no_loss' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.no_loss

/-- info: 'Pruning.limits' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.limits

/-- info: 'Pruning.two' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.two

/-- info: 'Pruning.one_more' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.one_more

/-- info: 'Pruning.candidates' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Pruning.candidates
