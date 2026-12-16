---
Template: Symbol
Name: StringRewritingCompleteRuns
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingCompleteRuns
Keywords: [complete run, updating order, evolution, normal form, string rewriting, singleway evolution, event ordering]
SeeAlso: [StringRewritingRun, StringRewritingCausalGraph, GraphCausalInvariantQ, StringRewritingReachableNormalForms, TerminatingQ, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations]
---

## Usage

<code>[StringRewritingCompleteRuns]()[*rules*, *s*]</code> gives every complete run of the string rewriting *rules* from the string *s*, each as a list of events.

<!-- #| annotation: 26.12.16: Design review - StringRewritingCompleteRuns enumerates the runs the formal definition IsCompleteRun of the formal environment accepts, the ones GraphCausalInvariant quantifies over. The runs are counted from each state of the finite, acyclic state graph first and then listed by rank, so neither the count nor the listing recurses, and the run limit is checked against the count before any run is built. A system that does not terminate has runs that never complete, so the function gives a Failure rather than the complete runs alone, which would be a misleading answer to what the updating orders are. Prior art: none of the ecosystem's multiway functions lists complete runs; they evolve all branches together for a number of steps, and WolframModel follows one updating order at a time. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one. An event is `{rule, position}`, both counted from 1.
- A complete run is a list of events, each applying to the string the one before it left, after which no event applies: the definition `WolframPhysics.StringSystem.IsCompleteRun` of the formal environment. Its last string is a normal form.
- The runs are ordered by their events: the runs through the first event of *s* come first, then those through the second, and so on at every string.
- The rules must terminate from *s*. The result is a <code>[Failure]()</code> tagged `"NotTerminating"` when a cycle of states is reachable from *s*, `"StateLimitReached"` when the exploration finds more than `"StateLimit"` states, and `"RunLimitReached"` when there are more than `"RunLimit"` complete runs.
- The following options can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |
| `"RunLimit"` | `10000` | the largest number of complete runs listed |

- Arguments that are not string rules with a string return unevaluated.

## Basic Examples

The three complete runs of System B, two through `"XB"` and `"AY"` and one of a single event:

```wl
StringRewritingCompleteRuns[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {{{1, 1}, {2, 2}}, {{2, 2}, {1, 1}}, {{3, 1}}} -->

---

Each complete run of System A is a single event:

```wl
StringRewritingCompleteRuns[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => {{{1, 1}}, {{2, 1}}} -->

## Scope

The six complete runs of System B' from `"AAAA"`, among them left to right and pairs first (`systemB'_leftToRight_complete`, `systemB'_pairsFirst_complete`):

```wl
StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAA"]
```

<!-- => {{{1, 1}, {1, 1}, {1, 1}}, {{1, 1}, {1, 2}, {1, 1}}, {{1, 2}, {1, 1}, {1, 1}}, {{1, 2}, {1, 2}, {1, 1}}, {{1, 3}, {1, 1}, {1, 1}}, {{1, 3}, {1, 2}, {1, 1}}} -->

---

From a normal form the only complete run is the run of no events:

```wl
StringRewritingCompleteRuns[{"AA" -> "A"}, "A"]
```

<!-- => {{}} -->

---

System A' has two complete runs, one event each:

```wl
StringRewritingCompleteRuns[{"AA" -> "B"}, "AAA"]
```

<!-- => {{{1, 1}}, {{1, 2}}} -->

## Options

### "StateLimit"

Reducing six letters one at a time passes through six states, more than a limit of 3:

```wl
StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAAAA", "StateLimit" -> 3]
```

---

With the default limit there are 120 complete runs:

```wl
Length[StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAAAA"]]
```

<!-- => 120 -->

### "RunLimit"

System B' has six complete runs from `"AAAA"`, more than a limit of 5:

```wl
StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAA", "RunLimit" -> 5]
```

---

The tag of the failure says which limit stopped it:

```wl
StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAA", "RunLimit" -> 5]["Tag"]
```

<!-- => "RunLimitReached" -->

## Properties and Relations

Every complete run of System B ends at its one normal form:

```wl
Map[Function[run, Last[StringRewritingRun[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", run]["States"]]], StringRewritingCompleteRuns[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]]
```

<!-- => {"XY", "XY", "XY"} -->

---

<code>[GraphCausalInvariantQ]()</code> compares the causal graphs of the complete runs:

```wl
GraphCausalInvariantQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => False -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.IsCompleteRun"]
```

## Possible Issues

System Four does not terminate from `"B"`: its runs need not complete, and the result is a <code>[Failure]()</code>:

```wl
StringRewritingCompleteRuns[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

---

The tag says why:

```wl
StringRewritingCompleteRuns[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]["Tag"]
```

<!-- => "NotTerminating" -->

---

A system that grows without repeating a state has no complete run, and the exploration stops at the state limit:

```wl
StringRewritingCompleteRuns[{"A" -> "AA"}, "A", "StateLimit" -> 50]["Tag"]
```

<!-- => "StateLimitReached" -->

---

The number of complete runs grows factorially with the length of the string; from seven letters System B' has 720:

```wl
Length[StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAAAAA"]]
```

<!-- => 720 -->
