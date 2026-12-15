import Accounting

/-!
A second count can use the position of one arc. Give selected vertices
an extra allowance, paid only to sides hitting at least two vertices.
Each vertex pays at most k−1 times because it has a private side.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


structure Spot (m : ℕ) where
  a : Fin m
  b : Fin m
  c : Fin m
  d : Fin m
  mult : ℕ
  ab : a < b
  bc : b < c
  cd : c < d

def spot {m : ℕ} (a b c d t : ℕ)
    (ok : a < b ∧ b < c ∧ c < d ∧ d < m := by decide) : Spot m :=
  ⟨⟨a,by omega⟩,⟨b,by omega⟩,⟨c,by omega⟩,⟨d,by omega⟩,t,ok.1,ok.2.1,ok.2.2.1⟩

abbrev Gifts (m : ℕ) := List (Fin m × ℕ)

def gift : Gifts m → ℕ
  | [] => 0
  | x :: xs => x.2 + gift xs

def earned (f : Fin m → Bool) : Gifts m → ℕ
  | [] => 0
  | x :: xs => (if f x.1 then x.2 else 0) + earned f xs

def events : List (Spot m) → ℕ
  | [] => 0
  | q :: qs => q.mult + events qs

def spend (f : Fin m → Bool) : List (Spot m) → ℕ
  | [] => 0
  | q :: qs =>
    (if (f q.a || f q.c) && (f q.b || f q.d) then q.mult else 0) + spend f qs

def mark (A : Fin m → Row n) (e : Fin n) (i : Fin m) := decide (e ∈ A i)

variable {A : Fin m → Row n}

theorem at_spots (good : Good k A) (qs : List (Spot m)) :
    events qs * k ≤ ∑ e ∈ active A, spend (mark A e) qs := by
  induction qs with
  | nil => simp [events,spend]
  | cons q qs ih =>
    rw [events,add_mul]
    simp only [spend,sum_add_distrib]
    refine Nat.add_le_add ?_ ih
    let W := eligible (A q.a) (A q.b) (A q.c) (A q.d)
    have sub : W ⊆ active A := by
      intro e he
      rcases mem_union.mp (mem_inter.mp he).1 with a|c
      · exact mem_active.mpr ⟨_,a⟩
      exact mem_active.mpr ⟨_,c⟩
    have le := (good.cross _ _ _ _ q.ab q.bc q.cd).many
    calc
      _ ≤ q.mult * W.card := Nat.mul_le_mul_left _ le
      _ = ∑ _e ∈ (active A).filter (· ∈ W), q.mult := by
        simp [filter_mem_eq_inter,inter_eq_right.mpr sub,mul_comm]
      _ = _ := by rw [sum_filter]; simp [W,eligible,mark]

theorem nonprivate (good : Good k A) (priv : Private A) (i : Fin m) :
    ((active A).filter fun e => (supportAt A e).card ≠ 1 ∧ e ∈ A i).card ≤ k-1 := by
  obtain ⟨u,hit,miss⟩ := priv i
  have one : (supportAt A u).card = 1 := by
    apply card_eq_one.mpr
    refine ⟨i,?_⟩
    ext j
    rw [mem_support,mem_singleton]
    exact ⟨fun h => Classical.byContradiction fun ne => miss j ne h,fun eq => eq.symm ▸ hit⟩
  rw [← good.tight i,← card_erase_of_mem hit]
  apply card_le_card
  intro e he
  obtain ⟨_,ne,h⟩ := mem_filter.mp he
  exact mem_erase.mpr ⟨fun eq => ne (eq.symm ▸ one),h⟩

def bonus (A : Fin m → Row n) (e : Fin n) (ys : Gifts m) :=
  if (supportAt A e).card = 1 then 0 else earned (mark A e) ys

theorem allowed (good : Good k A) (priv : Private A) (ys : Gifts m) :
    ∑ e ∈ active A, bonus A e ys ≤ (k-1)*gift ys := by
  induction ys with
  | nil => simp [bonus,gift,earned]
  | cons x xs ih =>
    have eq (e) : bonus A e (x :: xs) =
        (if (supportAt A e).card ≠ 1 ∧ e ∈ A x.1 then x.2 else 0) + bonus A e xs := by
      by_cases h : (supportAt A e).card = 1 <;> simp [bonus,h,earned,mark]
    simp only [eq,sum_add_distrib,gift,mul_add]
    refine Nat.add_le_add ?_ ih
    rw [← sum_filter,sum_const,smul_eq_mul]
    exact Nat.mul_le_mul_right _ (nonprivate good priv _)

variable [NeZero m]

def mask (r : Fin m) (s : ℕ) (i : Fin m) := decide ((i-r).val < s)

