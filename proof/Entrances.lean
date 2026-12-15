import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Union
import Mathlib.Data.Finset.Max
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
A menu of routes in a single time block. Each route needs all its components.
Each component is down on a prescribed number of slots. There are no further
restrictions. Routes can share components.

Loss is the number of slots in which a fixed route fails and a different
route works. A single history can minimise this loss for every fixed route
at once. The construction uses a history with the most slots on which every
route fails. It preserves those slots and nests remaining failures.

This theorem concerns marginal counts. It takes no view on the transit data,
on the choice of routes or on whether someone can change plans in time.
-/

open Finset
namespace Entrances

variable {E S : Type*} [DecidableEq S]

def fits (clock : Finset S) (d : E → ℕ) (h : E → Finset S) :=
  ∀ i, h i ⊆ clock ∧ (h i).card = d i

def blocked (clock : Finset S) (routes : Finset (Finset E)) (h : E → Finset S) :=
  clock.filter fun t => ∀ r ∈ routes, t ∈ r.biUnion h

def lost (clock : Finset S) (routes : Finset (Finset E)) (h : E → Finset S)
    (r : Finset E) := (r.biUnion h \ blocked clock routes h).card

variable {clock : Finset S} {routes : Finset (Finset E)} {d : E → ℕ} {h : E → Finset S}

/-- An upper bound on joint failure time suffices to certify a lower bound. -/
theorem lower (ok : fits clock d h) {k : ℕ} (cut : (blocked clock routes h).card ≤ k)
    (r : Finset E) : r.sup d - k ≤ lost clock routes h r := by
  have one : r.sup d ≤ (r.biUnion h).card := by
    refine Finset.sup_le_iff.mpr fun i hi => ?_
    rw [← (ok i).2]
    exact card_le_card (fun x hx => mem_biUnion.mpr ⟨i, hi, hx⟩)
  have left : (r.biUnion h).card ≤ lost clock routes h r + (blocked clock routes h).card :=
    card_le_card_sdiff_add_card
  omega

/-- Joint failure requires an outage on every proposed route. -/
theorem routeCap (ok : fits clock d h) {r : Finset E} (hr : r ∈ routes) :
    (blocked clock routes h).card ≤ ∑ i ∈ r, d i := by
  have sub : blocked clock routes h ⊆ r.biUnion h :=
    fun _ ht => (mem_filter.mp ht).2 r hr
  exact (card_le_card sub).trans (card_biUnion_le.trans
    (sum_le_sum fun i _ => le_of_eq (ok i).2))

private noncomputable def first (s : Finset S) (n : ℕ) : Finset S :=
  (s.toList.take n).toFinset

private theorem first_sub (s : Finset S) (n : ℕ) : first s n ⊆ s := by
  intro t ht
  exact mem_toList.mp (List.take_subset _ _ (List.mem_toFinset.mp ht))

private theorem first_mono (s : Finset S) {m n : ℕ} (hm : m ≤ n) :
    first s m ⊆ first s n := by
  intro t ht
  have take : t ∈ (s.toList.take n).take m := by
    rw [List.take_take, min_eq_left hm]
    exact List.mem_toFinset.mp ht
  exact List.mem_toFinset.mpr (List.take_subset _ _ take)

private theorem first_card (s : Finset S) (n : ℕ) : (first s n).card = min n s.card := by
  unfold first
  rw [List.toFinset_card_of_nodup (s.nodup_toList.sublist (List.take_sublist _ _)),
    List.length_take, length_toList]

