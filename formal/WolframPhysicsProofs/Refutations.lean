import WolframPhysicsProofs.CriticalPairs

/-!
# The claims about causal invariance and confluence, proved or refuted

The table of `docs/notes/CausalInvariance.md`, one theorem per row and reading. Four string
systems decide it, every fact about them proved by `decide`:

* System A: rules `A → B` and `A → C`, from `A`.
* System B: rules `A → X`, `B → Y` and `AB → XY`, from `AB`.
* System A': the single rule `AA → B`, from `AAA`.
* System B': the single rule `AA → A`, from `AAAA`, and from every string.
* System Four: rules `B → A`, `B → C`, `C → B` and `C → X`, from `B`: local confluence without
  termination, as strings, and from every string.

A and B are the smallest witnesses; A' and B' answer the objection that A and B rely on two rules
or on a redundant composite rule, and the general refutations are stated through them.

The headline is `causalOrder_depends_on_updatingOrder`: B' terminates and is confluent, yet
reduced left to right its causal graph is the chain `e0 → e1 → e2`, and reduced in pairs first it
is `e0 → e2 ← e1`. Even the transitive closures, the causal orders, are not isomorphic, a total
order against a V. This refutes the Technical Introduction 6.5 under the branch-pair reading.
`causalOrder_depends_on_updatingOrder_of_total` strengthens it: B' terminates, is confluent and
resolves every branch pair from every string, so the claim fails even under total causal
invariance.

The Technical Introduction 5.5 row, "if a rule is going to be totally causal invariant then there
is a certain core set of branch pairs that must resolve, and if all these resolve then the rule is
guaranteed to be totally causal invariant", is true for string systems:
`totalBranchPair_iff_criticalPairs_join`, the critical pair lemma of `CriticalPairs.lean`. The total
causal invariance of B' and of System Four is decided by it. (The Technical Introduction 6.4 makes
the same claim for hypergraphs, where it is open, and false for double-pushout graph rewriting by
Plump's counterexample.)
-/

namespace WolframPhysics

open Relation StringSystem

/-- The letters of the four systems. -/
inductive Letter
  | A | B | C | X | Y
  deriving DecidableEq

/-- System A: rules `A → B` and `A → C`. -/
def systemA : StringSystem Letter := ⟨[([.A], [.B]), ([.A], [.C])]⟩

/-- System B: rules `A → X`, `B → Y` and `AB → XY`. -/
def systemB : StringSystem Letter := ⟨[([.A], [.X]), ([.B], [.Y]), ([.A, .B], [.X, .Y])]⟩

/-- System A': the rule `AA → B`. -/
def systemA' : StringSystem Letter := ⟨[([.A, .A], [.B])]⟩

/-- System B': the rule `AA → A`. -/
def systemB' : StringSystem Letter := ⟨[([.A, .A], [.A])]⟩

/-- System Four: rules `B → A`, `B → C`, `C → B` and `C → X`. -/
def systemFour : StringSystem Letter := ⟨[([.B], [.A]), ([.B], [.C]), ([.C], [.B]), ([.C], [.X])]⟩

/-! ## System A -/

theorem systemA_graphCausalInvariant : systemA.GraphCausalInvariant [.A] :=
  systemA.graphCausalInvariant_of_single_events (by decide +kernel) (by decide +kernel)

/-- The branch pair `(B, C)` never resolves. -/
theorem systemA_not_branchPairCausalInvariant : ¬ systemA.BranchPairCausalInvariant [.A] :=
  systemA.not_locallyConfluentFrom_of_normalForms (b := [.B]) (c := [.C]) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem systemA_not_confluentFrom : ¬ ConfluentFrom systemA.Step [.A] :=
  fun h => systemA_not_branchPairCausalInvariant h.locallyConfluentFrom

/-! ## System B -/

theorem systemB_terminatingFrom : TerminatingFrom systemB.Step [.A, .B] :=
  systemB.terminatingFrom_of_terminatesWithin (n := 2) (by decide +kernel)

/-- Every branch pair resolves at `XY`. -/
theorem systemB_branchPairCausalInvariant : systemB.BranchPairCausalInvariant [.A, .B] :=
  systemB.locallyConfluentFrom_of_check (L := [[.A, .B], [.X, .B], [.A, .Y], [.X, .Y]]) 2
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem systemB_confluentFrom : ConfluentFrom systemB.Step [.A, .B] :=
  newman_from systemB_terminatingFrom systemB_branchPairCausalInvariant

