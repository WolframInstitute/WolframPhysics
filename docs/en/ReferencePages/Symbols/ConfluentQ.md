---
Template: Symbol
Name: ConfluentQ
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/ConfluentQ
Keywords: [confluence, confluent, Church-Rosser, rewriting, string rewriting, common reduct, normal form, Newman's lemma, causal invariance]
SeeAlso: [LocallyConfluentQ, TerminatingQ, StringRewritingReachableNormalForms, GraphCausalInvariantQ, BranchPairCausalInvariantQ, StringRewritingStateGraph, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, MultiwaySystems, WolframPhysics]
---

## Usage

<code>[ConfluentQ]()[*rules*, *s*]</code> gives `True` when any two states reachable from a state reachable from the string *s* have a common reduct under the string rewriting *rules*, and `False` otherwise.

<code>[ConfluentQ]()[*g*, *v*]</code> gives `True` when any two vertices reachable from a vertex reachable from *v* in the graph *g* have a common reduct, and `False` otherwise.

<code>[ConfluentQ]()[*g*]</code> gives `True` when any two vertices reachable from one vertex of the graph *g* have a common reduct, and `False` otherwise.

<!-- #| annotation: 26.12.16: Design review - ConfluentQ computes the formal definitions ConfluentFrom and Confluent of the formal environment. On a finite relation an object is confluent exactly when it reaches a single terminal strongly connected component, so the graph forms are exact and need no search per pair; the rules form decides once the exploration of the reachable states completes. Prior art: Wolfram/Multicomputation's MultiwaySystem has a "CausalInvariantQ" property that tests confluence under that name, after a fixed number of steps; WolframInstitute/PureMath's StringRewritingConfluentQ decides confluence of a whole system by sound criteria on its critical pairs and has no form with a starting string. Neither decides confluence from a start, which is what the witness systems of the formalization need. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one. A graph *g* is read as a rewriting relation on its vertices: a directed edge is a step, an undirected edge is a step each way, and edge tags and parallel edges are ignored.
- <code>[ConfluentQ]()[*rules*, *s*]</code> computes the definition `WolframPhysics.ConfluentFrom` of the formal environment: any two reducts of a state reachable from *s* have a common reduct. <code>[ConfluentQ]()[*g*]</code> computes `WolframPhysics.Confluent`, the same of every vertex.
- A confluent system is locally confluent. A terminating, locally confluent system is confluent: Newman's lemma, proved as `newman` and, from a start, `newman_from`.
- A system confluent from *s* reaches at most one normal form from it.
- The graph forms are exact. <code>[ConfluentQ]()[*rules*, *s*]</code> decides once the exploration of the states reachable from *s* completes, and otherwise issues a message and returns unevaluated.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- Arguments that are neither string rules with a string nor a graph with one of its vertices give `False`.

## Basic Examples

System B is confluent from `"AB"`: every two branches meet again at `"XY"` (`systemB_confluentFrom`):

```wl
ConfluentQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => True -->

---

System A reaches the distinct normal forms `"B"` and `"C"` (`systemA_not_confluentFrom`):

```wl
ConfluentQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => False -->

---

The four-object relation of the rewriting literature, with steps from `"b"` to `"a"` and `"c"` and from `"c"` to `"b"` and `"d"`:

```wl
fourObjects = Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}, VertexLabels -> Automatic, ImageSize -> 160]
```

From `"b"` it reaches both normal forms `"a"` and `"d"`, so it is not confluent (`fourStep_not_confluent`):

```wl
ConfluentQ[fourObjects]
```

<!-- => False -->

## Scope

System Four, the four-object relation as strings, is not confluent from `"B"` (`systemFour_not_confluentFrom`):

```wl
ConfluentQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => False -->

---

System B' is confluent from `"AAAA"` (`systemB'_confluentFrom`):

```wl
ConfluentQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => True -->

---

System A' is not (`systemA'_not_confluentFrom`):

```wl
ConfluentQ[{"AA" -> "B"}, "AAA"]
```

<!-- => False -->

---

From the normal form `"a"` the four-object relation is confluent:

```wl
ConfluentQ[Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}], "a"]
```

<!-- => True -->

---

A cycle that no step leaves is confluent, though it does not terminate:

```wl
ConfluentQ[Graph[{0 -> 1, 0 -> 2, 1 -> 2, 2 -> 1}]]
```

<!-- => True -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5:

```wl
ConfluentQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

<!-- => ConfluentQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]; the message ConfluentQ::statelimit is issued and the expression returns unevaluated -->

---

With a limit of 20 the exploration completes:

```wl
ConfluentQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 20]
```

<!-- => True -->

## Properties and Relations

Newman's lemma, on System B: it terminates from `"AB"`:

```wl
TerminatingQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => True -->

It resolves every branch pair:

```wl
LocallyConfluentQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => True -->

And so it is confluent, with the one normal form `"XY"`:

```wl
StringRewritingReachableNormalForms[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {"XY"} -->

---

Without termination local confluence is not enough: System Four resolves every branch pair and reaches two normal forms:

```wl
StringRewritingReachableNormalForms[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => {"A", "X"} -->

---

Confluence and graph causal invariance are independent: System A is graph causal invariant and not confluent (`systemA_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => True -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.ConfluentFrom"]
```

## Possible Issues

A system that grows without ever repeating a state never completes its exploration; with a limit of 50 states the test issues a message and returns unevaluated:

```wl
ConfluentQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

<!-- => ConfluentQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]; the message ConfluentQ::statelimit is issued and the expression returns unevaluated -->

---

Confluence from every string is not decided, and the expression returns unevaluated:

```wl
ConfluentQ[{"AA" -> "A"}]
```

<!-- => ConfluentQ[{"AA" -> "A"}] -->
