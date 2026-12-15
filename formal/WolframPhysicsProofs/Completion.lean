import WolframPhysicsProofs.Refutations

/-!
# Completion: confluence gained, graph causal invariance lost

A completion adds rules that make an unresolved branch pair resolve. The sources present it as a
way to reach causal invariance: the wolframphysics.org glossary, Completion, "Some multiway systems
can be made causal invariant by adding a finite number of completions"; the Technical Introduction
5.20, "If a particular multiway graph terminates after a finite number of steps, then it is always
possible to add enough completion rules to the system to ensure causal invariance"; Gorard, Some
Quantum Mechanical Properties of the Wolfram Model (preprint pp. 13 and 15), with a completion that
adds both `x → y` and `y → x` for an unresolved critical pair `(x, y)`.

Under the graph reading a completion can destroy causal invariance. System A (`A → B`, `A → C`) is
graph causal invariant from `A`; completed by `B → C` it is confluent, and its complete runs `A → C`
and `A → B → C` have one and two events. System A' (`AA → B`) is graph causal invariant from `AAA`;
completed by `BA → AB` it is confluent, and its complete runs `AAA → AB` and `AAA → BA → AB` have
one and two events, so their causal graphs differ even with the rule of each event as a label.

Under the branch-pair reading the symmetric completion need not give confluence. From `A → B`,
`A → C`, `B → X`, `C → Y`, which terminates, adding `B → C` and `C → B` resolves every branch pair
from every string, yet `A` still reaches the two normal forms `X` and `Y`.
-/

namespace WolframPhysics

open Relation StringSystem

/-! ## System A completed -/

/-- System A completed by `B → C`: rules `A → B`, `A → C` and `B → C`. -/
def systemACompleted : StringSystem Letter := ⟨[([.A], [.B]), ([.A], [.C]), ([.B], [.C])]⟩

theorem systemACompleted_terminatingFrom : TerminatingFrom systemACompleted.Step [.A] :=
  systemACompleted.terminatingFrom_of_terminatesWithin (n := 2) (by decide +kernel)

/-- Every branch pair from `A` resolves at `C`. -/
theorem systemACompleted_branchPairCausalInvariant :
    systemACompleted.BranchPairCausalInvariant [.A] :=
  systemACompleted.locallyConfluentFrom_of_check (L := [[.A], [.B], [.C]]) 1
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem systemACompleted_confluentFrom : ConfluentFrom systemACompleted.Step [.A] :=
  newman_from systemACompleted_terminatingFrom systemACompleted_branchPairCausalInvariant

/-- The complete run `A → C` has one event, the run `A → B → C` two. -/
theorem systemACompleted_not_graphCausalInvariant :
    ¬ systemACompleted.GraphCausalInvariant [.A] :=
  systemACompleted.not_graphCausalInvariant_of_length_ne (es₁ := [(1, 0)])
    (es₂ := [(0, 0), (2, 0)]) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- Completing System A by `B → C` makes it confluent and destroys its graph causal invariance.
Glossary, Completion: "Some multiway systems can be made causal invariant by adding a finite number
of completions"; under the graph reading a completion does not preserve causal invariance. Witness:
System A completed by `B → C`.
Settles: CompletionsCanMakeCausalInvariant (2), TerminatingMultiwayAlwaysCompletable (4) -/
theorem systemA_completion_not_graphCausalInvariant :
    systemA.GraphCausalInvariant [.A] ∧ ¬ ConfluentFrom systemA.Step [.A] ∧
      ConfluentFrom systemACompleted.Step [.A] ∧ ¬ systemACompleted.GraphCausalInvariant [.A] :=
  ⟨systemA_graphCausalInvariant, systemA_not_confluentFrom, systemACompleted_confluentFrom,
    systemACompleted_not_graphCausalInvariant⟩

/-! ## System A' completed -/

/-- System A' completed by `BA → AB`: rules `AA → B` and `BA → AB`. -/
def systemA'Completed : StringSystem Letter := ⟨[([.A, .A], [.B]), ([.B, .A], [.A, .B])]⟩

theorem systemA'Completed_terminatingFrom :
    TerminatingFrom systemA'Completed.Step [.A, .A, .A] :=
  systemA'Completed.terminatingFrom_of_terminatesWithin (n := 2) (by decide +kernel)

/-- Every branch pair from `AAA` resolves at `AB`. -/
theorem systemA'Completed_branchPairCausalInvariant :
    systemA'Completed.BranchPairCausalInvariant [.A, .A, .A] :=
  systemA'Completed.locallyConfluentFrom_of_check (L := [[.A, .A, .A], [.B, .A], [.A, .B]]) 1
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem systemA'Completed_confluentFrom : ConfluentFrom systemA'Completed.Step [.A, .A, .A] :=
  newman_from systemA'Completed_terminatingFrom systemA'Completed_branchPairCausalInvariant

/-- The complete run `AAA → AB` has one event, the run `AAA → BA → AB` two. -/
theorem systemA'Completed_not_graphCausalInvariant :
    ¬ systemA'Completed.GraphCausalInvariant [.A, .A, .A] :=
  systemA'Completed.not_graphCausalInvariant_of_length_ne (es₁ := [(0, 1)])
    (es₂ := [(0, 0), (1, 0)]) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- Completing System A' by `BA → AB` makes it confluent from `AAA` and destroys its graph causal
