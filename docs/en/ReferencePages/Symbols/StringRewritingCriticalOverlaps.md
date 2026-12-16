---
Template: Symbol
Name: StringRewritingCriticalOverlaps
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingCriticalOverlaps
Keywords: [critical pair, critical pair lemma, overlap, string rewriting, total causal invariance, local confluence, Knuth-Bendix, branch pair]
SeeAlso: [TotalBranchPairCausalInvariantQ, StringRewritingUnresolvedBranchPairs, StringRewritingEvents, StringRewritingSuccessors, LocallyConfluentQ, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations, CausalGraphs, MultiwaySystems]
---

## Usage

<code>[StringRewritingCriticalOverlaps]()[*rules*]</code> gives the critical overlaps of the string rewriting *rules*, each as an association of the overlap, the two events on it and the two strings they make, its critical pair.

<!-- #| annotation: 26.12.16: Design review - StringRewritingCriticalOverlaps computes the critical pairs of the formal environment, criticalPairs, with its events counted from 1: every proper overlap of two left-hand sides, a rule with itself at a nonzero shift, and every left-hand side inside another, an empty one strictly inside included, since an empty left-hand side is a rule here as in the formalization. Each pair is a string with two events on it, so the reducts are the two successors a reader can recompute with StringRewritingRun. Named for the overlaps, not the pairs, because WolframInstitute/PureMath exports StringRewritingCriticalPairs, and the two paclets load together without one name shadowing the other. Prior art: PureMath's StringRewritingCriticalPairs, whose records carry "Peak", "Reducts", "Rules", "Positions" and "Type", which rejects an empty left-hand side, and which removes pairs repeated up to the order of their reducts. The Function Repository's CanonicalBranchPairs gives the canonical branch pairs of a rule set, resolved after a number of steps. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- A critical pair is a string on which two events overlap, with the two strings they make of it. The overlaps are every proper overlap of two left-hand sides, a rule with itself at a nonzero shift included, and every left-hand side inside another.
- Each pair is an association with the keys `"Overlap"`, the shortest string holding both left-hand sides, `"Events"`, the two events `{rule, position}` on it, counted from 1, and `"Reducts"`, the strings the two events make of it.
- Events whose left-hand sides do not overlap commute, so every branch pair of every string resolves exactly when each critical pair joins: the critical pair lemma for strings, the finite test section 5.5 of the Technical Introduction describes, proved as `totalBranchPairCausalInvariant_iff_criticalPairsJoinable`. <code>[TotalBranchPairCausalInvariantQ]()</code> decides it.
- <code>[StringRewritingCriticalOverlaps]()</code> computes the definition `WolframPhysics.StringSystem.criticalPairs` of the formal environment.
- An empty left-hand side strictly inside another is a critical pair; at either end of another it commutes and is not.
- The pairs are found from the left-hand sides alone, with no search, and the function takes no options.

## Basic Examples

The rule of System A' overlaps itself on `"AAA"`:

```wl
StringRewritingCriticalOverlaps[{"AA" -> "B"}]
```

<!-- => {<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"BA", "AB"}|>} -->

---

In System B, `"A"` and `"B"` each sit inside `"AB"`:

```wl
StringRewritingCriticalOverlaps[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}]
```

<!-- => {<|"Overlap" -> "AB", "Events" -> {{1, 1}, {3, 1}}, "Reducts" -> {"XB", "XY"}|>, <|"Overlap" -> "AB", "Events" -> {{2, 2}, {3, 1}}, "Reducts" -> {"AY", "XY"}|>} -->

## Scope

The two reducts of the self-overlap of System B' are the same string, so the pair joins at once (`systemB'_criticalPairs`):

```wl
StringRewritingCriticalOverlaps[{"AA" -> "A"}]
```

<!-- => {<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"AA", "AA"}|>} -->

---

Two rules with one left-hand side make a pair on it:

```wl
StringRewritingCriticalOverlaps[{"A" -> "B", "A" -> "C"}]
```

<!-- => {<|"Overlap" -> "A", "Events" -> {{1, 1}, {2, 1}}, "Reducts" -> {"B", "C"}|>} -->

---

A left-hand side of one letter cannot overlap itself:

```wl
StringRewritingCriticalOverlaps[{"A" -> "AA"}]
```

<!-- => {} -->

---

An empty left-hand side between the two letters of another overlaps it:

```wl
StringRewritingCriticalOverlaps[{"" -> "B", "AC" -> "D"}]
```

<!-- => {<|"Overlap" -> "AC", "Events" -> {{1, 2}, {2, 1}}, "Reducts" -> {"ABC", "D"}|>} -->

## Properties and Relations

<code>[TotalBranchPairCausalInvariantQ]()</code> decides from the critical pairs whether every branch pair of every string resolves; the pair of System A' does not join:

```wl
TotalBranchPairCausalInvariantQ[{"AA" -> "B"}]
```

<!-- => False -->

---

The reducts of a pair are successors of its overlap:

```wl
StringRewritingSuccessors[{"AA" -> "B"}, "AAA"]
```

<!-- => {"BA", "AB"} -->

---

The overlap of System A' is the start from which its branch pair never resolves:

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "B"}, "AAA"]
```

<!-- => {<|"State" -> "AAA", "Reducts" -> {"BA", "AB"}|>} -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.criticalPairs"]
```

## Possible Issues

The positions in `"Events"` are positions in `"Overlap"`, counted from 1, not in any longer string the overlap occurs in:

```wl
First[StringRewritingCriticalOverlaps[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}]]["Events"]
```

<!-- => {{1, 1}, {3, 1}} -->

---

An empty left-hand side at either end of another commutes with it and makes no pair:

```wl
StringRewritingCriticalOverlaps[{"" -> "B", "A" -> "C"}]
```

<!-- => {} -->
