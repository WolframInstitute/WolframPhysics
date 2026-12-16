---
Template: Symbol
Name: StringRewritingSuccessors
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingSuccessors
Keywords: [successor, one-step reduct, string rewriting, multiway step, rewriting relation]
SeeAlso: [StringRewritingEvents, StringRewritingStateGraph, StringRewritingReachableNormalForms, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, MultiwaySystems]
---

## Usage

<code>[StringRewritingSuccessors]()[*rules*, *s*]</code> gives the distinct strings that one event of the string rewriting *rules* makes of the string *s*.

<!-- #| annotation: 26.12.16: Design review - StringRewritingSuccessors computes the formal definitions successors and Step of the formal environment, the one-step relation every predicate of the paclet explores, with duplicates removed because the relation is a set of strings while several events can make the same one. StringReplaceList gives the same strings with one entry per replacement; this function exists so that the step relation of the formalization, empty left-hand sides included, has a name of its own beside StringRewritingEvents. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- Each event of <code>[StringRewritingEvents]()</code> replaces one occurrence of a left-hand side by its right-hand side. The successors are the strings the events make, without repeats, in the order of the events.
- The strings are the one-step reducts of *s*, the definitions `WolframPhysics.StringSystem.successors` and `WolframPhysics.StringSystem.Step` of the formal environment.
- Arguments that are not string rules with a string return unevaluated.

## Basic Examples

The three events of `"AA" -> "A"` on `"AAAA"` all make `"AAA"`:

```wl
StringRewritingSuccessors[{"AA" -> "A"}, "AAAA"]
```

<!-- => {"AAA"} -->

---

The successors of `"AB"` under System B:

```wl
StringRewritingSuccessors[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {"XB", "AY", "XY"} -->

## Scope

A normal form has no successor:

```wl
StringRewritingSuccessors[{"AA" -> "A"}, "A"]
```

<!-- => {} -->

---

A rule with an empty right-hand side deletes its left-hand side:

```wl
StringRewritingSuccessors[{"A" -> ""}, "AA"]
```

<!-- => {"A"} -->

---

A rule with an empty left-hand side inserts its right-hand side at every position:

```wl
StringRewritingSuccessors[{"" -> "B"}, "A"]
```

<!-- => {"BA", "AB"} -->

## Properties and Relations

<code>[StringReplaceList]()</code> gives one string for each replacement, repeats included:

```wl
StringReplaceList["AB", {"A" -> "X", "B" -> "Y", "AB" -> "XY"}]
```

<!-- => {"XB", "XY", "AY"} -->

---

The successors are the vertices one step from *s* in the state graph:

```wl
VertexOutComponent[StringRewritingStateGraph[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"], "AB", 1]
```

<!-- => {"AB", "XB", "AY", "XY"} -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.successors"]
```

## Possible Issues

Two events that make the same string give one successor; <code>[StringRewritingEvents]()</code> lists both:

```wl
StringRewritingEvents[{"AA" -> "A"}, "AAA"]
```

<!-- => {{1, 1}, {1, 2}} -->
