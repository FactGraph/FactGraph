import SingleContact

/-!
Translate any finite family of cuts on this chart. If every cut
hits some test and the tests are tight, the lower bound is just
the number of cuts.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {I : Type} [Fintype I] {k q : ℕ}

theorem Cut.linear {F} (h : Cut F) :
    ∃ g : Space 3, ∀ z : Space 3, (Pt.read z).total = 1 →
      (F (Pt.read z) ↔ 0 < row z g) := by
  obtain ⟨f,hf,eq⟩ := h
  obtain ⟨g,hg⟩ := hf.linear
  refine ⟨g,fun z hz => ?_⟩
  rw [eq _ hz,hg _ hz,Hemisphere.flip]

def hits (F : I → Pt → Prop) (p : Pt) : ℕ := ∑ i, tick (F i p)

/-- Count test-cut incidences in the two orders. -/
theorem incidence {m r : ℕ} (v : Fin m → Space 3) (u : Fin r → Space 3)
    (tight : ∀ j, (∑ i, if 0 < row (v j) (u i) then 1 else 0) = k)
    (active : ∀ i, ∃ j, 0 < row (v j) (u i)) :
    (∑ i, cost v (u i)) + r = m*k := by
  have count (i) : cost v (u i) + 1 = ∑ j, if 0 < row (v j) (u i) then 1 else 0 := by
    rw [cost,← card_filter]
    obtain ⟨j,hj⟩ := active i
    exact Nat.sub_add_cancel (card_pos.mpr ⟨j,mem_filter.mpr ⟨mem_univ _,hj⟩⟩)
  calc
    _ = ∑ i, (cost v (u i) + 1) := by simp [sum_add_distrib]
    _ = m*k := by simp_rw [count]; rw [sum_comm]; simp [tight]

theorem tight_bound (F : I → Pt → Prop) (shape : ∀ i, Cut (F i))
    (active : ∀ i, ∃ v : Tests b n, F i (trial v))
    (tight : ∀ v : Tests b n, hits F (trial v) = k)
    (deep : ∀ w, inHull b n w → k ≤ hits F (Pt.read w))
    (hk : 0 < k) (bound : sufficient 3 (k-1) q) : Fintype.card I ≤ q := by
  choose g sign using fun i => (shape i).linear
  let e := (Fintype.equivFin (Tests b n)).symm
  let d := (Fintype.equivFin I).symm
  let v := fun j => (trial (e j)).vec
  let u := fun i => g (d i)
  have pos (j) : 0 < row (v j) axis.vec := by
    rw [Hemisphere.flip,chart,show (Pt.read (v j)).total = 1 from (trial_listed (e j)).unit]
    exact zero_lt_one
  have count (z : Space 3) (hz : (Pt.read z).total = 1) :
      (∑ i, if 0 < row z (u i) then 1 else 0 : ℕ) = hits F (Pt.read z) := by
    apply Fintype.sum_equiv d
    intro i
    simp only [tick,sign _ z hz,u]
  have kept : covers (k-1) v u := by
    rw [ReturnMap.depth]
    intro z hz
    have mem : inHull b n z := by
      have sub : Set.range v ⊆ Set.range fun j : Tests b n => (trial j).vec := by
        rintro _ ⟨j,rfl⟩
        exact ⟨e j,rfl⟩
      exact convexHull_mono sub hz
    rw [Nat.sub_add_cancel hk,count _ mem.unit]
    exact deep _ mem
  have nonempty (i) : ∃ j, 0 < row (v j) (u i) := by
    obtain ⟨a,ha⟩ := active (d i)
    refine ⟨e.symm a,?_⟩
    simp only [v,e.apply_symm_apply]
    exact (sign _ (trial a).vec (trial_listed a).unit).mp ha
  have eq := incidence (k:=k) v u
    (fun j => (count (v j) (trial_listed (e j)).unit).trans (tight (e j))) nonempty
  have lower := open_bound kept pos bound
  rw [Nat.sub_add_cancel hk] at lower
  omega

end Bow
