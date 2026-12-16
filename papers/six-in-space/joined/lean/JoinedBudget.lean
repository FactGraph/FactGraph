import JoinedCosts
import SixInside

/-!
For an interior point at least b−1 whole groups contribute. At some
corner the coordinate is at least a third. Since b is at least two,
the outside gap nearest that corner contributes as well.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}
variable {p : Pt}

def bonus (b : ℕ) (v : ℝ) := tick ((3:ℝ)/5 < b*v)

theorem center_corner (hb : 0 < b) (h : ℕ) (v : ℝ) :
    whole b v * mass (h+1) + 2^h * bonus b v ≤ charges b (h+1) v := by
  let F := towardA (curve b (h+1)) v
  have bulk : whole b v * mass (h+1) ≤ ∑ j : Fin b, (cluster (h+1) j).gaps F := by
    rw [whole,sum_mul]
    apply sum_le_sum
    intro j _
    by_cases q : (j.rev.val:ℝ)+3/5 < (b:ℝ)*v
    · rw [yes q,one_mul,← mul_one (mass _),← (built (h+1) j).gaps_const]
      apply Tree.gaps_le
      intro l r g
      have low := (rank (h+1) j (l:=l) (r:=r) (.inl g)).trans_lt q
      exact (yes (mul_lt_mul_iff_of_pos_left (by positivity : (0:ℝ)<b) |>.mp low)).ge
    rw [no q,zero_mul]; omega
  have last : bonus b v ≤ F (column b (h+1) b).hi (east b) := by
    let j : Fin b := ⟨b-1,by omega⟩
    have eq : j.val+1=b := by change b-1+1=b; omega
    have zero : j.rev.val=0 := by rw [Fin.val_rev]; omega
    apply tick_le
    intro hv
    have low := rank (h+1) j (l:=(cluster (h+1) j).hi) (r:=east b)
      (.inr (.inr ⟨rfl,east_eq j eq⟩))
    rw [zero,Nat.cast_zero,zero_add] at low
    exact (mul_lt_mul_iff_of_pos_left (by positivity : (0:ℝ) < b)).mp (low.trans_lt hv)
  have pay := Nat.mul_le_mul_left (2^h) last
  unfold F at bulk pay
  rw [charges,fees,Nat.add_sub_cancel]
  exact Nat.add_le_add (bulk.trans (Nat.le_add_right _ _)) pay

theorem center (hb : 2 ≤ b) (h : ℕ) (unit : p.total = 1)
    (a : p.a ≤ 1) (c : p.b ≤ 1) (d : p.c ≤ 1) :
    sharedN b (h+1) ≤ charges b (h+1) p.a + charges b (h+1) p.b +
      charges b (h+1) p.c + reserve (h+1) := by
  have q : b ≤ whole b p.a + whole b p.b + whole b p.c + 1 := by
    unfold Pt.total at unit
    have bound : (b:ℝ) < (whole b p.a:ℝ) + whole b p.b + whole b p.c + 2 := by
      linarith [round_up b a,round_up b c,round_up b d,congrArg (fun x => (b:ℝ)*x) unit]
    have ii : b < whole b p.a + whole b p.b + whole b p.c + 2 := by exact_mod_cast bound
    omega
  have part : 1 ≤ bonus b p.a + bonus b p.b + bonus b p.c := by
    have eq : (b:ℝ)*p.a + b*p.b + b*p.c = b := by rw [← mul_add,← mul_add]; change (b:ℝ)*p.total=b; rw [unit,mul_one]
    have num : (2:ℝ) ≤ b := by exact_mod_cast hb
    simp only [bonus]
    rcases lt_or_ge ((3:ℝ)/5) (b*p.a) with i|i
    · rw [yes i]; omega
    rcases lt_or_ge ((3:ℝ)/5) (b*p.b) with j|j
    · rw [yes j]; omega
    rw [yes (show (3:ℝ)/5 < b*p.c by linarith)]
    omega
  have one := Nat.mul_le_mul_right (mass (h+1)) q
  have two := Nat.mul_le_mul_left (2^h) part
  simp only [add_mul,one_mul] at one
  simp only [mul_add,mul_one] at two
  have pos : 0 < b := by omega
  have l := center_corner pos h p.a
  have m := center_corner pos h p.b
  have r := center_corner pos h p.c
  rw [sharedN,reserve,Nat.add_sub_cancel,pow_succ]
  omega

