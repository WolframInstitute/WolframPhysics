---
Template: Symbol
Name: StringRewritingCausalGraph
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingCausalGraph
Keywords: [causal graph, causal edge, event, updating order, string rewriting, causal order, causal set, transitive closure, direct dependency]
SeeAlso: [StringRewritingRun, StringRewritingCompleteRuns, GraphCausalInvariantQ, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations, CausalGraphs, WolframPhysics]
---

## Usage

<code>[StringRewritingCausalGraph]()[*rules*, *s*, {$e_1$, $e_2$, …}]</code> gives the causal graph of the run of the events $e_i$ of the string rewriting *rules* from the string *s*.

<!-- #| annotation: 26.12.16: Design review - StringRewritingCausalGraph computes the formal definition causalGraph of the formal environment: the direct dependency of one event on another, as Technical Introduction 5.7 states it, and not its transitive closure, because the formalization's causal set statement depends on keeping the relation and its closure apart; TransitiveClosureGraph gives the causal order. The initial event is optional and off by default, since the definitions compare the graphs on the events of the run alone. Prior art: the Function Repository's WolframModel gives the "CausalGraph" of a hypergraph evolution with the same edge rule, an edge for each hyperedge one event creates and another destroys, under its own updating order; MultiwaySystem gives a causal graph of a multiway evolution, not of one run. Here the run, and so the updating order, is an argument. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one. An event is `{rule, position}`, both counted from 1, and each applies to the string the one before it left.
- The vertices are the events of the run, numbered 1, 2, … in order. There is an edge from event *i* to event *j* when event *j* consumed a character that event *i* produced: all or part of its input comes from the output of the other, as section 5.7 of the Technical Introduction defines a causal edge.
- The edges are the direct dependencies, not their transitive closure. <code>[TransitiveClosureGraph]()</code> of the result is the causal order of the run, a partial order on its events.
- <code>[StringRewritingCausalGraph]()</code> computes the definition `WolframPhysics.StringSystem.causalGraph` of the formal environment.
- The graph is drawn as the Wolfram Physics Project draws causal graphs, in the style [`WolframPhysicsProjectStyleData`](https://resources.wolframcloud.com/FunctionRepository/resources/WolframPhysicsProjectStyleData/) (WFR) gives for `"CausalGraph"`: the events orange, the initial event blue and the edges dark red. It fits within 360 by 300 points, so a long chain of events is drawn narrow rather than tall. Options of <code>[Graph]()</code> take precedence.
- When an event does not apply, the result is the <code>[Failure]()</code> of <code>[StringRewritingRun]()</code>.
- The following options can be given:

|   |   |   |
|---|---|---|
| `"InitialEvent"` | `False` | whether to include an event 0 that produced *s* |

- With `"InitialEvent" -> True` there is an edge from 0 to every event that consumed a character of *s*.
- Options of <code>[Graph]()</code> are passed to the result.

## Basic Examples

System B' reduced left to right: each event depends on the one before it, a chain:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}]
```

---

Reduced in pairs first: the last event depends on the first two, a V:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]
```

## Scope

The edges of the chain (`systemB'_leftToRight_path`):

```wl
EdgeList[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}]]
```

<!-- => {DirectedEdge[1, 2], DirectedEdge[2, 3]} -->

---

The edges of the V (`systemB'_pairsFirst_no_path`):

```wl
EdgeList[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]]
```

<!-- => {DirectedEdge[1, 3], DirectedEdge[2, 3]} -->

---

The two events of System B's run through `"XB"` consume only characters of `"AB"`, and depend on each other not at all:

```wl
EdgeList[StringRewritingCausalGraph[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", {{1, 1}, {2, 2}}]]
```

<!-- => {} -->

## Options

### "InitialEvent"

With an initial event 0 that produced `"AAAA"`:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}, "InitialEvent" -> True]
```

---

Every event of the chain also consumed a character of the start:

```wl
EdgeList[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}, "InitialEvent" -> True]]
```

<!-- => {DirectedEdge[0, 1], DirectedEdge[1, 2], DirectedEdge[0, 2], DirectedEdge[2, 3], DirectedEdge[0, 3]} -->

### Graph Options

The graph is drawn as the Wolfram Physics Project draws causal graphs. Options of <code>[Graph]()</code> are passed to the result and take precedence:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}, VertexStyle -> Red, EdgeStyle -> Gray, ImageSize -> {UpTo[160], UpTo[160]}]
```

## Properties and Relations

The causal graphs of the two updating orders are not isomorphic (`systemB'_causalGraphs_not_iso`):

```wl
IsomorphicGraphQ[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}], StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]]
```

<!-- => False -->

---

Nor are their transitive closures, the causal orders of the two runs, a total order against a V (`systemB'_causalOrders_not_iso`):

```wl
IsomorphicGraphQ[TransitiveClosureGraph[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}]], TransitiveClosureGraph[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]]]
```

<!-- => False -->

---

<code>[GraphCausalInvariantQ]()</code> compares the causal graphs of every complete run:

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => False -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.causalGraph"]
```

## Possible Issues

The causal graph is the direct dependency, which is not transitive: the chain has the edges from 1 to 2 and from 2 to 3 but none from 1 to 3 (`systemB'_leftToRight_not_transitive`):

```wl
EdgeQ[StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}], DirectedEdge[1, 3]]
```

<!-- => False -->

---

An event that does not apply gives the <code>[Failure]()</code> of the run; `"AA"` is gone after the first event:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AA", {{1, 1}, {1, 1}}]
```

---

Rules and positions are counted from 1, so an event written as the formalization counts, from 0, does not match and the expression returns unevaluated:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{0, 0}}]
```

<!-- => StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{0, 0}}] -->
