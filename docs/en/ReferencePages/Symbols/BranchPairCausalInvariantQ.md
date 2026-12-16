---
Template: Symbol
Name: BranchPairCausalInvariantQ
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/BranchPairCausalInvariantQ
Keywords: [causal invariance, branch pair, branch pair resolution, local confluence, string rewriting, multiway system, common successor]
SeeAlso: [GraphCausalInvariantQ, TotalBranchPairCausalInvariantQ, LocallyConfluentQ, ConfluentQ, StringRewritingUnresolvedBranchPairs, StringRewritingCriticalOverlaps, WolframPhysicsEnvironment]
RelatedGuides: [CausalInvariance, FormalFoundations, CausalGraphs, WolframPhysics]
---

## Usage

<code>[BranchPairCausalInvariantQ]()[*rules*, *s*]</code> gives `True` when every branch pair of every state reachable from the string *s* resolves under the string rewriting *rules*, and `False` otherwise.

<!-- #| annotation: 26.12.16: Design review - BranchPairCausalInvariantQ computes the formal definition BranchPairCausalInvariant of the formal environment, which is defined to be local confluence on the states reachable from the start, so it gives the answer of LocallyConfluentQ; it is a symbol of its own so that the two readings of causal invariance stand side by side under their own names, with messages under this one. Prior art: the Function Repository's CausalInvariantQ and BranchPairResolutions test branch pairs after a fixed number of steps, so a pair that resolves later counts as unresolved and the answer can change with the step count; this decides exactly or returns unevaluated. -->

## Details & Options

- The string rewriting *rules* are a list of string rules `lhs -> rhs`, and a single rule stands for a list of one.
- A branch pair is two events at one state that give distinct strings, "a pair of edges from a single node in the multiway graph" in the words of the wolframphysics.org glossary. It resolves when the two strings have a common reduct.
- <code>[BranchPairCausalInvariantQ]()[*rules*, *s*]</code> computes the definition `WolframPhysics.StringSystem.BranchPairCausalInvariant` of the formal environment: causal invariance as the Technical Introduction states it in section 5.5, "whether all branch pairs that can be generated will eventually resolve". It is local confluence on the states reachable from *s*, and gives the same answer as <code>[LocallyConfluentQ]()</code>.
- The branch-pair reading and the graph reading of <code>[GraphCausalInvariantQ]()</code> are independent: neither implies the other, even for terminating systems (`not_graphCausalInvariant_iff_branchPair`).
- With termination, resolving every branch pair makes every two branches meet again, which is confluence (`confluentFrom_of_branchPairCausalInvariant`, by Newman's lemma); without termination it does not.
- The test decides once the exploration of the states reachable from *s* completes, and otherwise issues a message and returns unevaluated.
- The following option can be given:

|   |   |   |
|---|---|---|
| `"StateLimit"` | `1000` | the number of states the exploration from *s* finds before it stops |

- Arguments that are not string rules with a string give `False`.

## Basic Examples

System B resolves its branch pairs at `"XY"` (`systemB_branchPairCausalInvariant`):

```wl
BranchPairCausalInvariantQ[{"A" -> "X", "B" -> "Y", "AB" -> "XY"}, "AB"]
```

<!-- => True -->

---

The branch pair of System A, `"B"` and `"C"`, never resolves (`systemA_not_branchPairCausalInvariant`):

```wl
BranchPairCausalInvariantQ[{"A" -> "B", "A" -> "C"}, "A"]
```

<!-- => False -->

## Scope

System Four resolves every branch pair from `"B"`, though it does not terminate (`systemFour_branchPairCausalInvariant`):

```wl
BranchPairCausalInvariantQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => True -->

---

System A' does not (`systemA'_not_branchPairCausalInvariant`):

```wl
BranchPairCausalInvariantQ[{"AA" -> "B"}, "AAA"]
```

<!-- => False -->

---

System B' does (`systemB'_branchPairCausalInvariant`):

```wl
BranchPairCausalInvariantQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => True -->

## Options

### "StateLimit"

Reducing ten letters one at a time passes through ten states, more than a limit of 5:

```wl
BranchPairCausalInvariantQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]
```

<!-- => BranchPairCausalInvariantQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 5]; the message BranchPairCausalInvariantQ::statelimit is issued and the expression returns unevaluated -->

---

With a limit of 20 the exploration completes:

```wl
BranchPairCausalInvariantQ[{"AA" -> "A"}, "AAAAAAAAAA", "StateLimit" -> 20]
```

<!-- => True -->

## Properties and Relations

System B' resolves every branch pair from `"AAAA"`, and its updating orders still give non-isomorphic causal graphs (`causalOrder_depends_on_updatingOrder`):

```wl
GraphCausalInvariantQ[{"AA" -> "A"}, "AAAA"]
```

<!-- => False -->

---

Without termination, branches need not meet again: System Four is not confluent from `"B"` (`systemFour_not_confluentFrom`):

```wl
ConfluentQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]
```

<!-- => False -->

---

The branch pairs that never resolve are the witnesses of a `False`:

```wl
StringRewritingUnresolvedBranchPairs[{"AA" -> "B"}, "AAA"]
```

<!-- => {<|"State" -> "AAA", "Reducts" -> {"BA", "AB"}|>} -->

---

<code>[TotalBranchPairCausalInvariantQ]()</code> asks the same of every string, through the critical pairs of the rules:

```wl
TotalBranchPairCausalInvariantQ[{"AA" -> "B"}]
```

<!-- => False -->

---

The definition it computes, as the formal environment states it, which <code>[WolframPhysicsEnvironment]()</code> gives:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.BranchPairCausalInvariant"]
```

## Possible Issues

A system that grows without ever repeating a state never completes its exploration; with a limit of 50 states the test issues a message and returns unevaluated:

```wl
BranchPairCausalInvariantQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]
```

<!-- => BranchPairCausalInvariantQ[{"A" -> "AA"}, "A", "StateLimit" -> 50]; the message BranchPairCausalInvariantQ::statelimit is issued and the expression returns unevaluated -->

---

The same system has no critical pair, so every branch pair of every string resolves, and the question from every string is decided:

```wl
TotalBranchPairCausalInvariantQ[{"A" -> "AA"}]
```

<!-- => True -->
