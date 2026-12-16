---
Template: Symbol
Name: StringRewritingUnresolvedBranchPairs
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/StringRewritingUnresolvedBranchPairs
Keywords: [branch pair, unresolved branch pair, local confluence, causal invariance, string rewriting, common reduct, witness]
SeeAlso: [LocallyConfluentQ, BranchPairCausalInvariantQ, StringRewritingCriticalOverlaps, StringRewritingReachableNormalForms, StringRewritingStateGraph]
RelatedGuides: [CausalInvariance, FormalFoundations, RewritingAndConfluence, MultiwaySystems]
---

## Usage

<code>[StringRewritingUnresolvedBranchPairs]()[*rules*, *s*]</code> gives the branch pairs of the strings reachable from the string *s* under the string rewriting *rules* that never resolve.

<!-- #| annotation: 26.12.16: Design review - StringRewritingUnresolvedBranchPairs is the witness side of LocallyConfluentQ and BranchPairCausalInvariantQ: it lists the pairs that refute the formal definition LocallyConfluentFrom of the formal environment, each pair once, at each string where it occurs. A pair counts as unresolved only when its two strings have no common reduct at all, which the complete exploration decides; there is no step bound after which a pair is declared unresolved. Prior art: the Function Repository's BranchPairResolutions sorts the branch pairs of a multiway system into resolved and unresolved after a fixed number of steps, so a pair that resolves later is listed as unresolved there. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- A branch pair is two distinct strings that events make of one string. It resolves when the two have a common reduct, reached in any number of steps from each.
- Each unresolved pair is an association with the keys `"State"`, the string the two branches leave, and `"Reducts"`, the two strings, in the order of the events that make them.
- The list is empty exactly when <code>[LocallyConfluentQ]()[*rules*, *s*]</code> and <code>[BranchPairCausalInvariantQ]()[*rules*, *s*]</code> give `True`; otherwise its pairs are the witnesses of their `False`.
- When the exploration finds more than `"StateLimit"` strings before it completes, the result is a <code>[Failure]()</code> tagged `"StateLimitReached"`.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- Arguments that are not string rules with a string return unevaluated.

## Basic Examples

The one branch pair of System A never resolves:

```wl
StringRewritingUnresolvedBranchPairs[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => {<|"State" -> "A", "Reducts" -> {"B", "C"}|>} -->

---

Neither does the branch pair of System A':

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "B"}, "AAA"]
```

<!-- => {<|"State" -> "AAA", "Reducts" -> {"BA", "AB"}|>} -->

## Scope

Every branch pair of System B resolves:

```wl
StringRewritingUnresolvedBranchPairs[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => {} -->

---

So does every branch pair of System Four, though it does not terminate:

```wl
StringRewritingUnresolvedBranchPairs[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => {} -->

---

From `"AAAA"` the rule `"AA" -> "B"` makes three strings; `"BAA"` and `"AAB"` both lead to `"BB"`, and the other two pairs never resolve:

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "B"}, "AAAA"]
```

<!-- => {<|"State" -> "AAAA", "Reducts" -> {"BAA", "ABA"}|>, <|"State" -> "AAAA", "Reducts" -> {"ABA", "AAB"}|>} -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5, and the result is a <code>[Failure]()</code>:

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

---

With a limit of 20 the exploration completes and finds no unresolved pair:

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 20]
```

<!-- => {} -->

## Properties and Relations

An unresolved pair is a `False` of <code>[LocallyConfluentQ]()</code>:

```wl
LocallyConfluentQ[{"AA" -> "B"}, "AAAA"]
```

<!-- => False -->

---

The two strings of an unresolved pair of System A' are distinct normal forms:

```wl
StringRewritingReachableNormalForms[{"AA" -> "B"}, "AAA"]
```

<!-- => {"BA", "AB"} -->

## Possible Issues

A system that grows without repeating a state never completes its exploration, and the result is a <code>[Failure]()</code> tagged `"StateLimitReached"`:

```wl
StringRewritingUnresolvedBranchPairs[{"A" -> "AA"}, "A", "StateLimit" -> 50]["Tag"]
```

<!-- => "StateLimitReached" -->

---

Only strings reachable from *s* are examined; from `"BA"` System A' has no branch pair at all:

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "B"}, "BA"]
```

<!-- => {} -->
