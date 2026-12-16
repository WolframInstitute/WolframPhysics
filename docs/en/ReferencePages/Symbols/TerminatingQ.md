---
Template: Symbol
Name: TerminatingQ
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/TerminatingQ
Keywords: [termination, terminating, rewriting, string rewriting, infinite run, cycle, normal form, Newman's lemma, rewriting relation]
SeeAlso: [LocallyConfluentQ, ConfluentQ, StringRewritingStateGraph, StringRewritingReachableNormalForms, GraphCausalInvariantQ, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, WolframPhysics]
---

## Usage

<code>[TerminatingQ]()[*rules*, *s*]</code> gives `True` when no infinite run of the string rewriting *rules* starts at the string *s*, and `False` otherwise.

<code>[TerminatingQ]()[*g*, *v*]</code> gives `True` when no infinite path of steps of the graph *g* starts at its vertex *v*, and `False` otherwise.

<code>[TerminatingQ]()[*g*]</code> gives `True` when the graph *g* has no infinite path of steps, and `False` otherwise.

<!-- #| annotation: 26.12.16: Design review - TerminatingQ computes the formal definitions TerminatingFrom and Terminating of the formal environment, the accessibility of every state under the converse of the step relation, and the tests check it against those definitions on every witness system. The rules form decides False as soon as the states it found hold a cycle, and True only when the exploration completes; a system that grows forever without repeating a state can never be decided, so the form returns unevaluated past the limit rather than guess. Prior art: neither the Function Repository's multiway functions nor Wolfram/Multicomputation test termination; they evolve for a fixed number of steps. WolframInstitute/PureMath bounds its string rewriting searches with MaxSteps and MaxStates and has no termination test. On a graph the test differs from AcyclicGraphQ, which counts a self-loop as acyclic. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one. An event applies one rule at one place where its left-hand side occurs in the state, overlapping occurrences included.
- A graph *g* is read as a rewriting relation on its vertices: a directed edge is a step, an undirected edge is a step each way, and edge tags and parallel edges are ignored.
- <code>[TerminatingQ]()[*rules*, *s*]</code> computes the definition `WolframPhysics.TerminatingFrom` of the formal environment: no infinite chain of steps starts at *s*. <code>[TerminatingQ]()[*g*]</code> computes `WolframPhysics.Terminating`, the same from every vertex.
- On a finite relation an infinite chain exists exactly when a cycle is reachable, a self-loop included, so the graph forms are exact.
- <code>[TerminatingQ]()[*rules*, *s*]</code> explores the states reachable from *s* breadth first. It gives `True` when the exploration completes with no cycle, `False` when the states it found hold a cycle, and otherwise issues a message and returns unevaluated.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- A graph is finite, and the option has no effect on the graph forms.
- Arguments that are neither string rules with a string nor a graph with one of its vertices give `False`.

## Basic Examples

The rule `"AA" -> "A"` shortens the string at every step, so it terminates from `"AAAA"`, as the formalization proves in `systemB'_terminatingFrom`:

```wl
TerminatingQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => True -->

---

System Four does not terminate from `"B"`, since the steps `"B" -> "C"` and `"C" -> "B"` repeat forever:

```wl
TerminatingQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => False -->

---

The four-object relation of the rewriting literature, with steps from `"b"` to `"a"` and `"c"` and from `"c"` to `"b"` and `"d"`:

```wl
fourObjects = Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}, VertexLabels -> Automatic, ImageSize -> 160]
```

Its cycle between `"b"` and `"c"` is an infinite path:

```wl
TerminatingQ[fourObjects]
```

<!-- => False -->

## Scope

From the normal form `"a"` nothing happens, so the relation terminates there:

```wl
TerminatingQ[Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}], "a"]
```

<!-- => True -->

---

From `"b"` the cycle is reachable:

```wl
TerminatingQ[Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}], "b"]
```

<!-- => False -->

---

A self-loop is an infinite path of one step repeated:

```wl
TerminatingQ[Graph[{1 -> 1}]]
```

<!-- => False -->

---

An undirected edge is a step each way, and so a cycle of two steps:

```wl
TerminatingQ[Graph[{1 <-> 2}]]
```

<!-- => False -->

---

A single rule stands for a list of one; System A' terminates from `"AAA"` (`systemA'_terminatingFrom`):

```wl
TerminatingQ["AA" -> "B", "AAA"]
```

<!-- => True -->

---

A rule with an empty right-hand side deletes, here down to the empty string:

```wl
TerminatingQ[{"A" -> ""}, "AA"]
```

<!-- => True -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5, so the test issues a message and returns unevaluated:

```wl
TerminatingQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

<!-- => TerminatingQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]; the message TerminatingQ::statelimit is issued and the expression returns unevaluated -->

---

With a limit of 20 the exploration completes:

```wl
TerminatingQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 20]
```

<!-- => True -->

## Properties and Relations

Termination from a string is termination of the graph of the states reachable from it:

```wl
TerminatingQ[StringRewritingStateGraph[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]]
```

<!-- => False -->

---

<code>[AcyclicGraphQ]()</code> counts a self-loop as acyclic:

```wl
AcyclicGraphQ[Graph[{1 -> 1}]]
```

<!-- => True -->

<code>[LoopFreeGraphQ]()</code> detects it, and a graph terminates exactly when both hold:

```wl
LoopFreeGraphQ[Graph[{1 -> 1}]]
```

<!-- => False -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.TerminatingFrom"]
```

## Possible Issues

A system that grows without ever repeating a state never completes its exploration; with a limit of 50 states the test issues a message and returns unevaluated:

```wl
TerminatingQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

<!-- => TerminatingQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]; the message TerminatingQ::statelimit is issued and the expression returns unevaluated -->

---

A cycle among the states found decides `False` even when infinitely many states are reachable:

```wl
TerminatingQ[{"A" -> "AA", "AA" -> "A"}, "A", "StateLimit" -> 50]
```

<!-- => False -->

---

Without a starting string there is no exploration to run, and the expression returns unevaluated:

```wl
TerminatingQ[{"AA" -> "A"}]
```

<!-- => TerminatingQ[{"AA" -> "A"}] -->

---

Arguments that are not a rewriting question give `False`:

```wl
TerminatingQ[{"A" -> 1}, "A"]
```

<!-- => False -->
