import JoinedGaps
import SixPairs
import SixPanels

/-!
Keep the numbered marks and two ends on each side. Restricting the
old set gives its geometry and finiteness without any new compactness
argument.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}
variable {p : Pt}

def mark (b h : ℕ) (t : ℝ) :=
  t = west b ∨ t = east b ∨ ∃ j : Fin b, (cluster h j).has t

def firstMark (b h : ℕ) (p : Pt) :=
  p = tip ∨ ∃ t, mark b h t ∧ p = onBow (curve b h) t

def dots (b h : ℕ) (p : Pt) := firstMark b h p ∨ firstMark b h p.rot ∨ firstMark b h p.rot.rot

theorem old (hb : 0 < b) (q : mark b h t) : ∃ u : Fin b, sample h u t := by
  rcases q with rfl|rfl|⟨u,m⟩
  · exact ⟨⟨0,hb⟩,.inl (west_eq _ rfl)⟩
  · exact ⟨⟨b-1,by omega⟩,.inr (.inl (east_eq _ (by simp; omega)))⟩
  exact ⟨u,.inr (.inr m)⟩

theorem mark_bounds (hb : 0 < b) (q : mark b h t) : 0 < t ∧ t < 1 := by
  obtain ⟨_,m⟩ := old hb q
  exact sample_bounds m

theorem on_mark (q : mark b h t) : dots b h (onBow (curve b h) t) :=
  .inl (.inr ⟨t,q,rfl⟩)

theorem sites (hb : 0 < b) (h : ℕ) : Sites (curve b h) (dots b h) := by
  have s := Nested.placed hb h
  have m (p : Pt) (x : firstMark b h p) : first b h p := by
    rcases x with rfl|⟨t,c,rfl⟩
    · exact .inl rfl
    obtain ⟨u,r⟩ := old hb c
    exact .inr ⟨u,t,r,rfl⟩
  have sub (p : Pt) (x : dots b h p) : tests b h p :=
    x.imp (m _) (Or.imp (m _) (m _))
  refine ⟨s.bend,.inl (.inl rfl),?_,s.fin.subset (fun {_} x => sub _ x),
    fun p x => s.form p (sub p x)⟩
  rintro p (x|x|x)
  · exact .inr (.inr x)
  · exact .inl x
  exact .inr (.inl x)

end Joined

/-!
The paid gaps form a subset of the old slots. At a noncorner mark
exactly one test in each pair hits. A second hit can be spent only
on the side along which we formed the pairs.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}
variable {F G : ℝ → ℝ → ℕ} {p : Pt} {l r : ℝ}

def slot (b h : ℕ) (l r : ℝ) :=
  ∃ j : Fin b, (cluster h j).slot (start j) (Nested.stop j) l r

theorem first_slot (hb : 0 < b) (h : ℕ) : slot b h (west b) (column b h 1).lo := by
  let j : Fin b := ⟨0,hb⟩
  exact ⟨j,.inr (.inl ⟨west_eq j rfl,congrArg Tree.lo (col h j)⟩)⟩

theorem last_slot (hb : 0 < b) (h : ℕ) : slot b h (column b h b).hi (east b) := by
  let j : Fin b := ⟨b-1,by omega⟩
  have e : j.val+1=b := by change b-1+1=b; omega
  have eq := (congrArg (column b h) e.symm).trans (col h j)
  exact ⟨j,.inr (.inr ⟨congrArg Tree.hi eq,east_eq j e⟩)⟩

theorem fees_le (hb : 0 < b) (w : ∀ l r, slot b h l r → F l r ≤ G l r) :
    fees b h F ≤ fees b h G :=
  Nat.add_le_add (Nat.add_le_add
    (sum_le_sum fun j _ => Tree.gaps_le fun l r g => w l r ⟨j,.inl g⟩)
    (Nat.mul_le_mul_left _ (w _ _ (first_slot hb h))))
    (Nat.mul_le_mul_left _ (w _ _ (last_slot hb h)))

theorem fees_eq (hb : 0 < b) (w : ∀ l r, slot b h l r → F l r = G l r) :
    fees b h F = fees b h G :=
  le_antisymm (fees_le hb fun l r g => (w l r g).le) (fees_le hb fun l r g => (w l r g).ge)

theorem fees_add (b h : ℕ) (F G : ℝ → ℝ → ℕ) :
    fees b h (fun l r => F l r + G l r) = fees b h F + fees b h G := by
  have eq (u : Tree) : u.gaps (fun x z => F x z + G x z) = u.gaps F + u.gaps G := by
    induction u with
    | leaf => rfl
    | fork _ _ i j => simp only [Tree.gaps,i,j]; ring
  simp only [fees,eq,sum_add_distrib]
  ring

def sharedN (b h : ℕ) := b*mass h + 2^h
def reserve (h : ℕ) := mass h + 2^(h-1)

