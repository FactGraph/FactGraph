import JoinedBudget

/-!
Rotate the side calculation in three ways. The count at every
non-marked point of the polygon is at least the target depth.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}
variable {p : Pt}

def depth (b h : ℕ) := 3*expected b h + sharedN b h + 2*reserve h
def score (b h : ℕ) := 3*depth b h + 3*b*mass h
def side (b h : ℕ) (p : Pt) :=
  along b h p + charges b h p.a + reserve h*tick (0 < p.a) + reserve h*tick (p = tip)
def tally (b h : ℕ) (p : Pt) := side b h p + side b h p.rot + side b h p.rot.rot

theorem turn (b h : ℕ) (p : Pt) : tally b h p.rot = tally b h p := by
  rw [tally,tally,Pt.turn]
  omega

theorem paid (hb : 0 < b) (h : ℕ) : Pays (dots b (h+1)) (score b (h+1)) (tally b (h+1)) := by
  have s := sites hb (h+1)
  have positive : Pays (dots b (h+1)) 1 (fun p => tick (0 < p.a)) :=
    Pays.one ((Flat.const 0).cut Flat.a) ⟨tip,s.head,zero_lt_one⟩
  have r := (((along_paid hb (h+1)).add (charges_paid hb h)).add
    (positive.many (reserve (h+1)))).add (s.tip_single.many (reserve (h+1)))
  have n := r.rot s.next
  have all := (r.add n).add (n.rot s.next)
  convert all using 1
  unfold score depth
  ring

theorem above (hb : 0 < b) (h : ℕ) (r : 0 ≤ p.t ∧ p.t ≤ 1)
    (c : 0 < p.c) : along b h p = expected b h := by
  have pe := (curve_bound hb h).1.pos
  apply top hb
  · exact div_pos (add_pos_of_pos_of_nonneg c (mul_nonneg (mul_nonneg pe.le r.1)
      (sub_nonneg.mpr r.2))) pe
  intro x y hx hy hz
  rw [above_line pe,line]
  exact add_pos_of_nonneg_of_pos c.le
    (secant_pos pe (by linarith) (by linarith) (by linarith) (by linarith) r.1 r.2)

theorem unroll (b h : ℕ) (p : Pt) :
    tally b h p = along b h p + along b h p.rot + along b h p.rot.rot +
      (charges b h p.a + charges b h p.b + charges b h p.c) +
      reserve h * (tick (0 < p.a) + tick (0 < p.b) + tick (0 < p.c)) +
      reserve h * (tick (p = tip) + tick (p.rot = tip) + tick (p.rot.rot = tip)) := by
  unfold tally side
  rw [show p.rot.a = p.b by rfl,show p.rot.rot.a = p.c by rfl]
  ring

theorem outer (hb : 0 < b) (h : ℕ) (r : Away (dots b (h+1)) p) (c : p.c ≤ 0) :
    depth b (h+1) ≤ tally b (h+1) p := by
  have s := sites hb (h+1)
  have g := s.clear r
  have t := s.clear (r.rot s.next)
  have u := s.clear ((r.rot s.next).rot s.next)
  have a : p.a < 1 := t.2.2
  have d : p.b < 1 := u.2.2
  have unit := r.unit
  unfold Pt.total at unit
  have x : 0 < p.a := by linarith
  have z : 0 < p.b := by linarith
  have bound := at_side hb h r.unit g.2.1.2 c g.1
  rw [unroll,depth,above hb _ t.2.1 x,above hb _ u.2.1 z,
    yes x,yes z,no c.not_gt,mul_comm (reserve _) (1+1+0)]
  omega

theorem coverage (hb : 2 ≤ b) (h : ℕ) (p : Pt) (r : Away (dots b (h+1)) p) :
    depth b (h+1) ≤ tally b (h+1) p := by
  have pos : 0 < b := by omega
  have s := sites pos (h+1)
  rcases le_or_gt p.c 0 with c|c
  · exact outer pos h r c
  rcases le_or_gt p.a 0 with x|x
  · rw [← turn]
    exact outer pos h (r.rot s.next) x
  rcases le_or_gt p.b 0 with z|z
  · rw [← turn,← turn]
    exact outer pos h ((r.rot s.next).rot s.next) z
  have g := s.clear r
  have t := s.clear (r.rot s.next)
  have u := s.clear ((r.rot s.next).rot s.next)
  have bound := center hb h r.unit t.2.2.le u.2.2.le g.2.2.le
  rw [unroll,depth,above pos _ g.2.1 c,above pos _ t.2.1 x,
    above pos _ u.2.1 z,yes x,yes z,yes c,mul_comm (reserve _) (1+1+1)]
  omega

