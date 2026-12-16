import BatchGroups

/-!
An added depth of j uses 3j cuts plus a bonus of j−2 for j≥2.
Each group has 2^L labels, so no batch here adds more than 2^L+1.
Take as many full batches as fit, then a last smaller one.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {S : Region} {r t n j b L K a c v : ℕ}

theorem Holds.add (x : Holds S r a) (y : Holds S t b) : Holds S (r+t) (a+b) := by
  obtain ⟨f,p,u,x⟩ := x
  obtain ⟨g,q,w,y⟩ := y
  exact ⟨_,p.add q,fun z k => congrArg₂ (·+·) (u z k) (w z k),
    fun z h => Nat.add_le_add (x z h) (y z h)⟩

theorem Holds.repeat (x : Holds S r a) (m : ℕ) : Holds S (m*r) (m*a) := by
  obtain ⟨f,p,u,d⟩ := x
  exact ⟨_,p.mul m,fun z k => congrArg (m*·) (u z k),
    fun z h => Nat.mul_le_mul_left m (d z h)⟩

theorem batch (hb : 2 ≤ b) (sz : j ≤ 2^L+1) :
    Holds (dots b L) j (3*j+(j-2)) := by
  match j with
  | 0 => exact ⟨_,Pays.zero,fun _ _ => rfl,fun _ _ => le_rfl⟩
  | 1 => exact ⟨_,three_cuts (sites (by omega : 0 < b) L),fun _ _ => rfl,fun _ _ => le_rfl⟩
  | j+2 =>
    rw [show 3*(j+2)+(j+2-2) = 4*(j+1)+2 by omega]
    exact several hb (show 0 < j+1 by omega) (by omega : j+1 ≤ 2^L)

def gain (n r : ℕ) := r/n*(n-2)+(r%n-2)

theorem split_count (pn : 2 ≤ n) (sz : r = c*n+t) (u : t < n) :
    gain n r = c*(n-2)+(t-2) := by
  have pos : 0 < n := by omega
  have lo : c ≤ r/n := (Nat.le_div_iff_mul_le pos).mpr (by omega)
  have hi : r/n < c+1 := (Nat.div_lt_iff_lt_mul pos).mpr (by rw [Nat.add_mul];omega)
  have d : r/n = c := by omega
  have identity := Nat.div_add_mod r n
  rw [d,mul_comm n] at identity
  rw [gain,d,show r%n=t by omega]

theorem div_rem (r n : ℕ) : r = r/n*n + r%n := by
  rw [mul_comm,Nat.div_add_mod]

theorem gain_step (pn : 2 ≤ n) (r : ℕ) :
    gain n r ≤ gain n (r+1) ∧ gain n (r+1) ≤ gain n r+1 := by
  have g := div_rem r n
  have a := Nat.mod_lt r (by omega : 0 < n)
  rcases Nat.eq_or_lt_of_le (show r%n+1 ≤ n by omega) with e|e
  · have h : r+1 = (r/n+1)*n+0 := by rw [Nat.add_mul]; omega
    rw [split_count pn g a,split_count pn h (by omega),Nat.add_mul,one_mul]
    omega
  rw [split_count pn g a,split_count pn (show r+1 = r/n*n+(r%n+1) by omega) e]
  omega

theorem gain_mono (pn : 2 ≤ n) (rt : r ≤ t) :
    gain n r ≤ gain n t ∧ gain n t+r ≤ gain n r+t := by
  induction t, rt using Nat.le_induction with
  | base => omega
  | succ t _ ih => have z := gain_step pn t; omega

theorem gain_le (pn : 2 ≤ n) (r : ℕ) : gain n r ≤ r := by
  simpa [gain] using (gain_mono pn (Nat.zero_le r)).2

theorem gain_add (pn : 2 ≤ n) (sj : j ≤ n) (r : ℕ) :
    gain n r+(j-2) ≤ gain n (r+j) := by
  have g := div_rem r n
  have a := Nat.mod_lt r (by omega : 0 < n)
  rcases lt_or_ge (r%n+j) n with m|m
  · rw [split_count pn g a,split_count pn (show r+j = r/n*n+(r%n+j) by omega) m]
    omega
  have h : r+j = (r/n+1)*n+(r%n+j-n) := by rw [Nat.add_mul]; omega
  rw [split_count pn g a,split_count pn h (by omega),Nat.add_mul,one_mul]
  omega

theorem gain_best (pn : 2 ≤ n) (A : List ℕ) (bounded : ∀ j ∈ A, j ≤ n) :
    (A.map (fun j => j-2)).sum ≤ gain n A.sum := by
  induction A with
  | nil => simp
  | cons j A ih =>
    have x := ih fun i h => bounded i (List.mem_cons_of_mem j h)
    have v := gain_add pn (bounded j List.mem_cons_self) A.sum
    rw [List.map_cons,List.sum_cons,List.sum_cons,add_comm j]
    omega

def cap (L : ℕ) := 2^L+1
theorem enough (L : ℕ) : 2 ≤ cap L := by
  have t := Nat.two_pow_pos L
  unfold cap
  omega

theorem fill (hb : 2 ≤ b) (L r : ℕ) :
    Holds (dots b L) r (3*r+gain (cap L) r) := by
  let n := cap L
  let c := r/n
  let t := r%n
  have d : r = c*n+t := div_rem _ _
  have small : t < n := Nat.mod_lt r (lt_of_lt_of_le (by decide) (enough L))
  have all := ((batch hb (show n ≤ 2^L+1 by rfl)).repeat c).add
    (batch hb (show t ≤ 2^L+1 from small.le))
  rw [split_count (enough L) d small]
  convert all using 1
  change 3*r+(c*(n-2)+(t-2))=c*(3*n+(n-2))+(3*t+(t-2))
  rw [d]; ring

theorem improved (l : 0 < L) (hb : 2 ≤ b) (ha : 0 < a) (sz : K = a*cost L b+r) :
    a*score b L+3*r+gain (cap L) r ≤ needed (K-1) := by
  rw [← cost_eq l] at sz
  obtain ⟨h,rfl⟩ := Nat.exists_eq_succ_of_ne_zero l.ne'
  have pos : 0 < b := by omega
  have s := sites pos (h+1)
  have base : Holds (dots b (h+1)) (depth b (h+1)) (score b (h+1)) :=
    ⟨_,paid pos h,tight pos h,coverage hb h⟩
  obtain ⟨f,y,u,z⟩ := (base.repeat a).add (fill hb (h+1) r)
  rw [← sz] at u z
  rw [← add_assoc] at y
  have kt : 0 < K := sz.symm ▸ Nat.add_pos_left (Nat.mul_pos ha (positive _ _)) _
  exact use_ledger s.fin s.unit y u z kt (least_needed _).1

end Joined.Batch
