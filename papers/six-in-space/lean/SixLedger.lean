import TightCount

/-!
A ledger for affine cuts. A singleton entry is exact at tests. Elsewhere
the corresponding small open cut may give us extra coverage.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

abbrev Region := Pt → Prop
abbrev Tally := Pt → ℕ

def total (L : List Region) (p : Pt) := (L.map (fun u => tick (u p))).sum

def Pays (S : Region) (n : ℕ) (f : Tally) :=
  ∃ L : List Region, L.length = n ∧
    (∀ u ∈ L, Cut u ∧ ∃ p, S p ∧ u p) ∧
    (∀ p, S p → total L p = f p) ∧
    ∀ p, p.total = 1 → f p ≤ total L p

variable {S : Region} {n m : ℕ} {f g : Tally}

theorem Pays.one {U : Region} (h : Cut U) (active : ∃ p, S p ∧ U p) :
    Pays S 1 (fun p => tick (U p)) := by
  refine ⟨[U],rfl,?_,?_,?_⟩
  · simpa using And.intro h active
  · intro p _
    simp [total]
  intro p _
  simp [total]

theorem Pays.zero : Pays S 0 (fun _ => 0) :=
  ⟨[],rfl,by simp,by simp [total],fun _ _ => Nat.zero_le _⟩

theorem Pays.add (F : Pays S n f) (G : Pays S m g) :
    Pays S (n+m) (fun p => f p + g p) := by
  obtain ⟨l,rfl,a,b,c⟩ := F
  obtain ⟨r,rfl,d,e,h⟩ := G
  have eq (p) : total (l++r) p = total l p + total r p := by simp [total]
  refine ⟨l++r,List.length_append,fun u hu =>
    (List.mem_append.mp hu).elim (a u) (d u),?_,?_⟩
  · intro p hp
    rw [eq,b p hp,e p hp]
  intro p hp
  rw [eq]
  exact Nat.add_le_add (c p hp) (h p hp)

theorem Pays.mul (F : Pays S n f) (r : ℕ) :
    Pays S (r*n) (fun p => r*f p) := by
  induction r with
  | zero => simpa using (Pays.zero (S:=S))
  | succ r ih => simpa only [Nat.succ_mul] using ih.add F

theorem Pays.many (F : Pays S 1 f) (r : ℕ) :
    Pays S r (fun p => r*f p) := by simpa only [mul_one] using F.mul r

theorem Pays.sum {ι : Type} (I : Finset ι) {F : ι → Tally}
    (pay : ∀ i ∈ I, Pays S n (F i)) :
    Pays S (I.card*n) (fun p => ∑ i ∈ I, F i p) := by
  induction I using Finset.induction_on with
  | empty => simpa using (Pays.zero (S:=S))
  | @insert a I H ih =>
    rw [card_insert_of_notMem H,add_mul,one_mul,add_comm]
    simp only [sum_insert H]
    exact (pay a (mem_insert_self _ _)).add (ih fun i h => pay i (mem_insert_of_mem h))

theorem Pays.rot (F : Pays S n f) (next : ∀ p, S p → S p.rot) :
    Pays S n (fun p => f p.rot) := by
  obtain ⟨l,rfl,a,b,c⟩ := F
  let r := l.map (fun u (p : Pt) => u p.rot)
  have eq (p) : total r p = total l p.rot := by simp [r,total,Function.comp_def]
  refine ⟨r,List.length_map _,?_,fun p hp => (eq p).trans (b _ (next _ hp)),
    fun p hp => (c p.rot (p.total_rot.trans hp)).trans_eq (eq p).symm⟩
  intro u hu
  obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hu
  obtain ⟨cut,p,hp,h⟩ := a v hv
  exact ⟨cut.rot,p.rot.rot,next _ (next _ hp),h⟩

def Exposes (S : Region) (v : Pt) :=
  ∃ f, Flat f ∧ f v = 0 ∧ ∀ p, S p → p ≠ v → 0 < f p

