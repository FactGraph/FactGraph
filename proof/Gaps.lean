import Overlap

/-!
Exact counts under marginal constraints. A person chooses one endpoint
of each edge. A person qualifies if every vertex is chosen at least once.
Two distinct edges may share at most one vertex. An absent edge provides
no mark. The interpolation argument also applies to linear hypergraphs.

The path argument produces a double loss at a hypothetical gap. The
pivot lemmas use a third person to undo one loss. When everybody starts
qualified, count edges and vertices instead. Finally, a rectangular table
gives a bipartite graph with one edge per cell.
-/

open Finset Function
open scoped Classical

noncomputable section

namespace Overlap.Exchange

variable {E V : Type} {n k : ℕ}

abbrev Board (n : ℕ) (E V : Type) := Fin n → E → V

/-- a e v people direct edge e towards v. -/
def Fits (a : E → V → ℕ) (x : Board n E V) : Prop :=
  ∀ e v, (∑ p, if x p e = v then 1 else 0 : ℕ) = a e v

def fiber (x : Board n E V) (e : E) (v : V) := univ.filter fun p => x p e = v

theorem fits_iff (a : E → V → ℕ) (x : Board n E V) :
    Fits a x ↔ ∀ e v, #(fiber x e v) = a e v := by
  simp [Fits, fiber]

/-- Two distinct vertices determine at most one edge. In fact an edge
can have more than two choices, as in a linear hypergraph. -/
structure MeetOnce (a : E → V → ℕ) : Prop where
  unique : ∀ e f u v, 0 < a e u → 0 < a e v → 0 < a f u → 0 < a f v → u ≠ v → e = f

/-- Number satisfying any rule on a single person's choices. -/
def score (R : (E → V) → Prop) (x : Board n E V) : ℕ :=
  ∑ p, if R (x p) then 1 else 0

def Exactly (n : ℕ) (a : E → V → ℕ) (k : ℕ) : Prop :=
  ∃ x : Board n E V, Fits a x ∧ score Surjective x = k

private def swapCell (x : Board n E V) (p q : Fin n) (e : E) : Board n E V :=
  fun s f => if f = e then x (Equiv.swap p q s) e else x s f

section Moves

variable {a : E → V → ℕ} {x y : Board n E V} {p q : Fin n} {e : E}

private theorem Fits.pos (h : Fits a x) (p : Fin n) (e : E) : 0 < a e (x p e) := by
  rw [← h e]
  exact lt_of_lt_of_le (by simp : (0 : ℕ) < if x p e = x p e then 1 else 0)
    (single_le_sum (f := fun q => if x q e = x p e then 1 else 0)
      (fun _ _ => Nat.zero_le _) (mem_univ p))

private theorem Fits.swap (h : Fits a x) (p q : Fin n) (e : E) :
    Fits a (swapCell x p q e) := by
  intro f v
  by_cases hf : f = e
  · subst f
    rw [← h e v]
    simpa only [swapCell, if_true] using
      Equiv.sum_comp (Equiv.swap p q) (fun i : Fin n => if x i e = v then 1 else (0 : ℕ))
  · simpa only [swapCell, if_neg hf] using h f v

private theorem left :
    swapCell x p q e p = update (x p) e (x q e) := by
  funext f
  by_cases h : f = e
  · subst f
    simp [swapCell]
  · simp [swapCell, h]

private theorem right :
    swapCell x p q e q = update (x q) e (x p e) := by
  funext f
  by_cases h : f = e
  · subst f
    simp [swapCell]
  · simp [swapCell, h]

private theorem unchanged {s : Fin n} (hp : s ≠ p) (hq : s ≠ q) :
    swapCell x p q e s = x s := by
  funext f
  by_cases h : f = e
  · simp [swapCell, h, Equiv.swap_apply_of_ne_of_ne hp hq]
  · simp [swapCell, h]

private theorem comparePair (s t : Fin n → ℕ) (ne : p ≠ q)
    (eq : ∀ i, i ≠ p → i ≠ q → s i = t i) :
    (∑ i, s i) + t p + t q = (∑ i, t i) + s p + s q := by
  let rest := (univ.erase p).erase q
  have er : ∑ i ∈ rest, s i = ∑ i ∈ rest, t i := by
    refine sum_congr rfl fun i hi => eq i ?_ (mem_erase.mp hi).1
    exact (mem_erase.mp (mem_erase.mp hi).2).1
  have split (f : Fin n → ℕ) : (∑ i ∈ rest, f i) + f q + f p = ∑ i, f i := by
    rw [show rest = (univ.erase p).erase q from rfl,
      sum_erase_add _ f (mem_erase.mpr ⟨ne.symm, mem_univ _⟩), sum_erase_add _ f (mem_univ _)]
  have := split s
  have := split t
  omega

private theorem scoreSwap (R : (E → V) → Prop) (x : Board n E V) (ne : p ≠ q) (e : E) :
    score R (swapCell x p q e) +
      (if R (x p) then 1 else 0) + (if R (x q) then 1 else 0) =
    score R x + (if R (update (x p) e (x q e)) then 1 else 0) +
      (if R (update (x q) e (x p e)) then 1 else 0) := by
  rw [← left, ← right]
  exact comparePair (fun i => if R (swapCell x p q e i) then 1 else 0)
    (fun i => if R (x i) then 1 else 0) ne fun i hp hq => by simp only [unchanged hp hq]

private theorem cap (R : (E → V) → Prop) (x : Board n E V) : score R x ≤ n := by
  unfold score
  simpa using (sum_le_sum (s := univ) (f := fun i => if R (x i) then 1 else 0)
    (g := fun _ : Fin n => (1 : ℕ)) (fun i _ => by by_cases h : R (x i) <;> simp [h]))

