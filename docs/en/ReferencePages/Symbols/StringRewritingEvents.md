---
Template: Symbol
Name: StringRewritingEvents
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingEvents
Keywords: [event, string rewriting, rule application, position, overlapping occurrence, enabled event, multiway system]
SeeAlso: [StringRewritingSuccessors, StringRewritingRun, StringRewritingStateGraph, StringRewritingCompleteRuns, WolframPhysicsEnvironment]
RelatedGuides: [RewritingAndConfluence, FormalFoundations, MultiwaySystems]
---

## Usage

<code>[StringRewritingEvents]()[*rules*, *s*]</code> gives the events of the string rewriting *rules* that apply to the string *s*.

<!-- #| annotation: 26.12.16: Design review - StringRewritingEvents computes the formal definition enabled of the formal environment, with the rule index and the position counted from 1 where the formalization counts from 0, so that an event reads like a Part index and a StringTake position. An event is the pair {rule, position} and nothing more: the runs, the causal graphs and the state graph all name events this way. Prior art: StringReplaceList gives the strings the events make, not the events; WolframInstitute/PureMath's StringRewritingBranchPairs carries redex positions inside its branch pair records. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- An event is `{rule, position}`: the index of a rule in *rules* and the position in *s* where its left-hand side starts, both counted from 1.
- Every occurrence of every left-hand side is an event, overlapping occurrences included.
- The events are ordered by rule and then by position.
- An empty left-hand side occurs before every character and at the end, at the positions 1 to `StringLength[s] + 1`.
- <code>[StringRewritingEvents]()</code> computes the definition `WolframPhysics.StringSystem.enabled` of the formal environment, whose rules and positions are counted from 0.
- Arguments that are not string rules with a string return unevaluated.

## Basic Examples

The left-hand side `"AA"` occurs three times in `"AAAA"`, overlapping:

```wl
StringRewritingEvents[{"AA" -> "A"}, "AAAA"]
```

<!-- => {{1, 1}, {1, 2}, {1, 3}} -->

---

The events of System B on `"AB"`, by rule and then by position:

```wl
StringRewritingEvents[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {{1, 1}, {2, 2}, {3, 1}} -->

## Scope

No event applies to a normal form:

```wl
StringRewritingEvents[{"AA" -> "A"}, "A"]
```

<!-- => {} -->

---

An empty left-hand side applies at every position, the end included:

```wl
StringRewritingEvents[{"" -> "B"}, "A"]
```

<!-- => {{1, 1}, {1, 2}} -->

---

A single rule stands for a list of one:

```wl
StringRewritingEvents["AA" -> "B", "AAA"]
```

<!-- => {{1, 1}, {1, 2}} -->

## Properties and Relations

The positions are those of <code>[StringPosition]()</code> with overlaps:

```wl
StringPosition["AAAA", "AA", Overlaps -> All]
```

<!-- => {{1, 2}, {2, 3}, {3, 4}} -->

---

Each event makes a string, and <code>[StringRewritingSuccessors]()</code> gives the distinct ones:

```wl
StringRewritingSuccessors[{"AA" -> "A"}, "AAAA"]
```

<!-- => {"AAA"} -->

---

<code>[StringReplaceList]()</code> gives the string each replacement makes:

```wl
StringReplaceList["AAAA", "AA" -> "A"]
```

<!-- => {"AAA", "AAA", "AAA"} -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.enabled"]
```

## Possible Issues

An event names a rule by its index, so a rule listed twice gives two events at each place:

```wl
StringRewritingEvents[{"A" -> "B", "A" -> "B"}, "A"]
```

<!-- => {{1, 1}, {2, 1}} -->

---

Rules and positions are counted from 1: the event the formalization writes `(2, 0)`, the third rule of System B at the first position, is `{3, 1}` here:

```wl
Last[StringRewritingEvents[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]]
```

<!-- => {3, 1} -->
