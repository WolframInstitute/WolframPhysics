---
Template: Symbol
Name: StringRewritingRun
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingRun
Keywords: [run, updating order, evolution, event, string rewriting, causal dependency, consumed, produced, token]
SeeAlso: [StringRewritingCausalGraph, StringRewritingCompleteRuns, StringRewritingEvents, GraphCausalInvariantQ, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations]
---

## Usage

<code>[StringRewritingRun]()[*rules*, *s*, {$e_1$, $e_2$, …}]</code> applies the events $e_i$ of the string rewriting *rules* to the string *s* in turn and gives the strings of the run and what each event consumed.

<!-- #| annotation: 26.12.16: Design review - StringRewritingRun computes the formal definitions run and applyTagged of the formal environment: every character carries the place of the event that produced it, 0 for the start, and an event records the tags of the characters it consumes. "ConsumedFrom" keeps one entry per consumed character, in order, rather than a set of events, because the formalization does and because the causal graph needs only that list. A run that cannot continue is a Failure that names the event and the state, rather than a partial run. Prior art: the Function Repository's WolframModel evolves hypergraphs with an "EventOrderingFunction" and records which events created and destroyed each edge; this is the same bookkeeping for strings, with the updating order given explicitly as the list of events. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- An event is `{rule, position}`: the index of a rule and the position where its left-hand side starts in the current string, both counted from 1. Each event applies to the string the one before it left.
- The result is an association with the keys `"States"`, the strings of the run from *s* to its end, and `"ConsumedFrom"`, one list for each event.
- The list of an event in `"ConsumedFrom"` has one entry for each character it consumed, in order: the place in the run of the event that produced the character, or 0 for a character of *s*.
- <code>[StringRewritingRun]()</code> computes the definitions `WolframPhysics.StringSystem.run` and `WolframPhysics.StringSystem.applyTagged` of the formal environment, whose rules, positions and events are counted from 0.
- <code>[StringRewritingCausalGraph]()</code> draws the causal graph of the run from `"ConsumedFrom"`.
- When an event does not apply, the result is a <code>[Failure]()</code> tagged `"EventNotApplicable"` that names the first such event and the string it did not apply to.
- Arguments that are not string rules, a string and a list of events of positive integers return unevaluated.

## Basic Examples

System B' reduced left to right: each event consumes the character the one before it produced and a character of `"AAAA"`:

```wl
StringRewritingRun[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 1}, {1, 1}}]
```

<!-- => <|"States" -> {"AAAA", "AAA", "AA", "A"}, "ConsumedFrom" -> {{0, 0}, {1, 0}, {2, 0}}|> -->

---

Reduced in pairs first, the last event consumes the characters of the first two:

```wl
StringRewritingRun[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]
```

<!-- => <|"States" -> {"AAAA", "AAA", "AA", "A"}, "ConsumedFrom" -> {{0, 0}, {0, 0}, {1, 2}}|> -->

## Scope

The complete run of System B with one event:

```wl
StringRewritingRun[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", {{3, 1}}]
```

<!-- => <|"States" -> {"AB", "XY"}, "ConsumedFrom" -> {{0, 0}}|> -->

---

Its run through `"XB"`, whose two events depend on nothing but the start:

```wl
StringRewritingRun[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", {{1, 1}, {2, 2}}]
```

<!-- => <|"States" -> {"AB", "XB", "XY"}, "ConsumedFrom" -> {{0}, {0}}|> -->

---

An event of an empty left-hand side consumes nothing:

```wl
StringRewritingRun[{"" -> "B"}, "A", {{1, 2}}]
```

<!-- => <|"States" -> {"A", "AB"}, "ConsumedFrom" -> {{}}|> -->

---

The run of no events is the start alone:

```wl
StringRewritingRun[{"AA" -> "A"}, "AAAA", {}]
```

<!-- => <|"States" -> {"AAAA"}, "ConsumedFrom" -> {}|> -->

## Properties and Relations

The causal graph of the run reduced in pairs first, read off `"ConsumedFrom"`:

```wl
StringRewritingCausalGraph[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]
```

---

A run is complete when no event applies to its last string:

```wl
StringRewritingEvents[{"AA" -> "A"}, Last[StringRewritingRun[{"AA" -> "A"}, "AAAA", {{1, 1}, {1, 2}, {1, 1}}]["States"]]]
```

<!-- => {} -->

---

<code>[StringRewritingCompleteRuns]()</code> lists every complete run; System B' has six from `"AAAA"`:

```wl
Length[StringRewritingCompleteRuns[{"AA" -> "A"}, "AAAA"]]
```

<!-- => 6 -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.run"]
```

## Possible Issues

An event that does not apply gives a <code>[Failure]()</code> naming it:

```wl
failure = StringRewritingRun[{"AA" -> "A"}, "AAAA", {{1, 3}, {1, 3}}]
```

The second event, `{1, 3}`, does not apply to `"AAA"`, which is only three characters long:

```wl
failure["MessageParameters"]
```

<!-- => {2, {1, 3}, "AAA"} -->

---

Rules and positions are counted from 1, so an event written as the formalization counts, from 0, does not match and the expression returns unevaluated:

```wl
StringRewritingRun[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", {{2, 0}}]
```

<!-- => StringRewritingRun[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB", {{2, 0}}] -->
