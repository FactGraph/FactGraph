import JoinedBridge

/-!
The first and last columns are single endpoints. Each interior
column is an entire group of labels. Column numbers start at zero.
The cuts across a gap use the same index once from each column.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

def west (b : ℕ) := 48*margin b
def east (b : ℕ) := 1-west b

theorem west_eq (u : Fin b) (zero : u.val = 0) : west b = start u := by
  unfold west start mid margin
  rw [zero,Nat.cast_zero]
  ring

theorem east_eq (u : Fin b) (last : u.val+1=b) : east b = Nested.stop u := by
  have he := west_eq u.rev (by rw [Fin.val_rev]; omega)
  rw [east,he,(turn_block u).2.1]
  ring

theorem ends (hb : 0 < b) : 0 < west b ∧ west b < east b ∧ east b < 1 := by
  obtain ⟨p,_⟩ := margin_bounds hb
  have hg : margin b ≤ 1/100 := by
    have B : (1:ℝ) ≤ b := by exact_mod_cast hb
    nlinarith [scaled hb]
  unfold east west
  constructor
  · positivity
  constructor <;> linarith

def column (b h : ℕ) : ℕ → Tree
  | 0 => .leaf (west b)
  | j+1 => if hj : j < b then cluster h ⟨j,hj⟩ else .leaf (east b)

@[simp] theorem col (h : ℕ) (u : Fin b) :
    column b h (u.val+1) = cluster h u := by simp [column,u.isLt]

@[simp] theorem last_col (b h : ℕ) : column b h (b+1) = .leaf (east b) := by
  simp [column]

theorem cover (h : ℕ) (u : Fin b) :
    (column b h u.val).hi ≤ start u ∧ Nested.stop u ≤ (column b h (u.val+2)).lo := by
  constructor
  · cases hi : u.val with
    | zero => exact (west_eq u hi).le
    | succ i =>
      let v : Fin b := ⟨i,by omega⟩
      have lt : v < u := by change i < _; omega
      have he : column b h (i+1) = cluster h v := col h v
      rw [he]
      exact (built h v).space.order.2.2.1.le.trans (ordered lt).le
  rcases Nat.eq_or_lt_of_le u.isLt with last|more
  · rw [show u.val+2=b+1 by omega,last_col]
    exact (east_eq u last).symm.le
  let v : Fin b := ⟨u.val+1,more⟩
  have lt : u < v := Nat.lt_succ_self _
  rw [show column b h (u.val+2) = cluster h v from col h v]
  exact (ordered lt).le.trans (built h v).space.order.1.le

def before (h : ℕ) (u : Fin b) := (column b h u.val).hi
def after (h : ℕ) (u : Fin b) := (column b h (u.val+2)).lo

theorem placed (h : ℕ) (u : Fin b) :
    Good (curve b h) h (before h u) (after h u) (cluster h u) :=
  (built h u).wider (cover h u).1 (cover h u).2

theorem gap (hb : 0 < b) (h : ℕ) (ib : i ≤ b) :
    (column b h i).hi < (column b h (i+1)).lo := by
  rcases ib.eq_or_lt with rfl|lt
  · let u : Fin i := ⟨i-1,by omega⟩
    have last : u.val+1 = i := by change i-1+1=i; omega
    have eq : column i h i = cluster h u := by
      calc
        _ = column i h (u.val+1) := congrArg (column i h) last.symm
        _ = _ := col h u
    rw [eq,last_col,Tree.lo,east_eq u last]
    exact (built h u).space.order.2.2.1
  let u : Fin b := ⟨i,lt⟩
  rw [show column b h (i+1) = cluster h u from col h u]
  exact (placed h u).space.order.1

theorem limits (hb : 0 < b) (h i : ℕ) :
    0 < (column b h i).lo ∧ (column b h i).lo ≤ (column b h i).hi ∧
    (column b h i).hi < 1 := by
  have endpt := ends hb
  cases i with
  | zero => simp only [column,Tree.lo,Tree.hi]; exact ⟨endpt.1,le_rfl,by linarith⟩
  | succ i =>
    simp only [column]
    split
    · rename_i hi
      have x := (built h ⟨i,hi⟩).space.order
      have z := interval (b:=b) ⟨i,hi⟩
      exact ⟨z.1.trans x.1,x.2.1,x.2.2.1.trans z.2⟩
    simp only [Tree.lo,Tree.hi]
    exact ⟨endpt.1.trans endpt.2.1,le_rfl,endpt.2.2⟩

