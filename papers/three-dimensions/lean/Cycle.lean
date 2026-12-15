import Chart

/-!
A cyclic reindexing preserves the crossing conditions. In particular an
index cannot appear, disappear, reappear and disappear around the list.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}

variable {A : Fin m → Row n}

theorem Cross.turn {P Q R S : Row n} (h : Cross k P Q R S) :
    Cross k Q R S P := by
  constructor
  · simpa only [eligible,union_comm R P,inter_comm (Q ∪ S)] using h.many
  · exact h.second.trans (by rw [union_comm])
  · rw [inter_comm]
    exact h.first

theorem cycle_val (a b : Fin m) :
    (a+b).val = if a.val+b.val < m then a.val+b.val else a.val+b.val-m := by
  rw [Fin.val_add]
  split
  · exact Nat.mod_eq_of_lt (by omega)
  rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)]

theorem back_val (a b : Fin m) :
    (a-b).val = if b ≤ a then a.val-b.val else m-b.val+a.val := by
  split
  · exact Fin.sub_val_of_le (by assumption)
  rw [Fin.sub_def]
  exact Nat.mod_eq_of_lt (by omega)

theorem turn_val (a b : Fin m) :
    (a+b).val = a.val+b.val ∧ a.val+b.val < m ∨
    (a+b).val = a.val+b.val-m ∧ m ≤ a.val+b.val := by
  rw [cycle_val]
  split <;> omega

theorem Good.rotate (h : Good k A) (r : Fin m) : Good k (fun i => A (i+r)) := by
  refine ⟨fun i => h.tight _,?_⟩
  intro i j l t ij jl lt
  have eqi := turn_val i r
  have eqj := turn_val j r
  have eql := turn_val l r
  have eqt := turn_val t r
  by_cases ti : t.val+r.val < m ∨ m ≤ i.val+r.val
  · exact h.cross _ _ _ _ (by omega) (by omega) (by omega)
  by_cases li : l.val+r.val < m
  · exact (h.cross (t+r) (i+r) (j+r) (l+r) (by omega) (by omega) (by omega)).turn
  by_cases ji : j.val+r.val < m
  · exact (h.cross (l+r) (t+r) (i+r) (j+r) (by omega) (by omega) (by omega)).turn.turn
  exact (h.cross (j+r) (l+r) (t+r) (i+r) (by omega) (by omega) (by omega)).turn.turn.turn

def supportAt (A : Fin m → Row n) (e : Fin n) := univ.filter fun i => e ∈ A i

@[simp] theorem mem_support {i : Fin m} {e : Fin n} :
    i ∈ supportAt A e ↔ e ∈ A i := by simp [supportAt]

variable [NeZero m]

theorem block {e : Fin n} (h : Good k A) (out : e ∉ A 0) (live : e ∈ active A) :
    ∃ a b : Fin m, a ≤ b ∧ ∀ j, e ∈ A j ↔ a ≤ j ∧ j ≤ b := by
  let s := supportAt A e
  obtain ⟨i,hit⟩ := mem_active.mp live
  have ne : s.Nonempty := ⟨i,mem_support.mpr hit⟩
  let a := s.min' ne
  let b := s.max' ne
  have ma : e ∈ A a := mem_support.mp (min'_mem _ _)
  have mb : e ∈ A b := mem_support.mp (max'_mem _ _)
  have pa : 0 < a := lt_of_le_of_ne (Fin.zero_le _) (by rintro eq; exact out (eq.symm ▸ ma))
  refine ⟨a,b,min'_le _ _ (max'_mem _ _),fun j => ⟨fun hj =>
    ⟨min'_le _ _ (mem_support.mpr hj),le_max' _ _ (mem_support.mpr hj)⟩,?_⟩⟩
  rintro ⟨aj,jb⟩
  rcases aj.eq_or_lt with rfl|l
  · exact ma
  rcases jb.eq_or_lt with rfl|r
  · exact mb
  have alt := (h.cross 0 a j b pa l r).second (mem_inter.mpr ⟨ma,mb⟩)
  exact (mem_union.mp alt).resolve_left out

/-- A nonempty set of positions hit by a row is one cyclic arc. -/
theorem arc {e : Fin n} (h : Good k A) (live : e ∈ active A) :
    ∃ (r : Fin m) (s : ℕ), 1 ≤ s ∧ s ≤ m ∧ ∀ i, e ∈ A i ↔ (i-r).val < s := by
  by_cases all : ∀ i, e ∈ A i
  · exact ⟨0,m,NeZero.pos m,le_rfl,fun i => iff_of_true (all _) (Fin.isLt _)⟩
  push Not at all
  obtain ⟨u,hu⟩ := all
  have mem : e ∈ active (fun i => A (i+u)) := by
    obtain ⟨j,hj⟩ := mem_active.mp live
    exact mem_active.mpr ⟨j-u,by simpa using hj⟩
  obtain ⟨a,b,ab,c⟩ := block (h.rotate u) (by simpa using hu) mem
  refine ⟨a+u,b.val-a.val+1,by omega,by omega,fun i => ?_⟩
  obtain ⟨j,rfl⟩ : ∃ j, i = j+u := ⟨i-u,by simp⟩
  rw [c,add_sub_add_right_eq_sub,back_val]
  split <;> omega

end ThreeD
