import CornerMain

/-!
The main groups need at most Q+H spare hits. In the narrower
bow the paid pairs are at least as effective as before.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b h : ℕ} {T : Params} {e : ℝ}

theorem pay_main (hb : 0 < b) (s : Sites e (cloud e T)) (le : e ≤ curve b h)
    (add : ∀ t, mark b h t → T t) :
    Pays (cloud e T) (3*expected b h+b*mass h) (fun p => localCount b h p.t (height e p)) := by
  have rows (i : ℕ) :
      Pays (cloud e T) (2^h) (fun p => row b h i p.t (height e p)) := by
    have eq := Pays.sum (F:=fun j : Fin (2^h) => fun p =>
      over (path b h i j) (path b h (i+1) j) p.t (height e p))
      univ fun j _ => s.upper (unit hb i j).1 (unit hb (i+1) j).1
    simpa only [card_univ,Fintype.card_fin,Nat.mul_one,row] using eq
  have up := Pays.sum (F:=fun i : Fin (b+1) => fun p => row b h i.val p.t (height e p))
    univ fun i _ => rows i.val
  have down := Pays.sum (n:=2*2^h+mass h)
    (F:=fun j : Fin b => fun p => floorRow h j p.t (height e p)) univ
    (fun j _ => by
      have d := lower_paid (thinner le (placed h j)) s
        (fun t m => member (add t (.inr (.inr ⟨j,m⟩))))
      rwa [(placed h j).size] at d)
  have w := (s.single (west b) (member (add _ (.inl rfl)))).many (2^h)
  have z := (s.single (east b) (member (add _ (.inr (.inl rfl))))).many (2^h)
  have all := ((up.add down).add w).add z
  simp only [card_univ,Fintype.card_fin] at all
  convert all using 1
  unfold expected
  ring

theorem primary (hb : 0 < b) (pe : 0 < e) (le : e ≤ limit b (h+1))
    (add : Extends T (mark b (h+1)) (limit b (h+1))) :
    Side T e (limit b (h+1)) (expected b (h+1)) (sharedN b (h+1)) (b*mass (h+1))
      (fun p => localCount b (h+1) p.t (height e p))
      (fun a => fees b (h+1) (towardA e a)) := by
  have s := ok_main hb pe le add
  have l : e ≤ curve b (h+1) := by unfold limit at le; linarith
  apply s.get_pair (pay_main hb (frame s.bend s.valid) l add.2.1)
  · have te : tip.t = 0 := by norm_num [Pt.t,tip]
    rw [te]
    exact outside hb _ (by rw [height,te]; simp [tip,sag]) (.inl (ends hb).1)
  · have te : tip.rot.rot.t = 1 := by norm_num [Pt.t,tip,Pt.rot]
    rw [te]
    exact outside hb _ (by rw [height,te]; simp [tip,sag,Pt.rot]) (.inr (ends hb).2.2)
  · intro p r c
    apply top hb
    · exact div_pos (add_pos_of_pos_of_nonneg c (mul_nonneg (mul_nonneg pe.le r.1)
        (sub_nonneg.mpr r.2))) pe
    intro x y hx hy hz
    rw [above_line pe,line]
    exact add_pos_of_nonneg_of_pos c.le
      (secant_pos pe (by linarith) (by linarith) (by linarith) (by linarith) r.1 r.2)
  · intro t m
    rw [on_t,low_site]
    rcases add.2.2 t m with x|x|x
    · rcases x with rfl|rfl|⟨j,g⟩
      · exact at_west hb _
      · exact at_east hb _
      exact label j g
    · exact outside hb _ le_rfl (.inl (x.trans (narrow hb _)))
    exact outside hb _ le_rfl (.inr (by unfold east; linarith [narrow hb (h+1)]))
  intro p y t
  refine (local_depth hb h y t).trans (Nat.add_le_add_left ?_ _)
  apply fees_le hb
  intro a z _
  apply tick_le
  rintro ⟨f,g⟩
  have := mul_le_mul_of_nonneg_right l y.le
  exact ⟨by linarith,by linarith⟩

theorem main_estimate (hb : 2 ≤ b) (pe : 0 < e) (le : e ≤ limit b (h+1))
    (add : Extends T (mark b (h+1)) (limit b (h+1))) :
    ∀ p, Away (cloud e T) p → inside p → sharedN b (h+1) ≤
      fees b (h+1) (towardA e p.a) + fees b (h+1) (towardA e p.b) +
      fees b (h+1) (towardA e p.c) + reserve (h+1) := by
  have pos : 0 < b := by omega
  have r := primary pos pe le add
  intro p q _
  have f := r.sites
  have c := center hb h q.unit (f.clear (q.rot f.next)).2.2.le
    (f.clear ((q.rot f.next).rot f.next)).2.2.le (f.clear q).2.2.le
  have grow (x : ℝ) : charges b (h+1) x ≤ fees b (h+1) (towardA e x) := by
    apply fees_le pos
    rintro l u ⟨j,m⟩
    obtain ⟨_,_,lt,gt,_⟩ := slot_bounds m
    apply tick_le
    intro a
    unfold limit at le
    have k := mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (show e ≤ curve b (h+1) by linarith) lt.le)
      (by linarith : 0 ≤ 1-u)
    unfold edgeA sag at *
    linarith
  exact c.trans (Nat.add_le_add (Nat.add_le_add
    (Nat.add_le_add (grow _) (grow _)) (grow _)) le_rfl)

theorem main_groups (hb : 2 ≤ b) (h : ℕ) :
    Possible (3*expected b (h+1)+sharedN b (h+1)) (b*mass (h+1)) (reserve (h+1)) := by
  have pos : 0 < b := by omega
  refine ⟨_,_,room_main pos (h+1),?_⟩
  intro e pe le T add
  have r := primary pos pe le add
  exact ⟨_,r.fit (main_estimate hb pe le add)⟩

end Joined.Corner
