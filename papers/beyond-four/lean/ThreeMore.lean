import FinalCuts

/-!
Cover once more by isolating corner A and using B > 0 and B < t C
for a sufficiently small positive t. Each test gains exactly one hit.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def corner (b n : ℕ) : Tests b n := (0,none)

theorem smallTilt (b n : ℕ) : ∃ t : ℝ, 0 < t ∧ ∀ v : Tests b n,
    0 < (trial v).b → ¬ (trial v).b < t * (trial v).c := by
  let f (v : Tests b n) := if 0 < (trial v).b then (trial v).b else 1
  obtain ⟨a,_,lo⟩ := exists_min_image univ f ⟨corner b n,mem_univ _⟩
  have ht : 0 < f a := by unfold f; split <;> first | assumption | exact zero_lt_one
  refine ⟨_,ht,fun v pos => not_lt.mpr ?_⟩
  have small : (trial v).c ≤ 1 :=
    (trial_listed v).top.elim le_of_lt (fun h => by rw [h]; exact le_rfl)
  have d := lo v (mem_univ _)
  rw [show f v = (trial v).b from if_pos pos] at d
  exact (mul_le_of_le_one_right ht.le small).trans d

theorem three_cuts (hb : 0 < b) (n : ℕ) :
    ∃ F : Fin 3 → Pt → Prop, (∀ i, Cut (F i)) ∧
      (∀ i, ∃ v : Tests b n, F i (trial v)) ∧
      (∀ v : Tests b n, hits F (trial v) = 1) ∧
      ∀ w, inHull b n w → 1 ≤ hits F (Pt.read w) := by
  obtain ⟨one,shape,mark⟩ := tiny hb (corner b n)
  obtain ⟨t,pos,lo⟩ := smallTilt b n
  let F : Fin 3 → Pt → Prop :=
    ![one,fun p => 0 < p.b,fun p => p.b < t*p.c]
  have eq (p : Pt) :
      hits F p = tick (one p) + (tick (0 < p.b) + tick (p.b < t*p.c)) := by
    simp [hits,F,Fin.sum_univ_succ]
  have tight (v : Tests b n) : hits F (trial v) = 1 := by
    rw [eq]
    by_cases a : v = corner b n
    · subst v
      rw [yes ((mark _).mpr rfl)]
      change 1 + (tick (0 < (0:ℝ)) + tick ((0:ℝ) < t*0)) = 1
      simp [tick]
    rw [no (mt (mark v).mp a),zero_add]
    by_cases h : 0 < (trial v).b
    · rw [yes h,no (lo v h),add_zero]
    have c : 0 < (trial v).c := by
      have H : (trial v).a < 1 := (trial_listed v).next.top.resolve_right
        (fun e => a (trial_inj (Pt.rot_inj (q:=apex) e)))
      have u := (trial_listed v).unit
      unfold Pt.total at u
      linarith
    rw [no h,yes ((not_lt.mp h).trans_lt (mul_pos pos c)),zero_add]
  refine ⟨F,?_,?_,tight,?_⟩
  · intro i
    fin_cases i
    · exact shape
    · exact (Flat.const 0).cut Flat.second
    exact Flat.second.cut (Flat.scale t Flat.c)
  · intro i
    fin_cases i
    · exact ⟨corner b n,(mark _).mpr rfl⟩
    · exact ⟨(2,none),zero_lt_one⟩
    exact ⟨(1,none),show (0:ℝ) < t*1 by simpa using pos⟩
  intro w hw
  by_cases hv : listed b n (Pt.read w)
  · obtain ⟨v,e⟩ := hv
    rw [← e,tight]
  rw [eq]
  by_cases h : 0 < (Pt.read w).b
  · rw [yes h]; omega
  have a : (Pt.read w).a < 1 := ((hw.away hv).inside hb).2.2.1.1
  have u := hw.unit
  unfold Pt.total at u
  have c : 0 < (Pt.read w).c := by linarith
  rw [yes ((not_lt.mp h).trans_lt (mul_pos pos c))]
  omega

theorem final_count {I : Type} [Fintype I] {r q : ℕ}
    (hb : 0 < b) (hn : 0 < n) (F : I → Pt → Prop) (shape : ∀ i, Cut (F i))
    (active : ∀ i, ∃ v : Tests b n, F i (trial v))
    (eq : ∀ p, hits F p = totalHits b n p)
    (bound : sufficient 3 (weight b n+r-1) q) :
    Fintype.card I + 3*(n+b*(2*n+4)) + 3*r ≤ q := by
  obtain ⟨G,cut,used,tight,deep⟩ := tight_list hb hn F shape active eq
  obtain ⟨L,lcut,lused,ltight,ldeep⟩ := three_cuts hb n
  let H : (I ⊕ Extra b n) ⊕ (Fin 3 × Fin r) → Pt → Prop :=
    Sum.elim G (fun z => L z.1)
  have total (p : Pt) : hits H p = hits G p + hits L p * r := by
    rw [hits,Fintype.sum_sum_type,Fintype.sum_prod_type,hits,hits,sum_mul]
    simp [H,mul_comm]
  have num : Fintype.card (Fin 3 × Fin r) = 3*r := by simp
  rw [← extra_card,← Fintype.card_sum,← num,← Fintype.card_sum]
  refine tight_bound (b:=b) (n:=n) H ?_ ?_ ?_ ?_ (by unfold weight; positivity) bound
  · rintro (i|v)
    · exact cut i
    exact lcut v.1
  · rintro (i|v)
    · exact used i
    exact lused v.1
  · intro v
    rw [total,tight,ltight,one_mul]
  intro w hw
  rw [total]
  exact Nat.add_le_add (deep w hw) (le_mul_of_one_le_left (Nat.zero_le r) (ldeep w hw))

end Bow
