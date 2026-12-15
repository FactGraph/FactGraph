import TightCount
import ContactLines

/-!
Restore every missing incidence by an open cut hitting just that test.
The index type retains every repeated corner cut.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {I : Type} [Fintype I]

theorem tiny (hb : 0 < b) (v : Tests b n) :
    ∃ F, Cut F ∧ ∀ u : Tests b n, (F (trial u) ↔ u = v) := by
  obtain ⟨f,hf,z,above⟩ := exposed_trial hb v
  let g (u : Tests b n) := if u = v then 1 else f (trial u)
  have pos (u) : 0 < g u := by
    unfold g
    split
    · exact zero_lt_one
    next h => exact above _ (trial_listed u) (trial_inj.ne h)
  obtain ⟨a,_,lo⟩ := exists_min_image univ g ⟨v,mem_univ _⟩
  refine ⟨_,hf.cut (Flat.const (g a)),fun u => ?_⟩
  change f (trial u) < g a ↔ u = v
  constructor
  · intro lt
    by_contra ne
    have le := lo u (mem_univ _)
    exact lt.not_ge ((show g u = f (trial u) from if_neg ne) ▸ le)
  rintro rfl
  rw [z]
  exact pos _

abbrev Extra (b n : ℕ) := (v : Tests b n) × Fin (shortage v.2)

theorem extra_card (b n : ℕ) :
    Fintype.card (Extra b n) = 3*(n+b*(2*n+4)) := by
  rw [Fintype.card_sigma,Fintype.sum_prod_type]
  simp only [Fintype.card_fin,Fintype.sum_option,shortage]
  simp only [sum_const,card_univ,Fintype.card_fin,Place,Fintype.card_prod,Fintype.card_bool,
    smul_eq_mul,mul_one]
  ring

theorem tight_list (hb : 0 < b) (hn : 0 < n) (F : I → Pt → Prop) (shape : ∀ i, Cut (F i))
    (active : ∀ i, ∃ v : Tests b n, F i (trial v))
    (eq : ∀ p, hits F p = totalHits b n p) :
    ∃ G : I ⊕ Extra b n → Pt → Prop, (∀ i, Cut (G i)) ∧
      (∀ i, ∃ v : Tests b n, G i (trial v)) ∧
      (∀ v : Tests b n, hits G (trial v) = weight b n) ∧
      ∀ w, inHull b n w → weight b n ≤ hits G (Pt.read w) := by
  choose iso cut mark using fun v : Tests b n => tiny hb v
  let G : I ⊕ Extra b n → Pt → Prop := Sum.elim F (fun z => iso z.1)
  have total (p : Pt) : hits G p = totalHits b n p + ∑ v : Tests b n,
      shortage v.2 * tick (iso v p) := by
    rw [hits,Fintype.sum_sum_type,Fintype.sum_sigma,← eq]
    simp [G,hits]
  have tight (v : Tests b n) : hits G (trial v) = weight b n := by
    rw [total]
    simp only [tick,mark,mul_ite,mul_one,mul_zero,sum_ite_eq,mem_univ,if_true]
    exact at_trial v
  refine ⟨G,?_,?_,tight,?_⟩
  · rintro (i|v)
    · exact shape i
    exact cut v.1
  · rintro (i|v)
    · exact active i
    exact ⟨v.1,(mark _ _).mpr rfl⟩
  intro w hw
  by_cases a : listed b n (Pt.read w)
  · obtain ⟨v,e⟩ := a
    rw [← e,tight]
  rw [total]
  exact (depth_away hn ((hw.away a).inside hb)).trans (Nat.le_add_right _ _)

end Bow