private theorem all_iff (R : (E → V) → Prop) (x : Board n E V) :
    score R x = n ↔ ∀ p, R (x p) := by
  have g : score R x = #(univ.filter fun p => R (x p)) := by
    simp [score]
  rw [g]
  simpa using (card_filter_eq_iff (s := univ) (p := fun p => R (x p)))

end Moves

section Path

variable [Fintype E] {a : E → V → ℕ} {x y : Board n E V}

private def distance (x y : Board n E V) : ℕ :=
  ∑ i, ∑ e, if x i e = y i e then 0 else 1

private theorem closer (hx : Fits a x) (hy : Fits a y) (ne : x ≠ y) :
    ∃ p q e, p ≠ q ∧ x p e ≠ x q e ∧ distance (swapCell x p q e) y < distance x y := by
  obtain ⟨p,e,bad⟩ : ∃ p e, x p e ≠ y p e := by
    by_contra! h
    exact ne (funext fun i => funext (h i))
  let s := univ.filter fun q => x q e = y p e
  let t := univ.filter fun q => y q e = y p e
  have eqst : #s = #t := by
    have h := (hx e (y p e)).trans (hy e (y p e)).symm
    simpa [s, t, ← sum_filter] using h
  obtain ⟨q,xq,yq⟩ : ∃ q, x q e = y p e ∧ y q e ≠ y p e := by
    by_contra! h
    have sub : s ⊆ t := fun i hi => mem_filter.mpr ⟨mem_univ _, h i (mem_filter.mp hi).2⟩
    have same := eq_of_subset_of_card_le sub eqst.ge
    exact bad (mem_filter.mp (show p ∈ s by rw [same]; simp [t])).2
  have pq : p ≠ q := fun h => bad (h.symm ▸ xq)
  refine ⟨p, q, e, pq, by simpa [xq] using bad, ?_⟩
  let d (z : Board n E V) (i : Fin n) (f : E) := if z i f = y i f then 0 else 1
  let w := swapCell x p q e
  have h := comparePair (fun i => ∑ f, d w i f) (fun i => ∑ f, d x i f) pq
    (fun i hp hq => by simp only [d, w, unchanged hp hq])
  have change (i) : (∑ f, d w i f) + d x i e = (∑ f, d x i f) + d w i e := by
    have eq : ∑ f ∈ univ.erase e, d w i f = ∑ f ∈ univ.erase e, d x i f :=
      sum_congr rfl fun f hf => by simp [w, d, swapCell, (mem_erase.mp hf).1]
    rw [← sum_erase_add _ (d w i) (mem_univ e), ← sum_erase_add _ (d x i) (mem_univ e), eq]
    omega
  dsimp only at h
  have hp := change p
  have hq := change q
  have hp0 : d w p e = 0 := by simp [w, d, swapCell, xq]
  have hp1 : d x p e = 1 := by simp [d, bad]
  have hq1 : d x q e = 1 := by simp [d, xq, Ne.symm yq]
  have hq0 : d w q e ≤ 1 := by unfold d; split <;> omega
  change (∑ i, ∑ f, d w i f) < ∑ i, ∑ f, d x i f
  omega

/-- If k is missing, a single exchange must take two people out of
the group. Choose an assignment above k closest to the lower witness. -/
private theorem skipped (R : (E → V) → Prop) (hx : Fits a x) (hy : Fits a y)
    (high : k < score R x) (low : score R y < k)
    (gap : ∀ z : Board n E V, Fits a z → score R z ≠ k) :
    ∃ (z : Board n E V) (p q : Fin n) (e : E),
      Fits a z ∧ score R z = k + 1 ∧ p ≠ q ∧ z p e ≠ z q e ∧
      R (z p) ∧ R (z q) ∧ ¬ R (update (z p) e (z q e)) ∧ ¬ R (update (z q) e (z p e)) := by
  have start : ∃ d, ∃ z : Board n E V, Fits a z ∧ k < score R z ∧ distance z y = d :=
    ⟨_, x, hx, high, rfl⟩
  obtain ⟨z, hz, above, dist⟩ := Nat.find_spec start
  have zy : z ≠ y := by rintro rfl; omega
  obtain ⟨p, q, e, pq, diff, closer'⟩ := closer hz hy zy
  have below : score R (swapCell z p q e) < k := by
    apply lt_of_le_of_ne _ (gap _ (hz.swap p q e))
    by_contra! h
    have h' := Nat.find_min' start ⟨_, hz.swap p q e, h, rfl⟩
    omega
  have h := scoreSwap R z pq e
  refine ⟨z,p,q,e,hz,?_,pq,diff,?_⟩
  · split_ifs at h <;> omega
  · split_ifs at h <;> simp_all only [not_false_eq_true, and_self] <;> omega

end Path

section Pivot

variable {a : E → V → ℕ} {x : Board n E V} {p q s : Fin n} {e : E}

/-- No other edge serves the same vertex for this person. -/
private def Only (f : E → V) (e : E) := ∀ d, f d = f e → d = e

private theorem loses {f : E → V} {v : V} (good : Surjective f) (diff : f e ≠ v) :
    ¬ Surjective (update f e v) ↔ Only f e := by
  constructor
  · intro h d hd
    by_contra de
    apply h
    intro u
    obtain ⟨m, rfl⟩ := good u
    by_cases hm : m = e
    · exact ⟨d, by simp [de, hd, hm]⟩
    · exact ⟨m, by simp [hm]⟩
  · intro h bad
    obtain ⟨d, hd⟩ := bad (f e)
    by_cases de : d = e
    · subst d
      exact diff (by simpa using hd.symm)
    · exact de (h d (by simpa [de] using hd))