invariance there: the complete runs `AAA → AB` and `AAA → BA → AB` have one and two events, so their
causal graphs differ even when each event is labeled by its rule. Witness: System A' completed by
`BA → AB`, with one rule more than A' and the same refutation as System A completed.
Settles: CompletionsCanMakeCausalInvariant (2), TerminatingMultiwayAlwaysCompletable (4) -/
theorem systemA'_completion_not_graphCausalInvariant :
    systemA'.GraphCausalInvariant [.A, .A, .A] ∧ ¬ ConfluentFrom systemA'.Step [.A, .A, .A] ∧
      ConfluentFrom systemA'Completed.Step [.A, .A, .A] ∧
      ¬ systemA'Completed.GraphCausalInvariant [.A, .A, .A] :=
  ⟨systemA'_graphCausalInvariant, systemA'_not_confluentFrom, systemA'Completed_confluentFrom,
    systemA'Completed_not_graphCausalInvariant⟩

/-! ## The symmetric completion -/

/-- The system the symmetric completion starts from: rules `A → B`, `A → C`, `B → X` and `C → Y`. -/
def symBase : StringSystem Letter := ⟨[([.A], [.B]), ([.A], [.C]), ([.B], [.X]), ([.C], [.Y])]⟩

/-- `symBase` completed symmetrically for its one critical pair `(B, C)`: `B → C` and `C → B`
added. -/
def symCompletion : StringSystem Letter :=
  ⟨[([.A], [.B]), ([.A], [.C]), ([.B], [.X]), ([.C], [.Y]), ([.B], [.C]), ([.C], [.B])]⟩

theorem symBase_terminatingFrom : TerminatingFrom symBase.Step [.A] :=
  symBase.terminatingFrom_of_terminatesWithin (n := 2) (by decide +kernel)

/-- The critical pairs of `symBase`: only `(B, C)` and `(C, B)`, from `A`. -/
theorem symBase_criticalPairs : symBase.criticalPairs = [([.B], [.C]), ([.C], [.B])] := by
  decide +kernel

/-- `A` reaches the two normal forms `X` and `Y`. -/
theorem symBase_not_confluentFrom : ¬ ConfluentFrom symBase.Step [.A] := by
  intro h
  have hX : ReflTransGen symBase.Step [.A] [.X] :=
    ReflTransGen.head (show symBase.Step [.A] [.B] by decide +kernel)
      (ReflTransGen.single (by decide +kernel))
  have hY : ReflTransGen symBase.Step [.A] [.Y] :=
    ReflTransGen.head (show symBase.Step [.A] [.C] by decide +kernel)
      (ReflTransGen.single (by decide +kernel))
  have nX := symBase.normalForm_of_successors_eq_nil (s := [.X]) (by decide +kernel)
  have nY := symBase.normalForm_of_successors_eq_nil (s := [.Y]) (by decide +kernel)
  exact absurd (h.eq_of_normalForm hX hY nX nY) (by decide +kernel)

/-- The symmetric completion resolves every branch pair from every string: its critical pairs
`(B, C)`, `(X, C)` and `(Y, B)` and their mirrors each join within two steps. -/
theorem symCompletion_totalBranchPairCausalInvariant :
    symCompletion.TotalBranchPairCausalInvariant :=
  symCompletion.totalBranchPairCausalInvariant_of_check 2 (by decide +kernel)

/-- `A` still reaches the two normal forms `X` and `Y`. -/
theorem symCompletion_not_confluentFrom : ¬ ConfluentFrom symCompletion.Step [.A] := by
  intro h
  have hX : ReflTransGen symCompletion.Step [.A] [.X] :=
    ReflTransGen.head (show symCompletion.Step [.A] [.B] by decide +kernel)
      (ReflTransGen.single (by decide +kernel))
  have hY : ReflTransGen symCompletion.Step [.A] [.Y] :=
    ReflTransGen.head (show symCompletion.Step [.A] [.C] by decide +kernel)
      (ReflTransGen.single (by decide +kernel))
  have nX := symCompletion.normalForm_of_successors_eq_nil (s := [.X]) (by decide +kernel)
  have nY := symCompletion.normalForm_of_successors_eq_nil (s := [.Y]) (by decide +kernel)
  exact absurd (h.eq_of_normalForm hX hY nX nY) (by decide +kernel)

/-- The symmetric completion does not give confluence. Gorard, Some Quantum Mechanical Properties of
the Wolfram Model (preprint p. 15): the completion starts "from some multiway system that is
terminating [...] but whose evolution is not causal invariant" and produces one "which is
nevertheless causal invariant"; and p. 13, the critical pair lemma and Newman's lemma guarantee a
confluent result. `symBase` terminates from `A` and is not confluent there; adding `B → C` and
`C → B` for its one critical pair resolves every branch pair from every string, and `A` still
reaches the two normal forms `X` and `Y`. Witness: `symCompletion`.
Settles: MultiwayCompletionYieldsCausalInvariance (1), KnuthBendixCorrectnessGuarantee (3) -/
theorem symmetricCompletion_not_confluent :
    TerminatingFrom symBase.Step [.A] ∧ ¬ ConfluentFrom symBase.Step [.A] ∧
      symCompletion.TotalBranchPairCausalInvariant ∧ ¬ ConfluentFrom symCompletion.Step [.A] :=
  ⟨symBase_terminatingFrom, symBase_not_confluentFrom, symCompletion_totalBranchPairCausalInvariant,
    symCompletion_not_confluentFrom⟩

end WolframPhysics
