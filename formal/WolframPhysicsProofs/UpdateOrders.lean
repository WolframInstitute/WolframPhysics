import WolframPhysicsProofs.NonOverlap

/-!
# Orders of updates

Which orders of events a string rewriting system admits. A deletion makes the order of two events
matter although neither consumes what the other produced (the system DeletionAdjacency). Infinite
runs, their causal graphs and their fairness: the run of `A → BB`, `B → A` that always rewrites the
first letter has a chain as its causal graph and starves an event, and another infinite run from the
same string has a causal graph that branches, so infinite runs do not all have isomorphic causal
graphs.
-/

namespace WolframPhysics

open Relation

/-! ## A deletion constrains the order of updates -/

/-- The catalog's DeletionAdjacency system: `C → (empty)`, `AB → D`, the letter `D` written `X`. -/
def systemDeletionAdjacency : StringSystem Letter := ⟨[([.C], []), ([.A, .B], [.X])]⟩

/-- The initial string `ACB`. -/
def acb : List Letter := [.A, .C, .B]

/-- Delete `C`, then rewrite the `AB` it brought together. -/
def deletionRun : List Event := [(0, 1), (1, 0)]

theorem deletionRun_complete : systemDeletionAdjacency.IsCompleteRun acb deletionRun := by
  decide +kernel

/-- The causal graph of the run has no edge: the second event consumes nothing the first produced,
the first producing nothing. -/
theorem deletionRun_no_edge :
    ∀ i j : Fin deletionRun.length, ¬ systemDeletionAdjacency.causalGraph acb deletionRun i j := by
  decide +kernel

