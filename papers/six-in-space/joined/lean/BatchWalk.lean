import BatchPair

/-!
Take s matched chords pᵢqᵢ in increasing order, and the s+1
interleaved chords from each previous p to the next q. The outer
endpoints are P 0 and Q s. The count at a mark is independent of
which intermediate labels we selected.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

abbrev Seq := ℕ → ℝ

def Steps (P Q : Seq) (s : ℕ) :=
  ∀ i < s, P i < P (i+1) ∧ P (i+1) < Q i ∧ Q i < Q (i+1)

def partialSum (P Q : Seq) (s : ℕ) (t y : ℝ) :=
  ∑ i ∈ range s, pair (P i) (P (i+1)) (Q i) t y

def zig (P Q : Seq) (s : ℕ) (t y : ℝ) :=
  partialSum P Q s t y + under (P s) (Q s) t y

variable {P Q : Seq} {s : ℕ} {t y : ℝ}

theorem Steps.down (a : Steps P Q (s+1)) : Steps P Q s :=
  fun i h => a i (by omega)

theorem step_sum (P Q : Seq) (s : ℕ) (t y : ℝ) :
    partialSum P Q (s+1) t y =
      partialSum P Q s t y + pair (P s) (P (s+1)) (Q s) t y := by
  simp only [partialSum,sum_range_succ]

theorem between (a : Steps P Q s) (hy : 0 < y) :
    s + under (P 0) (Q 0) t y ≤ zig P Q s t y ∧
    s + under (P s) (Q s) t y ≤ zig P Q s t y := by
  induction s with
  | zero => simp [zig,partialSum]
  | succ n ih =>
    obtain ⟨l,r⟩ := ih a.down
    obtain ⟨x,u,z⟩ := a n (by omega)
    obtain ⟨v,w⟩ := compare (t:=t) x u z hy
    unfold zig at *
    rw [step_sum]
    omega

theorem on_axis (a : Steps P Q s) (last : P s < Q s) (t : ℝ) :
    zig P Q s t 0 + tick (Q s ≤ t) = s + tick (P 0 < t) := by
  have v : partialSum P Q s t 0 + tick (P s < t) = s + tick (P 0 < t) := by
    clear last
    induction s with
    | zero => simp [partialSum]
    | succ n ih =>
      obtain ⟨x,u,_⟩ := a n (by omega)
      rw [step_sum]
      have h := ih a.down
      have m := zero_pair x u t
      omega
  unfold zig
  have h := zero_low last t
  omega

theorem high_pair {a p q : ℝ} (ap : a < p) (pq : p < q) (pa : 0 < a) (qq : q < 1)
    (h : 0 < y) (z : ∀ u v, 0 < u → u < v → v < 1 → (t-u)*(v-t) < y) :
    pair a p q t y = 1 := by
  rw [pair,under,over,atSite,atSite,
    no (z a q pa (ap.trans pq) qq).not_gt,yes (z p q (pa.trans ap) pq qq),
    no (fun h' : t=p ∧ y=0 => h.ne' h'.2),no (fun h' : t=q ∧ y=0 => h.ne' h'.2)]

theorem high (a : Steps P Q s)
    (bounds : ∀ i ≤ s, 0 < P i ∧ P i < Q i ∧ Q i < 1)
    (h : 0 < y) (z : ∀ u v, 0 < u → u < v → v < 1 → (t-u)*(v-t) < y) :
    zig P Q s t y = s := by
  obtain ⟨x,u,r⟩ := bounds s le_rfl
  unfold zig partialSum
  rw [under,no (z _ _ x u r).not_gt,add_zero]
  trans ∑ _ ∈ range s, 1
  · refine sum_congr rfl fun i hi => ?_
    obtain ⟨w,m,_⟩ := a i (mem_range.mp hi)
    obtain ⟨p,_,q⟩ := bounds i (mem_range.mp hi).le
    exact high_pair w m p q h z
  simp

end Joined.Batch
