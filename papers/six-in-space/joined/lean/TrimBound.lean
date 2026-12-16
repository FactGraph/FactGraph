import TrimLinks
import JoinedPadding

/-!
Delete d links. A link that is removed costs one hit at each
retained mark and at most one elsewhere. All other costs here
come from cuts that have lost their last marked hit.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Trim
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h u K d : ℕ}

def budget (b u i : ℕ) := if 0 < i ∧ i < b then u else 0

theorem row_plan (hb : 0 < b) (small : u ≤ 2^h) (i : Fin (b+1)) :
    Can (kept b h u) (2^h) 0 (budget b u i)
      (fun p => row b h i.val p.t (height (curve b h) p)) := by
  let q (j : Fin (2^h)) := tick (eligible b h u i j)
  have part (j : Fin (2^h)) :
      Can (kept b h u) 1 0 (q j)
        (fun p => over (path b h i j) (path b h (i.val+1) j) p.t (height (curve b h) p)) := by
    have pay := (shape hb h u).upper (unit hb i j).1 (unit hb (i.val+1) j).1
    unfold q
    by_cases hit : eligible b h u i j
    · rw [yes hit]
      apply Can.free pay (fun _ m => covers hb (by omega) j hit m)
      intro p
      unfold over
      by_cases r : (p.t-path b h i j)*(path b h (i.val+1) j-p.t) < height (curve b h) p
      · rw [yes r]
      rw [no r]
      omega
    rw [no hit]
    exact Can.keep pay
  have all := Can.sum (q:=q) (F:=fun j : Fin (2^h) => fun p =>
    over (path b h i j) (path b h (i.val+1) j) p.t (height (curve b h) p))
    univ (fun j _ => part j)
  simp only [card_univ,Fintype.card_fin,Nat.mul_one,Nat.mul_zero] at all
  apply all.weaken le_rfl
  unfold budget
  split
  · rename_i hi
    let l : Fin b := ⟨i.val-1,by omega⟩
    let r : Fin b := ⟨i.val,hi.2⟩
    have e : l.val+1=i.val := by change i.val-1+1=i.val; omega
    have c := count (l:=l) (r:=r) e small
    rwa [e] at c
  omega

theorem capacity (hb : 0 < b) (u : ℕ) :
    (∑ i : Fin (b+1), budget b u i) = (b-1)*u := by
  obtain ⟨a,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hb.ne'
  rw [Fin.sum_univ_succ,Fin.sum_univ_castSucc]
  simp [budget]

theorem along_plan (hb : 0 < b) (small : u ≤ 2^h) :
    Can (kept b h u) (3*expected b h+b*mass h) (b*loss h u) ((b-1)*u) (along b h) := by
  let e := curve b h
  have s := shape hb h u
  have up := Can.sum (q:=fun i : Fin (b+1) => budget b u i)
    (F:=fun i : Fin (b+1) => fun p => row b h i.val p.t (height e p)) univ
    (fun i _ => row_plan hb small i)
  have down := Can.sum (q:=fun _ => 0)
    (F:=fun j : Fin b => fun p => floorRow h j p.t (height e p)) univ
    (fun j _ => one_group j small)
  have w := Can.keep ((s.single (west b) (retain (.inl rfl))).many (2^h))
  have z := Can.keep ((s.single (east b) (retain (.inr (.inl rfl)))).many (2^h))
  have all := ((up.add down).add w).add z
  simp only [card_univ,Fintype.card_fin,Nat.mul_zero,zero_add,add_zero,
    Finset.sum_const_zero,capacity hb] at all
  convert all using 1
  unfold expected
  ring

theorem plan (hb : 0 < b) (small : u ≤ 2^(h+1)) :
    Can (kept b (h+1) u) (score b (h+1)) (3*b*loss (h+1) u)
      (3*(b-1)*u) (tally b (h+1)) := by
  have s := shape hb (h+1) u
  have positive : Pays (kept b (h+1) u) 1 (fun p => tick (0 < p.a)) :=
    Pays.one ((Flat.const 0).cut Flat.a) ⟨tip,s.head,zero_lt_one⟩
  have other := ((corner_payment s.head hb h).add (positive.many (reserve (h+1)))).add
    (s.tip_single.many (reserve (h+1)))
  have r := (along_plan hb small).add (Can.keep other)
  have clean : Can (kept b (h+1) u) (3*expected b (h+1)+b*mass (h+1)+
      (sharedN b (h+1)+reserve (h+1)+reserve (h+1))) (b*loss (h+1) u) ((b-1)*u)
      (side b (h+1)) := by
    unfold side
    simpa only [add_zero,add_assoc] using r
  have n := clean.rot s.next
  have all := (clean.add n).add (n.rot s.next)
  convert all using 1
  · unfold score depth
    ring
  · ring
  · ring

theorem trim_bound (hb : 2 ≤ b) (hh : 0 < h) (small : u ≤ 2^h)
    (cap : d ≤ 3*(b-1)*u) (total : K+d = depth b h) (pos : 0 < K) :
    score b h ≤ needed (K-1) + 3*b*loss h u + d := by
  obtain ⟨h,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hh.ne'
  change K+d = depth b (h+1) at total
  change score b (h+1) ≤ needed (K-1) + 3*b*loss (h+1) u + d
  have j : 0 < b := by omega
  have s := shape j (h+1) u
  obtain ⟨z,F,c,p,m,y⟩ := plan j small d cap
  have exactAt (x) (r : kept b (h+1) u x) : F x = K := by
    have a := m x r
    rw [tight j h x (old_site r)] at a
    omega
  have away (x) (r : Away (kept b (h+1) u) x) : K ≤ F x := by
    have a := y x r
    have k := coverage hb h x (old_away r)
    omega
  have f := use_ledger s.fin s.unit p exactAt away pos (least_needed _).1
  omega

end Joined.Trim
