---
Template: Symbol
Name: LocallyConfluentQ
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/LocallyConfluentQ
Keywords: [local confluence, locally confluent, weak confluence, branch pair, rewriting, string rewriting, joinable, common reduct, Newman's lemma]
SeeAlso: [ConfluentQ, TerminatingQ, BranchPairCausalInvariantQ, TotalBranchPairCausalInvariantQ, StringRewritingUnresolvedBranchPairs, StringRewritingStateGraph, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, MultiwaySystems]
---

## Usage

<code>[LocallyConfluentQ]()[*rules*, *s*]</code> gives `True` when every branch pair of every state reachable from the string *s* resolves under the string rewriting *rules*, and `False` otherwise.

<code>[LocallyConfluentQ]()[*g*, *v*]</code> gives `True` when any two one-step reducts of any vertex reachable from *v* in the graph *g* have a common reduct, and `False` otherwise.

<code>[LocallyConfluentQ]()[*g*]</code> gives `True` when any two one-step reducts of any vertex of the graph *g* have a common reduct, and `False` otherwise.

<!-- #| annotation: 26.12.16: Design review - LocallyConfluentQ computes the formal definitions LocallyConfluentFrom and LocallyConfluent of the formal environment. Two objects of a finite relation have a common reduct exactly when they reach a common terminal strongly connected component, which makes the graph forms exact without a search per pair. The rules form decides once the exploration of the reachable states completes and returns unevaluated otherwise. Prior art: the Function Repository's BranchPairResolutions and CanonicalBranchPairs sort branch pairs into resolved and unresolved after a fixed number of steps, so a pair that resolves later is reported as unresolved; WolframInstitute/PureMath's StringRewritingLocallyConfluentQ decides local confluence of a whole system from its critical pairs, the question TotalBranchPairCausalInvariantQ answers here, and has no form with a starting string. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one. A graph *g* is read as a rewriting relation on its vertices: a directed edge is a step, an undirected edge is a step each way, and edge tags and parallel edges are ignored.
- A branch pair is two distinct one-step reducts of one state. It resolves when the two have a common reduct, reached in any number of steps from each.
- <code>[LocallyConfluentQ]()[*rules*, *s*]</code> computes the definition `WolframPhysics.LocallyConfluentFrom` of the formal environment: every branch pair of every state reachable from *s* resolves. <code>[LocallyConfluentQ]()[*g*]</code> computes `WolframPhysics.LocallyConfluent`, the same of every vertex.
- Local confluence on the reachable states is causal invariance as the Technical Introduction states it in section 5.5, and <code>[BranchPairCausalInvariantQ]()</code> gives the same answer.
- The graph forms are exact. <code>[LocallyConfluentQ]()[*rules*, *s*]</code> decides once the exploration of the states reachable from *s* completes, and otherwise issues a message and returns unevaluated.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- Arguments that are neither string rules with a string nor a graph with one of its vertices give `False`.

## Basic Examples

System Four resolves every branch pair from `"B"` (`systemFour_branchPairCausalInvariant`):

```wl
LocallyConfluentQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => True -->

---

The branch pair of System A, the strings `"B"` and `"C"`, never resolves (`systemA_not_branchPairCausalInvariant`):

```wl
LocallyConfluentQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => False -->

---

The four-object relation of the rewriting literature, with steps from `"b"` to `"a"` and `"c"` and from `"c"` to `"b"` and `"d"`:

```wl
fourObjects = Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}, VertexLabels -> Automatic, ImageSize -> 160]
```

It is locally confluent (`fourStep_locallyConfluent`):

```wl
LocallyConfluentQ[fourObjects]
```

<!-- => True -->

## Scope

System A' from `"AAA"` reaches the distinct normal forms `"BA"` and `"AB"` in one step each (`systemA'_not_branchPairCausalInvariant`):

```wl
LocallyConfluentQ[{"AA" -> "B"}, "AAA"]
```

<!-- => False -->

---

System B resolves its branch pairs at `"XY"` (`systemB_branchPairCausalInvariant`):

```wl
LocallyConfluentQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => True -->

---

A fork is not locally confluent:

```wl
LocallyConfluentQ[Graph[{1 -> 2, 1 -> 3}]]
```

<!-- => False -->

---

From one of its leaves the fork has no branch pair at all:

```wl
LocallyConfluentQ[Graph[{1 -> 2, 1 -> 3}], 2]
```

<!-- => True -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5:

```wl
LocallyConfluentQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

<!-- => LocallyConfluentQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]; the message LocallyConfluentQ::statelimit is issued and the expression returns unevaluated -->

---

With a limit of 20 the exploration completes:

```wl
LocallyConfluentQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 20]
```

<!-- => True -->

## Properties and Relations

Local confluence is not confluence without termination; the four-object relation is not confluent (`fourStep_not_confluent`):

```wl
ConfluentQ[Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}]]
```

<!-- => False -->

---

The branch pairs that never resolve are the witnesses of a `False`:

```wl
StringRewritingUnresolvedBranchPairs[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => {<|"State" -> "A", "Reducts" -> {"B", "C"}|>} -->

---

<code>[BranchPairCausalInvariantQ]()</code> is the same test under the name of causal invariance:

```wl
BranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => False -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.LocallyConfluentFrom"]
```

## Possible Issues

A system that grows without ever repeating a state never completes its exploration; with a limit of 50 states the test issues a message and returns unevaluated:

```wl
LocallyConfluentQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

<!-- => LocallyConfluentQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]; the message LocallyConfluentQ::statelimit is issued and the expression returns unevaluated -->

---

Without a starting string the expression returns unevaluated:

```wl
LocallyConfluentQ[{"A" -> "AA"}]
```

<!-- => LocallyConfluentQ[{"A" -> "AA"}] -->

<code>[TotalBranchPairCausalInvariantQ]()</code> decides local confluence from every string at once, through the critical pairs, and needs no exploration from a start:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "AA"}]
```

<!-- => True -->
