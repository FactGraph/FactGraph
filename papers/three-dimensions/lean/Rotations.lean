import Cycle

/-!
Each template is a quadrilateral with the first corner at zero. For
any row the number of eligible rotations depends only on the arc size.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


variable {A : Fin m → Row n}

theorem one_block {e : Fin n} (r : Fin m) {s : ℕ} (hs : s ≤ m)
    (he : ∀ i, e ∈ A i ↔ (i-r).val < s) : (supportAt A e).card = s := by
  haveI : NeZero m := ⟨Nat.ne_of_gt (Nat.zero_lt_of_lt r.isLt)⟩
  have eq : (supportAt A e).card = (univ.filter fun i : Fin m => i.val < s).card := by
    rw [supportAt,card_filter,card_filter]
    exact Fintype.sum_equiv (Equiv.subRight r) _ _ (fun i => by simp [he])
  rw [eq]
  rcases hs.eq_or_lt with rfl|small
  · simp
  have cut : (univ.filter fun i : Fin m => i.val < s) = Iio (⟨s,small⟩ : Fin m) := by
    ext i
    simp [Fin.lt_def]
  rw [cut,Fin.card_Iio]

theorem sum_rows (G : Fin m → Row n) (T : Row n) (sub : ∀ j, G j ⊆ T) :
    ∑ j, (G j).card = ∑ e ∈ T, (supportAt G e).card := by
  calc
    _ = ∑ j, ∑ e ∈ T, if e ∈ G j then 1 else 0 := by
      apply sum_congr rfl
      intro i _
      rw [← card_filter,filter_mem_eq_inter,inter_eq_right.mpr (sub i)]
    _ = _ := by rw [sum_comm]; simp only [supportAt,card_filter]

theorem mass (h : Good k A) :
    ∑ e ∈ active A, (supportAt A e).card = m*k := by
  rw [← sum_rows A _ (fun i _ hi => mem_active.mpr ⟨i,hi⟩)]
  simp [h.tight]

/-- Multiplicity is a whole number. The corners are offsets from zero. -/
structure Template (m : ℕ) where
  i : Fin m
  j : Fin m
  l : Fin m
  copies : ℕ
  pos : 0 < i.val
  ij : i < j
  jl : j < l

def Template.sees (t : Template m) (s r : ℕ) : ℕ :=
  if (r < s ∨ (t.j.val+r)%m < s) ∧
      ((t.i.val+r)%m < s ∨ (t.l.val+r)%m < s) then 1 else 0

def Template.tally (t : Template m) (s : ℕ) : ℕ → ℕ
  | 0 => 0
  | p+1 => t.tally s p + t.sees s p

theorem Template.tally_eq (t : Template m) (s : ℕ) :
    t.tally s m = ∑ j : Fin m, t.sees s j.val := by
  rw [Fin.sum_univ_eq_sum_range]
  suffices ∀ p, t.tally s p = ∑ j ∈ range p, t.sees s j from this m
  intro p
  induction p with
  | zero => simp [tally]
  | succ p ih => rw [tally,ih,sum_range_succ]

variable [NeZero m]

def Template.rows (t : Template m) (A : Fin m → Row n) (r : Fin m) :=
  eligible (A r) (A (t.i+r)) (A (t.j+r)) (A (t.l+r))

theorem Template.deep (t : Template m) (h : Good k A) (r : Fin m) :
    k ≤ (t.rows A r).card := by
  have pos : (0 : Fin m) < t.i := t.pos
  simpa only [zero_add,rows] using ((h.rotate r).cross _ _ _ _ pos t.ij t.jl).many

theorem Template.cost (t : Template m) (h : Good k A) {e : Fin n} (live : e ∈ active A) :
    (supportAt (t.rows A) e).card = t.tally (supportAt A e).card m := by
  obtain ⟨r,s,_,hs,span⟩ := arc h live
  rw [one_block r hs span,t.tally_eq,supportAt,card_filter]
  apply Fintype.sum_equiv (Equiv.subRight r)
  intro i
  simp only [rows,eligible,mem_inter,mem_union,span,Equiv.subRight_apply,
    sees,add_sub_assoc,Fin.val_add]

theorem Template.collect (t : Template m) (h : Good k A) :
    m*k ≤ ∑ e ∈ active A, t.tally (supportAt A e).card m := by
  have sub (r) : t.rows A r ⊆ active A := by
    intro e he
    rcases mem_union.mp (mem_inter.mp he).1 with a|b
    · exact mem_active.mpr ⟨_,a⟩
    exact mem_active.mpr ⟨_,b⟩
  have le := sum_le_sum (s := univ) (fun r _ => t.deep h r)
  rw [sum_rows _ _ sub] at le
  refine le_trans (by simpa using le : m*k ≤ _) ?_
  exact sum_le_sum fun e he => (t.cost h he).le

end ThreeD
