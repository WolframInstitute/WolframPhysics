import WolframPhysicsProofs.CausalSets
import WolframPhysicsProofs.Refutations

/-!
# The causal graph is neither the causal order nor its Hasse diagram

The causal graph of a run relates two events when the later consumes a symbol the earlier
produced (`StringSystem.causalGraph`). Its reflexive-transitive closure is the causal order
(`StringSystem.causalOrder`), and the order's covering relation is its Hasse diagram. The sources
identify the causal graph with one or the other: Wolfram, Technical Introduction 5.14, "The actual
graph is essentially the Hasse diagram of the poset"; Gorard (arXiv 2011.12174, p. 31), "links
correspond exactly to the directed edges in the corresponding Hasse diagram for the causal set, and
are therefore directly analogous to directed edges in a causal network".

Neither holds. System B' reduced left to right gives the chain `e0 → e1 → e2`, which is not
transitive (`systemB'_leftToRight_not_transitive`), so the causal graph is not the order. System
Triangle, rules `X → AB`, `A → C` and `CB → Y` from `X`, has the one run `X, AB, CB, Y`: its last
event consumes the `C` the second made and the `B` the first made, so its causal graph has the edges
`e0 → e1`, `e1 → e2` and `e0 → e2`, and `e0 → e2` is not a covering pair, since `e0 < e1 < e2`. So
the causal graph is not the Hasse diagram either; it lies between the two.
-/

namespace WolframPhysics

open Relation StringSystem

/-- System Triangle: rules `X → AB`, `A → C` and `CB → Y`. -/
def systemTriangle : StringSystem Letter := ⟨[([.X], [.A, .B]), ([.A], [.C]), ([.C, .B], [.Y])]⟩

/-- The run `X → AB → CB → Y` of System Triangle. -/
def triangleRun : List Event := [(0, 0), (1, 0), (2, 0)]

theorem systemTriangle_triangleRun_complete : systemTriangle.IsCompleteRun [.X] triangleRun := by
  decide +kernel

/-- The causal graph of the run has the three edges `e0 → e1`, `e1 → e2` and `e0 → e2`. -/
theorem systemTriangle_edges :
    systemTriangle.causalGraph [.X] triangleRun ⟨0, by decide⟩ ⟨1, by decide⟩ ∧
      systemTriangle.causalGraph [.X] triangleRun ⟨1, by decide⟩ ⟨2, by decide⟩ ∧
      systemTriangle.causalGraph [.X] triangleRun ⟨0, by decide⟩ ⟨2, by decide⟩ := by
  decide +kernel

/-- The edge `e0 → e2` of Triangle's causal graph is not a covering pair of its causal order, since
`e0 < e1 < e2`: the causal graph is not transitively reduced. Wolfram, Technical Introduction 5.14:
"The actual graph is essentially the Hasse diagram of the poset"; Gorard (arXiv 2011.12174, p. 31):
links, the covering pairs, "are therefore directly analogous to directed edges in a causal
network". Witness: System Triangle.
Settles: CausalGraphIsHasseDiagram (1), LinksAreHasseEdges (2) -/
theorem systemTriangle_not_covBy :
    ¬ @CovBy (Fin triangleRun.length)
      (@Preorder.toLT _ (systemTriangle.causalOrder [.X] triangleRun).toPreorder)
      ⟨0, by decide⟩ ⟨2, by decide⟩ := by
  obtain ⟨h01, h12, -⟩ := systemTriangle_edges
  have lt01 : @LT.lt (Fin triangleRun.length)
      (@Preorder.toLT _ (systemTriangle.causalOrder [.X] triangleRun).toPreorder)
      ⟨0, by decide⟩ ⟨1, by decide⟩ :=
    And.intro (ReflTransGen.single h01) fun h10 =>
      absurd (systemTriangle.reflTransGen_causalGraph_le h10) (by decide)
  have lt12 : @LT.lt (Fin triangleRun.length)
      (@Preorder.toLT _ (systemTriangle.causalOrder [.X] triangleRun).toPreorder)
      ⟨1, by decide⟩ ⟨2, by decide⟩ :=
    And.intro (ReflTransGen.single h12) fun h21 =>
      absurd (systemTriangle.reflTransGen_causalGraph_le h21) (by decide)
  intro hc
  exact hc.2 lt01 lt12

/-- The claim that every edge of a causal graph is a covering pair of the causal order, for every
string system and every complete run: false, by System Triangle.
Settles: CausalGraphIsHasseDiagram (1), LinksAreHasseEdges (2) -/
theorem not_causalGraph_imp_covBy :
    ¬ ∀ (S : StringSystem Letter) (s : List Letter) (es : List Event), S.IsCompleteRun s es →
      ∀ i j, S.causalGraph s es i j →
        @CovBy (Fin es.length) (@Preorder.toLT _ (S.causalOrder s es).toPreorder) i j :=
  fun h => systemTriangle_not_covBy
    (h _ _ _ systemTriangle_triangleRun_complete _ _ systemTriangle_edges.2.2)

/-- In B' reduced left to right, `e0` and `e2` have no edge between them, yet `e0` precedes `e2` in
the causal order. Gorard (arXiv 2011.12174, p. 7): "All other pairs of updating events that are not
connected by directed edges in the causal network (and which therefore form antichains in the
associated causal partial order) may be considered to be spacelike-separated"; two events with no
edge can be causally related. Witness: System B' reduced left to right.
Settles: NonAdjacentEventsFormAntichains (1) -/
theorem systemB'_leftToRight_precedes_without_edge :
    ¬ systemB'.causalGraph aaaa leftToRight ⟨0, by decide⟩ ⟨2, by decide⟩ ∧
      ReflTransGen (systemB'.causalGraph aaaa leftToRight) ⟨0, by decide⟩ ⟨2, by decide⟩ := by
  have h01 : systemB'.causalGraph aaaa leftToRight ⟨0, by decide⟩ ⟨1, by decide⟩ := by
    decide +kernel
  have h12 : systemB'.causalGraph aaaa leftToRight ⟨1, by decide⟩ ⟨2, by decide⟩ := by
    decide +kernel
  exact ⟨by decide +kernel, ReflTransGen.head h01 (ReflTransGen.single h12)⟩

/-- The causal graph is neither the causal order nor its Hasse diagram. wolframphysics.org
glossary, Partial Ordering: "The causal graph represents the partial order relations between such
events." B' reduced left to right gives a causal graph that is not transitive, so not an order;
Triangle gives one with an edge that is not a covering pair, so not the Hasse diagram.
Settles: CausalGraphRepresentsPartialOrder (2) -/
theorem causalGraph_neither_order_nor_hasseDiagram :
    (¬ ∀ x y z, systemB'.causalGraph aaaa leftToRight x y →
      systemB'.causalGraph aaaa leftToRight y z → systemB'.causalGraph aaaa leftToRight x z) ∧
    systemTriangle.causalGraph [.X] triangleRun ⟨0, by decide⟩ ⟨2, by decide⟩ ∧
    ¬ @CovBy (Fin triangleRun.length)
      (@Preorder.toLT _ (systemTriangle.causalOrder [.X] triangleRun).toPreorder)
      ⟨0, by decide⟩ ⟨2, by decide⟩ :=
  ⟨systemB'_leftToRight_not_transitive, systemTriangle_edges.2.2, systemTriangle_not_covBy⟩

end WolframPhysics
