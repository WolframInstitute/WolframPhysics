---
Template: Symbol
Name: StringRewritingStateGraph
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingStateGraph
Keywords: [states graph, multiway graph, multiway system, string rewriting, rewriting relation, event, reachable states]
SeeAlso: [StringRewritingSuccessors, StringRewritingEvents, StringRewritingReachableNormalForms, TerminatingQ, LocallyConfluentQ, ConfluentQ, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, MultiwaySystems]
---

## Usage

<code>[StringRewritingStateGraph]()[*rules*, *s*]</code> gives the graph of the strings reachable from the string *s* under the string rewriting *rules*, with an edge for each event.

<code>[StringRewritingStateGraph]()[*rules*, *s*, *n*]</code> gives the graph of the strings reached from *s* within *n* steps.

<!-- #| annotation: 26.12.16: Design review - StringRewritingStateGraph draws the step relation of the formal environment, Step, with one edge per event rather than per pair of strings, tagged by the event, so that the branch pairs a reader looks for are visible as parallel or diverging edges. The graph forms of TerminatingQ, LocallyConfluentQ and ConfluentQ read it as a relation and ignore the tags. Prior art: the Function Repository's MultiwaySystem gives a "StatesGraph" of a string multiway system after a fixed number of steps; the form without a step count here explores until no new string appears, up to the state limit. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- The vertices are strings. Each event `{rule, position}` that applies to a string gives an edge `DirectedEdge[string, successor, {rule, position}]` tagged and labeled by the event, so several events that make the same string give parallel edges.
- The edges are the steps of the definition `WolframPhysics.StringSystem.Step` of the formal environment, one for each event.
- The graph is drawn as the Wolfram Physics Project draws states graphs, in the style [`WolframPhysicsProjectStyleData`](https://resources.wolframcloud.com/FunctionRepository/resources/WolframPhysicsProjectStyleData/) (WFR) gives for `"StatesGraph"`: each string in a blue frame and the edges gray, here labeled by their events. It fits within 360 by 300 points, so a long chain of strings is drawn narrow rather than tall. Options of <code>[Graph]()</code> take precedence.
- <code>[StringRewritingStateGraph]()[*rules*, *s*]</code> explores until no new string appears. <code>[StringRewritingStateGraph]()[*rules*, *s*, *n*]</code> stops after *n* steps: the strings first reached at step *n* are vertices without their outgoing edges.
- The graph forms of <code>[TerminatingQ]()</code>, <code>[LocallyConfluentQ]()</code> and <code>[ConfluentQ]()</code> read the result as a rewriting relation.
- When the exploration finds more than `"StateLimit"` strings before it completes or reaches step *n*, the result is a <code>[Failure]()</code> tagged `"StateLimitReached"`.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- Options of <code>[Graph]()</code> are passed to the result.

## Basic Examples

The states of System B' from `"AAAA"`, with an edge for each of the events that shorten each string:

```wl
StringRewritingStateGraph[{"AA" -> "A"}, "AAAA"]
```

---

The states of System Four from `"B"`, with the cycle between `"B"` and `"C"` and the normal forms `"A"` and `"X"`:

```wl
StringRewritingStateGraph[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

## Scope

The rule `"A" -> "AA"` never stops; within three steps it reaches four strings:

```wl
StringRewritingStateGraph[{"A" -> "AA"}, "A", 3]
```

---

The vertices are the strings reached:

```wl
VertexList[StringRewritingStateGraph[{"A" -> "AA"}, "A", 3]]
```

<!-- => {"A", "AA", "AAA", "AAAA"} -->

---

The edges of one step from `"AAAA"` are tagged by the three events:

```wl
EdgeList[StringRewritingStateGraph[{"AA" -> "A"}, "AAAA", 1]]
```

<!-- => {DirectedEdge["AAAA", "AAA", {1, 1}], DirectedEdge["AAAA", "AAA", {1, 2}], DirectedEdge["AAAA", "AAA", {1, 3}]} -->

---

Within no steps the graph is the start alone:

```wl
VertexList[StringRewritingStateGraph[{"AA" -> "A"}, "AAAA", 0]]
```

<!-- => {"AAAA"} -->

## Options

### "StateLimit"

Without a step count, the exploration of `"A" -> "AA"` never completes, and stops at the limit with a <code>[Failure]()</code>:

```wl
StringRewritingStateGraph[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

### Graph Options

The graph is drawn as the Wolfram Physics Project draws states graphs. Options of <code>[Graph]()</code> are passed to the result and take precedence, here plain vertices labeled by their strings, and a size:

```wl
StringRewritingStateGraph[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", VertexShapeFunction -> "Circle", VertexStyle -> Orange, VertexLabels -> Automatic, ImageSize -> {UpTo[240], UpTo[200]}]
```

## Properties and Relations

The graph forms of the predicates read the state graph as a relation; System Four's resolves every branch pair:

```wl
LocallyConfluentQ[StringRewritingStateGraph[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]]
```

<!-- => True -->

It is not confluent:

```wl
ConfluentQ[StringRewritingStateGraph[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]]
```

<!-- => False -->

---

The normal forms are the vertices with no outgoing edge:

```wl
StringRewritingReachableNormalForms[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => {"A", "X"} -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.Step"]
```

## Possible Issues

Several events that make the same string give parallel edges, so the edges count events, not pairs of strings:

```wl
EdgeCount[StringRewritingStateGraph[{"AA" -> "A"}, "AAAA"]]
```

<!-- => 6 -->

---

The tag of the failure past the state limit:

```wl
StringRewritingStateGraph[{"A" -> "AA"}, "A", "StateLimit" -> 50]["Tag"]
```

<!-- => "StateLimitReached" -->
