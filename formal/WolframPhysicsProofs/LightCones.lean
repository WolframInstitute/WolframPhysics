import WolframPhysicsProofs.Rewriting

/-!
# Chronological and causal futures in a causal graph

Gorard (arXiv 2004.14810, p. 18, equations 33 and 34) carries over to causal graphs "standard
algebraic properties of the chronological and causal future and past", among them that the
chronological future is idempotent, `I⁺(I⁺(S)) = I⁺(S)`. In a Lorentzian manifold this holds
because `I⁺(S)` is open. In a causal graph, with `I⁺(S)` the events a path of one or more edges
leads to from `S` and `J⁺(S)` those a path of zero or more edges leads to, it fails on a single
edge: `I⁺({x}) = {y}` for the edge `x → y`, and `I⁺({y})` is empty. The causal future is
idempotent, and contains the chronological future.

Sets of events are predicates here.
-/

namespace WolframPhysics

open Relation

variable {α : Type*}

/-- The chronological future `I⁺(S)` of a set of events `S` in a causal graph `r`: the events a path
of one or more edges leads to from an event of `S`. -/
def chronologicalFuture (r : α → α → Prop) (S : α → Prop) (y : α) : Prop :=
  ∃ x, S x ∧ TransGen r x y

/-- The causal future `J⁺(S)`: the events a path of zero or more edges leads to from an event of
`S`. -/
def causalFuture (r : α → α → Prop) (S : α → Prop) (y : α) : Prop :=
  ∃ x, S x ∧ ReflTransGen r x y

/-- The causal graph with one edge, `false → true`. -/
def singleEdge (a b : Bool) : Prop :=
  a = false ∧ b = true

/-- Every path of the single edge goes from `false` to `true`. -/
theorem singleEdge_transGen {a b : Bool} (h : TransGen singleEdge a b) : a = false ∧ b = true := by
  induction h with
  | single h => exact h
  | tail _ hbc ih => exact ⟨ih.1, hbc.2⟩

/-- The chronological future is not idempotent in a causal graph: on the single edge
`false → true`, `I⁺({false}) = {true}` but `I⁺(I⁺({false})) = I⁺({true})` is empty. Gorard (arXiv
2004.14810, p. 18, equation 33) states `I⁺(S) = I⁺(I⁺(S))` among the "standard algebraic properties
of the chronological and causal future and past" of a causal graph. Witness: the single edge.
Settles: ChronologicalFutureIdempotentDiscrete (1) -/
theorem chronologicalFuture_not_idempotent :
    chronologicalFuture singleEdge (chronologicalFuture singleEdge (· = false)) ≠
      chronologicalFuture singleEdge (· = false) := by
  intro h
  have ht : chronologicalFuture singleEdge (· = false) true :=
    ⟨false, rfl, TransGen.single ⟨rfl, rfl⟩⟩
  rw [← h] at ht
  obtain ⟨x, ⟨y, -, hyx⟩, hxt⟩ := ht
  have h1 : x = true := (singleEdge_transGen hyx).2
  have h2 : x = false := (singleEdge_transGen hxt).1
  rw [h1] at h2
  cases h2

/-- The causal future is idempotent, `J⁺(J⁺(S)) = J⁺(S)`, unlike the chronological future.
Settles: ChronologicalFutureIdempotentDiscrete (2) -/
theorem causalFuture_idempotent (r : α → α → Prop) (S : α → Prop) :
    causalFuture r (causalFuture r S) = causalFuture r S := by
  funext y
  apply propext
  constructor
  · rintro ⟨x, ⟨w, hw, hwx⟩, hxy⟩
    exact ⟨w, hw, hwx.trans hxy⟩
  · rintro ⟨x, hx, hxy⟩
    exact ⟨y, ⟨x, hx, hxy⟩, ReflTransGen.refl⟩

/-- The chronological future lies in the causal future.
Settles: ChronologicalFutureIdempotentDiscrete (3) -/
theorem chronologicalFuture_le_causalFuture (r : α → α → Prop) (S : α → Prop) (y : α)
    (h : chronologicalFuture r S y) : causalFuture r S y := by
  obtain ⟨x, hx, hxy⟩ := h
  exact ⟨x, hx, hxy.to_reflTransGen⟩

end WolframPhysics
