import WolframPhysicsProofs.Refutations
import WolframPhysicsProofs.BinaryOperations

/-!
# Reachable non-overlap: the positive theorem of causal invariance

Systems B and B' of `Refutations.lean` show that branch pairs that resolve do not give isomorphic
causal graphs. This module proves the theorem that does: when no two distinct events enabled in a
state reachable from `s` overlap, every two complete runs from `s` have isomorphic causal graphs
(`graphCausalInvariant_of_reachableNonOverlap`). Its decidable sufficient condition is
orthogonality (`Orthogonal`): non-empty left-hand sides, none properly overlapping another or
itself, and none a factor of another. B' (`AA → A`) fails it by self-overlap, as it must; its
critical pairs are all trivial, so a condition on critical pairs could not replace it.

The proof is a permutation argument, Mazurkiewicz's trace equivalence for strings. Two enabled
events that do not overlap commute (`diamond`): each stays enabled after the other, and the two
orders reach the same string, the tokens they produce trading their origins. An event enabled at
the start of a complete run stays enabled until the run executes it, since no event that overlaps
it ever becomes enabled, and a complete run ends where nothing is enabled; so it can be brought to
the front of the run by commuting it past the events before it (`bring_forward`). By induction on
the length of the run, any two complete runs then execute the same events up to a permutation of
their places, and the permutation carries the consumed origins of each event to those of its image
(`UsedPerm`), so it is an isomorphism of the causal graphs.
-/

namespace WolframPhysics

open Relation

namespace StringSystem

section Lists

variable {α : Type*}

