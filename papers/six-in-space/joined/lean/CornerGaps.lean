import CornerRotate

/-!
Each gap pays once at every mark and at least once near an
edge. A second hit supplies the local shortage between labels.
These facts apply to either kind of chain.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

abbrev CostFn := ℝ → ℝ → ℕ

structure Slots (T : Params) (e z : ℝ) (V : ℕ)
    (B : ℝ → ℝ → Prop) (F : CostFn → ℕ) : Prop where
  bend : Bend e
  small : e ≤ z
  valid : Valid T
  range : ∀ l r, B l r → 0 < l ∧ r < 1 ∧ l+2*z < r ∧ ∀ t, T t → t ≤ l ∨ r ≤ t
  mono : ∀ {g h}, (∀ l r, B l r → g l r ≤ h l r) → F g ≤ F h
  add : ∀ g h, F (fun l r => g l r+h l r) = F g+F h
  const : ∀ c, F (fun _ _ => c) = V*c
  flip : ∀ v, F (towardA e v) = F (towardB e v)
  pay : ∀ {f : Pt → CostFn}, (∀ l r, B l r → Pays (cloud e T) 1 (fun p => f p l r)) →
    Pays (cloud e T) V (fun p => F (f p))

namespace Slots

variable {T : Params} {e z : ℝ} {V : ℕ} {B : ℝ → ℝ → Prop} {F : CostFn → ℕ}
variable (s : Slots T e z V B F)
include s

theorem same {g h : CostFn} (eq : ∀ l r, B l r → g l r = h l r) : F g = F h :=
  le_antisymm (s.mono fun l r m => (eq l r m).le) (s.mono fun l r m => (eq l r m).ge)

theorem span {l r : ℝ} (m : B l r) : 0 < l ∧ r < 1 ∧ l+e < r := by
  obtain ⟨a,b,c,_⟩ := s.range l r m
  exact ⟨a,b,by linarith [s.bend.pos,s.small]⟩

theorem fees {l r : ℝ} (m : B l r) : 0 < edgeA e r ∧ edgeA e r < 1 := by
  obtain ⟨a,b,c⟩ := s.span m
  have d := on_bounds s.bend.pos s.bend.small (by linarith [s.bend.pos] : 0 < r) b
  exact ⟨d.1,d.2.1⟩

theorem edge_hits (a b : ℝ) (deep : 1-z ≤ a+b) :
    V ≤ F (towardA e a) + F (towardA e b) := by
  rw [s.flip b,← s.add,← mul_one V,← s.const]
  apply s.mono
  intro l r m
  obtain ⟨u,v,g,_⟩ := s.range _ _ m
  have p := s.bend.pos
  have q := s.small
  have x := (sag_bounds p u (by linarith : l < 1)).2
  have y := (sag_bounds p (by linarith : 0 < r) v).2
  have lt : edgeA e r + edgeB e l < a+b := by unfold edgeA edgeB; linarith
  unfold towardA towardB
  rcases lt_or_ge (edgeA e r) a with h|h
  · rw [yes h]; omega
  rw [yes (by linarith : edgeB e l < b)]
  omega

theorem get_pair {R Z : ℕ} {P : Tally}
    (ready : Pays (cloud e T) (3*R+Z) P)
    (left : P tip = R) (right : P tip.rot.rot = R)
    (high : ∀ p, (0 ≤ p.t ∧ p.t ≤ 1) → 0 < p.c → P p = R)
    (hit : ∀ t, T t → P (onBow e t) = R)
    (localHit : ∀ p, 0 < height e p → p.t ≤ 1 →
      R ≤ P p + F (crosses e p.t (height e p))) :
    Side T e z R V Z P (fun a => F (towardA e a)) := by
  refine ⟨s.bend,s.valid,ready,?_,?_,?_,left,right,high,?_,?_,s.edge_hits⟩
  · apply s.pay (f:=fun p => towardA e p.a)
    intro l r g
    exact Pays.one ((Flat.const _).cut Flat.a) ⟨tip,(frame s.bend s.valid).head,(s.fees g).2⟩
  · intro x hx
    rw [← mul_zero V,← s.const]
    exact s.same fun l r g => no (hx.trans_lt (s.fees g).1).not_gt
  · rw [← mul_one V,← s.const]
    exact s.same fun l r g => yes (s.fees g).2
  · intro t m
    refine ⟨hit t m,?_⟩
    rw [s.flip (edgeB _ _),← s.add,← mul_one V,← s.const]
    apply s.same
    intro l r g
    obtain ⟨x,y,k⟩ := s.span g
    exact just_one s.bend x y k (s.valid.bounds t m).1 (s.valid.bounds t m).2
      ((s.range _ _ g).2.2.2 t m)
  intro p unit le c deep
  have v := localHit p deep le
  have paid : F (fun l r => 1 + crosses e p.t (height e p) l r) ≤
      F (fun l r => towardA e p.a l r + towardB e p.b l r) := by
    apply s.mono
    intro l r g
    obtain ⟨x,y,k⟩ := s.span g
    exact both s.bend x y unit c k deep
  rw [s.add,s.add,s.const,mul_one,← s.flip p.b] at paid
  omega

end Slots

end Joined.Corner
