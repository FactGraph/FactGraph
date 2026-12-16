import SixCross

/-!
The crossing lies in both open segments, so each of its two
coordinates is strictly between the values at the gap endpoints.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

variable {e A B a b p q t y : ℝ} {u : Tree} {h : ℕ}

def place (e t y : ℝ) : Pt :=
  ⟨edgeA e t-e*y/2,edgeB e t-e*y/2,e*y-sag e t⟩

@[simp] theorem place_unit (e t y) : (place e t y).total = 1 := by
  simp only [Pt.total,place,edgeA,edgeB]
  ring

@[simp] theorem place_t (e t y) : (place e t y).t = t := by
  simp only [Pt.t,place,edgeA,edgeB]
  ring

theorem place_height (he : 0 < e) : height e (place e t y) = y := by
  rw [height,place_t]
  change (e*y-sag e t+sag e t)/e = _
  rw [sub_add_cancel,mul_div_cancel_left₀ _ he.ne']

def meet (A B p q : ℝ) := (p*B-A*q)/(p+B-A-q)

theorem meet_cross (ha : 0 ≤ A) (hb : B ≤ 1) (left : A < p) (mid : p < q)
    (right : q < B) :
    let t := meet A B p q
    Cross A B p q t ((t-A)*(q-t)) := by
  have d : 0 < p+B-A-q := by linarith
  have eq := div_mul_cancel₀ (p*B-A*q) d.ne'
  unfold meet
  refine ⟨left,(lt_div_iff₀ d).mpr ?_,(div_lt_iff₀ d).mpr ?_,right,ha,hb,rfl,?_⟩
  · nlinarith [mul_pos (sub_pos.mpr left) (sub_pos.mpr mid)]
  · nlinarith [mul_pos (sub_pos.mpr right) (sub_pos.mpr mid)]
  linarith

theorem Good.gap_ends (s : Good e h a b u) (gap : u.gap p q) :
    u.has p ∧ u.has q := by
  induction s with
  | leaf => contradiction
  | fork _ x z l r =>
    rcases gap with f|f|⟨rfl,rfl⟩
    · exact ⟨.inl (l f).1,.inl (l f).2⟩
    · exact ⟨.inr (r f).1,.inr (r f).2⟩
    exact ⟨.inl x.edges.2,.inr z.edges.1⟩

private theorem interpolate (lo : a < t) (hi : t < b) (f : y = (t-a)*(b-t)) :
    ∃ i j : ℝ, 0 < i ∧ 0 < j ∧ i+j=1 ∧
      (place e t y).vec = i • (onBow e a).vec + j • (onBow e b).vec := by
  have d := sub_pos.mpr (lo.trans hi)
  refine ⟨(b-t)/(b-a),(t-a)/(b-a),div_pos (sub_pos.mpr hi) d,
    div_pos (sub_pos.mpr lo) d,?_,?_⟩
  · rw [← add_div, show b-t+(t-a)=b-a by ring,div_self d.ne']
  subst y
  ext k
  fin_cases k <;> simp [Pt.vec,place,onBow,edgeA,edgeB,sag] <;> field_simp <;> ring

theorem place_mem {S : Region} (lo : a < t) (hi : t < b) (f : y = (t-a)*(b-t))
    (x : S (onBow e a)) (z : S (onBow e b)) :
    (place e t y).vec ∈ hull S := by
  obtain ⟨i,j,ip,jp,u,g⟩ := interpolate (e:=e) lo hi f
  rw [g]
  have mem {v} (q : S v) : v.vec ∈ hull S := by
    apply subset_convexHull ℝ
    exact ⟨⟨v,q⟩,rfl⟩
  exact convex_convexHull ℝ _ (mem x) (mem z) ip.le jp.le u

theorem incB (bend : Bend e) (x : 0 < a) (z : a < b) (w : b < 1) :
    edgeB e a < edgeB e b := by
  rw [← edge_rev,← edge_rev,decA bend.pos bend.small
    (by linarith) (by linarith) (by linarith) (by linarith)]
  linarith

private theorem between (bend : Bend e) (aa : 0 < a) (bb : b < 1)
    (lo : a < t) (hi : t < b) (f : y = (t-a)*(b-t)) :
    edgeA e b < (place e t y).a ∧ (place e t y).a < edgeA e a ∧
    edgeB e a < (place e t y).b ∧ (place e t y).b < edgeB e b ∧
    (place e t y).c < 0 := by
  obtain ⟨i,j,ip,jp,u,g⟩ := interpolate (e:=e) lo hi f
  have za := congrFun g 0
  have zb := congrFun g 1
  have zc := congrFun g 2
  change (place e t y).a = i*edgeA e a+j*edgeA e b at za
  change (place e t y).b = i*edgeB e a+j*edgeB e b at zb
  change (place e t y).c = i*(-sag e a)+j*(-sag e b) at zc
  have ab := lo.trans hi
  have d := (decA bend.pos bend.small aa (ab.trans bb) (aa.trans ab) bb).mpr ab
  have m := incB bend aa ab bb
  have s := (sag_bounds bend.pos aa (ab.trans bb)).1
  have w := (sag_bounds bend.pos (aa.trans ab) bb).1
  refine ⟨?_,?_,?_,?_,?_⟩
  · nlinarith only [za,congrArg (fun x => x*edgeA e b) u, mul_lt_mul_of_pos_left d ip]
  · nlinarith only [za,congrArg (fun x => x*edgeA e a) u, mul_lt_mul_of_pos_left d jp]
  · nlinarith only [zb,congrArg (fun x => x*edgeB e a) u, mul_lt_mul_of_pos_left m jp]
  · nlinarith only [zb,congrArg (fun x => x*edgeB e b) u, mul_lt_mul_of_pos_left m ip]
  linarith [mul_pos ip s,mul_pos jp w]

theorem Cross.coordinates (s : Cross A B p q t y) (bend : Bend e)
    (aa : 0 < A) (bb : B < 1) :
    edgeA e q < (place e t y).a ∧ (place e t y).a < edgeA e p ∧
    edgeB e p < (place e t y).b ∧ (place e t y).b < edgeB e q ∧
    (place e t y).c < 0 := by
  obtain ⟨g,_,_,j,c⟩ := between bend aa (s.right.trans bb) (s.left.trans s.low) s.high s.first
  obtain ⟨_,m,n,_,_⟩ := between bend (aa.trans s.left) bb s.low (s.high.trans s.right) s.second
  exact ⟨g,m,n,j,c⟩

end Nested
