import WolframPhysicsProofs.Rewriting
import Mathlib.Order.RelIso.Basic
import Mathlib.Data.Fintype.Card

/-!
# String rewriting, runs, causal graphs and the two readings of causal invariance

A string rewriting system has rules `lhs → rhs` over an alphabet. An event is a rule applied at a
position. A run is a list of events applied in turn, and its causal graph is the relation on its
events in which event `i` precedes event `j` when `j` consumes a symbol that `i` produced
(wolframphysics.org glossary, Causal Graph; Technical Introduction 5.7, "all or part of its input
comes from the output of the other event"; Gorard, arXiv 2004.14810, Definition 4). The relation is
the direct dependency, not its transitive closure. (Technical Introduction 6.1, on hypergraphs,
relates events that share an element instead, a different relation.)

Two definitions of causal invariance appear in the sources, and both are stated here:

* `GraphCausalInvariant S s`: every complete run from `s` has an isomorphic causal graph
  (glossary, Causal Invariance; Gorard, Definition 9; Piskunov, Confluence and Causal Invariance).
  It compares complete runs only: it holds vacuously when no run from `s` completes (`A → AA` from
  `A`), and of a system with both complete and infinite runs it says nothing about the infinite
  ones. The reading over fair infinite runs is pending.
* `BranchPairCausalInvariant S s`: every branch pair of a state reachable from `s` resolves, that
  is, the step relation is locally confluent there (Technical Introduction 5.5, "whether all branch
  pairs that can be generated will eventually resolve"; glossary, Branch Pair). Strings resolve up
  to equality. Total causal invariance, the same from every string, is what the Technical
  Introduction 5.2 calls "essentially the confluence property"; 6.3's "every pair of paths that
  diverge must reconverge" is confluence itself, which local confluence gives only with
  termination.

The rest of the file is the machinery that lets a statement about every run of a concrete system
be proved by computation: a list of the enabled events, an enumeration of the runs of bounded
length, and the theorem that every run is enumerated.
-/

namespace WolframPhysics

open Relation

/-- A string rewriting system: its rules `lhs → rhs` over the alphabet `σ`. -/
structure StringSystem (σ : Type*) where
  rules : List (List σ × List σ)

/-- An event: the index of a rule and the position where its left-hand side is matched. -/
abbrev Event := ℕ × ℕ

/-- A symbol of a run, with the index of the event that produced it, or `none` when it was in the
initial string. -/
abbrev Token (σ : Type*) := σ × Option ℕ

namespace StringSystem

variable {σ : Type*} [DecidableEq σ] (S : StringSystem σ)

/-- The string an event makes of `s`, if the rule's left-hand side occurs at the position. -/
def applyEvent (e : Event) (s : List σ) : Option (List σ) :=
  match S.rules[e.1]? with
  | none => none
  | some (l, r) =>
    if e.2 ≤ s.length ∧ (s.drop e.2).take l.length = l then
      some (s.take e.2 ++ r ++ s.drop (e.2 + l.length))
    else none

/-- The strings one event makes of `s`. -/
def successors (s : List σ) : List (List σ) :=
  (List.range S.rules.length).flatMap fun i =>
    (List.range (s.length + 1)).filterMap fun p => S.applyEvent (i, p) s

/-- One step of the system: `t` is what some event makes of `s`. -/
def Step (s t : List σ) : Prop :=
  t ∈ S.successors s

instance (s t : List σ) : Decidable (S.Step s t) :=
  inferInstanceAs (Decidable (t ∈ S.successors s))

theorem applyEvent_rule {e : Event} {s t : List σ} (h : S.applyEvent e s = some t) :
    e.1 < S.rules.length ∧ e.2 ≤ s.length := by
  unfold applyEvent at h
  split at h
  · simp at h
  · rename_i l r hr
    by_cases hc : e.2 ≤ s.length ∧ (s.drop e.2).take l.length = l
    · exact ⟨(List.getElem?_eq_some_iff.mp hr).1, hc.1⟩
    · rw [if_neg hc] at h
      simp at h

/-- A step is an event: the computable successors are exactly the results of the events. -/
theorem step_iff {s t : List σ} : S.Step s t ↔ ∃ e, S.applyEvent e s = some t := by
  constructor
  · intro h
    obtain ⟨i, -, h⟩ := List.mem_flatMap.mp h
    obtain ⟨p, -, hp⟩ := List.mem_filterMap.mp h
    exact ⟨(i, p), hp⟩
  · rintro ⟨⟨i, p⟩, h⟩
    have hb := S.applyEvent_rule h
    exact List.mem_flatMap.mpr ⟨i, List.mem_range.mpr hb.1,
      List.mem_filterMap.mpr ⟨p, List.mem_range.mpr (Nat.lt_succ_of_le hb.2), h⟩⟩

/-- A step replaces one occurrence of a rule's left-hand side by its right-hand side. -/
theorem step_iff_exists_split {s t : List σ} :
    S.Step s t ↔ ∃ l r u v, (l, r) ∈ S.rules ∧ s = u ++ l ++ v ∧ t = u ++ r ++ v := by
  rw [step_iff]
  constructor
  · rintro ⟨e, h⟩
    unfold applyEvent at h
    split at h
    · simp at h
    · rename_i l r hr
      by_cases hc : e.2 ≤ s.length ∧ (s.drop e.2).take l.length = l
      · rw [if_pos hc] at h
        have hd : s.drop e.2 = l ++ s.drop (e.2 + l.length) := by
          have := List.take_append_drop l.length (s.drop e.2)
          rw [hc.2, List.drop_drop] at this
          exact this.symm
        refine ⟨l, r, s.take e.2, s.drop (e.2 + l.length), List.mem_iff_getElem?.mpr ⟨e.1, hr⟩,
          ?_, (Option.some.inj h).symm⟩
        conv_lhs => rw [← List.take_append_drop e.2 s, hd]
        simp only [List.append_assoc]
      · rw [if_neg hc] at h
        simp at h
  · rintro ⟨l, r, u, v, hm, rfl, rfl⟩
    obtain ⟨i, hi⟩ := List.mem_iff_getElem?.mp hm
    refine ⟨(i, u.length), ?_⟩
    have hc : u.length ≤ (u ++ l ++ v).length ∧
        ((u ++ l ++ v).drop u.length).take l.length = l := by
      refine ⟨?_, by simp⟩
      simp only [List.length_append]
      omega
    have e1 : (u ++ l ++ v).take u.length = u := by simp
    have e2 : (u ++ l ++ v).drop (u.length + l.length) = v := by
      rw [List.append_assoc, ← List.drop_drop]
      simp
    unfold applyEvent
    simp only [hi]
    rw [if_pos hc, e1, e2]

/-- A system whose every step shortens the string terminates. -/
theorem terminating_of_length_lt (h : ∀ s t, S.Step s t → t.length < s.length) :
    Terminating S.Step := by
  have hwf : WellFounded (fun a b : List σ => a.length < b.length) :=
    InvImage.wf List.length Nat.lt_wfRel.wf
  exact Subrelation.wf (fun {a b} hab => h b a hab) hwf

/-! ## Runs and causal graphs -/

/-- An event applied to a string of tokens at the `k`-th place of a run: the new string, whose
produced symbols carry `k`, and the origins of the tokens the event consumed. -/
def applyTagged (e : Event) (k : ℕ) (s : List (Token σ)) :
    Option (List (Token σ) × List (Option ℕ)) :=
  match S.rules[e.1]? with
  | none => none
  | some (l, r) =>
    if e.2 ≤ s.length ∧ ((s.drop e.2).take l.length).map Prod.fst = l then
      some (s.take e.2 ++ r.map (fun x => (x, some k)) ++ s.drop (e.2 + l.length),
        ((s.drop e.2).take l.length).map Prod.snd)
    else none

/-- Events applied in turn, the first at place `k`: the final string of tokens and, for each
event, the origins of the tokens it consumed. -/
def runFrom : List Event → ℕ → List (Token σ) →
    Option (List (Token σ) × List (List (Option ℕ)))
  | [], _, s => some (s, [])
  | e :: es, k, s =>
    match S.applyTagged e k s with
    | none => none
    | some (s', used) =>
      match runFrom es (k + 1) s' with
      | none => none
      | some (s'', rest) => some (s'', used :: rest)

/-- The tokens of an initial string. -/
def tag (s : List σ) : List (Token σ) :=
  s.map fun x => (x, none)

omit [DecidableEq σ] in
theorem tag_fst (s : List σ) : (tag s).map Prod.fst = s := by
  simp [tag, List.map_map, Function.comp_def]

/-- The run of a list of events from the string `s`, if every event applies in turn. -/
def run (s : List σ) (es : List Event) :
    Option (List (Token σ) × List (List (Option ℕ))) :=
  S.runFrom es 0 (tag s)

/-- Whether the events are a run from `s` that ends where no event applies. -/
def completeRunB (s : List σ) (es : List Event) : Bool :=
  match S.run s es with
  | none => false
  | some (t, _) => (S.successors (t.map Prod.fst)).isEmpty

/-- A complete run from `s`: every event applies in turn, and none applies to the final string. -/
def IsCompleteRun (s : List σ) (es : List Event) : Prop :=
  S.completeRunB s es = true

instance (s : List σ) (es : List Event) : Decidable (S.IsCompleteRun s es) :=
  inferInstanceAs (Decidable (_ = true))

/-- Whether event `j` of the run consumed a token that event `i` produced. -/
def causalEdge (s : List σ) (es : List Event) (i j : ℕ) : Bool :=
  match S.run s es with
  | none => false
  | some (_, used) => (used.getD j []).contains (some i)

/-- The causal graph of a run: event `i` precedes event `j` when `j` consumed a token that `i`
produced. The direct dependency, not its transitive closure. -/
def causalGraph (s : List σ) (es : List Event) (i j : Fin es.length) : Prop :=
  S.causalEdge s es i j = true

instance (s : List σ) (es : List Event) (i j : Fin es.length) :
    Decidable (S.causalGraph s es i j) :=
  inferInstanceAs (Decidable (_ = true))

/-- Causal invariance as the glossary, Gorard's Definition 9 and Piskunov state it: every complete
run from `s` has an isomorphic causal graph. It compares complete runs only, so it holds vacuously
when no run from `s` completes (`A → AA` from `A`), and of a system with both complete and infinite
runs it says nothing about the infinite ones. The reading over fair infinite runs is pending. -/
def GraphCausalInvariant (s : List σ) : Prop :=
  ∀ ⦃es₁ es₂ : List Event⦄, S.IsCompleteRun s es₁ → S.IsCompleteRun s es₂ →
    Nonempty (S.causalGraph s es₁ ≃r S.causalGraph s es₂)

/-- Causal invariance as the Technical Introduction 5.5 states it, "whether all branch pairs that
can be generated will eventually resolve": every branch pair of a state reachable from `s`
resolves. -/
def BranchPairCausalInvariant (s : List σ) : Prop :=
  LocallyConfluentFrom S.Step s

/-- Total causal invariance (Technical Introduction 5.2): branch pairs resolve from every state.
5.2 calls it "essentially the confluence property"; it is local confluence of the whole step
relation, which gives confluence only with termination. -/
def TotalBranchPairCausalInvariant : Prop :=
  LocallyConfluent S.Step

/-! ## Every run, enumerated -/

/-- The events that apply to `s`. -/
def enabled (s : List σ) : List Event :=
  (List.range S.rules.length).flatMap fun i =>
    ((List.range (s.length + 1)).filter fun p => (S.applyEvent (i, p) s).isSome).map
      fun p => (i, p)

/-- The runs from `s` of at most `n` events. -/
def runsUpTo : ℕ → List σ → List (List Event)
  | 0, _ => [[]]
  | n + 1, s => [] :: (S.enabled s).flatMap fun e =>
      match S.applyEvent e s with
      | none => []
      | some t => (runsUpTo n t).map (e :: ·)

theorem mem_enabled {e : Event} {s t : List σ} (h : S.applyEvent e s = some t) :
    e ∈ S.enabled s := by
  obtain ⟨i, p⟩ := e
  have hb := S.applyEvent_rule h
  unfold enabled
  exact List.mem_flatMap.mpr ⟨i, List.mem_range.mpr hb.1, List.mem_map.mpr ⟨p,
    List.mem_filter.mpr ⟨List.mem_range.mpr (Nat.lt_succ_of_le hb.2), by simp [h]⟩, rfl⟩⟩

/-- What an event does to the symbols does not depend on their origins. -/
theorem applyTagged_fst {e : Event} {k : ℕ} {s s' : List (Token σ)} {used : List (Option ℕ)}
    (h : S.applyTagged e k s = some (s', used)) :
    S.applyEvent e (s.map Prod.fst) = some (s'.map Prod.fst) := by
  unfold applyTagged at h
  unfold applyEvent
  split at h
  · simp at h
  · rename_i l r hr
    by_cases hc : e.2 ≤ s.length ∧ ((s.drop e.2).take l.length).map Prod.fst = l
    · rw [if_pos hc] at h
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      have hc' : e.2 ≤ (s.map Prod.fst).length ∧
          ((s.map Prod.fst).drop e.2).take l.length = l := by
        refine ⟨by simpa using hc.1, ?_⟩
        rw [← List.map_drop, ← List.map_take]
        exact hc.2
      rw [if_pos hc']
      simp [List.map_take, List.map_drop, List.map_map, Function.comp_def]
    · rw [if_neg hc] at h
      simp at h

/-- Every run of at most `n` events is enumerated. -/
theorem mem_runsUpTo : ∀ (es : List Event) (n k : ℕ) (s : List (Token σ)) r,
    S.runFrom es k s = some r → es.length ≤ n → es ∈ S.runsUpTo n (s.map Prod.fst)
  | [], n, _, _, _, _, _ => by cases n <;> simp [runsUpTo]
  | e :: es, n, k, s, r, h, hn => by
    cases n with
    | zero => simp at hn
    | succ n =>
      simp only [runFrom] at h
      rcases ht : S.applyTagged e k s with _ | ⟨s', used⟩
      · simp [ht] at h
      · simp only [ht] at h
        rcases hr : S.runFrom es (k + 1) s' with _ | ⟨s'', rest⟩
        · simp [hr] at h
        · have hs := S.applyTagged_fst ht
          have ih := mem_runsUpTo es n (k + 1) s' (s'', rest) hr (by simpa using hn)
          rw [runsUpTo]
          refine List.mem_cons_of_mem _ (List.mem_flatMap.mpr ⟨e, S.mem_enabled hs, ?_⟩)
          simp only [hs]
          exact List.mem_map.mpr ⟨es, ih, rfl⟩

/-- A run's prefix is a run. -/
theorem runFrom_append : ∀ (es₁ es₂ : List Event) (k : ℕ) (s : List (Token σ)) r,
    S.runFrom (es₁ ++ es₂) k s = some r → ∃ r', S.runFrom es₁ k s = some r'
  | [], _, _, s, _, _ => ⟨(s, []), rfl⟩
  | e :: es₁, es₂, k, s, r, h => by
    simp only [List.cons_append, runFrom] at h ⊢
    rcases ht : S.applyTagged e k s with _ | ⟨s', used⟩
    · simp [ht] at h
    · simp only [ht] at h ⊢
      rcases hr : S.runFrom (es₁ ++ es₂) (k + 1) s' with _ | r''
      · simp [hr] at h
      · obtain ⟨⟨s'', rest⟩, hr'⟩ := runFrom_append es₁ es₂ (k + 1) s' r'' hr
        rw [hr']
        exact ⟨_, rfl⟩

/-- When the enumeration finds no run of `n + 1` events, no run is longer than `n`. -/
theorem length_le_of_runsUpTo {n : ℕ} {s : List σ}
    (hb : ∀ es ∈ S.runsUpTo (n + 1) s, es.length ≤ n) {es : List Event} {r}
    (h : S.run s es = some r) : es.length ≤ n := by
  rcases Nat.lt_or_ge n es.length with hlt | hle
  · exfalso
    unfold run at h
    rw [← List.take_append_drop (n + 1) es] at h
    obtain ⟨r', hr'⟩ := S.runFrom_append _ _ _ _ _ h
    have hmem := S.mem_runsUpTo (es.take (n + 1)) (n + 1) 0 (tag s) r' hr'
      (by simp [List.length_take])
    rw [tag_fst] at hmem
    have hlen := hb _ hmem
    simp [List.length_take] at hlen
    omega
  · exact hle

theorem run_eq_some_of_isCompleteRun {s : List σ} {es : List Event}
    (h : S.IsCompleteRun s es) : ∃ r, S.run s es = some r := by
  unfold IsCompleteRun completeRunB at h
  rcases hr : S.run s es with _ | r
  · simp [hr] at h
  · exact ⟨r, rfl⟩

/-- Every complete run is among the runs of at most `n` events, once the enumeration shows that no
run is longer. -/
theorem mem_runsUpTo_of_isCompleteRun {n : ℕ} {s : List σ}
    (hb : ∀ es ∈ S.runsUpTo (n + 1) s, es.length ≤ n) {es : List Event}
    (h : S.IsCompleteRun s es) : es ∈ S.runsUpTo n s := by
  obtain ⟨r, hr⟩ := S.run_eq_some_of_isCompleteRun h
  have hmem := S.mem_runsUpTo es n 0 (tag s) r hr (S.length_le_of_runsUpTo hb hr)
  rwa [tag_fst] at hmem

/-! ## Isomorphism of causal graphs -/

/-- Two relations with no pairs on sets of the same size are isomorphic. -/
theorem nonempty_relIso_of_forall_not {n m : ℕ} (hnm : n = m) {r : Fin n → Fin n → Prop}
    {r' : Fin m → Fin m → Prop} (hr : ∀ i j, ¬ r i j) (hr' : ∀ i j, ¬ r' i j) :
    Nonempty (r ≃r r') := by
  subst hnm
  exact ⟨⟨Equiv.refl _, fun {i j} => iff_of_false (hr' _ _) (hr _ _)⟩⟩

/-- A relation with a path of two steps is not isomorphic to one without. -/
theorem isEmpty_relIso_of_path {α β : Type*} {r : α → α → Prop} {r' : β → β → Prop}
    (h : ∃ a b c, r a b ∧ r b c) (h' : ∀ a b c, ¬ (r' a b ∧ r' b c)) : IsEmpty (r ≃r r') :=
  ⟨fun f => by
    obtain ⟨a, b, c, hab, hbc⟩ := h
    exact h' (f a) (f b) (f c) ⟨f.map_rel_iff.mpr hab, f.map_rel_iff.mpr hbc⟩⟩

/-- A relation with no path of two steps is its own transitive closure. -/
theorem transGen_iff_of_no_path {α : Type*} {r : α → α → Prop}
    (h : ∀ a b c, ¬ (r a b ∧ r b c)) {a b : α} : TransGen r a b ↔ r a b := by
  refine ⟨fun hab => ?_, TransGen.single⟩
  induction hab with
  | single hr => exact hr
  | tail _ hbc ih => exact absurd ⟨ih, hbc⟩ (h _ _ _)

/-- Graph causal invariance of a system whose complete runs from `s` are single events, by
computation: no run has two events, and each complete run's one event consumes only tokens of the
initial string. -/
theorem graphCausalInvariant_of_single_events {s : List σ}
    (hb : ∀ es ∈ S.runsUpTo 2 s, es.length ≤ 1)
    (key : ∀ es ∈ S.runsUpTo 1 s, S.completeRunB s es = true →
      es.length = 1 ∧ S.causalEdge s es 0 0 = false) :
    S.GraphCausalInvariant s := by
  have one : ∀ {es}, S.IsCompleteRun s es →
      es.length = 1 ∧ ∀ i j : Fin es.length, ¬ S.causalGraph s es i j := by
    intro es hc
    obtain ⟨hlen, hedge⟩ := key es (S.mem_runsUpTo_of_isCompleteRun hb hc) hc
    refine ⟨hlen, fun i j hij => ?_⟩
    have hi := i.isLt
    have hj := j.isLt
    have hi0 : (i : ℕ) = 0 := by omega
    have hj0 : (j : ℕ) = 0 := by omega
    unfold causalGraph at hij
    rw [hi0, hj0, hedge] at hij
    exact Bool.false_ne_true hij
  intro es₁ es₂ h₁ h₂
  obtain ⟨l₁, n₁⟩ := one h₁
  obtain ⟨l₂, n₂⟩ := one h₂
  exact nonempty_relIso_of_forall_not (l₁.trans l₂.symm) n₁ n₂

/-- Two complete runs of different lengths refute graph causal invariance. -/
theorem not_graphCausalInvariant_of_length_ne {s : List σ} {es₁ es₂ : List Event}
    (h₁ : S.IsCompleteRun s es₁) (h₂ : S.IsCompleteRun s es₂) (hne : es₁.length ≠ es₂.length) :
    ¬ S.GraphCausalInvariant s := fun h => by
  obtain ⟨f⟩ := h h₁ h₂
  exact hne (by simpa using Fintype.card_congr f.toEquiv)

/-- A path of two steps in a causal graph, from the computed edges. -/
theorem causalGraph_path {s : List σ} {es : List Event} {a b c : ℕ} (ha : a < es.length)
    (hb : b < es.length) (hc : c < es.length) (hab : S.causalEdge s es a b = true)
    (hbc : S.causalEdge s es b c = true) :
    ∃ x y z : Fin es.length, S.causalGraph s es x y ∧ S.causalGraph s es y z :=
  ⟨⟨a, ha⟩, ⟨b, hb⟩, ⟨c, hc⟩, hab, hbc⟩

/-- No path of two steps in a causal graph, from the computed edges. -/
theorem causalGraph_no_path {s : List σ} {es : List Event}
    (h : ∀ a < es.length, ∀ b < es.length, ∀ c < es.length,
      ¬ (S.causalEdge s es a b = true ∧ S.causalEdge s es b c = true)) :
    ∀ x y z : Fin es.length, ¬ (S.causalGraph s es x y ∧ S.causalGraph s es y z) :=
  fun x y z => h x x.isLt y y.isLt z z.isLt

/-! ## The causal graph points forward -/

/-- Every token of `s` was produced before place `k`. -/
def TagsBelow (k : ℕ) (s : List (Token σ)) : Prop :=
  ∀ x ∈ s, ∀ m, x.2 = some m → m < k

omit [DecidableEq σ] in
theorem tagsBelow_tag (s : List σ) : TagsBelow 0 (tag s) := by
  intro x hx m hm
  simp only [tag, List.mem_map] at hx
  obtain ⟨a, -, rfl⟩ := hx
  simp at hm

/-- An event at place `k` produces tokens tagged `k` and consumes tokens produced before `k`. -/
theorem applyTagged_tags {e : Event} {k : ℕ} {s s' : List (Token σ)} {used : List (Option ℕ)}
    (hs : TagsBelow k s) (h : S.applyTagged e k s = some (s', used)) :
    TagsBelow (k + 1) s' ∧ ∀ m, some m ∈ used → m < k := by
  unfold applyTagged at h
  split at h
  · simp at h
  · rename_i l r hr
    by_cases hc : e.2 ≤ s.length ∧ ((s.drop e.2).take l.length).map Prod.fst = l
    · rw [if_pos hc] at h
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      constructor
      · intro x hx m hm
        simp only [List.mem_append, List.mem_map] at hx
        rcases hx with (hx | ⟨y, -, rfl⟩) | hx
        · have := hs x (List.mem_of_mem_take hx) m hm
          omega
        · simp at hm
          omega
        · have := hs x (List.mem_of_mem_drop hx) m hm
          omega
      · intro m hm
        simp only [List.mem_map] at hm
        obtain ⟨x, hx, hxm⟩ := hm
        exact hs x (List.mem_of_mem_drop (List.mem_of_mem_take hx)) m hxm
    · rw [if_neg hc] at h
      simp at h

/-- In a run whose first event is at place `k`, the event at place `k + j` consumes only tokens
produced before it. -/
theorem runFrom_tags : ∀ (es : List Event) (k : ℕ) (s s'' : List (Token σ))
    (used : List (List (Option ℕ))), TagsBelow k s → S.runFrom es k s = some (s'', used) →
    ∀ j m, some m ∈ used.getD j [] → m < k + j
  | [], k, s, s'', used, _, h, j, m, hm => by
    simp only [runFrom, Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨-, rfl⟩ := h
    simp at hm
  | e :: es, k, s, s'', used, hs, h, j, m, hm => by
    simp only [runFrom] at h
    rcases ht : S.applyTagged e k s with _ | ⟨s', used₀⟩
    · simp [ht] at h
    · simp only [ht] at h
      rcases hr : S.runFrom es (k + 1) s' with _ | ⟨s₂, rest⟩
      · simp [hr] at h
      · simp only [hr, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨-, rfl⟩ := h
        obtain ⟨hs', hused⟩ := S.applyTagged_tags hs ht
        cases j with
        | zero =>
          have := hused m (by simpa using hm)
          omega
        | succ j =>
          have := runFrom_tags es (k + 1) s' s₂ rest hs' hr j m (by simpa using hm)
          omega

/-- An event depends only on earlier events. -/
theorem causalEdge_lt {s : List σ} {es : List Event} {i j : ℕ}
    (h : S.causalEdge s es i j = true) : i < j := by
  unfold causalEdge at h
  rcases hr : S.run s es with _ | ⟨t, used⟩
  · simp [hr] at h
  · simp only [hr] at h
    have hm : some i ∈ used.getD j [] := List.contains_iff_mem.mp h
    have := S.runFrom_tags es 0 (tag s) t used (tagsBelow_tag s) hr j i hm
    omega

/-- The causal graph of any run of any string system points forward in the run, so it is
acyclic.
Settles: CausalGraphIsDirectedAcyclic (2), CausalNetworkDefinition (2), ClosedTimelikeCurvesAreCausalLoops (1), ClosedTimelikeCurvesInconsistentWithCausalInvariance (2) -/
theorem causalGraph_lt {s : List σ} {es : List Event} {i j : Fin es.length}
    (h : S.causalGraph s es i j) : (i : ℕ) < j :=
  S.causalEdge_lt h

theorem transGen_causalGraph_lt {s : List σ} {es : List Event} {i j : Fin es.length}
    (h : TransGen (S.causalGraph s es) i j) : (i : ℕ) < j := by
  induction h with
  | single h => exact S.causalGraph_lt h
  | tail _ hbc ih => exact Nat.lt_trans ih (S.causalGraph_lt hbc)

theorem reflTransGen_causalGraph_le {s : List σ} {es : List Event} {i j : Fin es.length}
    (h : ReflTransGen (S.causalGraph s es) i j) : (i : ℕ) ≤ j := by
  induction h with
  | refl => exact Nat.le_refl _
  | tail _ hbc ih => exact Nat.le_trans ih (Nat.le_of_lt (S.causalGraph_lt hbc))

/-- The reflexive-transitive closure of a causal graph is antisymmetric: with reflexivity and
transitivity, a partial order on the events of the run.
Settles: CausalGraphRepresentsPartialOrder (1), CausalGraphDefinesPartialOrder (1), CausalGraphIsHasseDiagram (2), CausalGraphDefinesPartialOrderInEventHorizons (1), TransitiveReductionIsCausalSet (2), WolframModelGeneratesCausalSets (1) -/
theorem reflTransGen_causalGraph_antisymm {s : List σ} {es : List Event} {i j : Fin es.length}
    (hij : ReflTransGen (S.causalGraph s es) i j) (hji : ReflTransGen (S.causalGraph s es) j i) :
    i = j :=
  Fin.ext (Nat.le_antisymm (S.reflTransGen_causalGraph_le hij) (S.reflTransGen_causalGraph_le hji))

/-! ## Reachable states, joins and termination, by computation -/

/-- The strings reached from `s` in at most `k` steps. -/
def reachWithin : ℕ → List σ → List (List σ)
  | 0, s => [s]
  | k + 1, s => s :: (S.successors s).flatMap (reachWithin k)

theorem reflTransGen_of_mem_reachWithin {k : ℕ} {s t : List σ} (h : t ∈ S.reachWithin k s) :
    ReflTransGen S.Step s t := by
  induction k generalizing s with
  | zero =>
    simp only [reachWithin, List.mem_singleton] at h
    subst h
    exact ReflTransGen.refl
  | succ k ih =>
    simp only [reachWithin, List.mem_cons, List.mem_flatMap] at h
    rcases h with rfl | ⟨u, hu, ht⟩
    · exact ReflTransGen.refl
    · exact ReflTransGen.head hu (ih ht)

/-- A list of strings that holds `s` and every successor of its members holds every string
reachable from `s`. -/
theorem mem_of_reflTransGen {L : List (List σ)} {s a : List σ} (hs : s ∈ L)
    (hL : ∀ x ∈ L, ∀ y ∈ S.successors x, y ∈ L) (h : ReflTransGen S.Step s a) : a ∈ L := by
  induction h with
  | refl => exact hs
  | tail _ hbc ih => exact hL _ ih _ hbc

/-- Local confluence from `s`, by computation: a list closed under successors holds `s`, and the
two sides of every branch pair of its members share a string reached within `k` steps. -/
theorem locallyConfluentFrom_of_check {L : List (List σ)} {s : List σ} (k : ℕ) (hs : s ∈ L)
    (hL : ∀ x ∈ L, ∀ y ∈ S.successors x, y ∈ L)
    (hj : ∀ x ∈ L, ∀ b ∈ S.successors x, ∀ c ∈ S.successors x,
      ∃ y ∈ S.reachWithin k b, y ∈ S.reachWithin k c) :
    LocallyConfluentFrom S.Step s := by
  intro a b c hsa hab hac
  obtain ⟨y, hb, hc⟩ := hj a (S.mem_of_reflTransGen hs hL hsa) b hab c hac
  exact ⟨y, S.reflTransGen_of_mem_reachWithin hb, S.reflTransGen_of_mem_reachWithin hc⟩

/-- Whether every run from `s` ends within `n` steps. -/
def terminatesWithin : ℕ → List σ → Bool
  | 0, s => (S.successors s).isEmpty
  | n + 1, s => (S.successors s).all (terminatesWithin n)

theorem terminatingFrom_of_terminatesWithin {n : ℕ} {s : List σ}
    (h : S.terminatesWithin n s = true) : TerminatingFrom S.Step s := by
  induction n generalizing s with
  | zero =>
    refine Acc.intro s fun t ht => ?_
    simp only [terminatesWithin, List.isEmpty_iff] at h
    simp [Step, h] at ht
  | succ n ih =>
    refine Acc.intro s fun t ht => ?_
    simp only [terminatesWithin, List.all_eq_true] at h
    exact ih (h t ht)

theorem normalForm_of_successors_eq_nil {s : List σ} (h : S.successors s = []) :
    NormalForm S.Step s :=
  fun t ht => by simp [Step, h] at ht

/-- A branch pair whose sides are distinct normal forms never resolves. -/
theorem not_locallyConfluentFrom_of_normalForms {s b c : List σ} (hb : S.Step s b)
    (hc : S.Step s c) (nb : S.successors b = []) (nc : S.successors c = []) (hne : b ≠ c) :
    ¬ LocallyConfluentFrom S.Step s := fun h => by
  obtain ⟨d, hbd, hcd⟩ := h ReflTransGen.refl hb hc
  exact hne (((S.normalForm_of_successors_eq_nil nb).eq_of_reflTransGen hbd).trans
    ((S.normalForm_of_successors_eq_nil nc).eq_of_reflTransGen hcd).symm)

end StringSystem

end WolframPhysics