/-- The complete run `AB → XY` has one event, the run through `XB` has two. -/
theorem systemB_not_graphCausalInvariant : ¬ systemB.GraphCausalInvariant [.A, .B] :=
  systemB.not_graphCausalInvariant_of_length_ne (es₁ := [(2, 0)]) (es₂ := [(0, 0), (1, 1)])
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## System A': one rule, `AA → B` -/

theorem systemA'_terminatingFrom : TerminatingFrom systemA'.Step [.A, .A, .A] :=
  systemA'.terminatingFrom_of_terminatesWithin (n := 1) (by decide +kernel)

/-- The complete runs `AAA → BA` and `AAA → AB` are one event each. -/
theorem systemA'_graphCausalInvariant : systemA'.GraphCausalInvariant [.A, .A, .A] :=
  systemA'.graphCausalInvariant_of_single_events (by decide +kernel) (by decide +kernel)

/-- `BA` and `AB` are distinct normal forms. -/
theorem systemA'_not_branchPairCausalInvariant :
    ¬ systemA'.BranchPairCausalInvariant [.A, .A, .A] :=
  systemA'.not_locallyConfluentFrom_of_normalForms (b := [.B, .A]) (c := [.A, .B])
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel)

theorem systemA'_not_confluentFrom : ¬ ConfluentFrom systemA'.Step [.A, .A, .A] :=
  fun h => systemA'_not_branchPairCausalInvariant h.locallyConfluentFrom

/-! ## System B': one rule, `AA → A` -/

/-- The initial string `AAAA`. -/
def aaaa : List Letter := [.A, .A, .A, .A]

/-- `AAAA` reduced left to right: `AAAA → AAA → AA → A`, each event at position 0. -/
def leftToRight : List Event := [(0, 0), (0, 0), (0, 0)]

/-- `AAAA` reduced in pairs first: `(AA)(AA) → A(AA) → AA → A`. -/
def pairsFirst : List Event := [(0, 0), (0, 1), (0, 0)]

theorem systemB'_terminatingFrom : TerminatingFrom systemB'.Step aaaa :=
  systemB'.terminatingFrom_of_terminatesWithin (n := 3) (by decide +kernel)

/-- Every branch pair resolves: all the events of a state give the same string. -/
theorem systemB'_branchPairCausalInvariant : systemB'.BranchPairCausalInvariant aaaa :=
  systemB'.locallyConfluentFrom_of_check (L := [aaaa, [.A, .A, .A], [.A, .A], [.A]]) 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem systemB'_confluentFrom : ConfluentFrom systemB'.Step aaaa :=
  newman_from systemB'_terminatingFrom systemB'_branchPairCausalInvariant

theorem systemB'_leftToRight_complete : systemB'.IsCompleteRun aaaa leftToRight := by
  decide +kernel

theorem systemB'_pairsFirst_complete : systemB'.IsCompleteRun aaaa pairsFirst := by
  decide +kernel

/-- Left to right, the causal graph has the path `e0 → e1 → e2`. -/
theorem systemB'_leftToRight_path :
    ∃ x y z : Fin leftToRight.length, systemB'.causalGraph aaaa leftToRight x y ∧
      systemB'.causalGraph aaaa leftToRight y z :=
  systemB'.causalGraph_path (a := 0) (b := 1) (c := 2) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- In pairs first, the causal graph `e0 → e2 ← e1` has no path of two steps. -/