end Joined

/-!
Realise the tallies as affine cuts. Every link hits a corner, every
lower cut has an interior label, and each isolator hits its own mark.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

theorem lower_paid {u : Tree} {e a d : ℝ} {S : Region}
    (s : Good e h a d u) (form : Sites e S) (marks : ∀ t, u.has t → S (onBow e t)) :
    Pays S (2*u.n+mass h) (fun p => u.lowerCount a d p.t (height e p)) := by
  induction s with
  | @leaf a d t q => exact (form.single t (marks t rfl)).many 2
  | @fork j a d u v room left right i k =>
    have x := i fun t m => marks t (.inl m)
    have z := k fun t m => marks t (.inr m)
    have bottom := form.lower room.order.1 (room.le.trans_lt room.order.2.2.1)
      (marks u.lo (.inl left.edges.1))
    have cost : 2*(u.fork v).n+mass (j+1) =
        (2*u.n+mass j+(2*v.n+mass j))+u.n := by
      rw [Tree.n,mass]
      have eq := left.size
      omega
    rw [cost]
    exact (x.add z).add (bottom.many u.n)

theorem row_paid (hb : 0 < b) (h i : ℕ) :
    Pays (dots b h) (2^h) (fun p => row b h i p.t (height (curve b h) p)) := by
  have eq := Pays.sum (F:=fun j : Fin (2^h) => fun p =>
    over (path b h i j) (path b h (i+1) j) p.t (height (curve b h) p))
    univ fun j _ => (sites hb h).upper (unit hb i j).1 (unit hb (i+1) j).1
  simpa only [card_univ,Fintype.card_fin,Nat.mul_one,row] using eq

theorem along_paid (hb : 0 < b) (h : ℕ) :
    Pays (dots b h) (3*expected b h+b*mass h) (along b h) := by
  let e := curve b h
  have up := Pays.sum (F:=fun i : Fin (b+1) => fun p => row b h i.val p.t (height e p))
    univ fun i _ => row_paid hb h i.val
  have down := Pays.sum (n:=2*2^h+mass h)
    (F:=fun j : Fin b => fun p => floorRow h j p.t (height e p)) univ
    (fun j _ => by
      have d := lower_paid (placed h j) (sites hb h)
        (fun t m => on_mark (.inr (.inr ⟨j,m⟩)))
      rwa [(placed h j).size] at d)
  have w := ((sites hb h).single (west b) (on_mark (.inl rfl))).many (2^h)
  have z := ((sites hb h).single (east b) (on_mark (.inr (.inl rfl)))).many (2^h)
  have all := ((up.add down).add w).add z
  simp only [card_univ,Fintype.card_fin] at all
  convert all using 1
  unfold expected
  ring

theorem corner_payment {S : Region} (head : S tip) (hb : 0 < b) (h : ℕ) :
    Pays S (sharedN b (h+1)) (fun p => charges b (h+1) p.a) := by
  let F (p : Pt) := towardA (curve b (h+1)) p.a
  have paid (l r : ℝ) (s : slot b (h+1) l r) :
      Pays S 1 (fun p => F p l r) := by
    obtain ⟨j,f⟩ := s
    exact Pays.one ((Flat.const _).cut Flat.a) ⟨tip,head,(price _ _ f).2⟩
  have groups := Pays.sum (S:=S) (n:=mass (h+1))
    (F:=fun j : Fin b => fun p => (cluster (h+1) j).gaps (F p)) univ
    (fun j _ => by
      rw [← mul_one (mass _),← (built _ j).gaps_const]
      exact Tree.pay_gaps (F:=F) fun l r g => paid l r ⟨j,.inl g⟩)
  have a := (paid _ _ (first_slot hb (h+1))).many (2^h)
  have d := (paid _ _ (last_slot hb (h+1))).many (2^h)
  have all := (groups.add a).add d
  simp only [card_univ,Fintype.card_fin] at all
  convert all using 1
  unfold sharedN
  rw [pow_succ]
  omega

theorem charges_paid (hb : 0 < b) (h : ℕ) :
    Pays (dots b (h+1)) (sharedN b (h+1)) (fun p => charges b (h+1) p.a) :=
  corner_payment (sites hb (h+1)).head hb h

end Joined