theorem separate (hb : 0 < b) (h : ℕ) (lt : i < j) (le : j ≤ b+1) :
    (column b h i).hi < (column b h j).lo := by
  induction j with
  | zero => omega
  | succ j ih =>
    have step := gap hb h (show j ≤ b by omega)
    rcases Nat.eq_or_lt_of_le (show i ≤ j by omega) with rfl|k
    · exact step
    exact (ih k (by omega)).trans ((limits hb h j).2.1.trans_lt step)

end Joined

/-!
List the labels in each column. The proof requires no particular
order for that list. There are b+1 rows of links across b groups.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h i j : ℕ} {t y : ℝ}

/-- Adjacent lists run in opposite orders. All earlier counts use
only the bijection. The order also provides links across trimmed ends. -/
def byRank (h : ℕ) (u : Fin b) : Fin (2^h) ↪o ℝ :=
  (cluster h u).labels.orderEmbOfFin ((built h u).card.trans (built h u).size)

def rankAt (h : ℕ) (u : Fin b) : Equiv.Perm (Fin (2^h)) :=
  if u.val % 2 = 0 then Equiv.refl _ else Fin.revPerm

def num (h : ℕ) (u : Fin b) (j : Fin (2^h)) := byRank h u (rankAt h u j)

theorem byRank_mem (h : ℕ) (u : Fin b) (i : Fin (2^h)) :
    (cluster h u).has (byRank h u i) :=
  ((cluster h u).mem_labels _).mp (orderEmbOfFin_mem _ _ _)

theorem enumeration (h : ℕ) (u : Fin b) : Lists (cluster h u) (num h u) := by
  refine ⟨fun _ => byRank_mem h u _,fun f => ?_⟩
  let E := (rankAt h u).trans ((cluster h u).labels.orderIsoOfFin
    ((built h u).card.trans (built h u).size)).toEquiv
  rw [← Finset.sum_attach (cluster h u).labels]
  exact Fintype.sum_equiv E _ (fun j => f j.val) fun _ => rfl

def path (b h : ℕ) : ℕ → Fin (2^h) → ℝ
  | 0 => fun _ => west b
  | i+1 => if hi : i < b then num h ⟨i,hi⟩ else fun _ => east b

@[simp] theorem on_col (h : ℕ) (u : Fin b) : path b h (u.val+1) = num h u := by
  simp [path,u.isLt]

@[simp] theorem end_col (b h : ℕ) : path b h (b+1) = fun _ => east b := by
  simp [path]

theorem bounds (b i : ℕ) (j : Fin (2^h)) :
    (column b h i).lo ≤ path b h i j ∧ path b h i j ≤ (column b h i).hi := by
  cases i with
  | zero => exact ⟨le_rfl,le_rfl⟩
  | succ i =>
    by_cases hi : i < b
    · simp only [column,path,dif_pos hi]
      exact (built h ⟨i,hi⟩).range ((enumeration h _).label j)
    simp [path,column,hi,Tree.lo,Tree.hi]

theorem unit (hb : 0 < b) (i : ℕ) (j : Fin (2^h)) :
    0 < path b h i j ∧ path b h i j < 1 :=
  ⟨(limits hb h i).1.trans_le (bounds b i j).1,
    (bounds b i j).2.trans_lt (limits hb h i).2.2⟩

theorem step (hb : 0 < b) (ib : i ≤ b) (j : Fin (2^h)) :
    path b h i j < path b h (i+1) j :=
  (bounds b i j).2.trans_lt ((gap hb h ib).trans_le (bounds b (i+1) j).1)

def row (b h i : ℕ) (t y : ℝ) :=
  ∑ j : Fin (2^h), over (path b h i j) (path b h (i+1) j) t y

theorem row_full (b h i : ℕ) (t y : ℝ)
    (high : ∀ j, (t-path b h i j)*(path b h (i+1) j-t) < y) :
    row b h i t y = 2^h := by
  unfold row
  rw [sum_congr rfl (g:=fun _ => 1) (fun j _ => show over _ _ _ _ = 1 from yes (high j))]
  simp

theorem clear (hb : 0 < b) (ib : i ≤ b) (pos : 0 ≤ y)
    (out : t < (column b h i).lo ∨ (column b h (i+1)).hi < t) :
    row b h i t y = 2^h := by
  apply row_full
  intro j
  have lt := step hb ib j
  apply lt_of_lt_of_le _ pos
  rcases out with out|out
  · have q := out.trans_le (bounds b i j).1
    exact mul_neg_of_neg_of_pos (by linarith) (by linarith)
  have q := (bounds b (i+1) j).2.trans_lt out
  exact mul_neg_of_pos_of_neg (by linarith) (by linarith)

end Joined