/-- Keep every failure inside the joint outage. Fill any spare slots in it
first. Any surplus then uses the same ordering of the remaining time. -/
theorem nest (ok : fits clock d h) (routes : Finset (Finset E)) :
    ∃ g, fits clock d g ∧ blocked clock routes h ⊆ blocked clock routes g ∧
      ∀ r : Finset E,
      lost clock routes g r ≤ r.sup d - (blocked clock routes h).card := by
  let C := blocked clock routes h
  have hc : C ⊆ clock := filter_subset _ _
  have choose (i : E) : ∃ s, h i ∩ C ⊆ s ∧ s ⊆ C ∧ s.card = min (d i) C.card := by
    refine exists_subsuperset_card_eq inter_subset_right ?_ (min_le_right _ _)
    exact le_min ((card_le_card inter_subset_left).trans (ok i).2.le)
      (card_le_card inter_subset_right)
  choose s retain inside size using choose
  let g := fun i => s i ∪ first (clock \ C) (d i - C.card)
  have incl : C ⊆ blocked clock routes g := by
    intro t ht
    refine mem_filter.mpr ⟨hc ht, fun r hr => ?_⟩
    obtain ⟨i, hi, hit⟩ := mem_biUnion.mp ((mem_filter.mp ht).2 r hr)
    exact mem_biUnion.mpr ⟨i, hi, mem_union_left _ (retain i (mem_inter.mpr ⟨hit, ht⟩))⟩
  refine ⟨g, ?_, incl, ?_⟩
  · intro i
    have tail := first_sub (clock \ C) (d i - C.card)
    have disj : Disjoint (s i) (first (clock \ C) (d i - C.card)) := by
      exact disjoint_left.mpr fun _ hs ht => (mem_sdiff.mp (tail ht)).2 (inside i hs)
    refine ⟨union_subset ((inside i).trans hc) (tail.trans sdiff_subset), ?_⟩
    dsimp only [g]
    rw [card_union_of_disjoint disj, size, first_card, card_sdiff_of_subset hc]
    have limit := card_le_card (ok i).1
    rw [(ok i).2] at limit
    omega
  · intro r
    have sub : r.biUnion g \ blocked clock routes g ⊆ first (clock \ C) (r.sup d - C.card) := by
      intro t ht
      obtain ⟨ht', notBoth⟩ := mem_sdiff.mp ht
      obtain ⟨i, hi, hit⟩ := mem_biUnion.mp ht'
      rcases mem_union.mp hit with hsi | outside
      · exact False.elim (notBoth (incl (inside i hsi)))
      · exact first_mono _ (Nat.sub_le_sub_right (le_sup hi) _) outside
    exact (card_le_card sub).trans ((first_card _ _).le.trans (min_le_left _ _))

