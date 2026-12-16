---
Template: Symbol
Name: StringRewritingReachableNormalForms
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingReachableNormalForms
Keywords: [normal form, irreducible string, final state, string rewriting, confluence, termination]
SeeAlso: [ConfluentQ, TerminatingQ, StringRewritingStateGraph, StringRewritingCompleteRuns, StringRewritingSuccessors, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, MultiwaySystems]
---

## Usage

<code>[StringRewritingReachableNormalForms]()[*rules*, *s*]</code> gives the normal forms of the string rewriting *rules* reachable from the string *s*, the strings to which no event applies.

<!-- #| annotation: 26.12.16: Design review - StringRewritingReachableNormalForms gives the strings of the formal definition NormalForm of the formal environment that are reachable from the start, in the order the breadth-first exploration finds them, which is the order a reader of the state graph meets them; sorting would hide that. Past the state limit the reachable normal forms are not known, and the result is a Failure rather than the ones found so far. Named for reachability, because WolframInstitute/PureMath exports StringRewritingNormalForms, and the two paclets load together without one name shadowing the other. Prior art: PureMath's StringRewritingNormalForms, which sorts its result and bounds its search with MaxSteps, MaxStates and TimeConstraint, so that it can miss a normal form where this function gives a Failure. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- A normal form is a string to which no event applies: the definition `WolframPhysics.NormalForm` of the formal environment.
- The normal forms come in the order a breadth-first exploration from *s* finds them, *s* itself first when it is one.
- A system confluent from *s* reaches at most one normal form; one that terminates from *s* reaches at least one.
- When the exploration finds more than `"StateLimit"` strings before it completes, the result is a <code>[Failure]()</code> tagged `"StateLimitReached"`.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- Arguments that are not string rules with a string return unevaluated.

## Basic Examples

System Four reaches two normal forms from `"B"`:

```wl
StringRewritingReachableNormalForms[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => {"A", "X"} -->

---

System A' reaches two from `"AAA"`, though it is graph causal invariant (`not_graphCausalInvariant_unique_normalForm`):

```wl
StringRewritingReachableNormalForms[{"AA" -> "B"}, "AAA"]
```

<!-- => {"BA", "AB"} -->

## Scope

System B reaches one:

```wl
StringRewritingReachableNormalForms[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {"XY"} -->

---

A string to which no event applies is its own normal form:

```wl
StringRewritingReachableNormalForms[{"AA" -> "A"}, "A"]
```

<!-- => {"A"} -->

---

A cycle with no exit reaches no normal form:

```wl
StringRewritingReachableNormalForms[{"A" -> "B", "B" -> "A"}, "A"]
```

<!-- => {} -->

---

Deleting every letter ends at the empty string:

```wl
StringRewritingReachableNormalForms[{"A" -> ""}, "AA"]
```

<!-- => {""} -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5:

```wl
StringRewritingReachableNormalForms[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

---

With a limit of 20 the exploration completes:

```wl
StringRewritingReachableNormalForms[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 20]
```

<!-- => {"A"} -->

## Properties and Relations

Two normal forms reachable from one string refute confluence (`systemA'_not_confluentFrom`):

```wl
ConfluentQ[{"AA" -> "B"}, "AAA"]
```

<!-- => False -->

---

System B' terminates and is confluent from `"AAAA"`, and every updating order ends at the one normal form:

```wl
StringRewritingReachableNormalForms[{"AA" -> "A"}, "AAAA"]
```

<!-- => {"A"} -->

---

The normal forms are the vertices of the state graph with no outgoing edge:

```wl
Select[VertexList[StringRewritingStateGraph[{"AA" -> "B"}, "AAA"]], Function[state, VertexOutDegree[StringRewritingStateGraph[{"AA" -> "B"}, "AAA"], state] === 0]]
```

<!-- => {"BA", "AB"} -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.NormalForm"]
```

## Possible Issues

A system that grows without repeating a state never completes its exploration, and the result is a <code>[Failure]()</code>:

```wl
StringRewritingReachableNormalForms[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

---

The tag of the failure:

```wl
StringRewritingReachableNormalForms[{"A" -> "AA"}, "A", "StateLimit" -> 50]["Tag"]
```

<!-- => "StateLimitReached" -->

---

The normal forms are in the order found, not sorted:

```wl
Sort[StringRewritingReachableNormalForms[{"AA" -> "B"}, "AAA"]]
```

<!-- => {"AB", "BA"} -->
