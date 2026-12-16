---
Template: Symbol
Name: TotalBranchPairCausalInvariantQ
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/TotalBranchPairCausalInvariantQ
Keywords: [total causal invariance, causal invariance, critical pair, critical pair lemma, local confluence, branch pair, string rewriting, Knuth-Bendix]
SeeAlso: [StringRewritingCriticalOverlaps, BranchPairCausalInvariantQ, GraphCausalInvariantQ, LocallyConfluentQ, ConfluentQ, StringRewritingUnresolvedBranchPairs, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations, CausalGraphs, MultiwaySystems]
---

## Usage

<code>[TotalBranchPairCausalInvariantQ]()[*rules*]</code> gives `True` when every branch pair of every string resolves under the string rewriting *rules*, and `False` otherwise.

<!-- #| annotation: 26.12.16: Design review - TotalBranchPairCausalInvariantQ computes the formal definition TotalBranchPairCausalInvariant of the formal environment, decided through the critical pairs, which the formalization proves equivalent (totalBranchPairCausalInvariant_iff_criticalPairsJoinable). Joinability of one pair is a search from both reducts; True once the two searches meet, False once both complete apart, and undecided otherwise, in which case the function returns unevaluated unless another pair already decides False. Prior art: the Function Repository's TotalCausalInvariantQ tests a multiway system after a fixed number of steps from its canonical branch pairs, and WolframInstitute/PureMath's StringRewritingLocallyConfluentQ decides the same property from the critical pairs with its own search bounds; this one follows the formal definition, decides exactly when each join is decided, and reports an undecided pair by name. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- <code>[TotalBranchPairCausalInvariantQ]()[*rules*]</code> computes the definition `WolframPhysics.StringSystem.TotalBranchPairCausalInvariant` of the formal environment: every branch pair of every string resolves, which is local confluence of the whole rewriting relation. It is total causal invariance, causal invariance "for all possible initial conditions" in section 5.2 of the Technical Introduction, read as branch pairs.
- Two events whose left-hand sides do not overlap commute, so a branch pair can fail to resolve only where two left-hand sides overlap. Every branch pair of every string resolves exactly when each critical pair of <code>[StringRewritingCriticalOverlaps]()</code> joins: the critical pair lemma for strings, the finite test of section 5.5, proved as `totalBranchPairCausalInvariant_iff_criticalPairsJoinable`.
- Whether a critical pair joins is searched from both of its reducts, up to `"StateLimit"` states from each. The test gives `False` as soon as a pair is found not to join, `True` when every pair joins, and otherwise issues a message naming the first undecided pair and returns unevaluated.
- Total causal invariance is local confluence, not confluence: a system can resolve every branch pair and still reach two normal forms when it does not terminate.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states each search from a reduct finds before it stops |

- Arguments that are not string rules give `False`.

## Basic Examples

System B' resolves every branch pair of every string (`systemB'_totalBranchPairCausalInvariant`):

```wl
TotalBranchPairCausalInvariantQ[{"AA" -> "A"}]
```

<!-- => True -->

---

The rule of System A' overlaps itself on `"AAA"`, whose reducts `"BA"` and `"AB"` never join:

```wl
TotalBranchPairCausalInvariantQ[{"AA" -> "B"}]
```

<!-- => False -->

## Scope

System Four resolves every branch pair of every string (`systemFour_totalBranchPairCausalInvariant`):

```wl
TotalBranchPairCausalInvariantQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}]
```

<!-- => True -->

---

System B does too:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}]
```

<!-- => True -->

---

Two rules with one left-hand side make a branch pair on it, which for System A never resolves:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C"}]
```

<!-- => False -->

---

Rules with no overlapping left-hand sides have no critical pair, so every branch pair resolves, even for a system that does not terminate:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "AA"}]
```

<!-- => True -->

## Options

### "StateLimit"

The critical pair on `"A"` of these rules joins only after `"C"` rewrites three times, which a search limited to 2 states does not see:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C", "C" -> "D", "D" -> "E", "E" -> "B"}, "StateLimit" -> 2]
```

<!-- => TotalBranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C", "C" -> "D", "D" -> "E", "E" -> "B"}, "StateLimit" -> 2]; the message TotalBranchPairCausalInvariantQ::joinlimit is issued and the expression returns unevaluated -->

---

With the default limit it does:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C", "C" -> "D", "D" -> "E", "E" -> "B"}]
```

<!-- => True -->

## Properties and Relations

The critical pairs the test decides through, one for System A':

```wl
StringRewritingCriticalOverlaps[{"AA" -> "B"}]
```

<!-- => {<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"BA", "AB"}|>} -->

---

On a single string, the test is <code>[BranchPairCausalInvariantQ]()</code>:

```wl
BranchPairCausalInvariantQ[{"AA" -> "B"}, "AAA"]
```

<!-- => False -->

---

Total causal invariance does not give confluence without termination: System Four is not confluent from `"B"` (`systemFour_not_confluentFrom`):

```wl
ConfluentQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => False -->

---

Nor does it give isomorphic causal graphs: System B' is not graph causal invariant from `"AAAA"` (`causalOrder_depends_on_updatingOrder_of_total`):

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => False -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.TotalBranchPairCausalInvariant"]
```

---

The critical pair lemma it decides through, a theorem of the environment:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.totalBranchPairCausalInvariant_iff_criticalPairsJoinable"]
```

## Possible Issues

The critical pair on `"A"` of these rules has the reducts `"AA"` and `"B"`; `"B"` is a normal form, and the strings reachable from `"AA"` never end and never include it, so the search cannot decide the pair:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "AA", "A" -> "B"}]
```

<!-- => TotalBranchPairCausalInvariantQ[{"A" -> "AA", "A" -> "B"}]; the message TotalBranchPairCausalInvariantQ::joinlimit is issued and the expression returns unevaluated -->

---

The test takes no starting string; with one the expression returns unevaluated:

```wl
TotalBranchPairCausalInvariantQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => TotalBranchPairCausalInvariantQ[{"AA" -> "A"}, "AAAA"] -->
