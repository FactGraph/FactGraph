import TrimLedger
import SixPanels

/-!
Every dyadic interval that still contains a mark pays for its own
lower cuts. Bound the total lost by counting disjoint intervals at
each size, independently of where the missing labels used to lie.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Trim
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

def penalty : ℕ → ℕ → ℕ
  | 0, _ => 0
  | j+1, t => penalty j t + 2^j * (t/2^(j+1))

theorem combine (h x y : ℕ) : penalty h x + penalty h y ≤ penalty h (x+y) := by
  induction h with
  | zero => simp [penalty]
  | succ j ih =>
    have t := Nat.add_le_add (Nat.div_mul_le_self x (2^(j+1)))
      (Nat.div_mul_le_self y (2^(j+1)))
    rw [← add_mul] at t
    have d := Nat.mul_le_mul_left (2^j) ((Nat.le_div_iff_mul_le (by positivity)).mpr t)
    rw [mul_add] at d
    simp only [penalty]
    omega

theorem larger (h : ℕ) {x y : ℕ} (p : x ≤ y) : penalty h x ≤ penalty h y := by
  have := combine h x (y-x)
  rw [Nat.add_sub_of_le p] at this
  omega

variable {u v : Tree} {a d e : ℝ} {S : Region} {h : ℕ}

def lost (e : ℝ) (S : Region) (u : Tree) :=
  (u.labels.filter fun t => ¬S (onBow e t)).card

theorem lost_fork (s : Good e h a v.lo u) (z : Good e h u.hi d v) :
    lost e S (u.fork v) = lost e S u + lost e S v := by
  unfold lost
  rw [Tree.labels,filter_union,card_union_of_disjoint]
  exact Disjoint.mono (filter_subset _ _) (filter_subset _ _) (s.disjoint z)

theorem last_layer (s : Good e h a d u) (form : Sites e S) :
    Can S 1 (lost e S u/2^h) 0 (fun p => under a d p.t (height e p)) := by
  by_cases c : ∃ t, u.has t ∧ S (onBow e t)
  · obtain ⟨t,m,w⟩ := c
    have b := s.range m
    exact (Can.keep (form.lower (s.space.order.1.trans_le b.1)
      (b.2.trans_lt s.space.order.2.2.1) w)).weaken (Nat.zero_le _) le_rfl
  have eq : lost e S u = 2^h := by
    rw [lost,filter_eq_self.mpr,s.card,s.size]
    exact fun t l h => c ⟨t,(u.mem_labels t).mp l,h⟩
  rw [eq,Nat.div_self (by positivity)]
  apply Can.cut (U:=fun p => height e p < (p.t-a)*(d-p.t)) _ form.unit
  refine ⟨_,(Flat.const 0).sub (line_flat e a d),fun p _ => ?_⟩
  exact (below_line form.bend.pos).trans sub_pos.symm

theorem lower (s : Good e h a d u) (form : Sites e S) :
    Can S (2*u.n+mass h) (2*lost e S u+penalty h (lost e S u)) 0
      (fun p => u.lowerCount a d p.t (height e p)) := by
  induction s with
  | @leaf a d t q =>
    have keep : Can S 1 (lost e S (.leaf t)) 0
        (fun p => atSite t p.t (height e p)) := by
      by_cases m : S (onBow e t)
      · exact (Can.keep (form.single t m)).weaken (Nat.zero_le _) le_rfl
      have eq : lost e S (.leaf t) = 1 := by
        rw [lost,filter_eq_self.mpr]
        · simp [Tree.labels]
        intro i b
        obtain rfl : i = t := (Tree.mem_labels _ _).mp b
        exact m
      rw [eq]
      apply Can.void
      · intro p hp
        apply no
        intro hit
        exact m ((site_iff form.bend.pos (form.unit p hp)).mp hit ▸ hp)
      exact fun p hp => no (fun z => (form.clear hp).1.ne' z.2)
    simpa only [penalty,Nat.add_zero,Nat.mul_zero,Tree.n,Tree.lowerCount,
      mass,Nat.mul_one] using keep.many 2
  | @fork j a d u v room left right i k =>
    have cut := (last_layer (.fork room left right) form).many u.n
    have all := (i.add k).add cut
    have cost : 2*(u.fork v).n+mass (j+1) =
        (2*u.n+mass j+(2*v.n+mass j))+u.n := by
      rw [Tree.n,mass]
      have eq := left.size
      omega
    rw [cost]
    apply all.weaken _ (Nat.zero_le _)
    rw [lost_fork left right,penalty,left.size]
    have := combine j (lost e S u) (lost e S v)
    omega

end Joined.Trim
