import WolframPhysicsProofs.Rewriting
import WolframPhysicsProofs.StringRewriting
import WolframPhysicsProofs.CriticalPairs
import WolframPhysicsProofs.CausalSets
import WolframPhysicsProofs.Refutations
import WolframPhysicsProofs.HasseDiagrams
import WolframPhysicsProofs.LightCones
import WolframPhysicsProofs.Completion
import WolframPhysicsProofs.CompletionTheory
import WolframPhysicsProofs.EffectiveCausalInvariance
import WolframPhysicsProofs.RuleSpace
import WolframPhysicsProofs.BinaryOperations
import WolframPhysicsProofs.ZXCalculus
import WolframPhysicsProofs.CanonicalCommutation
import WolframPhysicsProofs.LorentzLattice
import WolframPhysicsProofs.NonOverlap
import WolframPhysicsProofs.UpdateOrders

/-!
# WolframPhysicsProofs

The formal statements of WolframPhysics, on Mathlib: abstract rewriting and Newman's lemma, string
rewriting with runs and causal graphs, the two readings of causal invariance, the critical pair
lemma, causal sets, and the claims of `docs/notes/CausalInvariance.md` proved or refuted. Then
claims of the catalog `docs/research/wpp-formal-claims.md`, one module per subject: causal graphs
against Hasse diagrams, chronological and causal futures, completion, classes and spaces of rules,
the systems of binary operations, the completion rule (103) of ZX I, the canonical commutation
relation in finite dimension, and Lorentz transformations of the integer lattice. Then the positive
theorem of causal invariance, reachable non-overlap and orthogonality giving isomorphic causal
graphs of complete runs, and orders of updates: deletions, infinite runs and fairness.
-/
