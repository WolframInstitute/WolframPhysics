import WolframPhysicsProofs.StringRewriting
import Mathlib.Order.Interval.Finset.Basic

/-!
# Causal sets and transitive reduction

A causal set is a locally finite partial order (Bombelli, Lee, Meyer and Sorkin, Space-time as a
causal set, Phys. Rev. Lett. 59, 1987). Its transitive reduction is the covering relation `CovBy`,
its Hasse diagram.

Gorard (arXiv 2011.12174, pp. 8 and 10) says that the transitive reduction of a causal network is
exactly a causal set. The reduction is not an order: in any chain `a ⋖ b ⋖ c` it relates `a` to `b`
and `b` to `c` but not `a` to `c`. What holds is that a locally finite order is recovered from its
reduction as the reflexive-transitive closure, so the reduction determines the causal set without
being it.

The causal order of a run of a string system is the reflexive-transitive closure of its causal
graph. The causal graph points forward in the run (`StringSystem.causalGraph_lt`), so the closure
is antisymmetric and `StringSystem.causalOrder` is a partial order on the events; the run is
finite, so the order is locally finite and the statements above apply to it.
-/

namespace WolframPhysics

open Relation

variable {α : Type*}

/-- In a chain `a ⋖ b ⋖ c`, `a` is not covered by `c`. -/
theorem not_covBy_of_covBy_covBy [Preorder α] {a b c : α} (hab : a ⋖ b) (hbc : b ⋖ c) :
    ¬ a ⋖ c :=
  fun hac => hac.2 hab.1 hbc.1

/-- The covering relation of a three-element chain is not transitive, so the transitive reduction
of a causal set is not itself an order.
Settles: TransitiveReductionIsCausalSet (1), TransitivityFromTransitiveReduction (1) -/
theorem covBy_not_transitive : ¬ ∀ a b c : ℕ, a ⋖ b → b ⋖ c → a ⋖ c := fun h =>
  have h01 : (0 : ℕ) ⋖ 1 := ⟨by decide, fun c h1 h2 => by omega⟩
  have h12 : (1 : ℕ) ⋖ 2 := ⟨by decide, fun c h1 h2 => by omega⟩
  not_covBy_of_covBy_covBy h01 h12 (h 0 1 2 h01 h12)

/-- A causal set is recovered from its transitive reduction: in a locally finite partial order,
`a ≤ b` exactly when a chain of covers leads from `a` to `b`. -/
theorem le_iff_reflTransGen_covBy' [PartialOrder α] [LocallyFiniteOrder α] {a b : α} :
    a ≤ b ↔ ReflTransGen (· ⋖ ·) a b :=
  le_iff_reflTransGen_covBy

/-- Two locally finite partial orders with the same covering relation are the same order. -/
theorem le_iff_of_covBy_iff {o₁ o₂ : PartialOrder α}
    (l₁ : @LocallyFiniteOrder α (@PartialOrder.toPreorder α o₁))
    (l₂ : @LocallyFiniteOrder α (@PartialOrder.toPreorder α o₂))
    (h : ∀ a b, @CovBy α (@Preorder.toLT α (@PartialOrder.toPreorder α o₁)) a b ↔
      @CovBy α (@Preorder.toLT α (@PartialOrder.toPreorder α o₂)) a b) (a b : α) :
    o₁.le a b ↔ o₂.le a b := by
  refine (@le_iff_reflTransGen_covBy α o₁ l₁ a b).trans
    (Iff.trans ?_ (@le_iff_reflTransGen_covBy α o₂ l₂ a b).symm)
  simp only [h]

namespace StringSystem

variable {σ : Type*} [DecidableEq σ] (S : StringSystem σ)

/-- The causal order of a run: the reflexive-transitive closure of its causal graph, a partial
order on its events. A definition, not an instance, since `Fin` has its own order. -/
@[instance_reducible]
def causalOrder (s : List σ) (es : List Event) : PartialOrder (Fin es.length) where
  le := ReflTransGen (S.causalGraph s es)
  lt a b := ReflTransGen (S.causalGraph s es) a b ∧ ¬ ReflTransGen (S.causalGraph s es) b a
  le_refl _ := ReflTransGen.refl
  le_trans _ _ _ := ReflTransGen.trans
  le_antisymm _ _ := S.reflTransGen_causalGraph_antisymm

/-- The causal order of a run is recovered from its covering relation, its transitive reduction:
`le_iff_reflTransGen_covBy` applied to `causalOrder`, made locally finite by finiteness.
Settles: TransitiveReductionIsCausalSet (3), TransitiveReductionIsHasseDiagram (1), TransitiveReductionIsHasseDiagramInGorardCauchy (1), CausalGraphHasseDiagram (1), TransitiveReductionIsHasseDiagramInHomotopyTypes (1) -/
theorem causalOrder_le_iff_reflTransGen_covBy (s : List σ) (es : List Event)
    (a b : Fin es.length) :
    (S.causalOrder s es).le a b ↔
      ReflTransGen (fun x y => @CovBy _ (@Preorder.toLT _ (S.causalOrder s es).toPreorder) x y)
        a b :=
  @le_iff_reflTransGen_covBy (Fin es.length) (S.causalOrder s es)
    (@Fintype.toLocallyFiniteOrder _ (S.causalOrder s es).toPreorder _ (Classical.decRel _)
      (Classical.decRel _)) a b

end StringSystem

end WolframPhysics