private theorem stepTogether (gap : ¬ Exactly n a k) (hx : Fits a x)
    (count : score Surjective x = k+1) (hp : Surjective (x p))
    (hq : Surjective (x q)) (diff : x p e ≠ x q e)
    (one : Only (x p) e) : Only (x q) e := by
  apply (loses hq diff.symm).mp
  intro stays
  have ne : p ≠ q := by rintro rfl; contradiction
  have h := scoreSwap Surjective x ne e
  simp only [if_pos hp, if_pos hq, if_neg ((loses hp diff).mpr one), if_pos stays] at h
  exact gap ⟨_, hx.swap p q e, by omega⟩

private theorem bringBack (gap : ¬ Exactly n a k) (hx : Fits a x)
    (count : score Surjective x = k+1) (hp : Surjective (x p))
    (bad : ¬ Surjective (x s)) (diff : x p e ≠ x s e)
    (one : Only (x p) e) {u : V} (missing : ∀ f, x s f ≠ u) : u = x p e := by
  have ne : p ≠ s := by rintro rfl; contradiction
  have h := scoreSwap Surjective x ne e
  by_contra m
  have stays : ¬ Surjective (update (x s) e (x p e)) := by
    intro good
    obtain ⟨f, hf⟩ := good u
    by_cases ef : f = e
    · subst f
      exact m (by simpa using hf.symm)
    · exact missing f (by simpa [ef] using hf)
  simp only [if_pos hp, if_neg bad, if_neg ((loses hp diff).mpr one), if_neg stays] at h
  exact gap ⟨_, hx.swap p s e, by omega⟩

private theorem mustTouch (gap : ¬ Exactly n a k) (hx : Fits a x)
    (count : score Surjective x = k+1) (hp : Surjective (x p))
    (hq : Surjective (x q)) (diff : x p e ≠ x q e)
    (one : Only (x p) e) (two : Only (x q) e)
    (bad : ¬ Surjective (x s)) {u : V} (missing : ∀ f, x s f ≠ u) :
    u = x p e ∨ u = x q e := by
  by_cases ps : x p e = x s e
  · exact .inr (bringBack gap hx count hq bad (ps ▸ diff.symm) two missing)
  · exact .inl (bringBack gap hx count hp bad ps one missing)

/-- Distinct edges can share at most one endpoint. -/
private theorem otherEnd (simple : MeetOnce a) (hx : Fits a x)
    (diff : x p e ≠ x q e) {f : E} (fe : f ≠ e) (touch : x p f = x q e)
    (s : Fin n) : x s f ≠ x p e := by
  intro h
  apply fe
  exact simple.unique _ _ _ _ (h ▸ hx.pos s f) (touch ▸ hx.pos p f)
    (hx.pos p e) (hx.pos q e) diff