/-- The rule `AB → D` applies nowhere in `ACB`: no run from `ACB` starts with it. -/
theorem deletionAdjacency_second_rule_not_enabled (p : ℕ) :
    systemDeletionAdjacency.applyEvent (1, p) acb = none := by
  rcases h : systemDeletionAdjacency.applyEvent (1, p) acb with _ | t
  · rfl
  · obtain ⟨l, r, A, B, hr, hs, -, -⟩ := systemDeletionAdjacency.exists_split_of_applyEvent h
    have hr' : systemDeletionAdjacency.rules[1]? = some ([.A, .B], [.X]) := rfl
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj (Option.some.inj (hr'.symm.trans hr))
    have hn : ¬ ([.A, .B] : List Letter) <:+: acb := by decide +kernel
    exact (hn ⟨A, B, hs.symm⟩).elim

/-- With a deletion, the order of updates is not free within the causal constraint. Wolfram,
Technical Introduction 5.10 (arXiv 2004.08210v2, PDF page 171): "if the input for update V comes from
the output of update U, then U must already have happened before V can be done. But so long as this
constraint is satisfied, we can pick whatever order of updates we want". From `ACB` the complete run
that deletes `C` and then rewrites `AB` has no causal edge, so the constraint allows the reverse
order, yet `AB → D` applies nowhere in `ACB`, so no run executes it first.
Settles: UpdateOrderFreeWithinCausalConstraint (2) -/
theorem deletionAdjacency_order_not_free :
    systemDeletionAdjacency.IsCompleteRun acb deletionRun ∧
      (∀ i j : Fin deletionRun.length, ¬ systemDeletionAdjacency.causalGraph acb deletionRun i j) ∧
      ∀ p, systemDeletionAdjacency.applyEvent (1, p) acb = none :=
  ⟨deletionRun_complete, deletionRun_no_edge, deletionAdjacency_second_rule_not_enabled⟩

/-! ## Infinite runs -/

namespace StringSystem

variable {σ : Type*} [DecidableEq σ] (S : StringSystem σ)

/-- An infinite run from `s`: an event at every place `n`, applied to the tokens the earlier events
left, with the origins of the tokens it consumed. The events determine the tokens and the origins;
the run of every finite prefix is `InfiniteRun.run_prefix`. -/
structure InfiniteRun (s : List σ) where
  event : ℕ → Event
  tokens : ℕ → List (Token σ)
  used : ℕ → List (Option ℕ)
  start : tokens 0 = tag s
  step : ∀ n, S.applyTagged (event n) n (tokens n) = some (tokens (n + 1), used n)

/-- Where a position of the string goes when event `e` applies away from it: before the match it
stays, after the match it moves by the change of length. -/
def shift (e : Event) (q : ℕ) : ℕ :=
  if q < e.2 then q else q + S.rhsLength e.1 - S.lhsLength e.1

/-- A run with one more event at the end. -/
theorem runFrom_append_single {e : Event} :
    ∀ (es : List Event) (k : ℕ) (T T' T'' : List (Token σ)) (U : List (List (Option ℕ)))
      (u : List (Option ℕ)), S.runFrom es k T = some (T', U) →
      S.applyTagged e (k + es.length) T' = some (T'', u) →
      S.runFrom (es ++ [e]) k T = some (T'', U ++ [u])
  | [], k, T, T', T'', U, u, h, he => by
    obtain ⟨rfl, rfl⟩ := S.runFrom_nil_eq_some h
    exact S.runFrom_cons_eq (by simpa using he) rfl
  | d :: ds, k, T, T', T'', U, u, h, he => by
    obtain ⟨T₁, u₁, U', h₁, h₂, rfl⟩ := S.runFrom_cons_eq_some h
    have he' : S.applyTagged e (k + 1 + ds.length) T' = some (T'', u) := by
      rw [show k + 1 + ds.length = k + (d :: ds).length by simp only [List.length_cons]; omega]
      exact he
    exact S.runFrom_cons_eq h₁ (runFrom_append_single ds (k + 1) T₁ T' T'' U' u h₂ he')

namespace InfiniteRun

variable {S} {s : List σ} (ρ : S.InfiniteRun s)

/-- The string after `n` events. -/
def state (n : ℕ) : List σ :=
  (ρ.tokens n).map Prod.fst

/-- The causal graph of an infinite run, on the events `0, 1, 2, …`: `i → j` when event `j`
consumed a token that event `i` produced. -/
def CausalGraph (i j : ℕ) : Prop :=
  some i ∈ ρ.used j

/-- Every finite prefix of an infinite run is a run, with the tokens and the origins of the infinite
run. -/
theorem run_prefix (n : ℕ) :
    S.run s ((List.range n).map ρ.event) = some (ρ.tokens n, (List.range n).map ρ.used) := by
  induction n with
  | zero => simp [run, runFrom, ρ.start]
  | succ n ih =>
    rw [List.range_succ, List.map_append, List.map_append, List.map_singleton,
      List.map_singleton]
    exact S.runFrom_append_single _ 0 _ _ _ _ _ ih (by simpa using ρ.step n)

/-- The causal graph of an infinite run is that of its finite prefixes. -/
theorem causalGraph_iff {i j n : ℕ} (hj : j < n) :
    ρ.CausalGraph i j ↔ S.causalEdge s ((List.range n).map ρ.event) i j = true := by
  rw [S.causalEdge_of_run (ρ.run_prefix n), List.contains_iff_mem]
  simp [CausalGraph, List.getD_eq_getElem?_getD, hj]

/-- The event `(i, p n)` is starved from place `n` on: it is enabled after `n` events, and every
later event is another one that leaves its match alone, the match moving to `p (m + 1)`. -/
def Starved (i : ℕ) (p : ℕ → ℕ) (n : ℕ) : Prop :=
  (S.applyEvent (i, p n) (ρ.state n)).isSome ∧
    ∀ m, n ≤ m → ρ.event m ≠ (i, p m) ∧ Disjoint (S.span (ρ.event m)) (S.span (i, p m)) ∧
      p (m + 1) = S.shift (ρ.event m) (p m)

/-- A fair infinite run starves no event: an event enabled at some place is later executed, or a
token of its match is consumed by another event. -/
def Fair : Prop :=
  ∀ i p n, ¬ ρ.Starved i p n

end InfiniteRun

end StringSystem

open StringSystem

/-! ## The run that always rewrites the first letter -/

/-- The catalog's LeftmostRun system: `A → BB`, `B → A`, from `A`. -/
def systemLeftmostRun : StringSystem Letter := ⟨[([.A], [.B, .B]), ([.B], [.A])]⟩

/-- The tokens `B` left behind by the first `m` pairs of events of a leftmost run whose places
start at `c`, the latest first. -/
def leftmostTail (c : ℕ) : ℕ → List (Token Letter)
  | 0 => []
  | m + 1 => (.B, some (2 * m + c)) :: leftmostTail c m

/-- The events of a leftmost run: `A → BB` and `B → A` in turn, always at the first letter. -/
def leftmostEvent (n : ℕ) : Event :=
  if n % 2 = 0 then (0, 0) else (1, 0)

/-- The tokens of a leftmost run after `n` events, its first event at place `c`, from a first token
`A` of origin `o` followed by the tokens `Z` it never reaches. -/
def leftmostTokens (c : ℕ) (o : Option ℕ) (Z : List (Token Letter)) : ℕ → List (Token Letter)
  | 0 => (.A, o) :: Z
  | n + 1 =>
    if n % 2 = 0 then (.B, some (n + c)) :: (.B, some (n + c)) :: (leftmostTail c (n / 2) ++ Z)
    else (.A, some (n + c)) :: (leftmostTail c (n / 2 + 1) ++ Z)

/-- What the events of a leftmost run consume: each the token the previous one produced. -/
def leftmostUsed (c : ℕ) (o : Option ℕ) : ℕ → List (Option ℕ)
  | 0 => [o]
  | n + 1 => [some (n + c)]

theorem leftmost_step (c : ℕ) (o : Option ℕ) (Z : List (Token Letter)) (n : ℕ) :
    systemLeftmostRun.applyTagged (leftmostEvent n) (n + c) (leftmostTokens c o Z n) =
      some (leftmostTokens c o Z (n + 1), leftmostUsed c o n) := by
  rcases n with _ | n
  · have e : leftmostEvent 0 = (0, 0) := rfl
    have a := systemLeftmostRun.applyTagged_eq (i := 0) (p := 0) (k := 0 + c)
      (s := (.A, o) :: Z) (l := [.A]) (r := [.B, .B]) rfl (Nat.zero_le _) rfl
    rw [e, show leftmostTokens c o Z 0 = (.A, o) :: Z from rfl, a]
    simp [leftmostTokens, leftmostTail, leftmostUsed]
  · rcases Nat.mod_two_eq_zero_or_one n with h | h
    · have e : leftmostEvent (n + 1) = (1, 0) := by
        simp only [leftmostEvent]
        rw [if_neg (by omega)]
      have t₁ : leftmostTokens c o Z (n + 1) =
          (.B, some (n + c)) :: (.B, some (n + c)) :: (leftmostTail c (n / 2) ++ Z) := by
        simp only [leftmostTokens]
        rw [if_pos h]
      have t₂ : leftmostTokens c o Z (n + 1 + 1) =
          (.A, some (n + 1 + c)) :: ((.B, some (n + c)) :: leftmostTail c (n / 2) ++ Z) := by
        simp only [leftmostTokens]
        rw [if_neg (by omega), show (n + 1) / 2 + 1 = n / 2 + 1 by omega, leftmostTail.eq_2,
          show 2 * (n / 2) + c = n + c by omega]
      have a := systemLeftmostRun.applyTagged_eq (i := 1) (p := 0) (k := n + 1 + c)
        (s := (.B, some (n + c)) :: (.B, some (n + c)) :: (leftmostTail c (n / 2) ++ Z))
        (l := [.B]) (r := [.A]) rfl (Nat.zero_le _) rfl
      rw [e, t₁, a, t₂]
      simp [leftmostUsed]
    · have e : leftmostEvent (n + 1) = (0, 0) := by
        simp only [leftmostEvent]
        rw [if_pos (by omega)]
      have t₁ : leftmostTokens c o Z (n + 1) =
          (.A, some (n + c)) :: (leftmostTail c (n / 2 + 1) ++ Z) := by
        simp only [leftmostTokens]
        rw [if_neg (by omega)]
      have t₂ : leftmostTokens c o Z (n + 1 + 1) = (.B, some (n + 1 + c)) ::
          (.B, some (n + 1 + c)) :: (leftmostTail c (n / 2 + 1) ++ Z) := by
        simp only [leftmostTokens]
        rw [if_pos (by omega), show (n + 1) / 2 = n / 2 + 1 by omega]
      have a := systemLeftmostRun.applyTagged_eq (i := 0) (p := 0) (k := n + 1 + c)
        (s := (.A, some (n + c)) :: (leftmostTail c (n / 2 + 1) ++ Z))
        (l := [.A]) (r := [.B, .B]) rfl (Nat.zero_le _) rfl
      rw [e, t₁, a, t₂]
      simp [leftmostUsed]

/-- The run from `A` that always rewrites the first letter: `A, BB, AB, BBB, ABB, …`. -/
def leftmostRun : systemLeftmostRun.InfiniteRun [.A] where
  event := leftmostEvent
  tokens := leftmostTokens 0 none []
  used := leftmostUsed 0 none
  start := rfl
  step n := leftmost_step 0 none [] n

/-- Its causal graph is a chain: each event consumes exactly what the previous one produced. -/
theorem leftmostRun_causalGraph (i j : ℕ) : leftmostRun.CausalGraph i j ↔ j = i + 1 := by
  show some i ∈ leftmostUsed 0 none j ↔ j = i + 1
  rcases j with _ | j
  · simp only [leftmostUsed, List.mem_singleton]
    constructor
    · intro h
      cases h
    · intro h
      omega
  · simp only [leftmostUsed, List.mem_singleton]
    constructor
    · intro h
      have := Option.some.inj h
      omega
    · intro h
      congr 1
      omega

/-- It starves the `B` at the end of `BB`: after the first event, the event `B → A` at the last
letter stays enabled, and is never executed. -/
theorem leftmostRun_starved : leftmostRun.Starved 1 (fun m => (m + 1) / 2) 1 := by
  unfold InfiniteRun.Starved
  refine ⟨by decide +kernel, fun m hm => ?_⟩
  have l₀ : systemLeftmostRun.lhsLength 0 = 1 := rfl
  have l₁ : systemLeftmostRun.lhsLength 1 = 1 := rfl
  have r₀ : systemLeftmostRun.rhsLength 0 = 2 := rfl
  have r₁ : systemLeftmostRun.rhsLength 1 = 1 := rfl
  have hev : leftmostRun.event m = leftmostEvent m := rfl
  rcases Nat.mod_two_eq_zero_or_one m with h | h
  · have e : leftmostRun.event m = (0, 0) := by
      rw [hev]
      simp only [leftmostEvent]
      rw [if_pos h]
    rw [e]
    refine ⟨fun h' => ?_, systemLeftmostRun.disjoint_span_of_le ?_, ?_⟩
    · simp only [Prod.mk.injEq] at h'
      omega
    · right; right; left
      show 0 + systemLeftmostRun.lhsLength 0 ≤ (m + 1) / 2
      rw [l₀]
      omega
    · show (m + 1 + 1) / 2 = if (m + 1) / 2 < 0 then (m + 1) / 2 else
        (m + 1) / 2 + systemLeftmostRun.rhsLength 0 - systemLeftmostRun.lhsLength 0
      rw [if_neg (by omega), r₀, l₀]
      omega
  · have e : leftmostRun.event m = (1, 0) := by
      rw [hev]
      simp only [leftmostEvent]
      rw [if_neg (by omega)]
    rw [e]
    refine ⟨fun h' => ?_, systemLeftmostRun.disjoint_span_of_le ?_, ?_⟩
    · simp only [Prod.mk.injEq] at h'
      omega
    · right; right; left
      show 0 + systemLeftmostRun.lhsLength 1 ≤ (m + 1) / 2
      rw [l₁]
      omega
    · show (m + 1 + 1) / 2 = if (m + 1) / 2 < 0 then (m + 1) / 2 else
        (m + 1) / 2 + systemLeftmostRun.rhsLength 1 - systemLeftmostRun.lhsLength 1
      rw [if_neg (by omega), r₁, l₁]
      omega

/-- The leftmost run's causal graph is a chain, and the run is not fair. Wolfram, Technical
Introduction 5.11 (arXiv 2004.08210v2, PDF page 178): the rule "is causal invariant, but never evolves
to a definite state, and instead keeps growing forever". -/
theorem leftmostRun_chain_not_fair :
    (∀ i j, leftmostRun.CausalGraph i j ↔ j = i + 1) ∧ ¬ leftmostRun.Fair :=
  ⟨leftmostRun_causalGraph, fun h => h 1 (fun m => (m + 1) / 2) 1 leftmostRun_starved⟩

/-- Another run from `A`: `A → BB`, then the second `B`, then the first, both consuming what the first
event produced, then the first letter again and again. -/
def branchingEvent : ℕ → Event
  | 0 => (0, 0)
  | 1 => (1, 1)
  | 2 => (1, 0)
  | n + 3 => leftmostEvent n

def branchingTokens : ℕ → List (Token Letter)
  | 0 => [(.A, none)]
  | 1 => [(.B, some 0), (.B, some 0)]
  | 2 => [(.B, some 0), (.A, some 1)]
  | n + 3 => leftmostTokens 3 (some 2) [(.A, some 1)] n

def branchingUsed : ℕ → List (Option ℕ)
  | 0 => [none]
  | 1 => [some 0]
  | 2 => [some 0]
  | n + 3 => leftmostUsed 3 (some 2) n

theorem branching_step : ∀ n, systemLeftmostRun.applyTagged (branchingEvent n) n
    (branchingTokens n) = some (branchingTokens (n + 1), branchingUsed n)
  | 0 => by decide +kernel
  | 1 => by decide +kernel
  | 2 => by decide +kernel
  | n + 3 => leftmost_step 3 (some 2) [(.A, some 1)] n

def branchingRun : systemLeftmostRun.InfiniteRun [.A] where
  event := branchingEvent
  tokens := branchingTokens
  used := branchingUsed
  start := rfl
  step := branching_step

/-- Infinite runs of `A → BB`, `B → A` from `A` do not all have isomorphic causal graphs. Wolfram,
Technical Introduction 5.11 (arXiv 2004.08210v2, PDF page 178): "If we continued for an infinite
number of updates, all these would give the same result". The leftmost run's causal graph is a chain,
every event with one successor; in the branching run the first event has two, the second and the
third events both consuming a `B` it produced. Neither run is fair: the second one leaves an `A`
unrewritten forever. For fair runs the claim is not settled here.
Settles: InfiniteEvolutionsSameCausalGraph (1) -/
theorem systemLeftmostRun_infiniteRuns_not_iso :
    IsEmpty (leftmostRun.CausalGraph ≃r branchingRun.CausalGraph) := by
  refine ⟨fun f => ?_⟩
  have h₁ : branchingRun.CausalGraph 0 1 := by
    show some 0 ∈ [some 0]
    simp
  have h₂ : branchingRun.CausalGraph 0 2 := by
    show some 0 ∈ [some 0]
    simp
  have g₁ := (leftmostRun_causalGraph _ _).mp (f.symm.map_rel_iff.mpr h₁)
  have g₂ := (leftmostRun_causalGraph _ _).mp (f.symm.map_rel_iff.mpr h₂)
  have := f.symm.injective (g₁.trans g₂.symm)
  omega

/-- `A → BB`, `B → A` resolves every branch pair from every string: its left-hand sides are distinct
single letters. -/
theorem systemLeftmostRun_totalBranchPairCausalInvariant :
    systemLeftmostRun.TotalBranchPairCausalInvariant :=
  (systemLeftmostRun.causalInvariant_of_single_letters (by decide +kernel)
    (by decide +kernel)).1

/-- Every string reachable from `A` is non-empty and made of `A` and `B`. -/
theorem systemLeftmostRun_reachable {t : List Letter} (h : ReflTransGen systemLeftmostRun.Step [.A] t) :
    t ≠ [] ∧ ∀ x ∈ t, x = .A ∨ x = .B := by
  induction h with
  | refl => exact ⟨by simp, by simp⟩
  | tail _ hst ih =>
    obtain ⟨l, r, u, v, hr, rfl, rfl⟩ := systemLeftmostRun.step_iff_exists_split.mp hst
    have hr' : (l = [.A] ∧ r = [.B, .B]) ∨ (l = [.B] ∧ r = [.A]) := by
      simpa [systemLeftmostRun] using hr
    have hlr : r ≠ [] ∧ ∀ x ∈ r, x = .A ∨ x = .B := by
      rcases hr' with ⟨-, rfl⟩ | ⟨-, rfl⟩ <;> simp
    refine ⟨by simp [hlr.1], fun x hx => ?_⟩
    simp only [List.mem_append] at hx
    rcases hx with (hx | hx) | hx
    · exact ih.2 x (by simp [hx])
    · exact hlr.2 x hx
    · exact ih.2 x (by simp [hx])

/-- From `A` the rule never reaches a normal form, and it resolves every branch pair. Wolfram,
Technical Introduction 5.11 (arXiv 2004.08210v2, PDF page 178): "This rule is causal invariant, but
never evolves to a definite state, and instead keeps growing forever."
Settles: InfiniteEvolutionsSameCausalGraph (3) -/
theorem systemLeftmostRun_never_normal :
    (∀ t, ReflTransGen systemLeftmostRun.Step [.A] t → ∃ u, systemLeftmostRun.Step t u) ∧
      systemLeftmostRun.TotalBranchPairCausalInvariant := by
  refine ⟨fun t h => ?_, systemLeftmostRun_totalBranchPairCausalInvariant⟩
  obtain ⟨hne, hx⟩ := systemLeftmostRun_reachable h
  obtain ⟨x, rest, rfl⟩ := List.exists_cons_of_ne_nil hne
  rcases hx x (by simp) with rfl | rfl
  · exact ⟨[.B, .B] ++ rest, systemLeftmostRun.step_iff_exists_split.mpr
      ⟨[.A], [.B, .B], [], rest, by simp [systemLeftmostRun], rfl, rfl⟩⟩
  · exact ⟨[.A] ++ rest, systemLeftmostRun.step_iff_exists_split.mpr
      ⟨[.B], [.A], [], rest, by simp [systemLeftmostRun], rfl, rfl⟩⟩

end WolframPhysics
