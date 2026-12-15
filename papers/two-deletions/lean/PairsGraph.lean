import Sizes

/-!
An edge is the two-element short side. A support consists of the edge
together with a cover of all other edges that avoids its endpoints.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two

structure Graph (α : Type) where
  edges : Finset (Finset α)
  two : ∀ e ∈ edges, e.card = 2

namespace Graph
variable {α : Type} [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

def vertices := G.edges.biUnion id

theorem vertex : x ∈ G.vertices ↔ ∃ e ∈ G.edges, x ∈ e := by
  simp [vertices]

theorem inside (he : e ∈ G.edges) : e ⊆ G.vertices :=
  fun _ h => G.vertex.mpr ⟨e,he,h⟩

theorem distinct (he : {x,y} ∈ G.edges) : x ≠ y := by
  have h := G.two _ he
  rintro rfl
  simp at h

theorem flip (he : {x,y} ∈ G.edges) : {y,x} ∈ G.edges := by rwa [pair_comm]

theorem split (he : e ∈ G.edges) : ∃ u v, u ≠ v ∧ e = {u,v} :=
  card_eq_two.mp (G.two _ he)

theorem at_vertex (he : e ∈ G.edges) (hx : x ∈ e) : ∃ v, e = {x,v} := by
  obtain ⟨u,v,_,rfl⟩ := G.split he
  rcases mem_insert.mp hx with rfl|h
  · exact ⟨v,rfl⟩
  have := mem_singleton.mp h
  exact ⟨u,by rw [this,pair_comm]⟩

theorem cross (he : e ∈ G.edges) (hf : f ∈ G.edges) (ne : f ≠ e) :
    ∃ v ∈ f, v ∉ e := by
  by_contra! hn
  exact ne (eq_of_subset_of_card_le (fun v hv => hn v hv) (by rw [G.two _ he, G.two _ hf]))

variable [Fintype α]

def nb (x : α) := univ.filter fun y => {x,y} ∈ G.edges
def deg (x : α) := (G.nb x).card

@[simp] theorem neighbour : y ∈ G.nb x ↔ {x,y} ∈ G.edges := by simp [nb]

theorem not_self (x : α) : x ∉ G.nb x := by
  intro h
  exact G.distinct (G.neighbour.mp h) rfl

omit [Fintype α] in
theorem incident (hx : x ∈ G.vertices) : ∃ y, {x,y} ∈ G.edges := by
  obtain ⟨e,he,hx⟩ := G.vertex.mp hx
  obtain ⟨y,rfl⟩ := G.at_vertex he hx
  exact ⟨y,he⟩

theorem positive (he : {x,y} ∈ G.edges) : 1 ≤ G.deg x :=
  card_pos.mpr ⟨y,G.neighbour.mpr he⟩

theorem leaf (he : {x,y} ∈ G.edges) (hd : G.deg x = 1) (hf : {x,z} ∈ G.edges) : z = y := by
  have eq : G.nb x = {y} := (eq_of_subset_of_card_le
    (singleton_subset_iff.mpr (G.neighbour.mpr he)) (by simpa [deg] using hd.le)).symm
  exact mem_singleton.mp (eq ▸ G.neighbour.mpr hf : z ∈ ({y} : Finset α))

def Supports (e S : Finset α) : Prop :=
  e ⊆ S ∧ ∀ f ∈ G.edges, f ≠ e → ∃ x ∈ f, x ∈ S ∧ x ∉ e

private theorem best (e : Finset α) (he : e ∈ G.edges) :
    ∃ S, G.Supports e S ∧ ∀ R, G.Supports e R → S.card ≤ R.card := by
  let A := univ.filter fun S => G.Supports e S
  have on : G.Supports e univ := by
    refine ⟨subset_univ _,?_⟩
    intro f hf ne
    obtain ⟨u,h,t⟩ := G.cross he hf ne
    exact ⟨u,h,mem_univ _,t⟩
  obtain ⟨S,h,least⟩ := exists_min_image A card ⟨univ,mem_filter.mpr ⟨mem_univ _,on⟩⟩
  exact ⟨S,(mem_filter.mp h).2,fun R hR => least R (mem_filter.mpr ⟨mem_univ _,hR⟩)⟩

/-- Choose once, also when distinct minimum covers are available. -/
def S (e : Finset α) := if he : e ∈ G.edges then (G.best e he).choose else ∅
def rank (e : Finset α) := (G.S e).card

theorem covers (he : e ∈ G.edges) : G.Supports e (G.S e) := by
  rw [S,dif_pos he]
  exact (G.best e he).choose_spec.1

theorem smallest (he : e ∈ G.edges) {s : Finset α} (h : G.Supports e s) :
    G.rank e ≤ s.card := by
  rw [rank,S,dif_pos he]
  exact (G.best e he).choose_spec.2 _ h

theorem inS (he : {x,y} ∈ G.edges) : x ∈ G.S {x,y} :=
  (G.covers he).1 (mem_insert_self _ _)

theorem inS' (he : {x,y} ∈ G.edges) : y ∈ G.S {x,y} :=
  (G.covers he).1 (by simp)

theorem block (he : e ∈ G.edges) (hf : f ∈ G.edges) (ne : f ≠ e) :
    ∃ x ∈ f, x ∈ G.S e ∧ x ∉ e := (G.covers he).2 f hf ne

theorem star_sub (he : e ∈ G.edges) (hx : x ∈ e) : G.nb x ⊆ G.S e := by
  intro y hy
  by_cases h : y ∈ e
  · exact (G.covers he).1 h
  have ne : ({x,y} : Finset α) ≠ e := by intro eq; apply h; rw [←eq]; simp
  obtain ⟨z,hz,inside,off⟩ := G.block he (G.neighbour.mp hy) ne
  rcases mem_insert.mp hz with rfl|hz
  · exact (off hx).elim
  rwa [mem_singleton.mp hz] at inside

theorem deg_lt (he : e ∈ G.edges) (hx : x ∈ e) : G.deg x < G.rank e :=
  card_lt_card ⟨G.star_sub he hx,fun sub => G.not_self x (sub ((G.covers he).1 hx))⟩

theorem lower (he : e ∈ G.edges) : 2 ≤ G.rank e := by
  rw [← G.two _ he]
  exact card_le_card (G.covers he).1

theorem three (he : e ∈ G.edges) (hf : f ∈ G.edges) (ne : f ≠ e) : 3 ≤ G.rank e := by
  obtain ⟨v,_,hv,off⟩ := G.block he hf ne
  have h := card_lt_card (show e ⊂ G.S e from ⟨(G.covers he).1,fun s => off (s hv)⟩)
  rw [G.two _ he] at h
  exact h

def Fits (N : ℕ) := ∀ e ∈ G.edges, G.rank e ≤ N

def cost (N : ℕ) := G.vertices.card + ∑ e ∈ G.edges, (N-G.rank e)

end Graph
end Two
