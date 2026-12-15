import SixBuild
import SixGaps
import SixContact

/-!
One side has b disjoint blocks. Reflection interchanges blocks j
and j.rev, including all of the short gaps inside a block.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h : ℕ} {x l r : ℝ}

def margin (b : ℕ) : ℝ := 1 / 100 / b
def mid (j : Fin b) : ℝ := (j.val+(1:ℝ)/2)/b
def start (j : Fin b) := mid j - 2*margin b
def stop (j : Fin b) := mid j + 2*margin b
def curve (b h : ℕ) := radius h (margin b)
def cluster (h : ℕ) (j : Fin b) := make h (mid j) (margin b)
def sample (h : ℕ) (j : Fin b) (t : ℝ) := (cluster h j).site (start j) (stop j) t

theorem scaled (hb : 0 < b) : (b:ℝ)*margin b = 1/100 := by
  have p : (b:ℝ) ≠ 0 := by positivity
  rw [margin,mul_div_cancel₀ _ p]

theorem mid_scaled (j : Fin b) : (b:ℝ)*mid j = j.val + (1:ℝ)/2 := by
  have p : (b:ℝ) ≠ 0 := by exact_mod_cast (Fin.pos j).ne'
  rw [mid,mul_div_cancel₀ _ p]

theorem margin_bounds (hb : 0 < b) : 0 < margin b ∧ margin b ≤ 1 := by
  have p : (1:ℝ) ≤ b := by exact_mod_cast hb
  unfold margin
  exact ⟨by positivity,(div_le_iff₀ (by positivity : (0:ℝ) < b)).mpr (by linarith)⟩

theorem turn_block (j : Fin b) :
    mid j.rev = 1-mid j ∧ start j.rev = 1-stop j ∧ stop j.rev = 1-start j := by
  have hb := Fin.pos j
  have p : (0:ℝ) < b := by positivity
  have m : (j.rev.val:ℝ) + 1 + j.val = b := by
    exact_mod_cast (show j.rev.val+1+j.val=b by rw [Fin.val_rev]; omega)
  have q : mid j.rev = 1-mid j := by
    apply mul_left_cancel₀ p.ne'
    linarith [mid_scaled j,mid_scaled j.rev]
  unfold start stop
  exact ⟨q,by linarith,by linarith⟩

theorem turn_cluster (h : ℕ) (j : Fin b) : cluster h j.rev = (cluster h j).rev := by
  rw [cluster,cluster,make_rev,(turn_block j).1]

theorem curve_bound (hb : 0 < b) (h : ℕ) :
    Bend (curve b h) ∧ curve b h ≤ margin b := by
  obtain ⟨p,q⟩ := margin_bounds hb
  obtain ⟨g,t⟩ := radial h p q
  have l := (smaller p q).2.2
  unfold curve
  exact ⟨⟨g,by linarith⟩,by linarith⟩

theorem built (h : ℕ) (j : Fin b) : Good (curve b h) h (start j) (stop j) (cluster h j) := by
  obtain ⟨p,q⟩ := margin_bounds (Fin.pos j)
  exact grow h p q le_rfl (by unfold start; linarith) (by unfold stop; linarith)

theorem interval (j : Fin b) : 0 < start j ∧ stop j < 1 := by
  have hb := Fin.pos j
  have p : (0:ℝ) < b := by positivity
  have lt : (j.val:ℝ)+1 ≤ b := by exact_mod_cast j.isLt
  have nn : (0:ℝ) ≤ j.val := Nat.cast_nonneg _
  unfold start stop
  constructor <;> apply (mul_lt_mul_iff_of_pos_left p).mp <;>
    linarith [scaled hb,mid_scaled j]

theorem ordered {i j : Fin b} (p : i < j) : stop i < start j := by
  have hb := Fin.pos j
  have lt : (i.val:ℝ)+1 ≤ j.val := by exact_mod_cast p
  unfold start stop
  apply (mul_lt_mul_iff_of_pos_left (by positivity : (0:ℝ) < b)).mp
  linarith [scaled hb,mid_scaled i,mid_scaled j]

theorem Good.site_range {a z e : ℝ} {u : Tree} (s : Good e h a z u)
    (t : u.site a z x) : a ≤ x ∧ x ≤ z := by
  have q := s.space.order
  rcases t with rfl|rfl|t
  · constructor <;> linarith
  · constructor <;> linarith
  have bounds := s.range t
  constructor <;> linarith

theorem sample_bounds {i : Fin b} (c : sample h i x) : 0 < x ∧ x < 1 := by
  have limits := (built h i).site_range c
  have ends := interval i
  constructor <;> linarith

theorem separate (j : Fin b) {i : Fin b} (c : sample h i x) :
    x < start j ∨ stop j < x ∨ sample h j x := by
  have bounds := (built h i).site_range c
  rcases lt_trichotomy i j with p|rfl|p
  · exact Or.inl (bounds.2.trans_lt (ordered p))
  · exact Or.inr (Or.inr c)
  exact Or.inr (Or.inl ((ordered p).trans_le bounds.1))

theorem no_inside (j : Fin b) {i : Fin b} (c : sample h i x)
    (f : (cluster h j).slot (start j) (stop j) l r) : x ≤ l ∨ r ≤ x := by
  obtain ⟨a,z,_,t⟩ := (built h j).slot f
  rcases separate j c with m|m|m
  · exact Or.inl (m.le.trans a)
  · exact Or.inr (z.trans m.le)
  exact t _ m

theorem slot_bounds {j : Fin b}
    (f : (cluster h j).slot (start j) (stop j) l r) :
    0 < l ∧ l < 1 ∧ 0 < r ∧ r < 1 ∧ l + curve b h < r := by
  obtain ⟨a,z,q,_⟩ := (built h j).slot f
  have lim := interval j
  have pos := (curve_bound (Fin.pos j) h).1.pos
  exact ⟨by linarith,by linarith,by linarith,by linarith,q⟩

end Nested