/-- Two ways of cutting one list, the first cut no later than the second. -/
theorem append_eq_append_of_length_le {A C A' C' : List α} (h : A ++ C = A' ++ C')
    (hl : A.length ≤ A'.length) : ∃ X, A' = A ++ X ∧ C = X ++ C' := by
  rcases List.append_eq_append_iff.mp h with ⟨a', rfl, rfl⟩ | ⟨c', rfl, rfl⟩
  · exact ⟨a', rfl, rfl⟩
  · have hc : c' = [] := by
      simp only [List.length_append] at hl
      exact List.eq_nil_of_length_eq_zero (by omega)
    subst hc
    exact ⟨[], by simp, by simp⟩

/-- A factor as long as the list is the list. -/
theorem eq_of_infix_of_length_eq {a b : List α} (h : a <:+: b) (hl : a.length = b.length) :
    a = b := by
  obtain ⟨u, v, rfl⟩ := h
  simp only [List.length_append] at hl
  have hu : u = [] := List.eq_nil_of_length_eq_zero (by omega)
  have hv : v = [] := List.eq_nil_of_length_eq_zero (by omega)
  simp [hu, hv]

theorem getD_map_map {β : Type*} (g : α → β) :
    ∀ (W : List (List α)) (j : ℕ), (W.map (List.map g)).getD j [] = (W.getD j []).map g
  | [], j => by simp
  | w :: W, 0 => by simp
  | w :: W, j + 1 => by
    rw [List.map_cons, List.getD_cons_succ, List.getD_cons_succ]
    exact getD_map_map g W j

end Lists

variable {σ : Type*} [DecidableEq σ] (S : StringSystem σ)

/-! ## Spans, reachable non-overlap and orthogonality -/

/-- The length of the left-hand side of rule `i`, `0` when there is no rule `i`. -/
def lhsLength (i : ℕ) : ℕ :=
  match S.rules[i]? with
  | some (l, _) => l.length
  | none => 0

/-- The length of the right-hand side of rule `i`, `0` when there is no rule `i`. -/
def rhsLength (i : ℕ) : ℕ :=
  match S.rules[i]? with
  | some (_, r) => r.length
  | none => 0

/-- The span of an event: the positions of the string its left-hand side covers, the symbols it
rewrites. -/
def span (e : Event) : Set ℕ :=
  {p | e.2 ≤ p ∧ p < e.2 + S.lhsLength e.1}

/-- Reachable non-overlap: no two distinct events enabled in a state reachable from `s` rewrite a
common position. -/
def ReachableNonOverlap (s : List σ) : Prop :=
  ∀ t, ReflTransGen S.Step s t → ∀ e₁ ∈ S.enabled t, ∀ e₂ ∈ S.enabled t, e₁ ≠ e₂ →
    Disjoint (S.span e₁) (S.span e₂)

/-- A non-empty proper suffix of `u` is a prefix of `v`: the end of `u` overlaps the start of
`v`. -/
def ProperOverlap (u v : List σ) : Prop :=
  ∃ k, 0 < k ∧ k < u.length ∧ u.drop k <+: v

/-- Orthogonality, the decidable sufficient condition for reachable non-overlap: every left-hand
side is non-empty, no left-hand side properly overlaps another or itself, and of two rules neither
left-hand side is a factor of the other (two rules with the same left-hand side count as an
overlap). -/
def Orthogonal : Prop :=
  (∀ ρ ∈ S.rules, ρ.1 ≠ []) ∧ (∀ ρ₁ ∈ S.rules, ∀ ρ₂ ∈ S.rules, ¬ ProperOverlap ρ₁.1 ρ₂.1) ∧
    S.rules.Pairwise fun ρ₁ ρ₂ => ¬ ρ₁.1 <:+: ρ₂.1 ∧ ¬ ρ₂.1 <:+: ρ₁.1

instance (u v : List σ) : Decidable (u <+: v) :=
  decidable_of_iff (u = v.take u.length) List.prefix_iff_eq_take.symm

instance (u v : List σ) : Decidable (u <:+: v) :=
  decidable_of_iff (∃ p ∈ splits v, u <+: p.2) (by
    constructor
    · rintro ⟨p, hp, t, ht⟩
      exact ⟨p.1, t, by rw [mem_splits.mp hp, ← ht, List.append_assoc]⟩
    · rintro ⟨a, t, rfl⟩
      exact ⟨(a, u ++ t), mem_splits.mpr (List.append_assoc a u t), t, rfl⟩)

instance (u v : List σ) : Decidable (ProperOverlap u v) :=
  decidable_of_iff (∃ k ∈ List.range u.length, 0 < k ∧ u.drop k <+: v) (by
    unfold ProperOverlap
    constructor
    · rintro ⟨k, hk, h0, hp⟩
      exact ⟨k, h0, List.mem_range.mp hk, hp⟩
    · rintro ⟨k, h0, hk, hp⟩
      exact ⟨k, List.mem_range.mpr hk, h0, hp⟩)

instance : Decidable S.Orthogonal :=
  inferInstanceAs (Decidable ((∀ ρ ∈ S.rules, ρ.1 ≠ []) ∧
    (∀ ρ₁ ∈ S.rules, ∀ ρ₂ ∈ S.rules, ¬ ProperOverlap ρ₁.1 ρ₂.1) ∧
    S.rules.Pairwise fun ρ₁ ρ₂ => ¬ ρ₁.1 <:+: ρ₂.1 ∧ ¬ ρ₂.1 <:+: ρ₁.1))

/-- Whether the spans of two events are disjoint, computed. -/
def spansDisjointB (e₁ e₂ : Event) : Bool :=
  decide (S.lhsLength e₁.1 = 0 ∨ S.lhsLength e₂.1 = 0 ∨ e₁.2 + S.lhsLength e₁.1 ≤ e₂.2 ∨
    e₂.2 + S.lhsLength e₂.1 ≤ e₁.2)

omit [DecidableEq σ] in
theorem lhsLength_eq {i : ℕ} {l r : List σ} (h : S.rules[i]? = some (l, r)) :
    S.lhsLength i = l.length := by
  unfold lhsLength
  rw [h]

omit [DecidableEq σ] in
theorem rhsLength_eq {i : ℕ} {l r : List σ} (h : S.rules[i]? = some (l, r)) :
    S.rhsLength i = r.length := by
  unfold rhsLength
  rw [h]

omit [DecidableEq σ] in
/-- Two spans that do not meet, of non-empty left-hand sides, lie one before the other. -/
theorem le_or_le_of_disjoint {e₁ e₂ : Event} (h : Disjoint (S.span e₁) (S.span e₂))
    (h₁ : 0 < S.lhsLength e₁.1) (h₂ : 0 < S.lhsLength e₂.1) :
    e₁.2 + S.lhsLength e₁.1 ≤ e₂.2 ∨ e₂.2 + S.lhsLength e₂.1 ≤ e₁.2 := by
  by_contra hc
  rw [not_or] at hc
  obtain ⟨hc₁, hc₂⟩ := hc
  rcases le_total e₁.2 e₂.2 with hle | hle
  · exact Set.disjoint_left.mp h (show e₂.2 ∈ S.span e₁ by simp only [span, Set.mem_ofPred_eq]; omega)
      (show e₂.2 ∈ S.span e₂ by simp only [span, Set.mem_ofPred_eq]; omega)
  · exact Set.disjoint_left.mp h (show e₁.2 ∈ S.span e₁ by simp only [span, Set.mem_ofPred_eq]; omega)
      (show e₁.2 ∈ S.span e₂ by simp only [span, Set.mem_ofPred_eq]; omega)

omit [DecidableEq σ] in
/-- Spans one before the other, or empty, are disjoint. -/
theorem disjoint_span_of_le {e₁ e₂ : Event}
    (h : S.lhsLength e₁.1 = 0 ∨ S.lhsLength e₂.1 = 0 ∨ e₁.2 + S.lhsLength e₁.1 ≤ e₂.2 ∨
      e₂.2 + S.lhsLength e₂.1 ≤ e₁.2) :
    Disjoint (S.span e₁) (S.span e₂) := by
  refine Set.disjoint_left.mpr ?_
  intro p hp₁ hp₂
  simp only [span, Set.mem_ofPred_eq] at hp₁ hp₂
  omega

theorem isSome_of_mem_enabled {e : Event} {t : List σ} (h : e ∈ S.enabled t) :
    (S.applyEvent e t).isSome := by
  unfold enabled at h
  obtain ⟨i, -, h⟩ := List.mem_flatMap.mp h
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp h
  simpa using (List.mem_filter.mp hp).2

/-- Reachable non-overlap by computation: a list closed under successors holds `s`, and the
distinct enabled events of each of its members have disjoint spans. -/
theorem reachableNonOverlap_of_check {L : List (List σ)} {s : List σ} (hs : s ∈ L)
    (hL : ∀ x ∈ L, ∀ y ∈ S.successors x, y ∈ L)
    (h : ∀ t ∈ L, ∀ e₁ ∈ S.enabled t, ∀ e₂ ∈ S.enabled t, e₁ ≠ e₂ →
      S.spansDisjointB e₁ e₂ = true) :
    S.ReachableNonOverlap s := by
  intro t ht e₁ h₁ e₂ h₂ hne
  have hc := h t (S.mem_of_reflTransGen hs hL ht) e₁ h₁ e₂ h₂ hne
  simp only [spansDisjointB, decide_eq_true_eq] at hc
  exact S.disjoint_span_of_le hc

/-! ## Events as cuts of the string -/

/-- An event applies to `t` exactly when `t` is cut around its left-hand side at its position. -/
theorem exists_split_of_applyEvent {i p : ℕ} {t t' : List σ} (h : S.applyEvent (i, p) t = some t') :
    ∃ l r A B, S.rules[i]? = some (l, r) ∧ t = A ++ l ++ B ∧ A.length = p ∧
      t' = A ++ r ++ B := by
  unfold applyEvent at h
  split at h
  · simp at h
  · rename_i l r hr
    by_cases hc : p ≤ t.length ∧ (t.drop p).take l.length = l
    · rw [if_pos hc] at h
      have hd : t.drop p = l ++ t.drop (p + l.length) := by
        have := List.take_append_drop l.length (t.drop p)
        rw [hc.2, List.drop_drop] at this
        exact this.symm
      refine ⟨l, r, t.take p, t.drop (p + l.length), hr, ?_, ?_, (Option.some.inj h).symm⟩
      · conv_lhs => rw [← List.take_append_drop p t, hd]
        simp only [List.append_assoc]
      · rw [List.length_take]
        exact Nat.min_eq_left hc.1
    · rw [if_neg hc] at h
      simp at h

/-- A tagged event applies exactly when the tokens are cut around a match of its left-hand side at
its position; its output tokens carry its place `k`, and it consumes the origins of the match. -/
theorem applyTagged_eq_some_iff {i p k : ℕ} {T T' : List (Token σ)} {u : List (Option ℕ)} :
    S.applyTagged (i, p) k T = some (T', u) ↔
      ∃ l r A M B, S.rules[i]? = some (l, r) ∧ T = A ++ M ++ B ∧ A.length = p ∧
        M.map Prod.fst = l ∧ T' = A ++ r.map (fun x => (x, some k)) ++ B ∧
        u = M.map Prod.snd := by
  constructor
  · intro h
    unfold applyTagged at h
    split at h
    · simp at h
    · rename_i l r hr
      by_cases hc : p ≤ T.length ∧ ((T.drop p).take l.length).map Prod.fst = l
      · rw [if_pos hc] at h
        simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        refine ⟨l, r, T.take p, (T.drop p).take l.length, T.drop (p + l.length), hr, ?_, ?_,
          hc.2, rfl, rfl⟩
        · rw [← List.drop_drop, List.append_assoc, List.take_append_drop, List.take_append_drop]
        · rw [List.length_take]
          exact Nat.min_eq_left hc.1
      · rw [if_neg hc] at h
        simp at h
  · rintro ⟨l, r, A, M, B, hr, rfl, rfl, rfl, rfl, rfl⟩
    have hle : A.length ≤ (A ++ M ++ B).length := by simp
    have hm : (((A ++ M ++ B).drop A.length).take (M.map Prod.fst).length).map Prod.fst =
        M.map Prod.fst := by simp
    rw [S.applyTagged_eq hr hle hm]
    simp

/-- A tagged event's step, as a step of the strings. -/
theorem step_of_applyTagged {e : Event} {k : ℕ} {T T' : List (Token σ)} {u : List (Option ℕ)}
    (h : S.applyTagged e k T = some (T', u)) : S.Step (T.map Prod.fst) (T'.map Prod.fst) :=
  S.step_iff.mpr ⟨e, S.applyTagged_fst h⟩

theorem lhsLength_pos {e : Event} {k : ℕ} {T T' : List (Token σ)} {u : List (Option ℕ)}
    (hne : ∀ ρ ∈ S.rules, ρ.1 ≠ []) (h : S.applyTagged e k T = some (T', u)) :
    0 < S.lhsLength e.1 := by
  obtain ⟨i, p⟩ := e
  obtain ⟨l, r, -, -, -, hr, -⟩ := S.applyTagged_eq_some_iff.mp h
  have hl := hne (l, r) (List.mem_iff_getElem?.mpr ⟨i, hr⟩)
  show 0 < S.lhsLength i
  rw [S.lhsLength_eq hr]
  rcases l with _ | ⟨a, l⟩
  · exact absurd rfl hl
  · simp

/-- A complete run's final string has no successor. -/
theorem successors_eq_nil_of_isCompleteRun {s : List σ} {es : List Event} {T : List (Token σ)}
    {U : List (List (Option ℕ))} (h : S.IsCompleteRun s es) (hr : S.run s es = some (T, U)) :
    S.successors (T.map Prod.fst) = [] := by
  unfold IsCompleteRun completeRunB at h
  simp only [hr] at h
  exact List.isEmpty_iff.mp h

/-- A string with no successor rules out an empty left-hand side, which matches everywhere. -/
theorem lhs_ne_nil_of_successors_eq_nil {t : List σ} (h : S.successors t = []) :
    ∀ ρ ∈ S.rules, ρ.1 ≠ [] := by
  intro ρ hm hρ
  have hst : S.Step t (ρ.2 ++ t) :=
    S.step_iff_exists_split.mpr ⟨ρ.1, ρ.2, [], t, hm, by simp [hρ], by simp⟩
  simp [Step, h] at hst

/-! ## Runs, taken apart -/

theorem runFrom_nil_eq_some {k : ℕ} {T T' : List (Token σ)} {U : List (List (Option ℕ))}
    (h : S.runFrom [] k T = some (T', U)) : T' = T ∧ U = [] := by
  simp only [runFrom, Option.some.injEq, Prod.mk.injEq] at h
  exact ⟨h.1.symm, h.2.symm⟩

theorem runFrom_cons_eq_some {e : Event} {es : List Event} {k : ℕ} {T T'' : List (Token σ)}
    {U : List (List (Option ℕ))} (h : S.runFrom (e :: es) k T = some (T'', U)) :
    ∃ T' u U', S.applyTagged e k T = some (T', u) ∧ S.runFrom es (k + 1) T' = some (T'', U') ∧
      U = u :: U' := by
  simp only [runFrom] at h
  rcases ht : S.applyTagged e k T with _ | ⟨T', u⟩
  · simp [ht] at h
  · simp only [ht] at h
    rcases hr : S.runFrom es (k + 1) T' with _ | ⟨T₂, U'⟩
    · simp [hr] at h
    · simp only [hr, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact ⟨T', u, U', rfl, hr, rfl⟩

/-- A run records the consumed origins of each of its events. -/
theorem runFrom_length : ∀ {es : List Event} {k : ℕ} {T T' : List (Token σ)}
    {U : List (List (Option ℕ))}, S.runFrom es k T = some (T', U) → U.length = es.length
  | [], _, _, _, _, h => by
    obtain ⟨-, rfl⟩ := S.runFrom_nil_eq_some h
    rfl
  | _ :: _, _, _, _, _, h => by
    obtain ⟨_, _, _, -, h', rfl⟩ := S.runFrom_cons_eq_some h
    simp [runFrom_length h']

/-! ## Renaming origins -/

/-- The tokens with their origins renamed by `g`. -/
def retag (g : Option ℕ → Option ℕ) (T : List (Token σ)) : List (Token σ) :=
  T.map fun x => (x.1, g x.2)

omit [DecidableEq σ] in
theorem retag_append (g : Option ℕ → Option ℕ) (T T' : List (Token σ)) :
    retag g (T ++ T') = retag g T ++ retag g T' := by
  simp [retag]

omit [DecidableEq σ] in
theorem retag_fst (g : Option ℕ → Option ℕ) (T : List (Token σ)) :
    (retag g T).map Prod.fst = T.map Prod.fst := by
  simp [retag, List.map_map, Function.comp_def]

omit [DecidableEq σ] in
theorem retag_output (g : Option ℕ → Option ℕ) (r : List σ) (c : Option ℕ) :
    retag g (r.map fun x => (x, c)) = r.map fun x => (x, g c) := by
  simp [retag, List.map_map, Function.comp_def]

omit [DecidableEq σ] in
theorem retag_eq_self {g : Option ℕ → Option ℕ} :
    ∀ {T : List (Token σ)}, (∀ x ∈ T, g x.2 = x.2) → retag g T = T
  | [], _ => rfl
  | x :: T, h => by
    have ih : retag g T = T := retag_eq_self fun y hy => h y (List.mem_cons_of_mem _ hy)
    simp only [retag] at ih ⊢
    rw [List.map_cons, ih]
    simp [h x (by simp)]

/-- An event does the same to tokens whose origins are renamed, when the renaming keeps its own
place `k`. -/
theorem applyTagged_retag {g : Option ℕ → Option ℕ} {e : Event} {k : ℕ} {T T' : List (Token σ)}
    {u : List (Option ℕ)} (hg : g (some k) = some k) (h : S.applyTagged e k T = some (T', u)) :
    S.applyTagged e k (retag g T) = some (retag g T', u.map g) := by
  obtain ⟨i, p⟩ := e
  obtain ⟨l, r, A, M, B, hr, rfl, rfl, hM, rfl, rfl⟩ := S.applyTagged_eq_some_iff.mp h
  refine S.applyTagged_eq_some_iff.mpr ⟨l, r, retag g A, retag g M, retag g B, hr,
    by simp only [retag_append], by simp [retag], by rw [retag_fst, hM], ?_, ?_⟩
  · simp only [retag_append, retag_output, hg]
  · simp [retag, List.map_map, Function.comp_def]

/-- A run does the same to tokens whose origins are renamed, when the renaming keeps every place
from `k` on. -/
theorem runFrom_retag {g : Option ℕ → Option ℕ} :
    ∀ (es : List Event) (k : ℕ) (T T' : List (Token σ)) (U : List (List (Option ℕ))),
      (∀ m, k ≤ m → g (some m) = some m) → S.runFrom es k T = some (T', U) →
      S.runFrom es k (retag g T) = some (retag g T', U.map (List.map g))
  | [], k, T, T', U, _, h => by
    obtain ⟨rfl, rfl⟩ := S.runFrom_nil_eq_some h
    simp [runFrom]
  | e :: es, k, T, T', U, hg, h => by
    obtain ⟨T₁, u, U', h₁, h₂, rfl⟩ := S.runFrom_cons_eq_some h
    have a₁ := S.applyTagged_retag (hg k le_rfl) h₁
    have a₂ := runFrom_retag es (k + 1) T₁ T' U' (fun m hm => hg m (by omega)) h₂
    simpa only [List.map_cons] using S.runFrom_cons_eq a₁ a₂

/-- `relabel k n F` renames the origin `k + i` to `k + F i` for every `i < n`, and keeps every
other origin. -/
def relabel (k n : ℕ) (F : ℕ → ℕ) : Option ℕ → Option ℕ
  | some m => if k ≤ m ∧ m < k + n then some (k + F (m - k)) else some m
  | none => none

/-- The transposition of the first two places. -/
def swap01 (i : ℕ) : ℕ :=
  if i = 0 then 1 else if i = 1 then 0 else i

/-- A permutation of places shifted by one, the first place fixed. -/
def consPerm (F : ℕ → ℕ) (i : ℕ) : ℕ :=
  if i = 0 then 0 else F (i - 1) + 1

theorem consPerm_zero (F : ℕ → ℕ) : consPerm F 0 = 0 := by simp [consPerm]

theorem consPerm_succ (F : ℕ → ℕ) (j : ℕ) : consPerm F (j + 1) = F j + 1 := by simp [consPerm]

theorem swap01_zero : swap01 0 = 1 := by simp [swap01]

theorem swap01_one : swap01 1 = 0 := by simp [swap01]

theorem swap01_add_two (j : ℕ) : swap01 (j + 1 + 1) = j + 1 + 1 := by simp [swap01]

theorem relabel_of_not {k n m : ℕ} {F : ℕ → ℕ} (h : ¬ (k ≤ m ∧ m < k + n)) :
    relabel k n F (some m) = some m := by
  simp only [relabel, if_neg h]

theorem relabel_id (k n : ℕ) : ∀ x, relabel k n id x = x
  | none => rfl
  | some m => by
    simp only [relabel, id_eq]
    split_ifs with h
    · congr 1
      omega
    · rfl

theorem relabel_comp {k n : ℕ} {F G : ℕ → ℕ} (hF : ∀ i < n, F i < n) :
    ∀ x, relabel k n (G ∘ F) x = relabel k n G (relabel k n F x)
  | none => rfl
  | some m => by
    by_cases h : k ≤ m ∧ m < k + n
    · have hm := hF (m - k) (by omega)
      have h' : k ≤ k + F (m - k) ∧ k + F (m - k) < k + n := ⟨Nat.le_add_right _ _, by omega⟩
      simp only [relabel, if_pos h, if_pos h', Function.comp_apply, Nat.add_sub_cancel_left]
    · simp only [relabel, if_neg h]

theorem relabel_consPerm (k n : ℕ) (F : ℕ → ℕ) :
    ∀ x, relabel k (n + 1) (consPerm F) x = relabel (k + 1) n F x
  | none => rfl
  | some m => by
    simp only [relabel, consPerm]
    split_ifs <;> first
      | rfl
      | (exfalso; omega)
      | (congr 1; omega)
      | (rw [Nat.sub_sub]; congr 1; omega)

theorem relabel_swap01_some (k m : ℕ) :
    relabel k 2 swap01 (some m) = some (if m = k then k + 1 else if m = k + 1 then k else m) := by
  simp only [relabel, swap01]
  split_ifs <;> first | rfl | (exfalso; omega)

theorem relabel_swap01_eq {k n : ℕ} (hn : 2 ≤ n) : ∀ x, relabel k n swap01 x = relabel k 2 swap01 x
  | none => rfl
  | some m => by
    simp only [relabel, swap01]
    split_ifs <;> first | rfl | (exfalso; omega) | (congr 1; omega)

theorem relabel_swap01_involutive (k : ℕ) :
    ∀ x, relabel k 2 swap01 (relabel k 2 swap01 x) = x
  | none => rfl
  | some m => by
    by_cases h1 : m = k
    · subst h1
      simp [relabel_swap01_some]
    · by_cases h2 : m = k + 1
      · subst h2
        simp [relabel_swap01_some]
      · simp [relabel_swap01_some, h1, h2]

/-- The swap of the places `k` and `k + 1` keeps every place from `k + 2` on. -/
theorem relabel_swap01_of_le {k m : ℕ} (h : k + 2 ≤ m) : relabel k 2 swap01 (some m) = some m :=
  relabel_of_not (by omega)

/-- Renaming the places from `k'` on does not change whether an origin earlier than `k ≤ k'` is
consumed. -/
theorem mem_iff_relabel_mem {k k' n : ℕ} {F : ℕ → ℕ} {u : List (Option ℕ)} (hk : k ≤ k')
    (hu : ∀ m, some m ∈ u → m < k) (x : Option ℕ) : x ∈ u ↔ relabel k' n F x ∈ u := by
  cases x with
  | none => exact Iff.rfl
  | some m =>
    by_cases h : k' ≤ m ∧ m < k' + n
    · simp only [relabel, if_pos h]
      exact iff_of_false (fun hm => by have := hu m hm; omega)
        (fun hm => by have := hu _ hm; omega)
    · simp only [relabel, if_neg h, iff_self]

theorem mem_map_iff_of_involutive {g : Option ℕ → Option ℕ} (hg : ∀ x, g (g x) = x)
    {L : List (Option ℕ)} {x : Option ℕ} : x ∈ L.map g ↔ g x ∈ L := by
  constructor
  · intro h
    obtain ⟨y, hy, rfl⟩ := List.mem_map.mp h
    rwa [hg]
  · intro h
    exact List.mem_map.mpr ⟨g x, h, hg x⟩

/-! ## Runs that execute the same events in another order -/

/-- `U` and `V` are the consumed origins of the `n` events of two runs whose first event is at
place `k`, the same up to the permutation `F` of the places: event `j` of the first consumed the
origin `x` exactly when event `F j` of the second consumed `x` renamed by `F`. -/
def UsedPerm (k n : ℕ) (F : ℕ → ℕ) (U V : List (List (Option ℕ))) : Prop :=
  U.length = n ∧ V.length = n ∧ (∀ i < n, F i < n) ∧ (∀ i < n, ∀ j < n, F i = F j → i = j) ∧
    ∀ j < n, ∀ x, x ∈ U.getD j [] ↔ relabel k n F x ∈ V.getD (F j) []

theorem usedPerm_refl (k : ℕ) (U : List (List (Option ℕ))) : UsedPerm k U.length id U U :=
  ⟨rfl, rfl, fun _ hi => hi, fun _ _ _ _ h => h, fun j _ x => by rw [relabel_id]; exact Iff.rfl⟩

theorem UsedPerm.trans {k n : ℕ} {F G : ℕ → ℕ} {U V W : List (List (Option ℕ))}
    (h₁ : UsedPerm k n F U V) (h₂ : UsedPerm k n G V W) : UsedPerm k n (G ∘ F) U W := by
  obtain ⟨hU, -, hF, hFi, hUV⟩ := h₁
  obtain ⟨-, hW, hG, hGi, hVW⟩ := h₂
  refine ⟨hU, hW, fun i hi => hG _ (hF i hi),
    fun i hi j hj h => hFi i hi j hj (hGi _ (hF i hi) _ (hF j hj) h), fun j hj x => ?_⟩
  rw [relabel_comp hF]
  exact (hUV j hj x).trans (hVW (F j) (hF j hj) _)

/-- A first event consuming the same origins, all earlier than `k`, extends a permutation. -/
theorem UsedPerm.cons {k n : ℕ} {F : ℕ → ℕ} {U V : List (List (Option ℕ))}
    {u : List (Option ℕ)} (h : UsedPerm (k + 1) n F U V) (hu : ∀ m, some m ∈ u → m < k) :
    UsedPerm k (n + 1) (consPerm F) (u :: U) (u :: V) := by
  obtain ⟨hU, hV, hF, hFi, hUV⟩ := h
  refine ⟨by simp [hU], by simp [hV], fun i hi => ?_, fun i hi j hj hij => ?_, fun j hj x => ?_⟩
  · unfold consPerm
    split_ifs with h0
    · omega
    · have := hF (i - 1) (by omega)
      omega
  · unfold consPerm at hij
    split_ifs at hij
    all_goals first
      | omega
      | (have := hFi (i - 1) (by omega) (j - 1) (by omega) (by omega); omega)
  · rw [relabel_consPerm]
    cases j with
    | zero =>
      simp only [List.getD_cons_zero, consPerm_zero]
      exact mem_iff_relabel_mem (n := n) (F := F) (Nat.le_succ k) hu x
    | succ j =>
      simp only [List.getD_cons_succ, consPerm_succ]
      exact hUV j (by omega) x

/-- Two first events, each consuming origins earlier than `k`, executed in the other order: the
rest of the run is the same with the places `k` and `k + 1` swapped. -/
theorem usedPerm_swap {k : ℕ} {a b : List (Option ℕ)} {W : List (List (Option ℕ))}
    (ha : ∀ m, some m ∈ a → m < k) (hb : ∀ m, some m ∈ b → m < k) :
    UsedPerm k (W.length + 2) swap01 (b :: a :: W.map (List.map (relabel k 2 swap01)))
      (a :: b :: W) := by
  refine ⟨by simp, by simp, fun i hi => ?_, fun i hi j hj hij => ?_, fun j hj x => ?_⟩
  · unfold swap01
    split_ifs <;> omega
  · unfold swap01 at hij
    split_ifs at hij <;> omega
  · rcases j with _ | _ | j
    · simp only [List.getD_cons_zero, List.getD_cons_succ, swap01_zero]
      exact mem_iff_relabel_mem (n := W.length + 2) (F := swap01) le_rfl hb x
    · simp only [List.getD_cons_zero, List.getD_cons_succ, Nat.zero_add, swap01_one]
      exact mem_iff_relabel_mem (n := W.length + 2) (F := swap01) le_rfl ha x
    · rw [relabel_swap01_eq (n := W.length + 2) (by omega), swap01_add_two]
      simp only [List.getD_cons_succ, getD_map_map]
      exact mem_map_iff_of_involutive (relabel_swap01_involutive k)

/-! ## Non-overlapping events commute -/

omit [DecidableEq σ] in
/-- Tokens all produced before place `k` keep their origins under the swap of `k` and `k + 1`. -/
theorem retag_swap01_eq_self {k : ℕ} {T : List (Token σ)} (h : TagsBelow k T) :
    retag (relabel k 2 swap01) T = T :=
  retag_eq_self fun x hx => by
    rcases hx' : x.2 with _ | m
    · rfl
    · exact relabel_of_not (by have := h x hx m hx'; omega)

/-- Two enabled events whose spans do not meet commute. Event `d` at place `k`, then the event
that `e` has become at place `k + 1`, consumes what `e` then `d` would, and leaves the same tokens
with the places `k` and `k + 1` swapped. -/
theorem diamond {d e : Event} {k : ℕ} {T T_d T_e : List (Token σ)} {u_d u_e : List (Option ℕ)}
    (hT : TagsBelow k T) (hd : S.applyTagged d k T = some (T_d, u_d))
    (he : S.applyTagged e k T = some (T_e, u_e)) (hd₀ : 0 < S.lhsLength d.1)
    (he₀ : 0 < S.lhsLength e.1) (hde : Disjoint (S.span d) (S.span e)) :
    ∃ e' d' T₂, S.applyTagged e' (k + 1) T_d = some (T₂, u_e) ∧
      S.applyTagged d' (k + 1) T_e = some (retag (relabel k 2 swap01) T₂, u_d) := by
  have hlen := S.le_or_le_of_disjoint hde hd₀ he₀
  obtain ⟨i, p⟩ := d
  obtain ⟨j, q⟩ := e
  obtain ⟨l, r, A, M, B, hr, rfl, rfl, hM, rfl, rfl⟩ := S.applyTagged_eq_some_iff.mp hd
  obtain ⟨l', r', A', M', B', hr', hT', rfl, hM', rfl, rfl⟩ := S.applyTagged_eq_some_iff.mp he
  have hl : M.length = l.length := by rw [← hM, List.length_map]
  have hl' : M'.length = l'.length := by rw [← hM', List.length_map]
  simp only [S.lhsLength_eq hr, S.lhsLength_eq hr'] at hlen
  have sub : ∀ L : List (Token σ), (∀ x ∈ L, x ∈ A ++ M ++ B) → TagsBelow k L :=
    fun L hL x hx m hm => hT x (hL x hx) m hm
  rcases hlen with hlen | hlen
  · -- `d` before `e`
    obtain ⟨X, rfl, rfl⟩ := append_eq_append_of_length_le
      (show (A ++ M) ++ B = A' ++ (M' ++ B') by simpa only [List.append_assoc] using hT')
      (by simp only [List.length_append]; omega)
    have tA := sub A fun x hx => by simp [hx]
    have tX := sub X fun x hx => by simp [hx]
    have tB := sub B' fun x hx => by simp [hx]
    refine ⟨(j, (A ++ r.map (fun x => (x, some k)) ++ X).length), (i, A.length),
      A ++ r.map (fun x => (x, some k)) ++ X ++ r'.map (fun x => (x, some (k + 1))) ++ B',
      S.applyTagged_eq_some_iff.mpr ⟨l', r', A ++ r.map (fun x => (x, some k)) ++ X, M', B', hr',
        by simp only [List.append_assoc], rfl, hM', by simp only [List.append_assoc], rfl⟩,
      S.applyTagged_eq_some_iff.mpr ⟨l, r, A, M, X ++ r'.map (fun x => (x, some k)) ++ B', hr,
        by simp only [List.append_assoc], rfl, hM, ?_, rfl⟩⟩
    simp only [retag_append, retag_output, retag_swap01_eq_self tA, retag_swap01_eq_self tX,
      retag_swap01_eq_self tB, relabel_swap01_some, if_true, List.append_assoc]
    simp
  · -- `e` before `d`
    obtain ⟨X, rfl, rfl⟩ := append_eq_append_of_length_le
      (show (A' ++ M') ++ B' = A ++ (M ++ B) by simpa only [List.append_assoc] using hT'.symm)
      (by simp only [List.length_append]; omega)
    have tA := sub A' fun x hx => by simp [hx]
    have tX := sub X fun x hx => by simp [hx]
    have tB := sub B fun x hx => by simp [hx]
    refine ⟨(j, A'.length), (i, (A' ++ r'.map (fun x => (x, some k)) ++ X).length),
      A' ++ r'.map (fun x => (x, some (k + 1))) ++ X ++ r.map (fun x => (x, some k)) ++ B,
      S.applyTagged_eq_some_iff.mpr ⟨l', r', A', M', X ++ r.map (fun x => (x, some k)) ++ B, hr',
        by simp only [List.append_assoc], rfl, hM', by simp only [List.append_assoc], rfl⟩,
      S.applyTagged_eq_some_iff.mpr ⟨l, r, A' ++ r'.map (fun x => (x, some k)) ++ X, M, B, hr,
        by simp only [List.append_assoc], rfl, hM, ?_, rfl⟩⟩
    simp only [retag_append, retag_output, retag_swap01_eq_self tA, retag_swap01_eq_self tX,
      retag_swap01_eq_self tB, relabel_swap01_some, if_true, List.append_assoc]
    simp

/-! ## Complete runs execute the same events -/

variable {S}

/-- An event `e` enabled where a complete run starts can be brought to the front of the run: under
reachable non-overlap, the run executes what `e` becomes, and commuting it past the events before
it gives a run that starts with `e`, ends at the same string and consumes the same origins up to a
permutation of the places. -/
theorem bring_forward {s : List σ} (hs : S.ReachableNonOverlap s)
    (hne : ∀ ρ ∈ S.rules, ρ.1 ≠ []) :
    ∀ (es : List Event) (k : ℕ) (T T₂ : List (Token σ)) (U : List (List (Option ℕ)))
      (e : Event) (T_e : List (Token σ)) (u_e : List (Option ℕ)),
      ReflTransGen S.Step s (T.map Prod.fst) → TagsBelow k T →
      S.runFrom es k T = some (T₂, U) → S.successors (T₂.map Prod.fst) = [] →
      S.applyTagged e k T = some (T_e, u_e) →
      ∃ rest T₃ U', S.runFrom (e :: rest) k T = some (T₃, U') ∧
        T₃.map Prod.fst = T₂.map Prod.fst ∧ ∃ F, UsedPerm k es.length F U' U
  | [], k, T, T₂, U, e, T_e, u_e, _, _, h, hn, he => by
    obtain ⟨rfl, -⟩ := S.runFrom_nil_eq_some h
    have hst := S.step_of_applyTagged he
    simp [Step, hn] at hst
  | d :: ds, k, T, T₂, U, e, T_e, u_e, hreach, hT, h, hn, he => by
    obtain ⟨T_d, u_d, W, hd, hds, rfl⟩ := S.runFrom_cons_eq_some h
    by_cases hde : d = e
    · subst hde
      refine ⟨ds, T₂, u_d :: W, h, rfl, id, ?_⟩
      have hl := S.runFrom_length h
      rw [← hl]
      exact usedPerm_refl k _
    · have hdisj := hs _ hreach d (S.mem_enabled (S.applyTagged_fst hd)) e
        (S.mem_enabled (S.applyTagged_fst he)) hde
      obtain ⟨e', d', T₂', he', hd'⟩ := S.diamond hT hd he (S.lhsLength_pos hne hd)
        (S.lhsLength_pos hne he) hdisj
      have hreach' : ReflTransGen S.Step s (T_d.map Prod.fst) :=
        hreach.tail (S.step_of_applyTagged hd)
      obtain ⟨rest, T₃, U'', hrun, hfin, F, hF⟩ := bring_forward hs hne ds (k + 1) T_d T₂ W e'
        T₂' u_e hreach' (S.applyTagged_tags hT hd).1 hds hn he'
      obtain ⟨T₄, u₄, Z, he'', hrest, rfl⟩ := S.runFrom_cons_eq_some hrun
      rw [he'] at he''
      simp only [Option.some.injEq, Prod.mk.injEq] at he''
      obtain ⟨rfl, rfl⟩ := he''
      have hretag := S.runFrom_retag (g := relabel k 2 swap01) rest (k + 1 + 1) T₂' T₃ Z
        (fun m hm => relabel_swap01_of_le (by omega)) hrest
      have hnew := S.runFrom_cons_eq he (S.runFrom_cons_eq hd' hretag)
      have ha := (S.applyTagged_tags hT hd).2
      have hb := (S.applyTagged_tags hT he).2
      have hZ : Z.length + 1 = ds.length := by
        have := hF.1
        simpa using this
      have P₁ : UsedPerm k (d :: ds).length swap01
          (u_e :: u_d :: Z.map (List.map (relabel k 2 swap01))) (u_d :: u_e :: Z) := by
        have e₁ : (d :: ds).length = Z.length + 2 := by simp only [List.length_cons]; omega
        rw [e₁]
        exact usedPerm_swap ha hb
      have P₂ : UsedPerm k (d :: ds).length (consPerm F) (u_d :: u_e :: Z) (u_d :: W) :=
        hF.cons ha
      exact ⟨d' :: rest, retag (relabel k 2 swap01) T₃, _, hnew, by rw [retag_fst, hfin],
        _, P₁.trans P₂⟩

/-- Under reachable non-overlap, two complete runs from a reachable state execute the same events,
up to a permutation of their places that carries the origins each event consumes to those its
image consumes. -/
theorem usedPerm_of_complete {s : List σ} (hs : S.ReachableNonOverlap s)
    (hne : ∀ ρ ∈ S.rules, ρ.1 ≠ []) :
    ∀ (es₁ es₂ : List Event) (k : ℕ) (T T₁ T₂ : List (Token σ)) (U₁ U₂ : List (List (Option ℕ))),
      ReflTransGen S.Step s (T.map Prod.fst) → TagsBelow k T →
      S.runFrom es₁ k T = some (T₁, U₁) → S.successors (T₁.map Prod.fst) = [] →
      S.runFrom es₂ k T = some (T₂, U₂) → S.successors (T₂.map Prod.fst) = [] →
      ∃ F, UsedPerm k es₁.length F U₁ U₂
  | [], es₂, k, T, T₁, T₂, U₁, U₂, _, _, h₁, hn₁, h₂, _ => by
    obtain ⟨rfl, rfl⟩ := S.runFrom_nil_eq_some h₁
    cases es₂ with
    | nil =>
      obtain ⟨-, rfl⟩ := S.runFrom_nil_eq_some h₂
      exact ⟨id, usedPerm_refl k []⟩
    | cons d ds =>
      obtain ⟨T_d, u_d, W, hd, -, -⟩ := S.runFrom_cons_eq_some h₂
      have hst := S.step_of_applyTagged hd
      simp [Step, hn₁] at hst
  | e :: rest₁, es₂, k, T, T₁, T₂, U₁, U₂, hreach, hT, h₁, hn₁, h₂, hn₂ => by
    obtain ⟨T_e, u_e, W₁, he, hrest₁, rfl⟩ := S.runFrom_cons_eq_some h₁
    obtain ⟨rest₂, T₃, U', hrun, hfin, F₁, hF₁⟩ :=
      bring_forward hs hne es₂ k T T₂ U₂ e T_e u_e hreach hT h₂ hn₂ he
    obtain ⟨T_e', u_e', W₂, he', hrest₂, rfl⟩ := S.runFrom_cons_eq_some hrun
    rw [he] at he'
    simp only [Option.some.injEq, Prod.mk.injEq] at he'
    obtain ⟨rfl, rfl⟩ := he'
    obtain ⟨F₂, hF₂⟩ := usedPerm_of_complete hs hne rest₁ rest₂ (k + 1) T_e T₁ T₃ W₁ W₂
      (hreach.tail (S.step_of_applyTagged he)) (S.applyTagged_tags hT he).1 hrest₁ hn₁ hrest₂
      (by rw [hfin]; exact hn₂)
    have hcons := hF₂.cons (S.applyTagged_tags hT he).2
    have hlen : es₂.length = rest₁.length + 1 := by
      have h1 : (u_e :: W₂).length = es₂.length := hF₁.1
      have h2 : W₂.length = rest₁.length := hF₂.2.1
      simp only [List.length_cons] at h1
      omega
    rw [hlen] at hF₁
    exact ⟨F₁ ∘ consPerm F₂, hcons.trans hF₁⟩

variable (S)

theorem relabel_zero_some {n : ℕ} {F : ℕ → ℕ} {i : ℕ} (h : i < n) :
    relabel 0 n F (some i) = some (F i) := by
  simp [relabel, h]

/-- Two runs from `s` whose consumed origins agree up to a permutation of the places have
isomorphic causal graphs: the permutation is the isomorphism. -/
theorem nonempty_relIso_of_usedPerm {s : List σ} {es₁ es₂ : List Event}
    {T₁ T₂ : List (Token σ)} {U₁ U₂ : List (List (Option ℕ))} {F : ℕ → ℕ}
    (hr₁ : S.run s es₁ = some (T₁, U₁)) (hr₂ : S.run s es₂ = some (T₂, U₂))
    (hF : UsedPerm 0 es₁.length F U₁ U₂) :
    Nonempty (S.causalGraph s es₁ ≃r S.causalGraph s es₂) := by
  obtain ⟨-, hU₂, hmap, hinj, hmem⟩ := hF
  have hl : es₂.length = es₁.length := by
    rw [← S.runFrom_length hr₂]
    exact hU₂
  let f : Fin es₁.length → Fin es₂.length := fun i => ⟨F i, by rw [hl]; exact hmap i i.isLt⟩
  have hf : Function.Injective f := fun i j hij =>
    Fin.ext (hinj i i.isLt j j.isLt (congrArg Fin.val hij))
  have e : Fin es₁.length ≃ Fin es₂.length :=
    ⟨Fin.cast hl.symm, Fin.cast hl, fun _ => rfl, fun _ => rfl⟩
  have : Finite (Fin es₁.length) := Finite.intro (Equiv.refl _)
  have hb : Function.Bijective f := ⟨hf, (Finite.injective_iff_surjective_of_equiv e).mp hf⟩
  refine ⟨⟨Equiv.ofBijective f hb, fun {i j} => ?_⟩⟩
  show S.causalEdge s es₂ (F i) (F j) = true ↔ S.causalEdge s es₁ i j = true
  rw [S.causalEdge_of_run hr₁, S.causalEdge_of_run hr₂, List.contains_iff_mem,
    List.contains_iff_mem]
  have := hmem j j.isLt (some i)
  rw [relabel_zero_some i.isLt] at this
  exact this.symm

/-- The positive theorem: under reachable non-overlap, no two distinct events enabled in a state
reachable from `s` overlapping, every two complete runs from `s` have isomorphic causal graphs.
Wolfram, Technical Introduction 6.5 (arXiv 2004.08210v2, PDF page 256): causal invariance
"establishes that a rule produces the same causal graph independent of the particular order in
which update events occurred"; 8.5 (PDF page 362): "when there is causal invariance, the system in
a sense always has a unique causal history". False under the branch-pair reading (systems B and
B'), and true under reachable non-overlap, with or without branch-pair causal invariance.
Settles: CausalInvarianceGivesUniqueCausalGraph (3), CausalInvarianceUniqueCausalHistory (3) -/
theorem graphCausalInvariant_of_reachableNonOverlap {s : List σ} (h : S.ReachableNonOverlap s) :
    S.GraphCausalInvariant s := by
  intro es₁ es₂ h₁ h₂
  obtain ⟨⟨T₁, U₁⟩, hr₁⟩ := S.run_eq_some_of_isCompleteRun h₁
  obtain ⟨⟨T₂, U₂⟩, hr₂⟩ := S.run_eq_some_of_isCompleteRun h₂
  have hn₁ := S.successors_eq_nil_of_isCompleteRun h₁ hr₁
  have hn₂ := S.successors_eq_nil_of_isCompleteRun h₂ hr₂
  obtain ⟨F, hF⟩ := usedPerm_of_complete h (S.lhs_ne_nil_of_successors_eq_nil hn₁) es₁ es₂ 0
    (tag s) T₁ T₂ U₁ U₂ (by simpa only [tag_fst] using (ReflTransGen.refl : ReflTransGen S.Step s s))
    (tagsBelow_tag s) hr₁ hn₁ hr₂ hn₂
  exact S.nonempty_relIso_of_usedPerm hr₁ hr₂ hF

/-! ## Orthogonality -/

omit [DecidableEq σ] in
/-- Of two distinct rules of an orthogonal system, neither left-hand side is a factor of the
other. -/
theorem not_infix_of_orthogonal (h : S.Orthogonal) {i₁ i₂ : ℕ} {l₁ r₁ l₂ r₂ : List σ}
    (hr₁ : S.rules[i₁]? = some (l₁, r₁)) (hr₂ : S.rules[i₂]? = some (l₂, r₂)) (hi : i₁ ≠ i₂) :
    ¬ l₁ <:+: l₂ := by
  obtain ⟨hb₁, e₁⟩ := List.getElem?_eq_some_iff.mp hr₁
  obtain ⟨hb₂, e₂⟩ := List.getElem?_eq_some_iff.mp hr₂
  rcases Nat.lt_or_gt_of_ne hi with hlt | hlt
  · have := (List.pairwise_iff_getElem.mp h.2.2 i₁ i₂ hb₁ hb₂ hlt).1
    rwa [e₁, e₂] at this
  · have := (List.pairwise_iff_getElem.mp h.2.2 i₂ i₁ hb₂ hb₁ hlt).2
    rwa [e₁, e₂] at this

omit [DecidableEq σ] in
/-- In an orthogonal system, of two distinct matches in one string the one that starts first ends
before the other starts. -/
theorem le_of_orthogonal (h : S.Orthogonal) {i₁ i₂ : ℕ} {l₁ r₁ l₂ r₂ A₁ B₁ A₂ B₂ : List σ}
    (hr₁ : S.rules[i₁]? = some (l₁, r₁)) (hr₂ : S.rules[i₂]? = some (l₂, r₂))
    (ht : A₁ ++ l₁ ++ B₁ = A₂ ++ l₂ ++ B₂) (hle : A₁.length ≤ A₂.length)
    (hne : (i₁, A₁.length) ≠ (i₂, A₂.length)) : A₁.length + l₁.length ≤ A₂.length := by
  have hm₁ : (l₁, r₁) ∈ S.rules := List.mem_iff_getElem?.mpr ⟨i₁, hr₁⟩
  have hm₂ : (l₂, r₂) ∈ S.rules := List.mem_iff_getElem?.mpr ⟨i₂, hr₂⟩
  obtain ⟨D, rfl, hD⟩ := append_eq_append_of_length_le
    (show A₁ ++ (l₁ ++ B₁) = A₂ ++ (l₂ ++ B₂) by simpa only [List.append_assoc] using ht) hle
  by_contra hlt
  simp only [List.length_append, not_le] at hlt
  obtain ⟨X, rfl, hX⟩ := append_eq_append_of_length_le hD.symm (by omega)
  by_cases hD0 : D = []
  · subst hD0
    have hi : i₁ ≠ i₂ := fun hi => hne (by simp [hi])
    rcases List.append_eq_append_iff.mp hX with ⟨a', rfl, -⟩ | ⟨c', rfl, -⟩
    · exact S.not_infix_of_orthogonal h hr₂ hr₁ (Ne.symm hi) ⟨[], a', by simp⟩
    · exact S.not_infix_of_orthogonal h hr₁ hr₂ hi ⟨[], c', by simp⟩
  · rcases List.append_eq_append_iff.mp hX with ⟨a', rfl, -⟩ | ⟨c', rfl, -⟩
    · by_cases hi : i₁ = i₂
      · subst hi
        have hl := congrArg (fun p => p.1.length) (Option.some.inj (hr₁.symm.trans hr₂))
        simp only [List.length_append] at hl
        exact hD0 (List.eq_nil_of_length_eq_zero (by omega))
      · exact S.not_infix_of_orthogonal h hr₂ hr₁ (Ne.symm hi) ⟨D, a', by simp⟩
    · refine h.2.1 _ hm₁ _ hm₂ ⟨D.length, ?_, ?_, c', by simp⟩
      · rcases D with _ | ⟨a, D⟩
        · exact absurd rfl hD0
        · simp
      · simp only [List.length_append] at hlt ⊢
        omega

/-- Orthogonality gives reachable non-overlap, from every string: two distinct enabled events of an
orthogonal system never overlap. -/
theorem reachableNonOverlap_of_orthogonal (h : S.Orthogonal) (s : List σ) :
    S.ReachableNonOverlap s := by
  intro t _ e₁ h₁ e₂ h₂ hne
  obtain ⟨i₁, p₁⟩ := e₁
  obtain ⟨i₂, p₂⟩ := e₂
  obtain ⟨t₁, ht₁⟩ := Option.isSome_iff_exists.mp (S.isSome_of_mem_enabled h₁)
  obtain ⟨t₂, ht₂⟩ := Option.isSome_iff_exists.mp (S.isSome_of_mem_enabled h₂)
  obtain ⟨l₁, r₁, A₁, B₁, hr₁, rfl, rfl, -⟩ := S.exists_split_of_applyEvent ht₁
  obtain ⟨l₂, r₂, A₂, B₂, hr₂, ht, rfl, -⟩ := S.exists_split_of_applyEvent ht₂
  apply S.disjoint_span_of_le
  right
  right
  show A₁.length + S.lhsLength i₁ ≤ A₂.length ∨ A₂.length + S.lhsLength i₂ ≤ A₁.length
  rw [S.lhsLength_eq hr₁, S.lhsLength_eq hr₂]
  rcases le_total A₁.length A₂.length with hle | hle
  · exact Or.inl (S.le_of_orthogonal h hr₁ hr₂ ht hle hne)
  · exact Or.inr (S.le_of_orthogonal h hr₂ hr₁ ht.symm hle (Ne.symm hne))

/-- An orthogonal system has no critical pair, so it resolves every branch pair from every string.
Wolfram, Technical Introduction 5.5 (arXiv 2004.08210v2, PDF page 152): "whenever there is a set
of strings with no overlaps being used as the left-hand side of replacements, one is guaranteed to
have a system that is totally causal invariant".
Settles: NonOverlappingLHSTotallyCausalInvariant (1) -/
theorem totalBranchPairCausalInvariant_of_orthogonal (h : S.Orthogonal) :
    S.TotalBranchPairCausalInvariant := by
  apply S.totalBranchPairCausalInvariant_of_criticalPairsJoinable
  unfold CriticalPairsJoinable CriticalPair OverlapPair InclusionPair
  rintro b c (⟨l₁, r₁, l₂, r₂, u, v, w, h₁, h₂, hu, hv, hw, rfl, rfl, -, -⟩ |
    ⟨l₁, r₁, l₂, r₂, u, w, h₁, h₂, rfl, hd, -, -⟩)
  · refine (h.2.1 _ h₁ _ h₂ ⟨u.length, ?_, ?_, w, by simp⟩).elim
    · rcases u with _ | ⟨a, u⟩
      · exact absurd rfl hu
      · simp
    · rcases v with _ | ⟨a, v⟩
      · exact absurd rfl hv
      · simp
  · obtain ⟨i₁, hr₁⟩ := List.mem_iff_getElem?.mp h₁
    obtain ⟨i₂, hr₂⟩ := List.mem_iff_getElem?.mp h₂
    by_cases he : (u ++ l₂ ++ w, r₁) = (l₂, r₂)
    · have hl := congrArg (fun p => p.1.length) he
      simp only [List.length_append] at hl
      rcases hd with hd | hd
      · exact absurd he hd
      · exact (hd (List.eq_nil_of_length_eq_zero (by omega))).elim
    · have hi : i₁ ≠ i₂ := fun hi => he (by subst hi; exact Option.some.inj (hr₁.symm.trans hr₂))
      exact (S.not_infix_of_orthogonal h hr₂ hr₁ (Ne.symm hi) ⟨u, w, rfl⟩).elim

/-- Orthogonality gives both readings of causal invariance from every string: every branch pair
resolves, and every two complete runs have isomorphic causal graphs. Wolfram, Technical
Introduction 5.5 (arXiv 2004.08210v2, PDF page 152): "whenever there is a set of strings with no
overlaps being used as the left-hand side of replacements, one is guaranteed to have a system that
is totally causal invariant". The graph reading is proved for complete runs; the catalog's reading 2
also asks it of fair infinite runs, which is not proved here. -/
theorem causalInvariant_of_orthogonal (h : S.Orthogonal) :
    S.TotalBranchPairCausalInvariant ∧ ∀ s, S.GraphCausalInvariant s :=
  ⟨S.totalBranchPairCausalInvariant_of_orthogonal h, fun s =>
    S.graphCausalInvariant_of_reachableNonOverlap (S.reachableNonOverlap_of_orthogonal h s)⟩

omit [DecidableEq σ] in
/-- Rules whose left-hand sides are distinct single letters are orthogonal. -/
theorem orthogonal_of_single_letters (h₁ : ∀ ρ ∈ S.rules, ρ.1.length = 1)
    (h₂ : (S.rules.map Prod.fst).Nodup) : S.Orthogonal := by
  refine ⟨fun ρ hρ he => by simpa [he] using h₁ ρ hρ, fun ρ₁ hρ₁ ρ₂ _ ho => ?_, ?_⟩
  · obtain ⟨k, hk0, hk1, -⟩ := ho
    rw [h₁ ρ₁ hρ₁] at hk1
    omega
  · refine (List.pairwise_map.mp h₂).imp_of_mem fun {a b} ha hb hab => ⟨fun hi => ?_, fun hi => ?_⟩
    · exact hab (eq_of_infix_of_length_eq hi ((h₁ a ha).trans (h₁ b hb).symm))
    · exact hab (eq_of_infix_of_length_eq hi ((h₁ b hb).trans (h₁ a ha).symm)).symm

/-- Rules whose left-hand sides are distinct single letters give both readings of causal invariance
from every string. Wolfram, Technical Introduction 5.4 (arXiv 2004.08210v2, PDF page 145): "Rules
with signature k: 1->n must always be totally causal invariant." Proved for distinct left-hand
letters, a single rule among them; two rules on one letter, as in system A, fall outside. The graph
reading is proved for complete runs; the catalog's reading 2 also asks it of fair infinite runs, which
is not proved here.
Settles: SingleLetterLHSTotallyCausalInvariant (1) -/
theorem causalInvariant_of_single_letters (h₁ : ∀ ρ ∈ S.rules, ρ.1.length = 1)
    (h₂ : (S.rules.map Prod.fst).Nodup) :
    S.TotalBranchPairCausalInvariant ∧ ∀ s, S.GraphCausalInvariant s :=
  S.causalInvariant_of_orthogonal (S.orthogonal_of_single_letters h₁ h₂)

/-- A single rule whose non-empty left-hand side does not overlap itself gives both readings of
causal invariance from every string. Wolfram, Technical Introduction 7.2 (arXiv 2004.08210v2, PDF
page 337): "the simplest subgraphs that do not overlap themselves, and so guarantee causal
invariance".
Settles: NonSelfOverlapGuaranteesCausalInvariance (1) -/
theorem causalInvariant_of_not_selfOverlap {l r : List σ} (hl : l ≠ [])
    (h : ¬ ProperOverlap l l) :
    (⟨[(l, r)]⟩ : StringSystem σ).TotalBranchPairCausalInvariant ∧
      ∀ s, (⟨[(l, r)]⟩ : StringSystem σ).GraphCausalInvariant s := by
  refine StringSystem.causalInvariant_of_orthogonal _ ⟨?_, ?_, List.pairwise_singleton _ _⟩
  · intro ρ hρ
    simp only [List.mem_singleton] at hρ
    subst hρ
    exact hl
  · intro ρ₁ h₁ ρ₂ h₂
    simp only [List.mem_singleton] at h₁ h₂
    subst h₁ h₂
    exact h

end StringSystem

open StringSystem

/-! ## The sorting rule -/

/-- The sorting rule `BA → AB` of the Technical Introduction 5.9. -/
def systemSort : StringSystem Letter := ⟨[([.B, .A], [.A, .B])]⟩

/-- The initial string `BBBAA`. -/
def bbbaa : List Letter := [.B, .B, .B, .A, .A]

/-- The initial string `BBBBAAAA`, section 5.9's larger example. -/
def bbbbaaaa : List Letter := [.B, .B, .B, .B, .A, .A, .A, .A]

/-- `BA` does not overlap itself: the sorting rule is orthogonal. -/
theorem systemSort_orthogonal : systemSort.Orthogonal := by
  decide +kernel

/-- From `BBBAA`, by computation: no two distinct enabled events of a reachable string overlap. -/
theorem systemSort_reachableNonOverlap : systemSort.ReachableNonOverlap bbbaa :=
  systemSort.reachableNonOverlap_of_check (L := systemSort.reachWithin 6 bbbaa) (by decide +kernel)
    (by decide +kernel) (by decide +kernel)

/-- The complete runs from `BBBAA` are the runs of at most six events that the enumeration finds
complete, and there are five of them. -/
theorem systemSort_completeRuns :
    (∀ es, systemSort.IsCompleteRun bbbaa es ↔
      es ∈ (systemSort.runsUpTo 6 bbbaa).filter (systemSort.completeRunB bbbaa)) ∧
    ((systemSort.runsUpTo 6 bbbaa).filter (systemSort.completeRunB bbbaa)).length = 5 ∧
    ((systemSort.runsUpTo 6 bbbaa).filter (systemSort.completeRunB bbbaa)).Nodup := by
  refine ⟨fun es => ⟨fun h => List.mem_filter.mpr
    ⟨systemSort.mem_runsUpTo_of_isCompleteRun (by decide +kernel) h, h⟩,
    fun h => (List.mem_filter.mp h).2⟩, by decide +kernel, by decide +kernel⟩

/-- The sorting rule from `BBBAA` is graph causal invariant, by reachable non-overlap. -/
theorem systemSort_graphCausalInvariant : systemSort.GraphCausalInvariant bbbaa :=
  systemSort.graphCausalInvariant_of_reachableNonOverlap systemSort_reachableNonOverlap

/-- From `BBBAA` the sorting rule has exactly five complete runs, and their causal graphs are
isomorphic. Wolfram, Technical Introduction 5.9 (arXiv 2004.08210v2, PDF page 169): "There are five
different cases. But the remarkable fact is that they all correspond to isomorphic graphs."
Settles: SortingRuleIsomorphicCausalGraphs (1) -/
theorem systemSort_five_isomorphic :
    (∃ L : List (List Event), L.length = 5 ∧ L.Nodup ∧
      ∀ es, systemSort.IsCompleteRun bbbaa es ↔ es ∈ L) ∧
    systemSort.GraphCausalInvariant bbbaa :=
  ⟨⟨_, systemSort_completeRuns.2.1, systemSort_completeRuns.2.2, systemSort_completeRuns.1⟩,
    systemSort_graphCausalInvariant⟩

/-- The sorting rule from `BBBBAAAA`, section 5.9's larger example, is graph causal invariant, by
orthogonality rather than by enumerating its 24024 complete runs.
Settles: SortingRuleIsomorphicCausalGraphs (2) -/
theorem systemSort_graphCausalInvariant_bbbbaaaa : systemSort.GraphCausalInvariant bbbbaaaa :=
  (systemSort.causalInvariant_of_orthogonal systemSort_orthogonal).2 bbbbaaaa

/-- The sorting rule resolves every branch pair from every string: `BA` does not overlap itself. -/
theorem systemSort_totalBranchPairCausalInvariant : systemSort.TotalBranchPairCausalInvariant :=
  systemSort.totalBranchPairCausalInvariant_of_orthogonal systemSort_orthogonal

/-- The sorting rule is graph causal invariant from every string, and resolves every branch pair.
Wolfram, Finally We May Have a Path to the Fundamental Theory of Physics (2020), The Importance of
Causal Invariance: "even though different updates occur at different times, the graph of causal
relationships between updating events is always the same."
Settles: SortingCausalGraphSameForEveryUpdateOrder (1) -/
theorem systemSort_causalInvariant :
    systemSort.TotalBranchPairCausalInvariant ∧ ∀ s, systemSort.GraphCausalInvariant s :=
  systemSort.causalInvariant_of_orthogonal systemSort_orthogonal

end WolframPhysics
