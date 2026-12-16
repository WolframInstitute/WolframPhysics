---
Template: Symbol
Name: GraphCausalInvariantQ
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/GraphCausalInvariantQ
Keywords: [causal invariance, causal graph, updating order, complete run, isomorphic causal graphs, string rewriting, multiway system, Wolfram model]
SeeAlso: [BranchPairCausalInvariantQ, TotalBranchPairCausalInvariantQ, StringRewritingCompleteRuns, StringRewritingCausalGraph, StringRewritingRun, ConfluentQ, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations, CausalGraphs, WolframPhysics]
---

## Usage

<code>[GraphCausalInvariantQ]()[*rules*, *s*]</code> gives `True` when every complete run of the string rewriting *rules* from the string *s* has an isomorphic causal graph, and `False` otherwise.

<!-- #| annotation: 26.12.16: Design review - GraphCausalInvariantQ computes the formal definition GraphCausalInvariant of the formal environment: causal invariance as the wolframphysics.org glossary, Gorard's Definition 9 and Piskunov's bulletin state it, every updating order giving an isomorphic causal graph. The definition quantifies over complete runs, so it is decided only where the rules terminate; on a system that does not terminate it is vacuous or meaningless, and the function returns unevaluated there rather than report either. The causal graphs are compared once each, after removing duplicates, with IsomorphicGraphQ. Prior art: the Function Repository's CausalInvariantQ tests a multiway system after a fixed number of steps, and Wolfram/Multicomputation's MultiwaySystem has a "CausalInvariantQ" property that tests confluence; neither is this definition, and the formalization shows the definitions disagree in both directions. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one. An event is `{rule, position}`, the index of a rule and the position where its left-hand side starts, both counted from 1.
- <code>[GraphCausalInvariantQ]()[*rules*, *s*]</code> computes the definition `WolframPhysics.StringSystem.GraphCausalInvariant` of the formal environment: the causal graphs of any two complete runs from *s* are isomorphic. This is causal invariance as the wolframphysics.org glossary states it, "all possible paths yield the isomorphic causal graphs", and as Gorard's Definition 9 does.
- A complete run is a list of events, each applying to the state the one before it leaves, after which no event applies. <code>[StringRewritingCompleteRuns]()</code> lists them.
- The causal graph of a run has its events as vertices and an edge from one event to another when the second consumed a character the first produced, as <code>[StringRewritingCausalGraph]()</code> gives it. The graphs are compared as directed graphs with <code>[IsomorphicGraphQ]()</code>; which rule an event applies is not part of the comparison.
- Graph causal invariance and the branch-pair reading of <code>[BranchPairCausalInvariantQ]()</code> are independent: neither implies the other, even for terminating systems (`not_graphCausalInvariant_iff_branchPair`).
- The definition compares complete runs, so <code>[GraphCausalInvariantQ]()</code> decides only rules that terminate from *s*. When a cycle of states is reachable from *s*, when the exploration finds more than `"StateLimit"` states, or when there are more than `"RunLimit"` complete runs, it issues a message and returns unevaluated.
- The following options can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |
| `"RunLimit"` | `10000` | the number of complete runs compared |

- Arguments that are not string rules with a string give `False`.

## Basic Examples

Each complete run of System A is a single event, so every causal graph is one vertex (`systemA_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => True -->

---

System B has a complete run of one event and two of two events, whose causal graphs cannot be isomorphic (`systemB_not_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => False -->

## Scope

System A', a single rule, is graph causal invariant from `"AAA"` (`systemA'_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[{"AA" -> "B"}, "AAA"]
```

<!-- => True -->

---

System B' reduced left to right and reduced in pairs first gives a chain and a V of three events (`systemB'_not_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => False -->

---

With no rules the only complete run is the run of no events:

```wl
GraphCausalInvariantQ[{}, "AB"]
```

<!-- => True -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5:

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

<!-- => GraphCausalInvariantQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]; the message GraphCausalInvariantQ::statelimit is issued and the expression returns unevaluated -->

### "RunLimit"

System B' has six complete runs from `"AAAA"`, more than a limit of 5:

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA", "RunLimit" -> 5]
```

<!-- => GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA", "RunLimit" -> 5]; the message GraphCausalInvariantQ::runlimit is issued and the expression returns unevaluated -->

---

A limit of 6 compares them all:

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA", "RunLimit" -> 6]
```

<!-- => False -->

## Properties and Relations

The complete runs of System B, one of a single event and two of two events:

```wl
StringRewritingCompleteRuns[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {{{1, 1}, {2, 2}}, {{2, 2}, {1, 1}}, {{3, 1}}} -->

---

System B is not graph causal invariant, and yet it is confluent (`systemB_confluentFrom`):

```wl
ConfluentQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => True -->

---

System A is graph causal invariant and resolves no branch pair (`systemA_not_branchPairCausalInvariant`):

```wl
BranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => False -->

---

System B' resolves every branch pair of every string, and still its updating orders give non-isomorphic causal graphs (`causalOrder_depends_on_updatingOrder_of_total`):

```wl
TotalBranchPairCausalInvariantQ[{"AA" -> "A"}]
```

<!-- => True -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.GraphCausalInvariant"]
```

## Possible Issues

System Four does not terminate from `"B"`, so its complete runs are not all its runs, and the test issues a message and returns unevaluated:

```wl
GraphCausalInvariantQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => GraphCausalInvariantQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]; the message GraphCausalInvariantQ::nonterm is issued and the expression returns unevaluated -->

---

A system that grows without repeating a state has no complete run at all; with a limit of 50 states the test issues a message and returns unevaluated:

```wl
GraphCausalInvariantQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

<!-- => GraphCausalInvariantQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]; the message GraphCausalInvariantQ::statelimit is issued and the expression returns unevaluated -->

---

The number of complete runs grows factorially with the length of the string; from seven letters System B' has 720:

```wl
Length[StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAAAAA"]]
```

<!-- => 720 -->