end Joined

/-!
Tight counts at every mark, followed by the lifting lemma. The last
statement concerns ordinary finite sets in three dimensions.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}
variable {p : Pt} {q : ℕ}

theorem corner (hb : 0 < b) (h : ℕ) :
    tally b (h+1) tip = depth b (h+1) := by
  have s := sites hb (h+1)
  have head : along b (h+1) tip = expected b (h+1) := by
    have te : tip.t = 0 := by norm_num [Pt.t,tip]
    rw [along,te]
    exact outside hb _ (by rw [height,te]; simp [tip,sag]) (.inl (ends hb).1)
  have last : along b (h+1) tip.rot.rot = expected b (h+1) := by
    have te : tip.rot.rot.t = 1 := by norm_num [Pt.t,tip,Pt.rot]
    rw [along,te]
    exact outside hb _ (by rw [height,te]; simp [tip,sag,Pt.rot]) (.inr (ends hb).2.2)
  have mid := above hb (h+1) (s.form _ (s.next _ s.head)).span zero_lt_one
  have one : tip.rot ≠ tip := by intro e; norm_num [tip,Pt.rot] at e
  have two : tip.rot.rot ≠ tip := by intro e; norm_num [tip,Pt.rot] at e
  rw [unroll,mid,head,last,depth,no one,no two,yes (rfl : tip = tip),
    show tip.a = 1 from rfl,show tip.b = 0 from rfl,show tip.c = 0 from rfl,
    charges_one hb,charges_zero hb h le_rfl,yes zero_lt_one,no (lt_irrefl (0:ℝ))]
  ring

theorem on_bow (hb : 0 < b) (m : mark b (h+1) t) :
    tally b (h+1) (onBow (curve b (h+1)) t) = depth b (h+1) := by
  let p := onBow (curve b (h+1)) t
  have s := sites hb (h+1)
  have d := s.bend
  have x := mark_bounds hb m
  have r := on_bounds d.pos d.small x.1 x.2
  have a : 0 < p.a := r.1
  have c : 0 < p.b := r.2.2.1
  have neg : p.c < 0 := r.2.2.2.2.1
  have pa : p.a < 1 := r.2.1
  have pb : p.b < 1 := r.2.2.2.1
  have one : p ≠ tip := fun e => pa.ne (congrArg Pt.a e)
  have two : p.rot ≠ tip := fun e => pb.ne (congrArg Pt.a e)
  have three : p.rot.rot ≠ tip := fun e => (neg.trans zero_lt_one).ne (congrArg Pt.a e)
  have yesP := s.next p (on_mark m)
  have count : charges b (h+1) p.a + charges b (h+1) p.b = sharedN b (h+1) :=
    at_mark hb m
  have all : along b (h+1) p = expected b (h+1) := by
    unfold along p
    rw [on_t,low_site]
    rcases m with rfl|rfl|⟨j,g⟩
    · exact at_west hb _
    · exact at_east hb _
    exact label j g
  change tally _ _ p = _
  rw [unroll,depth,all,above hb _ (s.form _ yesP).span a,
    above hb _ (s.form _ (s.next _ yesP)).span c,count,charges_zero hb h neg.le,
    no one,no two,no three,yes a,yes c,no neg.le.not_gt]
  ring

theorem tight (hb : 0 < b) (h : ℕ) (p : Pt) (r : dots b (h+1) p) :
    tally b (h+1) p = depth b (h+1) := by
  have first (w) (k : firstMark b (h+1) w) : tally b (h+1) w = depth b (h+1) := by
    rcases k with rfl|⟨t,m,rfl⟩
    · exact corner hb _
    exact on_bow hb m
  rcases r with k|k|k
  · exact first _ k
  · rw [← turn]; exact first _ k
  rw [← turn,← turn]; exact first _ k

theorem positive (b h : ℕ) : 0 < depth b h := by unfold depth expected; positivity

theorem finite_bound (hb : 2 ≤ b) (hh : 0 < h) (bound : sufficient 3 (depth b h-1) q) :
    score b h ≤ q := by
  obtain ⟨h,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hh.ne'
  have pos : 0 < b := by omega
  have s := sites pos (h+1)
  exact use_ledger s.fin s.unit (paid pos h) (tight pos h) (coverage hb h) (positive _ _) bound

end Joined