theorem fees_const (b h k : ℕ) :
    fees b (h+1) (fun _ _ => k) = sharedN b (h+1) * k := by
  have eq (u : Fin b) := (built (h+1) u).gaps_const k
  simp only [fees,eq,sum_const,card_univ,Fintype.card_fin,smul_eq_mul,Nat.add_sub_cancel,
    sharedN,pow_succ]
  ring

def charges (b h : ℕ) (v : ℝ) := fees b h (towardA (curve b h) v)
def along (b h : ℕ) (p : Pt) := localCount b h p.t (height (curve b h) p)

theorem turn_ends (hb : 0 < b) (h : ℕ) :
    (column b h b).hi = 1-(column b h 1).lo := by
  let j : Fin b := ⟨0,hb⟩
  have e : j.rev.val+1=b := by rw [Fin.val_rev]; simp [j]; omega
  have eq := (congrArg (column b h) e.symm).trans (col h j.rev)
  rw [eq,turn_cluster,(Tree.ends _).2,show column b h 1=cluster h j from col h j]

theorem reflect_fees (e : ℝ) (hb : 0 < b) (h : ℕ) (v : ℝ) :
    fees b h (towardA e v) = fees b h (towardB e v) := by
  let F := towardA e v
  let G := towardB e v
  let flip : Fin b ≃ Fin b := ⟨Fin.rev,Fin.rev,Fin.rev_rev,Fin.rev_rev⟩
  have eq : (∑ j : Fin b, (cluster h j).gaps F) = ∑ j : Fin b, (cluster h j).gaps G := by
    refine ((Equiv.sum_comp flip (fun j => (cluster h j).gaps F)).symm).trans ?_
    apply sum_congr rfl
    intro j _
    change (cluster h j.rev).gaps F = _
    rw [turn_cluster,(built h j).reflect]
    simp only [F,G,towardA,edge_rev]
    rfl
  change fees b h F = fees b h G
  rw [fees,fees,eq,turn_ends hb]
  have one : F (west b) (column b h 1).lo = G (1-(column b h 1).lo) (east b) := by
    unfold F G towardA towardB
    rw [← edge_rev,sub_sub_cancel]
  have two : F (1-(column b h 1).lo) (east b) = G (west b) (column b h 1).lo := by
    unfold F G towardA towardB east
    rw [edge_rev]
  rw [one,two]
  omega

theorem reflect (hb : 0 < b) (h : ℕ) (v : ℝ) :
    charges b h v = fees b h (towardB (curve b h) v) :=
  reflect_fees _ hb h v

end Joined

/-!
A shared family at one corner is paired with the family at the other.
On the bow this gives a fixed count at marks and enough at other points.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}
variable {v : ℝ} {p : Pt}

theorem at_side (hb : 0 < b) (h : ℕ) (unit : p.total = 1) (le : p.t ≤ 1)
    (nonpos : p.c ≤ 0) (deep : 0 < height (curve b (h+1)) p) :
    expected b (h+1) + sharedN b (h+1) ≤ along b (h+1) p +
      (charges b (h+1) p.a + charges b (h+1) p.b) := by
  let e := curve b (h+1)
  let f := crosses e p.t (height e p)
  have pay : fees b (h+1) (fun l r => 1 + f l r) ≤ fees b (h+1)
      (fun l r => towardA e p.a l r + towardB e p.b l r) := by
    apply fees_le hb
    rintro l r ⟨j,m⟩
    obtain ⟨a,_,_,z,g⟩ := slot_bounds m
    exact both (curve_bound hb _).1 a z unit nonpos g deep
  rw [fees_add,fees_add,fees_const,mul_one] at pay
  rw [reflect hb _ p.b,along,charges]
  have bound := local_depth hb h deep le
  unfold extra at bound
  unfold f e at pay
  omega

theorem at_mark (hb : 0 < b) (m : mark b (h+1) t) :
    let e := curve b (h+1)
    charges b (h+1) (edgeA e t) + charges b (h+1) (edgeB e t) = sharedN b (h+1) := by
  obtain ⟨i,k⟩ := old hb m
  dsimp only
  rw [reflect hb _ (edgeB _ _),charges,← fees_add,← mul_one (sharedN _ _),
    ← fees_const]
  apply fees_eq hb
  rintro l r ⟨j,g⟩
  obtain ⟨a,_,_,z,d⟩ := slot_bounds g
  exact just_one (curve_bound hb _).1 a z d (sample_bounds k).1
    (sample_bounds k).2 (no_inside j k g)

theorem charges_zero (hb : 0 < b) (h : ℕ) (nonpos : v ≤ 0) : charges b (h+1) v = 0 := by
  rw [charges,← mul_zero (sharedN b (h+1)),← fees_const]
  apply fees_eq hb
  rintro l r ⟨j,g⟩
  exact no (nonpos.trans_lt (price _ j g).1).not_gt

theorem charges_one (hb : 0 < b) (h : ℕ) : charges b (h+1) 1 = sharedN b (h+1) := by
  rw [charges,← mul_one (sharedN _ _),← fees_const]
  apply fees_eq hb
  rintro l r ⟨j,g⟩
  exact yes (price _ j g).2

end Joined