theorem Pays.single {v : Pt} (fin : (setOf S).Finite) (sv : S v) (h : Exposes S v) :
    Pays S 1 (fun p => tick (p=v)) := by
  letI : Fintype {p // S p} := fin.fintype
  obtain ⟨a,flat,z,pos⟩ := h
  let b (u : {p // S p}) := if u.val = v then 1 else a u.val
  have good (u) : 0 < b u := by
    unfold b
    split
    · exact zero_lt_one
    next ne => exact pos _ u.property ne
  obtain ⟨u,_,lo⟩ := exists_min_image univ b ⟨⟨v,sv⟩,mem_univ _⟩
  let U (p) := a p < b u
  have yesU : U v := z.trans_lt (good u)
  refine ⟨[U],rfl,?_,?_,?_⟩
  · intro c hc
    rw [List.mem_singleton.mp hc]
    exact ⟨flat.cut (Flat.const _),v,sv,yesU⟩
  · intro p hp
    have eq : U p ↔ p = v := by
      refine ⟨fun hit => ?_,fun h => h.symm ▸ yesU⟩
      by_contra ne
      have le := lo ⟨p,hp⟩ (mem_univ _)
      exact hit.not_ge (le.trans_eq (if_neg ne))
    simp only [total,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,add_zero,eq]
  intro p _
  simp only [total,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,add_zero]
  exact tick_le fun h => h.symm ▸ yesU

theorem Pays.chart (F : Pays S n f) (unit : ∀ p, S p → p.total = 1)
    (eq : ∀ p : Pt, p.total = 1 → f p = g p) : Pays S n g := by
  obtain ⟨l,rfl,a,b,c⟩ := F
  exact ⟨l,rfl,a,fun p hp => (b _ hp).trans (eq p (unit p hp)),
    fun p hp => (eq p hp).ge.trans (c p hp)⟩

structure Away (S : Region) (p : Pt) : Prop where
  unit : p.total = 1
  weak : ∀ f, Flat f → (∀ x, S x → 0 ≤ f x) → 0 ≤ f p
  single : ∀ f, Flat f → (∀ x, S x → 0 ≤ f x) →
    (∀ x, S x → f x = 0 → ∀ y, S y → f y = 0 → x = y) → 0 < f p

theorem Away.rot {p} (h : Away S p) (next : ∀ x, S x → S x.rot) :
    Away S p.rot := by
  refine ⟨p.total_rot.trans h.unit,?_,?_⟩
  · intro a ha t
    exact h.weak _ ha.rot fun x hx => t _ (next x hx)
  intro a ha t z
  exact h.single _ ha.rot (fun x hx => t _ (next x hx))
    (fun x hx ex y hy ey => Pt.rot_inj (z _ (next x hx) ex _ (next y hy) ey))

abbrev testSet (S : Region) := {p : Pt // S p}
def hull (S : Region) := convexHull ℝ (Set.range (fun v : testSet S => v.val.vec))

theorem units (unit : ∀ p, S p → p.total = 1) {w} (h : w ∈ hull S) :
    (Pt.read w).total = 1 := by
  rw [← Bow.chart]
  apply le_antisymm
  · refine convexHull_min ?_ (convex_halfSpace_le (row axis.vec).isLinear 1) h
    rintro _ ⟨v,rfl⟩
    exact (Bow.chart _).le.trans (unit _ v.property).le
  refine convexHull_min ?_ (convex_halfSpace_ge (row axis.vec).isLinear 1) h
  rintro _ ⟨v,rfl⟩
  exact (unit _ v.property).ge.trans (Bow.chart v.val.vec).ge

theorem away (unit : ∀ p, S p → p.total = 1) {w} (h : w ∈ hull S) (off : ¬S (Pt.read w)) :
    Away S (Pt.read w) := by
  have e := units unit h
  refine ⟨e,?_,?_⟩
  · intro a ha test
    obtain ⟨u,hu⟩ := ha.linear
    rw [hu _ e]
    refine convexHull_min ?_ (convex_halfSpace_ge (row u).isLinear 0) h
    rintro _ ⟨v,rfl⟩
    rw [Set.mem_setOf,← hu v.val.vec (unit _ v.property)]
    exact test _ v.property
  intro a ha test one
  obtain ⟨u,hu⟩ := ha.linear
  let Z := {z | S (Pt.read z) ∧ row u z = 0}
  have uniq : ∀ x ∈ Z, ∀ y ∈ Z, x = y := by
    intro x hx y hy
    have i := one _ hx.1 ((hu _ (unit _ hx.1)).trans hx.2)
      _ hy.1 ((hu _ (unit _ hy.1)).trans hy.2)
    simpa only [Pt.vec_read] using congrArg Pt.vec i
  have ok : Set.range (fun v : testSet S => v.val.vec) ⊆ {x | 0 < row u x ∨ x ∈ Z} := by
    rintro _ ⟨v,rfl⟩
    have l := (test _ v.property).trans_eq (hu v.val.vec (unit _ v.property))
    exact l.eq_or_lt.elim (fun z => Or.inr ⟨v.property,z.symm⟩) Or.inl
  rw [hu _ e]
  exact (convexHull_min ok (positive_plus_one u Z uniq fun _ x => x.2) h).resolve_right
    (fun x => off x.1)

/-- All entries have a tight test. The lower bound applies to finite sets. -/
theorem use_ledger {k q} (fin : (setOf S).Finite) (unit : ∀ p, S p → p.total = 1)
    (list : Pays S n f) (tight : ∀ p, S p → f p = k)
    (deep : ∀ p, Away S p → k ≤ f p) (hk : 0 < k) (bound : sufficient 3 (k-1) q) :
    n ≤ q := by
  letI : Fintype {p // S p} := fin.fintype
  obtain ⟨l,rfl,items,atTest,offTest⟩ := list
  choose g sign using fun i => (items _ (List.get_mem l i)).1.linear
  let e := (Fintype.equivFin (testSet S)).symm
  let v := fun j => (e j).val.vec
  have pos (j) : 0 < row (v j) axis.vec := by
    rw [Hemisphere.flip,Bow.chart,show (Pt.read (v j)).total = 1 from unit _ (e j).property]
    exact zero_lt_one
  have count (z : Space 3) (hz : (Pt.read z).total = 1) :
      (∑ i, if 0 < row z (g i) then 1 else 0 : ℕ) = total l (Pt.read z) := by
    have c : total (List.ofFn l.get) (Pt.read z) = total l (Pt.read z) := by rw [List.ofFn_get]
    refine Eq.trans ?_ c
    unfold total
    rw [List.map_ofFn,List.sum_ofFn]
    exact sum_congr rfl fun i _ => by simp only [Function.comp_apply,tick,sign _ _ hz]
  have kept : covers (k-1) v g := by
    rw [ReturnMap.depth]
    intro z hz
    have mem : z ∈ hull S := by
      have sub : Set.range v ⊆ Set.range fun j : testSet S => j.val.vec := by
        rintro _ ⟨j,rfl⟩
        exact ⟨e j,rfl⟩
      exact convexHull_mono sub hz
    rw [Nat.sub_add_cancel hk,count _ (units unit mem)]
    by_cases a : S (Pt.read z)
    · rw [atTest _ a,tight _ a]
    exact (deep _ (away unit mem a)).trans (offTest _ (units unit mem))
  have nonempty (i) : ∃ j, 0 < row (v j) (g i) := by
    obtain ⟨p,hp,hit⟩ := (items _ (l.get_mem i)).2
    refine ⟨e.symm ⟨p,hp⟩,?_⟩
    simp only [v,e.apply_symm_apply]
    exact (sign _ p.vec (unit p hp)).mp hit
  have eq := incidence (k:=k) v g (fun j =>
    (count (v j) (unit _ (e j).property)).trans
      ((atTest _ (e j).property).trans (tight _ (e j).property))) nonempty
  have lower := open_bound kept pos bound
  rw [Nat.sub_add_cancel hk] at lower
  omega

end Nested