/-- The second table tests all starts. Only a specified arc pays the surcharge z. -/
def Charge (qs : List (Spot m)) (ys : Gifts m) (d z lo hi : ℕ) (r : Fin m) (s : ℕ) :=
  spend (mask r s) qs + d + (if r.val = 0 ∧ lo ≤ s ∧ s ≤ hi then z else 0) ≤
    d*s + (if s = 1 then 0 else earned (mask r s) ys)

instance (qs : List (Spot m)) (ys : Gifts m) (d z lo hi : ℕ) (r : Fin m) (s : ℕ) :
    Decidable (Charge qs ys d z lo hi r s) := by unfold Charge; infer_instance

abbrev Bills (qs : List (Spot m)) (ys : Gifts m) (d z lo hi : ℕ) :=
  ∀ r x : Fin m, Charge qs ys d z lo hi r (x.val+1)

theorem anchored (good : Good k A) (priv : Private A)
    {d z lo hi limit : ℕ} {qs : List (Spot m)} {ys : Gifts m}
    (bills : Bills qs ys d z lo hi)
    (gap : d*(m*k) + (k-1)*gift ys < events qs * k + d*(limit+1) + z)
    (u : Fin n) (hu : u ∈ active A)
    (span : ∃ s : ℕ, 1 ≤ s ∧ s ≤ m ∧ lo ≤ s ∧ s ≤ hi ∧ ∀ i, u ∈ A i ↔ i.val < s) :
    (active A).card ≤ limit := by
  have price : ∑ e ∈ active A, (spend (mark A e) qs + d + if e = u then z else 0) ≤
      ∑ e ∈ active A, (d*(supportAt A e).card + bonus A e ys) := by
    refine sum_le_sum fun e he => ?_
    obtain ⟨r,s,hs,hm,shape,pick⟩ : ∃ (r : Fin m) (s : ℕ), 1 ≤ s ∧ s ≤ m ∧
        (∀ i, e ∈ A i ↔ (i-r).val < s) ∧ (e = u → r.val = 0 ∧ lo ≤ s ∧ s ≤ hi) := by
      by_cases eq : e = u
      · obtain ⟨s,hs,hm,hl,hh,hit⟩ := span
        exact ⟨0,s,hs,hm,by simp only [eq,sub_zero,hit,implies_true],fun _ => ⟨rfl,hl,hh⟩⟩
      obtain ⟨r,s,hs,hm,hit⟩ := arc good he
      exact ⟨r,s,hs,hm,hit,fun eq' => (eq eq').elim⟩
    have eq : mark A e = mask r s := by funext i; simp [mark,mask,shape]
    have rule := bills r ⟨s-1,by omega⟩
    simp only [Charge,Nat.sub_add_cancel hs] at rule
    unfold bonus
    rw [eq,one_block r hm shape]
    refine le_trans (Nat.add_le_add_left ?_ _) rule
    split
    · rename_i eu
      rw [if_pos (pick eu)]
    exact Nat.zero_le _
  rw [sum_add_distrib,sum_add_distrib,sum_const,smul_eq_mul,mul_comm _ d,
    sum_ite_eq',if_pos hu,sum_add_distrib,← mul_sum,mass good] at price
  by_contra! h
  have lo' := Nat.add_le_add_right (Nat.add_le_add (at_spots good qs)
    (Nat.mul_le_mul_left d (show limit+1 ≤ (active A).card from h))) z
  exact gap.not_ge (lo'.trans (price.trans (Nat.add_le_add_left (allowed good priv ys) _)))

theorem anchor (good : Good k A) (priv : Private A)
    {d z lo hi limit : ℕ} {qs : List (Spot m)} {ys : Gifts m}
    (bills : Bills qs ys d z lo hi)
    (gap : d*(m*k) + (k-1)*gift ys < events qs * k + d*(limit+1) + z)
    (u : Fin n) (hu : u ∈ active A)
    (size : lo ≤ (supportAt A u).card ∧ (supportAt A u).card ≤ hi) :
    (active A).card ≤ limit := by
  obtain ⟨r,s,hs,hm,shape⟩ := arc good hu
  rw [one_block r hm shape] at size
  let B := fun i => A (i+r)
  have same : active A = active B := by
    ext e
    rw [mem_active,mem_active]
    exact ⟨fun ⟨i,h⟩ => ⟨i-r,by simpa [B] using h⟩,fun ⟨i,h⟩ => ⟨i+r,h⟩⟩
  have own : Private B := by
    intro i
    obtain ⟨e,hit,miss⟩ := priv (i+r)
    exact ⟨e,hit,fun j ne => miss (j+r) (fun eq => ne (add_right_cancel eq))⟩
  rw [same] at hu ⊢
  exact anchored (good.rotate r) own bills gap u hu
    ⟨s,hs,hm,size.1,size.2,fun i => by simp [shape]⟩

end ThreeD