/-- At a double loss, the first person covers the second endpoint
elsewhere. Every such covering edge must itself be indispensable. -/
private theorem otherOnly (simple : MeetOnce a) (gap : ¬ Exactly n a k)
    (hx : Fits a x) (count : score Surjective x = k+1)
    (hp : Surjective (x p)) (hq : Surjective (x q)) (diff : x p e ≠ x q e)
    (one : Only (x p) e) (two : Only (x q) e)
    {f : E} (fe : f ≠ e) (touch : x p f = x q e) : Only (x p) f := by
  have pq : p ≠ q := by rintro rfl; contradiction
  have d : x p f ≠ x q f := fun h => fe (two f (h.symm.trans touch))
  have away := otherEnd simple hx diff fe touch
  by_contra ha
  have stays : Surjective (update (x p) f (x q f)) := by
    by_contra drop
    exact ha ((loses hp d).mp drop)
  have stays' : Surjective (update (x q) f (x p f)) := by
    by_contra drop
    exact (loses hp d).mpr
      (stepTogether gap hx count hq hp d.symm ((loses hq d.symm).mp drop)) stays
  let y := swapCell x p q f
  have cnt : score Surjective y = k+1 := by
    have h := scoreSwap Surjective x pq f
    simp only [if_pos hp, if_pos hq, if_pos stays, if_pos stays'] at h
    unfold y
    omega
  have le : y p e = x p e := by simp [y, left, Ne.symm fe]
  have re : y q e = x q e := by simp [y, right, Ne.symm fe]
  have dep : Only (y p) e := by
    intro t h
    rw [le] at h
    by_cases tf : t = f
    · exact (away q (by simpa [y, left, tf] using h)).elim
    · exact one t (by simpa [y, left, tf] using h)
  have dep' : Only (y q) e :=
    stepTogether gap (hx.swap p q f) cnt (by simpa only [y, left] using stays)
      (by simpa only [y, right] using stays') (by rw [le, re]; exact diff) dep
  exact fe (dep' f (by rw [re]; simp [y, right, touch]))

private theorem thirdPerson (simple : MeetOnce a) (gap : ¬ Exactly n a k)
    (hx : Fits a x) (count : score Surjective x = k+1)
    (hp : Surjective (x p)) (hq : Surjective (x q)) (diff : x p e ≠ x q e)
    (one : Only (x p) e) (two : Only (x q) e)
    (bad : ¬ Surjective (x s)) (missing : ∀ f, x s f ≠ x p e) : False := by
  obtain ⟨f, touch⟩ := hp (x q e)
  have fe : f ≠ e := by rintro rfl; contradiction
  have d : x p f ≠ x q f := fun h => fe (two f (h.symm.trans touch))
  have away := otherEnd simple hx diff fe touch
  have dep := otherOnly simple gap hx count hp hq diff one two fe touch
  have dep' := stepTogether gap hx count hp hq d dep
  rcases mustTouch gap hx count hp hq d dep dep' bad missing with h|h
  · exact away p h.symm
  · exact away q h.symm

end Pivot

/-- Away from n - 1, the existence of arrangements above and below
a requested count suffices. The endpoints need not be sharp. -/
theorem interpolate [Fintype E] {a : E → V → ℕ} (simple : MeetOnce a)
    {x y : Board n E V} (hx : Fits a x) (hy : Fits a y)
    (above : k ≤ score Surjective x) (below : score Surjective y ≤ k)
    (room : k + 1 ≠ n) : Exactly n a k := by
  by_contra gap
  have high : k < score Surjective x := lt_of_le_of_ne above fun eq => gap ⟨_, hx, eq.symm⟩
  have low : score Surjective y < k := lt_of_le_of_ne below fun eq => gap ⟨_, hy, eq⟩
  obtain ⟨z, p, q, e, hz, count, _, diff, hp, hq, drop, drop'⟩ :=
    skipped Surjective hx hy high low (fun w hw eq => gap ⟨_, hw, eq⟩)
  have one := (loses hp diff).mp drop
  have two := (loses hq diff.symm).mp drop'
  apply room
  rw [← count, all_iff]
  intro s
  by_contra bad
  obtain ⟨v, hv⟩ := not_forall.mp bad
  have missing (f) : z s f ≠ v := fun h => hv ⟨_, h⟩
  rcases mustTouch gap hz count hp hq diff one two bad missing with e1|e2
  · subst v
    exact thirdPerson simple gap hz count hp hq diff one two bad missing
  · subst v
    exact thirdPerson simple gap hz count hq hp diff.symm two one bad missing

section Last

variable [Fintype E] {a : E → V → ℕ} {x : Board n E V}

def degree (f : E → V) (v : V) := #(univ.filter fun e => f e = v)

private theorem degree_pos {f : E → V} (h : Surjective f) (v) : 1 ≤ degree f v := by
  obtain ⟨e,he⟩ := h v
  exact card_pos.mpr ⟨e, mem_filter.mpr ⟨mem_univ _, he⟩⟩

private theorem degree_sum (hx : Fits a x) (v : V) :
    (∑ p, degree (x p) v) = ∑ e, a e v := by
  simp only [degree, card_filter]
  rw [sum_comm]
  exact sum_congr rfl fun e _ => hx e v

private theorem degree_one {f : E → V} {e : E} {v : V} (he : f e = v) :
    degree f v = 1 ↔ Only f e := by
  subst v
  unfold degree
  rw [card_eq_one]
  constructor
  · rintro ⟨d, hd⟩ i hi
    have h (j) (eq : f j = f e) : j = d :=
      mem_singleton.mp (hd ▸ (show j ∈ univ.filter fun t => f t = f e from
        mem_filter.mpr ⟨mem_univ j, eq⟩))
    exact (h i hi).trans (h e rfl).symm
  · intro h
    refine ⟨e, ?_⟩
    ext i
    exact ⟨fun hi => mem_singleton.mpr (h i (mem_filter.mp hi).2), by
      intro hi
      simp [mem_singleton.mp hi]⟩

omit [Fintype E] in
private theorem Fits.other (hx : Fits a x) {e : E} {v : V} (lt : a e v < n) :
    ∃ q, x q e ≠ v := by
  by_contra! all
  have eq := hx e v
  simp [all] at eq
  omega

omit [Fintype E] in
private theorem Fits.someone (hx : Fits a x) {e : E} {v : V} (pos : 0 < a e v) :
    ∃ q, x q e = v := by
  rw [← (fits_iff _ _).mp hx] at pos
  obtain ⟨q,hq⟩ := card_pos.mp pos
  exact ⟨q, (mem_filter.mp hq).2⟩

/-- If the line has no permanent mark and n - 1 is impossible,
a given person can get down to one mark while everyone still qualifies. -/
private theorem reduceToOne (hx : Fits a x) (good : ∀ p, Surjective (x p))
    (gap : ¬ Exactly n a k) (nk : n = k + 1)
    (p : Fin n) (v : V) (openLine : ∀ e, a e v < n) :
    ∃ z : Board n E V, Fits a z ∧ (∀ q, Surjective (z q)) ∧ degree (z p) v = 1 := by
  have start : ∃ m, ∃ z : Board n E V, Fits a z ∧ (∀ q, Surjective (z q)) ∧
      degree (z p) v = m := ⟨_, x, hx, good, rfl⟩
  obtain ⟨z,hz,all,least⟩ := Nat.find_spec start
  refine ⟨z,hz,all,?_⟩
  obtain ⟨e, he⟩ := all p v
  rw [degree_one he]
  by_contra extra
  obtain ⟨q, hq⟩ := hz.other (openLine e)
  have diff : z p e ≠ z q e := fun h => hq (h.symm.trans he)
  have ne : p ≠ q := by rintro rfl; contradiction
  have next : Surjective (update (z p) e (z q e)) := by
    by_contra bad
    exact extra ((loses (all p) diff).mp bad)
  have cnt := ((all_iff _ _).mpr all).trans nk
  have next' : Surjective (update (z q) e (z p e)) := by
    by_contra bad
    exact extra (stepTogether gap hz cnt (all q) (all p) diff.symm
      ((loses (all q) diff.symm).mp bad))
  have all' : ∀ s, Surjective (swapCell z p q e s) := by
    intro s
    by_cases sp : s = p
    · rw [sp, left]
      exact next
    by_cases sq : s = q
    · rw [sq, right]
      exact next'
    rw [unchanged sp sq]
    exact all s
  have lb := Nat.find_min' start ⟨_, hz.swap p q e, all', rfl⟩
  rw [left, ← least] at lb
  apply not_lt.mpr lb
  apply card_lt_card
  refine ⟨?_, fun sub => ?_⟩
  · intro f hf
    obtain ⟨h1,h2⟩ := mem_filter.mp hf
    by_cases fe : f = e
    · subst f
      exact (hq (by simpa using h2)).elim
    · exact mem_filter.mpr ⟨h1, by simpa [fe] using h2⟩
  · have he' := sub (mem_filter.mpr ⟨mem_univ e, he⟩)
    exact hq (by simpa using (mem_filter.mp he').2)

/-- Once one person depends on a mixed edge for a mark at v, every
person places just one mark on v in this assignment. -/
private theorem tightAtEdge {e : E} {p : Fin n}
    (simple : MeetOnce a) (hx : Fits a x) (good : ∀ i, Surjective (x i))
    (gap : ¬ Exactly n a k) (cnt : score Surjective x = k + 1)
    (mixed : a e (x p e) < n) (one : Only (x p) e) (q : Fin n) :
    degree (x q) (x p e) = 1 := by
  by_cases same : x q e = x p e
  · obtain ⟨s, hs⟩ := hx.other mixed
    have deps := stepTogether gap hx cnt (good p) (good s) hs.symm one
    exact (degree_one same).mpr
      (stepTogether gap hx cnt (good s) (good q) (by rw [same]; exact hs) deps)
  · have depq := stepTogether gap hx cnt (good p) (good q) (Ne.symm same) one
    obtain ⟨f, hf⟩ := good q (x p e)
    have fe : f ≠ e := by rintro rfl; contradiction
    exact (degree_one hf).mpr
      (otherOnly simple gap hx cnt (good q) (good p) same depq one fe hf)

private theorem tight (simple : MeetOnce a) (hx : Fits a x)
    (good : ∀ p, Surjective (x p)) (gap : ¬ Exactly n a k) (nk : n = k + 1)
    (v : V) (openLine : ∀ e, a e v < n) (p : Fin n) : degree (x p) v = 1 := by
  obtain ⟨z,hz,all,one⟩ := reduceToOne hx good gap nk p v openLine
  obtain ⟨e, he⟩ := all p v
  have cnt := ((all_iff _ _).mpr all).trans nk
  have allOne (q) : degree (z q) v = 1 := by
    have h := tightAtEdge simple hz all gap cnt (p := p) (e := e)
      (by rw [he]; exact openLine e) ((degree_one he).mp one) q
    rwa [he] at h
  have eq : (∑ _ : Fin n, 1 : ℕ) = ∑ q, degree (x q) v := by
    rw [degree_sum hx, ← degree_sum hz]
    simp [allOne]
  exact ((sum_eq_sum_iff_of_le (fun i _ => degree_pos (good i) v)).mp eq p (mem_univ _)).symm

variable [Fintype V]

/-- Vertices that receive no permanent mark. -/
def unprotected (n : ℕ) (a : E → V → ℕ) : Finset V :=
  univ.filter fun v => ∀ e, a e v < n

/-- Edges that can supply at least one such vertex. -/
def relevant (n : ℕ) (a : E → V → ℕ) : Finset E :=
  univ.filter fun e => ∃ v ∈ unprotected n a, 0 < a e v

private theorem permanent (hx : Fits a x) {v} (h : v ∉ unprotected n a) :
    ∃ e, ∀ p, x p e = v := by
  simp [unprotected] at h
  obtain ⟨e,h⟩ := h
  rw [← (fits_iff _ _).mp hx] at h
  have un : (fiber x e v) = univ := eq_of_subset_of_card_le (subset_univ _) (by simpa using h)
  exact ⟨e, fun p => (mem_filter.mp (show p ∈ fiber x e v by rw [un]; simp)).2⟩

private theorem shared (simple : MeetOnce a) (hx : Fits a x)
    (good : ∀ p, Surjective (x p)) (gap : ¬ Exactly n a k) (nk : n = k + 1)
    {e : E} (he : e ∈ relevant n a) (p : Fin n) : x p e ∈ unprotected n a := by
  obtain ⟨v,hv,pos⟩ := (mem_filter.mp he).2
  obtain ⟨q,hq⟩ := hx.someone pos
  by_contra h
  obtain ⟨f, hf⟩ := permanent hx h
  have diff : x q e ≠ x p e := fun eq => h ((hq.symm.trans eq) ▸ hv)
  have one := (degree_one hq).mp (tight simple hx good gap nk v (mem_filter.mp hv).2 q)
  have two := stepTogether gap hx (((all_iff _ _).mpr good).trans nk)
    (good q) (good p) diff one
  have fe := two f (hf p)
  exact diff (fe ▸ hf q)

private theorem balanced (simple : MeetOnce a) (hx : Fits a x)
    (good : ∀ p, Surjective (x p)) (gap : ¬ Exactly n a k) (nk : n = k + 1) :
    #(relevant n a) = #(unprotected n a) := by
  let p : Fin n := ⟨0, by omega⟩
  refine card_bij (fun e _ => x p e) (fun _ he => shared simple hx good gap nk he p) ?_ ?_
  · intro e he f _ eq
    have hv := shared simple hx good gap nk he p
    have only := (degree_one (e := e) (f := x p) rfl).mp
      (tight simple hx good gap nk _ (mem_filter.mp hv).2 p)
    exact (only f eq.symm).symm
  · intro v hv
    obtain ⟨e,he⟩ := good p v
    exact ⟨e, mem_filter.mpr ⟨mem_univ _, v, hv, he ▸ hx.pos p e⟩, he⟩

/-- At equality a qualifying person must place exactly one mark
on each unprotected vertex, exhausting all relevant edges. -/
private theorem exact_at_balance (hx : Fits a x)
    (eq : #(relevant n a) = #(unprotected n a))
    {p : Fin n} (good : Surjective (x p)) {v} (hv : v ∈ unprotected n a) :
    degree (x p) v = 1 := by
  have le (w) (_ : w ∈ unprotected n a) : 1 ≤ degree (x p) w := degree_pos good w
  refine ((sum_eq_sum_iff_of_le le).mp ?_ v hv).symm
  apply le_antisymm (sum_le_sum le)
  calc
    _ = #(univ.filter fun e => x p e ∈ unprotected n a) :=
      sum_card_fiberwise_eq_card_filter univ _ (x p)
    _ ≤ #(relevant n a) := card_le_card fun e he =>
      mem_filter.mpr ⟨mem_univ _, _, (mem_filter.mp he).2, hx.pos p e⟩
    _ = _ := by simp [eq]

private theorem missing_at_balance (hx : Fits a x) (good : ∀ p, Surjective (x p))
    (nk : n = k + 1) (eq : #(relevant n a) = #(unprotected n a)) :
    ¬ Exactly n a k := by
  rintro ⟨y,hy,tally⟩
  let s := univ.filter fun p => Surjective (y p)
  have size : #s = k := by
    unfold s
    rw [card_filter, ← tally]
    unfold score
    exact sum_congr rfl fun i _ => by by_cases h : Surjective (y i) <;> simp [h]
  have single : #(sᶜ) = 1 := by rw [card_compl, Fintype.card_fin, size]; omega
  obtain ⟨p,missing⟩ := card_eq_one.mp single
  have others (i : Fin n) (h : i ≠ p) : Surjective (y i) := by
    have mem : i ∈ s := by
      by_contra notin
      exact h (mem_singleton.mp (missing ▸ (mem_compl.mpr notin : i ∈ sᶜ)))
    exact (mem_filter.mp mem).2
  suffices Surjective (y p) by
    have mem : p ∈ s := mem_filter.mpr ⟨mem_univ _, this⟩
    exact mem_compl.mp (show p ∈ sᶜ by rw [missing]; simp) mem
  intro v
  by_cases free : v ∈ unprotected n a
  · have all (q) := exact_at_balance hx eq (good q) free
    have amount : (∑ q, degree (y q) v) = n := by
      rw [degree_sum hy, ← degree_sum hx]
      simp [all]
    have rest : ∑ q ∈ univ.erase p, degree (y q) v = n - 1 := by
      calc
        _ = ∑ _q ∈ univ.erase p, 1 := sum_congr rfl fun q hq =>
          exact_at_balance hy eq (others q (mem_erase.mp hq).1) free
        _ = _ := by simp
    rw [← sum_erase_add _ _ (mem_univ p), rest] at amount
    have nonzero : 0 < degree (y p) v := by omega
    obtain ⟨e,he⟩ := card_pos.mp nonzero
    exact ⟨_, (mem_filter.mp he).2⟩
  · obtain ⟨e,he⟩ := permanent hy free
    exact ⟨e, he p⟩

/-- If everyone can qualify, this counting test is necessary and
sufficient for the impossibility of leaving exactly one person out.
It includes the case in which everyone must always qualify. -/
theorem one_short_iff (simple : MeetOnce a) (top : Exactly n a n) (nk : n = k + 1) :
    ¬ Exactly n a k ↔ #(relevant n a) = #(unprotected n a) := by
  obtain ⟨y,hy,h⟩ := top
  have good := (all_iff _ _).mp h
  exact ⟨fun gap => balanced simple hy good gap nk, missing_at_balance hy good nk⟩

/-- A test for every k between any two attainable counts. -/
theorem exact_between (simple : MeetOnce a) {y : Board n E V}
    (hx : Fits a x) (hy : Fits a y)
    (above : k ≤ score Surjective x) (below : score Surjective y ≤ k) :
    Exactly n a k ↔ (k + 1 = n → Exactly n a n →
      #(relevant n a) ≠ #(unprotected n a)) := by
  constructor
  · intro hit nk top eq
    exact (one_short_iff simple top nk.symm).mpr eq hit
  · intro h
    by_cases nk : k + 1 = n
    · by_cases top : Exactly n a n
      · by_contra no
        exact h nk top ((one_short_iff simple top nk.symm).mp no)
      · have less : score Surjective x ≠ n := fun h => top ⟨x,hx,h⟩
        have := cap Surjective x
        exact ⟨x,hx,by omega⟩
    · exact interpolate simple hx hy above below nk

end Last

section Table

variable {X Y : Type} [DecidableEq X] [DecidableEq Y]

def counts (n : ℕ) (a : X → Y → ℕ) (e : X × Y) : X ⊕ Y → ℕ
  | .inl i => if i = e.1 then n - a e.1 e.2 else 0
  | .inr j => if j = e.2 then a e.1 e.2 else 0

def mark (c : X → Y → Finset (Fin n)) : Board n (X × Y) (X ⊕ Y) :=
  fun p e => if p ∈ c e.1 e.2 then .inr e.2 else .inl e.1

def readCells (x : Board n (X × Y) (X ⊕ Y)) (i : X) (j : Y) : Finset (Fin n) :=
  fiber x (i,j) (.inr j)

private theorem counts_meet (n : ℕ) (a : X → Y → ℕ) : MeetOnce (counts n a) := by
  constructor
  rintro ⟨i,j⟩ ⟨r,s⟩ (u|u) (v|v) h1 h2 h3 h4 ne <;>
    simp [counts] at * <;> grind

variable {a : X → Y → ℕ} {c : X → Y → Finset (Fin n)} {x : Board n (X × Y) (X ⊕ Y)}

private theorem mark_fits (hc : ∀ i j, #(c i j) = a i j) : Fits (counts n a) (mark c) := by
  rw [fits_iff]
  intro e v
  obtain ⟨i,j⟩ := e
  cases v with
  | inl u =>
    by_cases h : u = i
    · subst u
      have eq : (fiber (mark c) (i,j) (.inl i)) = (c i j)ᶜ := by
        ext p
        by_cases m : p ∈ c i j <;> simp [fiber, mark, m]
      rw [eq]
      simp [counts, card_compl, hc]
    · have eq : (fiber (mark c) (i,j) (.inl u)) = ∅ := by
        ext p
        by_cases m : p ∈ c i j <;> simp [fiber, mark, m, Ne.symm h]
      rw [eq]
      simp [counts, h]
  | inr v =>
    by_cases h : v = j
    · subst v
      have eq : (fiber (mark c) (i,j) (.inr j)) = c i j := by
        ext p
        by_cases m : p ∈ c i j <;> simp [fiber, mark, m]
      rw [eq]
      simp [counts, hc]
    · have eq : (fiber (mark c) (i,j) (.inr v)) = ∅ := by
        ext p
        by_cases m : p ∈ c i j <;> simp [fiber, mark, m, Ne.symm h]
      rw [eq]
      simp [counts, h]

private theorem read_fits (hx : Fits (counts n a) x) (i j) :
    #(readCells x i j) = a i j := by
  have h := (fits_iff _ _).mp hx (i, j) (.inr j)
  simpa [readCells, counts] using h

private theorem mark_read (hx : Fits (counts n a) x) : mark (readCells x) = x := by
  funext p e
  obtain ⟨i,j⟩ := e
  have h := hx.pos p (i,j)
  cases f : x p (i,j) with
  | inl r =>
    simp [f, counts] at h
    have eq : r = i := by split at h <;> simp_all
    subst r
    simp [fiber, mark, readCells, f]
  | inr s =>
    simp [f, counts] at h
    have eq : s = j := by split at h <;> simp_all
    subst s
    simp [fiber, mark, readCells, f]

omit [DecidableEq X] [DecidableEq Y] in
private theorem covers (c : X → Y → Finset (Fin n)) (p) :
    Surjective (mark c p) ↔ Extra c p := by
  constructor
  · intro h
    constructor
    · intro i
      obtain ⟨⟨r,j⟩, eq⟩ := h (.inl i)
      by_cases ht : p ∈ c r j
      · simp [mark, ht] at eq
      · have : r = i := by simpa [mark, ht] using eq
        exact ⟨j, this ▸ ht⟩
    · intro j
      obtain ⟨⟨i,s⟩, eq⟩ := h (.inr j)
      by_cases ht : p ∈ c i s
      · have : s = j := by simpa [mark, ht] using eq
        exact ⟨i, this ▸ ht⟩
      · simp [mark, ht] at eq
  · rintro ⟨rows, cols⟩ (i|j)
    · obtain ⟨j,h⟩ := rows i
      exact ⟨(i,j), by simp [mark, h]⟩
    · obtain ⟨i,h⟩ := cols j
      exact ⟨(i,j), by simp [mark, h]⟩

omit [DecidableEq X] [DecidableEq Y] in
private theorem marked_score (c : X → Y → Finset (Fin n)) :
    score Surjective (mark c) = #(univ.filter fun p => Extra c p) := by
  simp [score, covers]

/-- Exactly k people satisfy the extra rule. -/
def ExactExtra {X Y : Type} (n : ℕ) (a : X → Y → ℕ) (k : ℕ) : Prop :=
  ∃ c : X → Y → Finset (Fin n), (∀ i j, #(c i j) = a i j) ∧
    #(univ.filter fun p => Extra c p) = k

theorem criterion : Exactly n (counts n a) k ↔ ExactExtra n a k := by
  constructor
  · rintro ⟨z,hz,h⟩
    exact ⟨readCells z, read_fits hz, by rw [← marked_score, mark_read hz, h]⟩
  · rintro ⟨b,hb,h⟩
    exact ⟨mark b, mark_fits hb, by rw [marked_score, h]⟩

variable [Fintype X] [Fintype Y]

theorem between {u v : ℕ} (hi : Attain n a u) (lo : Outside n a v)
    (le : k ≤ u) (ge : n ≤ k + v) (room : k + 1 ≠ n) : ExactExtra n a k := by
  obtain ⟨b, g, hb, bg, good⟩ := hi
  obtain ⟨d, h, hd, dh, bad⟩ := lo
  apply criterion.mp
  refine interpolate (counts_meet n a) (mark_fits hb) (mark_fits hd) ?_ ?_ room
  · rw [marked_score]
    rw [← bg] at le
    exact le.trans (card_le_card fun i hi => mem_filter.mpr ⟨mem_univ _, good i hi⟩)
  · rw [marked_score]
    have sub : (univ.filter fun p => Extra d p) ⊆ hᶜ :=
      fun p hp => mem_compl.mpr fun hm => bad p hm (mem_filter.mp hp).2
    have t := card_le_card sub
    rw [card_compl, Fintype.card_fin, dh] at t
    omega

/-- Combine the previously proved endpoint tests with the only gap. -/
theorem exact_extra_iff : ExactExtra n a k ↔
    Attain n a k ∧ Outside n a (n-k) ∧
      (k+1 = n → Attain n a n →
        #(relevant n (counts n a)) ≠ #(unprotected n (counts n a))) := by
  have top : Attain n a n → Exactly n (counts n a) n :=
    fun ⟨b,g,hb,bg,good⟩ => by
      refine ⟨mark b, mark_fits hb, le_antisymm (cap _ _) ?_⟩
      rw [marked_score]
      exact bg.ge.trans (card_le_card fun i hi => mem_filter.mpr ⟨mem_univ _, good i hi⟩)
  constructor
  · intro hit
    have h := criterion.mpr hit
    obtain ⟨b,hb,bc⟩ := hit
    let g := univ.filter fun p => Extra b p
    refine ⟨⟨b,g,hb,bc,fun _ hp => (mem_filter.mp hp).2⟩, ⟨b,gᶜ,hb,?_,?_⟩, ?_⟩
    · rw [card_compl, Fintype.card_fin, show #g = k from bc]
    · exact fun p hp ex => mem_compl.mp hp (mem_filter.mpr ⟨mem_univ _, ex⟩)
    · intro nk possible eq
      exact (one_short_iff (counts_meet n a) (top possible) nk.symm).mpr eq h
  · rintro ⟨hi,lo,except⟩
    by_cases eq : k+1 = n
    · by_cases high : Attain n a n
      · apply criterion.mp
        by_contra no
        exact except eq high ((one_short_iff (counts_meet n a) (top high) eq.symm).mp no)
      · obtain ⟨b,g,hb,bg,good⟩ := hi
        let t := univ.filter fun p => Extra b p
        have gsub : g ⊆ t := fun i hi => mem_filter.mpr ⟨mem_univ _, good i hi⟩
        have le := card_le_card gsub
        have ne : #t ≠ n := fun h =>
          high ⟨b,t,hb,h,fun _ hp => (mem_filter.mp hp).2⟩
        have bound : #t ≤ n := by simpa using card_le_univ t
        exact ⟨b,hb,show #t = k by omega⟩
    · exact between hi lo le_rfl (by omega) eq

/-- Every intermediate count for the 17 marked regions, with one
assignment of 73 people to all the cells for each k. -/
theorem all_marked (k : ℕ) (hk : k ≤ 65) : ExactExtra 73 marked k :=
  between endpoints.1 endpoints.2.2 hk (by omega) (by omega)

end Table

section Increasing

variable {X Y : Type}

/-- A rule stays true when an individual picks up more hits. -/
def Increasing (R : (X → Y → Prop) → Prop) :=
  ∀ b c, (∀ i j, b i j → c i j) → R b → R c

def Same (b : X → Y → Prop) := ∃ i, ∀ j, b i j
def Varying (b : X → Y → Prop) := ∀ j, ∃ i, b i j

theorem same_increasing : Increasing (@Same X Y) := by
  rintro b c more ⟨i, hi⟩
  exact ⟨i, fun j => more i j (hi j)⟩

theorem varying_increasing : Increasing (@Varying X Y) := by
  intro b c more h j
  obtain ⟨i, hi⟩ := h j
  exact ⟨i, more i j hi⟩

def total (R : (X → Y → Prop) → Prop) (b : X → Y → Finset (Fin n)) :=
  #(univ.filter fun p => R (fun i j => p ∈ b i j))

private def hit (f : X × Y → X ⊕ Y) (i : X) (j : Y) := f (i,j) = .inr j

private theorem read_score (R : (X → Y → Prop) → Prop) (x : Board n (X × Y) (X ⊕ Y)) :
    total R (readCells x) = score (R ∘ hit) x := by
  unfold total score
  rw [card_filter]
  refine sum_congr rfl fun p _ => ?_
  have eq : (fun i j => p ∈ readCells x i j) = hit (x p) := by
    funext i j
    simp [readCells, fiber, hit]
  simp [eq]

private theorem input_score (R : (X → Y → Prop) → Prop) (b : X → Y → Finset (Fin n)) :
    score (R ∘ hit) (mark b) = total R b := by
  rw [← read_score]
  have eq : readCells (mark b) = b := by
    funext i j
    ext p
    by_cases h : p ∈ b i j <;> simp [mark, readCells, fiber, h]
  rw [eq]

private theorem gain {f g : E → V} {e : E} (tag : E → V)
    (more : f e = tag e → g e = tag e) (d : E) :
    f d = tag d → update f e (g e) d = tag d := by
  by_cases ne : d = e
  · subst d
    simpa using more
  · simp [ne]

/-- For any increasing rule, all counts between two witnesses occur.
Use same_increasing for a full row, varying_increasing for every column. -/
theorem monotone_between [Fintype X] [Fintype Y] [DecidableEq X] [DecidableEq Y]
    {R : (X → Y → Prop) → Prop} (up : Increasing R)
    {a : X → Y → ℕ} {b c : X → Y → Finset (Fin n)}
    (hb : ∀ i j, #(b i j) = a i j) (hc : ∀ i j, #(c i j) = a i j)
    (high : k ≤ total R b) (low : total R c ≤ k) :
    ∃ t : X → Y → Finset (Fin n), (∀ i j, #(t i j) = a i j) ∧ total R t = k := by
  by_contra gap
  have above : k < total R b := lt_of_le_of_ne high fun eq => gap ⟨b,hb,eq.symm⟩
  have below : total R c < k := lt_of_le_of_ne low fun eq => gap ⟨c,hc,eq⟩
  rw [← input_score] at above below
  have no (x : Board n (X × Y) (X ⊕ Y)) (hx : Fits (counts n a) x) :
      score (R ∘ hit) x ≠ k :=
    fun h => gap ⟨_, read_fits hx, (read_score R x).trans h⟩
  obtain ⟨z, p, q, e, _, _, _, _, hp, hq, dp, dq⟩ :=
    skipped (R ∘ hit) (mark_fits hb) (mark_fits hc) above below no
  let tag : X × Y → X ⊕ Y := fun d => .inr d.2
  by_cases yes : z p e = tag e
  · exact dq (up _ _ (fun i j => gain (f := z q) (g := z p) (e := e) tag (fun _ => yes) (i,j)) hq)
  · exact dp (up _ _ (fun i j => gain (f := z p) (g := z q) (e := e) tag
      (fun h => (yes h).elim) (i,j)) hp)

end Increasing

end Overlap.Exchange

#print axioms Overlap.Exchange.interpolate
#print axioms Overlap.Exchange.all_marked
#print axioms Overlap.Exchange.one_short_iff
#print axioms Overlap.Exchange.exact_between
#print axioms Overlap.Exchange.exact_extra_iff
#print axioms Overlap.Exchange.monotone_between
#print axioms Overlap.Exchange.same_increasing
#print axioms Overlap.Exchange.varying_increasing