theorem systemB'_pairsFirst_no_path :
    ∀ x y z : Fin pairsFirst.length, ¬ (systemB'.causalGraph aaaa pairsFirst x y ∧
      systemB'.causalGraph aaaa pairsFirst y z) :=
  systemB'.causalGraph_no_path (by decide +kernel)

/-- The two updating orders give non-isomorphic causal graphs, both of three events. -/
theorem systemB'_causalGraphs_not_iso :
    IsEmpty (systemB'.causalGraph aaaa leftToRight ≃r systemB'.causalGraph aaaa pairsFirst) :=
  isEmpty_relIso_of_path systemB'_leftToRight_path systemB'_pairsFirst_no_path

/-- The two updating orders give non-isomorphic causal orders: the transitive closure of the chain
is a total order, that of the V is the V. -/
theorem systemB'_causalOrders_not_iso :
    IsEmpty (TransGen (systemB'.causalGraph aaaa leftToRight) ≃r
      TransGen (systemB'.causalGraph aaaa pairsFirst)) := by
  refine isEmpty_relIso_of_path ?_ ?_
  · obtain ⟨x, y, z, hxy, hyz⟩ := systemB'_leftToRight_path
    exact ⟨x, y, z, TransGen.single hxy, TransGen.single hyz⟩
  · intro x y z
    rw [transGen_iff_of_no_path systemB'_pairsFirst_no_path,
      transGen_iff_of_no_path systemB'_pairsFirst_no_path]
    exact systemB'_pairsFirst_no_path x y z

/-- B' is not graph causal invariant from `AAAA`: its two complete runs left to right and in pairs
first have non-isomorphic causal graphs.
Settles: SingleElementRulesCausalInvariant (2) -/
theorem systemB'_not_graphCausalInvariant : ¬ systemB'.GraphCausalInvariant aaaa := fun h =>
  let ⟨f⟩ := h systemB'_leftToRight_complete systemB'_pairsFirst_complete
  systemB'_causalGraphs_not_iso.false f

/-- Left to right, the causal graph relates `e0` to `e1` and `e1` to `e2` but not `e0` to `e2`:
the direct dependency is not transitive, and the causal order is its closure.
Settles: CausalGraphDefinesPartialOrderInEventHorizons (2) -/
theorem systemB'_leftToRight_not_transitive :
    ¬ ∀ x y z, systemB'.causalGraph aaaa leftToRight x y →
      systemB'.causalGraph aaaa leftToRight y z → systemB'.causalGraph aaaa leftToRight x z := by
  intro h
  have h01 : systemB'.causalGraph aaaa leftToRight ⟨0, by decide⟩ ⟨1, by decide⟩ := by
    decide +kernel
  have h12 : systemB'.causalGraph aaaa leftToRight ⟨1, by decide⟩ ⟨2, by decide⟩ := by
    decide +kernel
  exact absurd (h _ _ _ h01 h12) (by decide +kernel)

/-! ## System B' from every string -/

/-- A step of B' turns one `AA` into `A`. -/
theorem systemB'_step_iff {s t : List Letter} :
    systemB'.Step s t ↔
      ∃ u v, s = u ++ Letter.A :: Letter.A :: v ∧ t = u ++ Letter.A :: v := by
  rw [step_iff_exists_split]
  constructor
  · rintro ⟨l, r, u, v, hm, rfl, rfl⟩
    simp only [systemB', List.mem_singleton, Prod.mk.injEq] at hm
    obtain ⟨rfl, rfl⟩ := hm
    exact ⟨u, v, by simp, by simp⟩
  · rintro ⟨u, v, rfl, rfl⟩
    exact ⟨[.A, .A], [.A], u, v, by simp [systemB'], by simp, by simp⟩

theorem systemB'_step_mk (u v : List Letter) :
    systemB'.Step (u ++ Letter.A :: Letter.A :: v) (u ++ Letter.A :: v) :=
  systemB'_step_iff.mpr ⟨u, v, rfl, rfl⟩

/-- Every step of B' shortens the string by one, so B' terminates from every string. -/
theorem systemB'_terminating : Terminating systemB'.Step :=
  systemB'.terminating_of_length_lt fun s t h => by
    obtain ⟨u, v, rfl, rfl⟩ := systemB'_step_iff.mp h
    simp only [List.length_append, List.length_cons]
    omega

/-- Two events of B' whose matches start `a` apart: at the same place they give the same string,
one apart (`AAA`) they give the same string too, two or more apart they commute. -/
theorem systemB'_join_of_overlap (u v₁ v₂ a : List Letter)
    (hs : Letter.A :: Letter.A :: v₁ = a ++ Letter.A :: Letter.A :: v₂) :
    Join (ReflTransGen systemB'.Step) (u ++ Letter.A :: v₁) (u ++ a ++ Letter.A :: v₂) := by
  rcases a with _ | ⟨x, _ | ⟨y, m⟩⟩
  · simp at hs
    subst hs
    simp only [List.append_nil]
    exact ⟨_, ReflTransGen.refl, ReflTransGen.refl⟩
  · simp at hs
    obtain ⟨rfl, rfl⟩ := hs
    simp only [List.append_assoc, List.singleton_append]
    exact ⟨_, ReflTransGen.refl, ReflTransGen.refl⟩
  · simp at hs
    obtain ⟨rfl, rfl, rfl⟩ := hs
    refine ⟨u ++ Letter.A :: (m ++ Letter.A :: v₂), ReflTransGen.single ?_,
      ReflTransGen.single ?_⟩
    · simpa using systemB'_step_mk (u ++ Letter.A :: m) v₂
    · simpa using systemB'_step_mk u (m ++ Letter.A :: v₂)

/-- B' resolves every branch pair from every string: total causal invariance in the branch-pair
reading (Technical Introduction 5.2). -/
theorem systemB'_totalBranchPairCausalInvariant : systemB'.TotalBranchPairCausalInvariant := by
  unfold TotalBranchPairCausalInvariant LocallyConfluent
  intro s t₁ t₂ h₁ h₂
  obtain ⟨u₁, v₁, rfl, rfl⟩ := systemB'_step_iff.mp h₁
  obtain ⟨u₂, v₂, hs, rfl⟩ := systemB'_step_iff.mp h₂
  rcases List.append_eq_append_iff.mp hs with ⟨a, rfl, h⟩ | ⟨c, rfl, h⟩
  · exact systemB'_join_of_overlap u₁ v₁ v₂ a h
  · obtain ⟨d, h1, h2⟩ := systemB'_join_of_overlap u₂ v₂ v₁ c h
    exact ⟨d, h2, h1⟩

/-- The critical pairs of B': its rule overlaps itself once, `AA` in `AAA`, and both sides give
`AA`. -/
theorem systemB'_criticalPairs :
    systemB'.criticalPairs = [([.A, .A], [.A, .A])] := by decide +kernel

/-- B' resolves every branch pair from every string, a second time, by the critical pair lemma: its
only critical pair has two equal sides, so it joins with no step. -/
theorem systemB'_totalBranchPairCausalInvariant_of_criticalPairs :
    systemB'.TotalBranchPairCausalInvariant :=
  systemB'.totalBranchPairCausalInvariant_of_check 0 (by decide +kernel)

/-- B' is confluent from every string, by Newman's lemma. -/
theorem systemB'_confluent : Confluent systemB'.Step :=
  newman systemB'_terminating systemB'_totalBranchPairCausalInvariant

/-- The headline. A one-rule string system that terminates and is confluent from `AAAA`, so
branch-pair causal invariant there, has two complete runs from `AAAA` whose causal graphs, and
whose causal orders, are not isomorphic. Wolfram, Technical Introduction 6.5: causal invariance
"establishes that a rule produces the same causal graph independent of the particular order in
which update events occurred"; false under the branch-pair reading of 5.5, and with confluence
(6.3) as well.
Settles: CausalInvarianceGivesUniqueCausalGraph (2), CausalInvarianceGivesSameCausalGraphsAcrossFrames (1) -/
theorem causalOrder_depends_on_updatingOrder :
    TerminatingFrom systemB'.Step aaaa ∧ ConfluentFrom systemB'.Step aaaa ∧
      systemB'.BranchPairCausalInvariant aaaa ∧
      systemB'.IsCompleteRun aaaa leftToRight ∧ systemB'.IsCompleteRun aaaa pairsFirst ∧
      IsEmpty (systemB'.causalGraph aaaa leftToRight ≃r systemB'.causalGraph aaaa pairsFirst) ∧
      IsEmpty (TransGen (systemB'.causalGraph aaaa leftToRight) ≃r
        TransGen (systemB'.causalGraph aaaa pairsFirst)) :=
  ⟨systemB'_terminatingFrom, systemB'_confluentFrom, systemB'_branchPairCausalInvariant,
    systemB'_leftToRight_complete, systemB'_pairsFirst_complete, systemB'_causalGraphs_not_iso,
    systemB'_causalOrders_not_iso⟩

/-- The headline under total causal invariance. B' terminates, is confluent and resolves every
branch pair from every string, yet from `AAAA` its two updating orders give non-isomorphic causal
graphs and non-isomorphic causal orders. This refutes the Technical Introduction 6.5, that causal
invariance "establishes that a rule produces the same causal graph independent of the particular
order in which update events occurred", even under total causal invariance (5.2), the strongest
branch-pair reading.
Settles: CausalInvarianceGivesUniqueCausalGraph (2), CausalInvarianceImpliesSpecialRelativityInWolframAnnouncement2020 (3) -/
theorem causalOrder_depends_on_updatingOrder_of_total :
    Terminating systemB'.Step ∧ Confluent systemB'.Step ∧
      systemB'.TotalBranchPairCausalInvariant ∧
      systemB'.IsCompleteRun aaaa leftToRight ∧ systemB'.IsCompleteRun aaaa pairsFirst ∧
      IsEmpty (systemB'.causalGraph aaaa leftToRight ≃r systemB'.causalGraph aaaa pairsFirst) ∧
      IsEmpty (TransGen (systemB'.causalGraph aaaa leftToRight) ≃r
        TransGen (systemB'.causalGraph aaaa pairsFirst)) :=
  ⟨systemB'_terminating, systemB'_confluent, systemB'_totalBranchPairCausalInvariant,
    systemB'_leftToRight_complete, systemB'_pairsFirst_complete, systemB'_causalGraphs_not_iso,
    systemB'_causalOrders_not_iso⟩

/-! ## System Four: local confluence without termination, as strings -/

/-- Every branch pair from `B` resolves: `(A, C)` at `A` through `C → B → A`, `(B, X)` at `X`
through `B → C → X`. -/
theorem systemFour_branchPairCausalInvariant : systemFour.BranchPairCausalInvariant [.B] :=
  systemFour.locallyConfluentFrom_of_check (L := [[.B], [.A], [.C], [.X]]) 2
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The critical pairs of System Four. Every rule turns one letter into one letter, so no two
left-hand sides overlap, and the critical pairs come only from two rules with the same left-hand
side: `B → A` and `B → C`, `C → B` and `C → X`. -/
theorem systemFour_criticalPairs :
    systemFour.criticalPairs = [([.A], [.C]), ([.C], [.A]), ([.B], [.X]), ([.X], [.B])] := by
  decide +kernel

/-- System Four resolves every branch pair from every string, by the critical pair lemma: `(A, C)`
joins at `A` through `C → B → A`, `(B, X)` at `X` through `B → C → X`, each within two steps. -/
theorem systemFour_totalBranchPairCausalInvariant : systemFour.TotalBranchPairCausalInvariant :=
  systemFour.totalBranchPairCausalInvariant_of_check 2 (by decide +kernel)

/-- `A` and `X` are distinct normal forms reachable from `B`. -/
theorem systemFour_not_confluentFrom : ¬ ConfluentFrom systemFour.Step [.B] := by
  intro h
  have hA : ReflTransGen systemFour.Step [.B] [.A] := ReflTransGen.single (by decide +kernel)
  have hX : ReflTransGen systemFour.Step [.B] [.X] :=
    ReflTransGen.head (show systemFour.Step [.B] [.C] by decide +kernel)
      (ReflTransGen.single (by decide +kernel))
  have nA := systemFour.normalForm_of_successors_eq_nil (s := [.A]) (by decide +kernel)
  have nX := systemFour.normalForm_of_successors_eq_nil (s := [.X]) (by decide +kernel)
  exact absurd (h.eq_of_normalForm hA hX nA nX) (by decide +kernel)

/-! ## The table, row by row -/

/-- Technical Introduction 6.5, that causal invariance "establishes that a rule produces the same
causal graph independent of the particular order in which update events occurred", under the
branch-pair reading of 5.5: false, even for a terminating system with one rule (system B'; system B
with three).
Settles: CausalInvarianceGivesUniqueCausalGraph (2), CausalInvarianceGivesSameCausalResults (2), CausalInvarianceUniqueCausalHistory (2), CausalInvarianceGivesGeneralCovarianceInGorardSingularities (2), CausalInvarianceGivesPathIndependentCausalGraph (2), CausalInvarianceGivesSameCausalGraphsAcrossFrames (1), MultiwayCausalGraphFactorsIntoIsomorphicCopies (2), MultiwayInvarianceImpliesCausalInvariance (2), SortingCausalGraphSameForEveryUpdateOrder (3), CausalInvarianceGivesGeneralCovariance (2), CausalInvarianceImpliesSpecialRelativityInWolframAnnouncement2020 (3) -/
theorem not_branchPair_imp_graphCausalInvariant :
    ¬ ∀ (S : StringSystem Letter) (s : List Letter), TerminatingFrom S.Step s →
      S.BranchPairCausalInvariant s → S.GraphCausalInvariant s :=
  fun h => systemB'_not_graphCausalInvariant
    (h _ _ systemB'_terminatingFrom systemB'_branchPairCausalInvariant)

/-- Technical Introduction 6.5 under total causal invariance (5.2): still false, with one rule
(system B' from every string).
Settles: CausalInvarianceGivesUniqueCausalGraph (2), CausalInvarianceGivesGeneralCovarianceInGorardSingularities (2), CausalInvarianceImpliesSpecialRelativityInWolframAnnouncement2020 (3) -/
theorem not_totalBranchPair_imp_graphCausalInvariant :
    ¬ ∀ (S : StringSystem Letter), Terminating S.Step → S.TotalBranchPairCausalInvariant →
      ∀ s, S.GraphCausalInvariant s :=
  fun h => systemB'_not_graphCausalInvariant
    (h _ systemB'_terminating systemB'_totalBranchPairCausalInvariant aaaa)

/-- Gorard (arXiv 2004.14810, pp. 9 and 12; arXiv 2011.12174, p. 22): "confluence is necessary for
causal invariance"; the Function Repository's CausalInvariantQ: causal invariance is "a sufficient
condition for confluence". Under the graph reading both say that causal invariance gives
confluence: false, even for a terminating system with one rule (system A'; system A with two).
Settles: ConfluenceNecessaryForCausalInvariance (1), ConfluenceNecessaryForCausalInvarianceInGorardCausalSets (1), ConfluenceNecessaryForCausalInvarianceInGorardCauchy (1), ConfluenceNecessaryForCausalInvarianceInZXI (1), CausalInvarianceSufficientForConfluence (1), CausalInvarianceDoesNotImplyConfluence (1), GlossaryConfluenceSimplifiedCausalInvariance (2), NonConfluenceViolatesCausalInvariance (1), DivergentPathsReconverge (2), CausalInvarianceVersusConfluence (2), CausalInvarianceGeneralizesConfluence (1), RelativityRequiresConfluence (1) -/
theorem not_graphCausalInvariant_imp_confluent :
    ¬ ∀ (S : StringSystem Letter) (s : List Letter), TerminatingFrom S.Step s →
      S.GraphCausalInvariant s → ConfluentFrom S.Step s :=
  fun h => systemA'_not_confluentFrom
    (h _ _ systemA'_terminatingFrom systemA'_graphCausalInvariant)

/-- The same claims under the branch-pair reading, without termination: false, since local
confluence does not give confluence. System Four resolves every branch pair from `B` and reaches
the two normal forms `A` and `X`; `not_locallyConfluent_imp_confluent` is the same fact for an
abstract relation.
Settles: ConfluenceNecessaryForCausalInvariance (2), ConfluenceNecessaryForCausalInvarianceInGorardCausalSets (2), ConfluenceNecessaryForCausalInvarianceInGorardCauchy (2), ConfluenceNecessaryForCausalInvarianceInZXI (2), CausalInvarianceSufficientForConfluence (2), CausalInvarianceImpliesBranchesMerge (3), StatesGraphPathsReconverge (1), CausalInvarianceIffCommonSuccessors (2), DivergentPathsReconverge (1), CausalInvarianceMicroscopicReversibility (2), CausalInvarianceBranchesEventuallyConverge (2), NonConfluenceViolatesCausalInvariance (2), SuperpositionBecomesSingleState (2), UniversalityFromCausalInvariance (2), ChurchRosserAndCausalInvariance (2) -/
theorem not_branchPair_imp_confluent :
    ¬ ∀ (S : StringSystem Letter) (s : List Letter), S.BranchPairCausalInvariant s →
      ConfluentFrom S.Step s :=
  fun h => systemFour_not_confluentFrom (h _ _ systemFour_branchPairCausalInvariant)

/-- The same claims under total causal invariance, without termination: still false. System Four
resolves every branch pair from every string, and is not confluent from `B`.
Settles: TotalCausalInvarianceIsConfluence (1) -/
theorem not_totalBranchPair_imp_confluent :
    ¬ ∀ (S : StringSystem Letter), S.TotalBranchPairCausalInvariant → Confluent S.Step :=
  fun h => systemFour_not_confluentFrom
    ((h _ systemFour_totalBranchPairCausalInvariant).confluentFrom _)

/-- The same claims under the branch-pair reading, with termination: true, by Newman's lemma.
Settles: ConfluenceNecessaryForCausalInvariance (2), ConfluenceNecessaryForCausalInvarianceInGorardCausalSets (2), ConfluenceNecessaryForCausalInvarianceInGorardCauchy (2), ConfluenceNecessaryForCausalInvarianceInZXI (2), CausalInvarianceSufficientForConfluence (2), NonConfluenceViolatesCausalInvariance (2), DivergentPathsReconverge (1), StatesGraphPathsReconverge (1), CausalInvarianceImpliesBranchesMerge (3) -/
theorem confluentFrom_of_branchPairCausalInvariant {σ : Type*} [DecidableEq σ]
    {S : StringSystem σ} {s : List σ} (ht : TerminatingFrom S.Step s)
    (h : S.BranchPairCausalInvariant s) : ConfluentFrom S.Step s :=
  newman_from ht h

/-- Technical Introduction 5.5: "if a rule is going to be totally causal invariant then there is a
certain core set of branch pairs that must resolve, and if all these resolve then the rule is
guaranteed to be totally causal invariant". True for string systems, as the critical pair lemma (6.4
says the same of hypergraphs, where it is open): `criticalPairs` lists finitely many critical pairs,
the overlaps and inclusions of the left-hand sides, and a string system resolves every branch pair
from every string exactly when each of them joins. System B' and System Four are decided this way
(`systemB'_totalBranchPairCausalInvariant_of_criticalPairs`,
`systemFour_totalBranchPairCausalInvariant`).
Settles: CriticalPairLemmaStrings (1), CriticalPairLemma (1) -/
theorem totalBranchPair_iff_criticalPairs_join {σ : Type*} [DecidableEq σ] (S : StringSystem σ) :
    S.TotalBranchPairCausalInvariant ↔
      ∀ p ∈ S.criticalPairs, Join (ReflTransGen S.Step) p.1 p.2 := by
  constructor
  · intro h p hp
    exact S.criticalPairsJoinable_of_totalBranchPairCausalInvariant h (S.mem_criticalPairs.mp hp)
  · intro h
    apply S.totalBranchPairCausalInvariant_of_criticalPairsJoinable
    unfold CriticalPairsJoinable
    intro b c hbc
    exact h (b, c) (S.mem_criticalPairs.mpr hbc)

/-- Gorard (arXiv 2011.12174, p. 22): "confluence is not sufficient for causal invariance". True
under the graph reading, even for a terminating system with one rule (system B'; system B with
three).
Settles: ConfluenceDoesNotImplyCausalInvariance (1), ConfluenceNotSufficientForCausalInvariance (1), ConfluenceNecessaryForCausalInvarianceInGorardCauchy (3), ConfluenceNecessaryForCausalInvarianceInZXI (3), ConfluenceNecessaryNotSufficientForCausalInvariance (3), GlossaryConfluenceSimplifiedCausalInvariance (1), CausalInvarianceVersusConfluence (2), CausalInvarianceGeneralizesConfluence (1), RelativityRequiresConfluence (1) -/
theorem not_confluent_imp_graphCausalInvariant :
    ¬ ∀ (S : StringSystem Letter) (s : List Letter), TerminatingFrom S.Step s →
      ConfluentFrom S.Step s → S.GraphCausalInvariant s :=
  fun h => systemB'_not_graphCausalInvariant (h _ _ systemB'_terminatingFrom systemB'_confluentFrom)

/-- The same claim under the branch-pair reading: false, confluence gives local confluence.
Settles: ConfluenceNotSufficientForCausalInvariance (2), CausalInvarianceGeneralizesConfluence (2) -/
theorem branchPairCausalInvariant_of_confluentFrom {σ : Type*} [DecidableEq σ]
    {S : StringSystem σ} {s : List σ} (h : ConfluentFrom S.Step s) :
    S.BranchPairCausalInvariant s :=
  h.locallyConfluentFrom

/-- Gorard, Some Quantum Mechanical Properties of the Wolfram Model (Complex Systems 29(2), 2020),
preprint p. 12: in a terminating system, branch-pair convergence is necessary and sufficient for
causal invariance. Under the graph reading, false both ways: system A' is graph causal invariant
without resolving its branch pairs, system B' resolves them without being graph causal
invariant.
Settles: TerminatingBranchPairConvergenceIffCausalInvariance (1), BranchPairConvergenceNecessaryForCausalInvariance (1), CausalInvarianceImpliesBranchesMerge (1), CausalInvarianceIffBranchPairsResolve (2) -/
theorem not_graphCausalInvariant_iff_branchPair :
    (¬ ∀ (S : StringSystem Letter) (s : List Letter), TerminatingFrom S.Step s →
      S.GraphCausalInvariant s → S.BranchPairCausalInvariant s) ∧
    (¬ ∀ (S : StringSystem Letter) (s : List Letter), TerminatingFrom S.Step s →
      S.BranchPairCausalInvariant s → S.GraphCausalInvariant s) :=
  ⟨fun h => systemA'_not_branchPairCausalInvariant
      (h _ _ systemA'_terminatingFrom systemA'_graphCausalInvariant),
    not_branchPair_imp_graphCausalInvariant⟩

/-- wolframphysics.org glossary, Causal Invariance: in a terminating system, causal invariance
makes the answer the same whatever path is taken. Under the graph reading, false: system A' is
terminating and graph causal invariant, and reaches the two normal forms `BA` and `AB`.
Settles: CausalInvarianceTerminatingUniqueAnswer (1), TerminatingCausalInvariantUniqueOutcome (1), TerminatingCausalInvarianceGivesUniqueNormalForm (2), CausalInvarianceMakesFinalResultOrderIndependent (1), TerminationGivesCanonicalForm (2), SortingRuleUniqueFinalResult (3), ChurchRosserAndCausalInvariance (3) -/
theorem not_graphCausalInvariant_unique_normalForm :
    ¬ ∀ (S : StringSystem Letter) (s b c : List Letter), TerminatingFrom S.Step s →
      S.GraphCausalInvariant s → ReflTransGen S.Step s b → ReflTransGen S.Step s c →
      NormalForm S.Step b → NormalForm S.Step c → b = c := fun h =>
  absurd (h systemA' [.A, .A, .A] [.B, .A] [.A, .B] systemA'_terminatingFrom
      systemA'_graphCausalInvariant (ReflTransGen.single (by decide +kernel))
      (ReflTransGen.single (by decide +kernel))
      (systemA'.normalForm_of_successors_eq_nil (by decide +kernel))
      (systemA'.normalForm_of_successors_eq_nil (by decide +kernel)))
    (by decide +kernel)

/-- The same claim under the branch-pair reading: true, by Newman's lemma.
Settles: CausalInvarianceTerminatingUniqueAnswer (2), TerminatingCausalInvariantUniqueOutcome (2), TerminatingCausalInvarianceGivesUniqueNormalForm (1), CausalInvarianceMakesFinalResultOrderIndependent (2), SortingRuleUniqueFinalResult (2) -/
theorem eq_of_normalForm_of_branchPairCausalInvariant {σ : Type*} [DecidableEq σ]
    {S : StringSystem σ} {s b c : List σ} (ht : TerminatingFrom S.Step s)
    (h : S.BranchPairCausalInvariant s) (hb : ReflTransGen S.Step s b)
    (hc : ReflTransGen S.Step s c) (nb : NormalForm S.Step b) (nc : NormalForm S.Step c) :
    b = c :=
  eq_of_normalForm_of_terminatingFrom ht h hb hc nb nc

/-- wolframphysics.org glossary, Causal Invariance: "every branch must eventually merge". Under the
graph reading, false, even for a terminating system with one rule: in system A' the branches
`BA` and `AB` never merge.
Settles: StatesGraphPathsReconverge (2), DivergentPathsReconverge (2), CausalInvarianceIffCommonSuccessors (3), SuperpositionBecomesSingleState (3), CausalInvarianceBranchesEventuallyConverge (1), CausalInvarianceImpliesBranchesMergeInHomotopyTypes (1) -/
theorem not_graphCausalInvariant_branches_merge :
    ¬ ∀ (S : StringSystem Letter) (s b c : List Letter), TerminatingFrom S.Step s →
      S.GraphCausalInvariant s → ReflTransGen S.Step s b → ReflTransGen S.Step s c →
      Join (ReflTransGen S.Step) b c :=
  fun h => systemA'_not_confluentFrom fun _ _ _ hsa hab hac =>
    h _ _ _ _ systemA'_terminatingFrom systemA'_graphCausalInvariant (hsa.trans hab)
      (hsa.trans hac)

/-- The same claim under the branch-pair reading: true of every two branches once the system
terminates, by Newman's lemma.
Settles: StatesGraphPathsReconverge (1), DivergentPathsReconverge (1), CausalInvarianceImpliesBranchesMerge (3), CausalInvarianceBranchesEventuallyConverge (2), CausalInvarianceMicroscopicReversibility (2), SuperpositionBecomesSingleState (2), UniversalityFromCausalInvariance (2) -/
theorem branches_merge_of_branchPairCausalInvariant {σ : Type*} [DecidableEq σ]
    {S : StringSystem σ} {s b c : List σ} (ht : TerminatingFrom S.Step s)
    (h : S.BranchPairCausalInvariant s) (hb : ReflTransGen S.Step s b)
    (hc : ReflTransGen S.Step s c) : Join (ReflTransGen S.Step) b c :=
  newman_from ht h ReflTransGen.refl hb hc

end WolframPhysics
