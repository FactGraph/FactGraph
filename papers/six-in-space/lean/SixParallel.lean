import SixSites

/-!
A single family of cuts at the first corner. Reflection writes
the same tally in terms of the gaps at the second end of a bow.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {a z : ℝ} {u : Tree} {S : Region} {F : Pt → ℝ → ℝ → ℕ}

theorem Tree.pay_gaps (w : ∀ l r, u.gap l r → Pays S 1 (fun p => F p l r)) :
    Pays S (u.gaps (fun _ _ => 1)) (fun p => u.gaps (F p)) := by
  induction u with
  | leaf => exact Pays.zero
  | fork u v i j =>
    have x := i fun l r h => w l r (.inl h)
    have y := j fun l r h => w l r (.inr (.inl h))
    exact (x.add y).add ((w _ _ (.inr (.inr ⟨rfl,rfl⟩))).mul u.n)

theorem Tree.pay_slots (w : ∀ l r, u.slot a z l r → Pays S 1 (fun p => F p l r)) :
    Pays S (u.spans a z (fun _ _ => 1)) (fun p => u.spans a z (F p)) := by
  have x := Tree.pay_gaps (F:=F) (u:=u) fun l r h => w l r (.inl h)
  have y := (w _ _ (.inr (.inl ⟨rfl,rfl⟩))).mul (u.n/2)
  have t := (w _ _ (.inr (.inr ⟨rfl,rfl⟩))).mul (u.n/2)
  exact (x.add y).add t

def towardA (e v : ℝ) (_ r : ℝ) := tick (edgeA e r < v)
def towardB (e v : ℝ) (l _ : ℝ) := tick (edgeB e l < v)

variable {b h : ℕ} {v : ℝ}

def atA (h : ℕ) (j : Fin b) (v : ℝ) :=
  (cluster h j).spans (start j) (stop j) (towardA (curve b h) v)

def atB (h : ℕ) (j : Fin b) (v : ℝ) :=
  (cluster h j).spans (start j) (stop j) (towardB (curve b h) v)

def shared (b h : ℕ) (v : ℝ) := ∑ j : Fin b, atA h j v

theorem mirrored (h : ℕ) (j : Fin b) (v : ℝ) : atA h j.rev v = atB h j v := by
  rw [atA,turn_cluster,(turn_block j).2.1,(turn_block j).2.2,(built h j).reverse]
  simp only [towardA,edge_rev,atB]
  rfl

theorem from_B (b h : ℕ) (v : ℝ) : shared b h v = ∑ j : Fin b, atB h j v := by
  let flip : Fin b ≃ Fin b := ⟨Fin.rev,Fin.rev,Fin.rev_rev,Fin.rev_rev⟩
  exact ((Equiv.sum_comp flip (fun j => atA h j v)).symm).trans
    (sum_congr rfl fun j _ => mirrored h j v)

theorem price (h : ℕ) (j : Fin b) {l r}
    (g : (cluster h j).slot (start j) (stop j) l r) :
    0 < edgeA (curve b h) r ∧ edgeA (curve b h) r < 1 := by
  have x := slot_bounds g
  have q := (curve_bound (Fin.pos j) h).1
  have w := on_bounds q.pos q.small x.2.2.1 x.2.2.2.1
  exact ⟨w.1,w.2.1⟩

theorem atA_paid (h : ℕ) (j : Fin b) :
    Pays (tests b (h+1)) (weight (h+1)) (fun p => atA (h+1) j p.a) := by
  rw [← mul_one (weight (h+1)),← (built (h+1) j).spans]
  apply Tree.pay_slots (F:=fun p => towardA (curve b (h+1)) p.a)
  intro x y f
  exact Pays.one ((Flat.const _).cut Flat.a)
    ⟨tip,(placed (Fin.pos j) _).head,(price _ _ f).2⟩

theorem shared_paid (b h : ℕ) :
    Pays (tests b (h+1)) (b * weight (h+1)) (fun p => shared b (h+1) p.a) := by
  have q := Pays.sum (F:=fun j : Fin b => fun p => atA (h+1) j p.a)
    univ (fun j _ => atA_paid h j)
  simpa only [card_univ,Fintype.card_fin,shared] using q

theorem atA_zero (h : ℕ) (j : Fin b) (q : v ≤ 0) : atA (h+1) j v = 0 := by
  rw [atA,← mul_zero (weight (h+1)),← (built (h+1) j).spans]
  apply Tree.spans_eq
  exact fun l r f => no ((q.trans_lt (price _ _ f).1).not_gt)

theorem shared_zero (b h : ℕ) (q : v ≤ 0) : shared b (h+1) v = 0 :=
  sum_eq_zero fun j _ => atA_zero h j q

theorem atA_full (h : ℕ) (j : Fin b)
    (hit : ∀ l r, (cluster (h+1) j).slot (start j) (stop j) l r →
      edgeA (curve b (h+1)) r < v) : atA (h+1) j v = weight (h+1) := by
  rw [atA,← mul_one (weight (h+1)),← (built (h+1) j).spans]
  exact Tree.spans_eq fun l r f => yes (hit l r f)

theorem shared_one (b h : ℕ) : shared b (h+1) 1 = b * weight (h+1) := by
  have H : ∀ j : Fin b, atA (h+1) j 1 = weight (h+1) :=
    fun j => atA_full h j (fun _ _ f => (price _ _ f).2)
  simp [shared,H]

end Nested