/-- An extremal history exists. It maximises the common outage and simultaneously
minimises loss against every fixed route. Even a fixed comparator outside the
menu can be used if loss means the missed slots, without subtracting its wins. -/
theorem sharp (routes : Finset (Finset E)) (feasible : ∀ i, d i ≤ clock.card) :
    ∃ g, fits clock d g ∧
      (∀ f, fits clock d f → (blocked clock routes f).card ≤ (blocked clock routes g).card) ∧
      ∀ r : Finset E, lost clock routes g r = r.sup d - (blocked clock routes g).card ∧
        ∀ f, fits clock d f → lost clock routes g r ≤ lost clock routes f r := by
  classical
  let possible := (range (clock.card + 1)).filter fun n =>
    ∃ f, fits clock d f ∧ (blocked clock routes f).card = n
  have mem {f} (ok : fits clock d f) : (blocked clock routes f).card ∈ possible :=
    mem_filter.mpr ⟨mem_range.mpr (Nat.lt_succ_of_le (card_le_card (filter_subset _ _))),
      f, ok, rfl⟩
  have start : fits clock d (fun i => first clock (d i)) := by
    intro i
    exact ⟨first_sub _ _, (first_card _ _).trans (min_eq_left (feasible i))⟩
  obtain ⟨h, ok, greatest⟩ := (mem_filter.mp (possible.max'_mem ⟨_, mem start⟩)).2
  have maximum : ∀ f, fits clock d f → (blocked clock routes f).card ≤
      (blocked clock routes h).card := by
    intro f hf
    rw [greatest]
    exact possible.le_max' _ (mem hf)
  obtain ⟨g, hg, incl, bound⟩ := nest ok routes
  have same := le_antisymm (maximum g hg) (card_le_card incl)
  refine ⟨g, hg, fun f hf => (maximum f hf).trans same.ge, ?_⟩
  intro r
  rw [same]
  exact ⟨le_antisymm (bound r) (lower hg same.le r),
    fun f hf => (bound r).trans (lower hf (maximum f hf) r)⟩


variable {B : Type*}

/-- The best fixed route is chosen after summing over the whole calendar. -/
def gain (blocks : Finset B) (times : B → Finset S) (menu : routes.Nonempty)
    (history : B → E → Finset S) :=
  routes.inf' menu fun r => ∑ b ∈ blocks, lost (times b) routes (history b) r

/-- Sum the excesses over the block maxima first. Only then minimise over routes. -/
def guarantee (blocks : Finset B) (menu : routes.Nonempty) (counts : B → E → ℕ)
    (k : B → ℕ) :=
  routes.inf' menu fun r => ∑ b ∈ blocks, (r.sup (counts b) - k b)

/-- One feasible history attains the formula and no feasible history improves
on it from the standpoint of a sceptic trying to make choice look worthless. -/
theorem across (blocks : Finset B) (times : B → Finset S) (menu : routes.Nonempty)
    (counts : B → E → ℕ) (feasible : ∀ b i, counts b i ≤ (times b).card) :
    ∃ (k : B → ℕ) (g : B → E → Finset S),
      (∀ b, fits (times b) (counts b) (g b) ∧
        (blocked (times b) routes (g b)).card = k b ∧
        ∀ f, fits (times b) (counts b) f → (blocked (times b) routes f).card ≤ k b) ∧
      gain blocks times menu g = guarantee blocks menu counts k ∧
      ∀ f, (∀ b ∈ blocks, fits (times b) (counts b) (f b)) →
        guarantee blocks menu counts k ≤ gain blocks times menu f := by
  choose g ok most attains using fun b => sharp routes (feasible b)
  let k := fun b => (blocked (times b) routes (g b)).card
  refine ⟨k, g, fun b => ⟨ok b, rfl, most b⟩, ?_, ?_⟩
  · exact inf'_congr menu rfl fun r _ => sum_congr rfl fun b _ => (attains b r).1
  · intro f hf
    refine le_inf' menu _ fun r hr => ?_
    have one : guarantee blocks menu counts k ≤ ∑ b ∈ blocks, (r.sup (counts b) - k b) :=
      Finset.inf'_le (s := routes) (fun p : Finset E => ∑ b ∈ blocks, (p.sup (counts b) - k b)) hr
    refine le_trans one (Finset.sum_le_sum ?_)
    intro b hb
    exact lower (hf b hb) (most b _ (hf b hb)) r

/-- To check for zero, discard any component over the limit in even one block.
Does any route remain? -/
theorem zero_iff (blocks : Finset B) (menu : routes.Nonempty) (counts : B → E → ℕ)
    (k : B → ℕ) :
    guarantee blocks menu counts k = 0 ↔
      ∃ r ∈ routes, ∀ b ∈ blocks, ∀ i ∈ r, counts b i ≤ k b := by
  let cost := fun r : Finset E => ∑ b ∈ blocks, (r.sup (counts b) - k b)
  have test (r : Finset E) :
      cost r = 0 ↔ ∀ b ∈ blocks, ∀ i ∈ r, counts b i ≤ k b := by
    simp only [cost, Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => Nat.zero_le _),
      Nat.sub_eq_zero_iff_le, Finset.sup_le_iff]
  change routes.inf' menu cost = 0 ↔ _
  constructor
  · intro eq
    obtain ⟨r, hr, best⟩ := exists_mem_eq_inf' menu cost
    exact ⟨r, hr, (test r).mp (best.symm.trans eq)⟩
  · rintro ⟨r, hr, works⟩
    exact Nat.eq_zero_of_le_zero ((inf'_le cost hr).trans_eq ((test r).mpr works))

#print axioms across
#print axioms zero_iff
end Entrances
