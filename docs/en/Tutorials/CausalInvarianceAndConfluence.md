---
Template: TechNote
Name: CausalInvarianceAndConfluence
Title: Causal Invariance and Confluence
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/tutorial/CausalInvarianceAndConfluence
Keywords: [causal invariance, total causal invariance, confluence, local confluence, termination, Newman's lemma, branch pair, critical pair, critical pair lemma, causal graph, causal order, updating order, string rewriting, binary operation, associativity, completion, formalization]
RelatedGuides: [FormalFoundations, CausalInvariance, RewritingAndConfluence, CausalGraphs]
RelatedTutorials: [FormalClaims]
---

The Wolfram Physics Project uses "causal invariance" for two properties that are not equivalent: every updating order of a rewriting system gives an isomorphic causal graph, or every branch pair resolves. Termination, local confluence and confluence, the standard notions of rewriting theory, are what both readings are measured against. Five small string rewriting systems settle how these properties relate: System A is graph causal invariant and not confluent, System B is confluent and not graph causal invariant, System B' gives two non-isomorphic causal graphs although every branch pair of every string resolves, and System Four is locally confluent and not confluent. The string systems of binary operations show the two readings parting for every operation, and completing System A gains confluence and loses graph causal invariance. Each fact below is computed by a function of the paclet and is a theorem of the formal environment <code>[WolframPhysicsEnvironment]()</code> gives, named beside the cell; every name stands under `WolframPhysics.`, and each section ends with its theorems as the environment states them.

## Two Readings of Causal Invariance

The graph reading compares causal graphs. The wolframphysics.org glossary defines causal invariance as "a property of multiway graphs whereby all possible paths yield the isomorphic causal graphs"; Gorard's Definition 9 in [arXiv 2004.14810](https://arxiv.org/abs/2004.14810) asks that the causal graphs of every path "are all, eventually, isomorphic as directed, acyclic graphs"; and Piskunov's bulletin [Confluence and Causal Invariance](https://bulletins.wolframphysics.org/2020/11/confluence-and-causal-invariance/) states it for evolutions that terminate: "the causal graphs for singleway evolutions with any possible event ordering functions are isomorphic". <code>[GraphCausalInvariantQ]()</code> decides this reading, the definition `GraphCausalInvariant` of the formalization: every complete run from a start has an isomorphic causal graph.

The branch-pair reading compares states. Section 5.5 of the [Technical Introduction](https://www.wolframphysics.org/technical-introduction/) says "the question of whether a system is causal invariant is then equivalent to the question of whether all branch pairs that can be generated will eventually resolve, in the sense that there is a common successor for both members of the pair", and the glossary defines a branch pair as "a pair of edges from a single node in the multiway graph". A branch pair is a divergence of one step, so this reading is local confluence on the states reachable from the start. <code>[BranchPairCausalInvariantQ]()</code> decides it, the definition `BranchPairCausalInvariant`.

Section 5.2 defines total causal invariance as causal invariance "for all possible initial conditions", and describes it as "essentially the confluence property discussed in the theory of term-rewriting systems". Read with branch pairs, it is local confluence of the whole rewriting relation, which <code>[TotalBranchPairCausalInvariantQ]()</code> decides, the definition `TotalBranchPairCausalInvariant`. Section 6.3 says that "as implied by causal invariance, every pair of paths that diverge must reconverge", which read literally is confluence, stronger than local confluence.

In both readings the causal graph is the one section 5.7 defines: its vertices are the events of one run, with an edge from one event to another when "all or part of its input comes from the output of the other event".

### When a Run Can Continue Forever

For a fixed initial state, the graph reading for nonterminating systems compares all fair maximal runs. A maximal run is either a finite run ending in a normal form or an infinite run. Every complete finite run qualifies. An infinite run is fair if every enabled match is eventually used or ceases to be enabled. A match follows the same tokens as their positions change. Graph causal invariance in this sense means that the directed causal graphs of any two such runs are isomorphic.

For example, from `"A"` the rules `"A" -> "B"` and `"A" -> "A"` allow a single event ending at `"B"` and an infinite chain of events replacing `"A"` with a fresh `"A"`. The chain is fair because each replacement consumes the token of the competing match. The one-event graph and the infinite chain cannot be isomorphic. Comparing only infinite runs would miss this pair.

The definition `GraphCausalInvariant` in the shipped environment compares complete finite runs. <code>[GraphCausalInvariantQ]()</code> decides that property for terminating systems. It does not decide the extension to fair maximal runs.

## Strings, Events and States

A string rewriting system is a list of rules between strings. An event applies one rule at one position, both counted from 1. System B has three rules:

```wl
systemB = {"A" -> "X", "B" -> "Y", "AB" -> "XY"}
```

<!-- => {"A" -> "X", "B" -> "Y", "AB" -> "XY"} -->

Three events apply to `"AB"`, the third rule replacing the whole string:

```wl
StringRewritingEvents[systemB, "AB"]
```

<!-- => {{1, 1}, {2, 2}, {3, 1}} -->

The state graph has the strings reachable from the start as vertices and an edge for each event:

```wl
StringRewritingStateGraph[systemB, "AB"]
```

The rewriting notions are about every chain of steps through this graph. The rules terminate from a string when no infinite chain starts there (`TerminatingFrom`); they are locally confluent from it when any two one-step reducts of a reachable state have a common reduct (`LocallyConfluentFrom`), and confluent when any two reducts do (`ConfluentFrom`). The definition `BranchPairCausalInvariant` is `LocallyConfluentFrom`, so <code>[BranchPairCausalInvariantQ]()</code> and <code>[LocallyConfluentQ]()</code> give the same answers. System B terminates from `"AB"`:

```wl
TerminatingQ[systemB, "AB"]
```

<!-- => True -->

The environment of the formalization, which holds the definitions and the theorems below:

```wl
env = WolframPhysicsEnvironment[]
```

In a statement about strings, `Step[S]` is the one-step relation of the system <code>S</code>. The expression `Reachable[r, x, y]` means that zero or more steps of <code>r</code> lead from *x* to *y*. In particular, a state is reachable from itself.

Display the statements and proofs with shorter names and logical symbols. The alphabet and its test for equality are implicit where the system determines them. <code>[Interpretation]()</code> keeps the original declaration or proof behind the displayed formula:

```wl
#| collapse: input
compact[expression_] := Module[{names, labels, display},
    names = DeleteDuplicates[Cases[expression, s_String /;
        StringStartsQ[s, "WolframPhysics."], Infinity, Heads -> True]];
    labels = StringReplace[names,
        StartOfString ~~ ("WolframPhysics.StringSystem." | "WolframPhysics.") -> ""];
    display = DeleteCases[expression,
        HoldPattern["inst" -> ("WolframPhysics.instDecidableEqLetter" | "instDecidableEqBool")], Infinity];
    display = display /. HoldPattern[Construct[h_, "WolframPhysics.Letter",
        "WolframPhysics.instDecidableEqLetter", args__]] :> h[args];
    Interpretation[display /. Thread[names -> labels] /.
        {"Eq" -> Equal, "And" -> And, "Not" -> Not, "Iff" -> Equivalent,
         "Relation.ReflTransGen" -> "Reachable"}, expression]
]
```

Confluence from a string, as the environment defines it: any two states reachable from it have a common reduct:

```wl
compact[env["WolframPhysics.ConfluentFrom"]]
```

## System A: Graph Causal Invariant, Not Confluent

System A rewrites `"A"` in two ways:

```wl
systemA = {"A" -> "B", "A" -> "C"}
```

<!-- => {"A" -> "B", "A" -> "C"} -->

Its state graph is one branch pair whose ends are normal forms:

```wl
StringRewritingStateGraph[systemA, "A"]
```

Each complete run is a single event:

```wl
StringRewritingCompleteRuns[systemA, "A"]
```

<!-- => {{{1, 1}}, {{2, 1}}} -->

So each causal graph is a single vertex, and all of them are isomorphic (`systemA_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[systemA, "A"]
```

<!-- => True -->

The branch pair never resolves, since `"B"` and `"C"` have no common reduct (`systemA_not_branchPairCausalInvariant`):

```wl
StringRewritingUnresolvedBranchPairs[systemA, "A"]
```

<!-- => {<|"State" -> "A", "Reducts" -> {"B", "C"}|>} -->

Two distinct normal forms are reachable, so System A is not confluent (`systemA_not_confluentFrom`):

```wl
ConfluentQ[systemA, "A"]
```

<!-- => False -->

The same happens with one rule and no redundancy. System A' has the single rule `"AA" -> "B"`:

```wl
systemAPrime = {"AA" -> "B"}
```

<!-- => {"AA" -> "B"} -->

From `"AAA"` it has two complete runs of one event each, and is graph causal invariant (`systemA'_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[systemAPrime, "AAA"]
```

<!-- => True -->

Yet it reaches two normal forms (`systemA'_not_confluentFrom`):

```wl
StringRewritingReachableNormalForms[systemAPrime, "AAA"]
```

<!-- => {"BA", "AB"} -->

Graph causal invariance therefore does not give a unique normal form, even for a terminating system (`not_graphCausalInvariant_unique_normalForm`). The glossary's statement that in a terminating system causal invariance makes the answer the same whatever path is taken holds under the branch-pair reading only.

The theorems of this section, as the environment states them. System A is graph causal invariant from `"A"`:

```wl
compact[env["WolframPhysics.systemA_graphCausalInvariant"]]
```

And not confluent from it:

```wl
compact[env["WolframPhysics.systemA_not_confluentFrom"]]
```

So graph causal invariance and termination together do not give a unique normal form:

```wl
compact[env["WolframPhysics.not_graphCausalInvariant_unique_normalForm"]]
```

## System B: Confluent, Not Graph Causal Invariant

Every branch pair of System B resolves at `"XY"`, and with termination it is confluent (`systemB_branchPairCausalInvariant`, `systemB_confluentFrom`):

```wl
ConfluentQ[systemB, "AB"]
```

<!-- => True -->

Its complete runs are the two through `"XB"` and `"AY"`, with two events each, and the run of the single event `{3, 1}`:

```wl
StringRewritingCompleteRuns[systemB, "AB"]
```

<!-- => {{{1, 1}, {2, 2}}, {{2, 2}, {1, 1}}, {{3, 1}}} -->

The run through `"XB"` has two independent events:

```wl
StringRewritingCausalGraph[systemB, "AB", {{1, 1}, {2, 2}}]
```

The run of one event has a causal graph of one vertex:

```wl
StringRewritingCausalGraph[systemB, "AB", {{3, 1}}]
```

Graphs with different numbers of vertices are not isomorphic (`systemB_not_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[systemB, "AB"]
```

<!-- => False -->

Systems A and B are both terminating, so for terminating systems neither reading implies the other. The formalization proves this with the single-rule systems A' and B' as its witnesses (`not_graphCausalInvariant_iff_branchPair`).

The theorems of this section, as the environment states them. System B is confluent from `"AB"`:

```wl
compact[env["WolframPhysics.systemB_confluentFrom"]]
```

And not graph causal invariant from it:

```wl
compact[env["WolframPhysics.systemB_not_graphCausalInvariant"]]
```

For terminating systems neither reading implies the other:

```wl
compact[env["WolframPhysics.not_graphCausalInvariant_iff_branchPair"]]
```

## System B': Two Updating Orders, Two Causal Orders

System B' has one rule, which halves a run of letters:

```wl
systemBPrime = {"AA" -> "A"}
```

<!-- => {"AA" -> "A"} -->

Two events at one place give the same string, two events one place apart give the same string either way, and events further apart commute, so every branch pair of every string resolves (`systemB'_totalBranchPairCausalInvariant`):

```wl
TotalBranchPairCausalInvariantQ[systemBPrime]
```

<!-- => True -->

From `"AAAA"` every path leads to `"A"`:

```wl
StringRewritingStateGraph[systemBPrime, "AAAA"]
```

The rules terminate and are confluent from `"AAAA"` (`systemB'_terminatingFrom`, `systemB'_confluentFrom`):

```wl
ConfluentQ[systemBPrime, "AAAA"]
```

<!-- => True -->

Reducing left to right applies the rule at position 1 three times:

```wl
leftToRight = {{1, 1}, {1, 1}, {1, 1}}
```

<!-- => {{1, 1}, {1, 1}, {1, 1}} -->

Reducing in pairs first applies it at positions 1 and 2 and then joins the two halves:

```wl
pairsFirst = {{1, 1}, {1, 2}, {1, 1}}
```

<!-- => {{1, 1}, {1, 2}, {1, 1}} -->

Both are complete runs of three events (`systemB'_leftToRight_complete`, `systemB'_pairsFirst_complete`). <code>[StringRewritingRun]()</code> records, for each event, which events produced the characters it consumed, 0 standing for the start; left to right, each event consumes the output of the one before it:

```wl
StringRewritingRun[systemBPrime, "AAAA", leftToRight]
```

<!-- => <|"States" -> {"AAAA", "AAA", "AA", "A"}, "ConsumedFrom" -> {{0, 0}, {1, 0}, {2, 0}}|> -->

In pairs first, the last event consumes the outputs of the first two:

```wl
StringRewritingRun[systemBPrime, "AAAA", pairsFirst]
```

<!-- => <|"States" -> {"AAAA", "AAA", "AA", "A"}, "ConsumedFrom" -> {{0, 0}, {0, 0}, {1, 2}}|> -->

The causal graph of left to right is a chain (`systemB'_leftToRight_path`):

```wl
chain = StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight]
```

The causal graph of pairs first is a V, with no path between its first two events (`systemB'_pairsFirst_no_path`):

```wl
vee = StringRewritingCausalGraph[systemBPrime, "AAAA", pairsFirst]
```

The two are not isomorphic (`systemB'_causalGraphs_not_iso`):

```wl
IsomorphicGraphQ[chain, vee]
```

<!-- => False -->

The causal graph records direct dependencies only, and the chain lacks the edge from its first event to its third (`systemB'_leftToRight_not_transitive`). The causal order of a run, the partial order a causal set is, is the transitive closure:

```wl
TransitiveClosureGraph[chain]
```

The causal orders differ too, a total order on three events against a V (`systemB'_causalOrders_not_iso`):

```wl
IsomorphicGraphQ[TransitiveClosureGraph[chain], TransitiveClosureGraph[vee]]
```

<!-- => False -->

So System B' is not graph causal invariant from `"AAAA"` (`systemB'_not_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[systemBPrime, "AAAA"]
```

<!-- => False -->

Section 6.5 of the Technical Introduction states that causal invariance "establishes that a rule produces the same causal graph independent of the particular order in which update events occurred". System B already refutes this under the branch-pair reading; System B' refutes it with a single rule that is terminating, confluent and branch-pair causal invariant from every string, so not even total causal invariance gives the same causal graph, or the same causal order (`causalOrder_depends_on_updatingOrder`, `causalOrder_depends_on_updatingOrder_of_total`).

The theorems of this section, as the environment states them. Every branch pair of every string resolves under System B':

```wl
compact[env["WolframPhysics.systemB'_totalBranchPairCausalInvariant"]]
```

Yet it is not graph causal invariant from `"AAAA"`:

```wl
compact[env["WolframPhysics.systemB'_not_graphCausalInvariant"]]
```

Its proof, the term TypeTheory's kernel checked against that statement: the run from left to right and the run of the pairs first are both complete, and an isomorphism of their causal graphs would be a contradiction:

```wl
compact[env["WolframPhysics.systemB'_not_graphCausalInvariant"]["Term"]]
```

## System Four: Locally Confluent, Not Confluent

System Four moves between `"B"` and `"C"` and leaves the cycle through `"A"` or `"X"`:

```wl
systemFour = {"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}
```

<!-- => {"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"} -->

Its state graph has a cycle and two normal forms:

```wl
StringRewritingStateGraph[systemFour, "B"]
```

Every branch pair resolves: `"A"` and `"C"` meet at `"A"`, and `"B"` and `"X"` meet at `"X"` (`systemFour_branchPairCausalInvariant`):

```wl
LocallyConfluentQ[systemFour, "B"]
```

<!-- => True -->

It is not confluent, since `"A"` and `"X"` are both reachable from `"B"` (`systemFour_not_confluentFrom`):

```wl
ConfluentQ[systemFour, "B"]
```

<!-- => False -->

The cycle is why: the rules do not terminate:

```wl
TerminatingQ[systemFour, "B"]
```

<!-- => False -->

Every branch pair of every string resolves as well (`systemFour_totalBranchPairCausalInvariant`), so under the branch-pair reading even total causal invariance does not give confluence without termination:

```wl
TotalBranchPairCausalInvariantQ[systemFour]
```

<!-- => True -->

The graph reading has no answer here: a system that does not terminate has runs that never complete, and <code>[GraphCausalInvariantQ]()</code> returns unevaluated with a message:

```wl
GraphCausalInvariantQ[systemFour, "B"]
```

<!-- => GraphCausalInvariantQ[{"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}, "B"]; the message GraphCausalInvariantQ::nonterm is issued and the expression returns unevaluated -->

System Four is the string form of a standard relation on four objects, given here as a graph:

```wl
fourObjects = Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}, VertexLabels -> Automatic, ImageSize -> 160]
```

The predicates read a graph as a rewriting relation; this one is locally confluent (`fourStep_locallyConfluent`):

```wl
LocallyConfluentQ[fourObjects]
```

<!-- => True -->

And not confluent (`fourStep_not_confluent`):

```wl
ConfluentQ[fourObjects]
```

<!-- => False -->

The theorems of this section, as the environment states them. Every branch pair of every string resolves under System Four:

```wl
compact[env["WolframPhysics.systemFour_totalBranchPairCausalInvariant"]]
```

And it is not confluent from `"B"`:

```wl
compact[env["WolframPhysics.systemFour_not_confluentFrom"]]
```

## Newman's Lemma

Newman's lemma is the converse with termination: a terminating, locally confluent relation is confluent (`newman`, and `newman_from` for the states reachable from one start). With termination, the branch-pair reading therefore gives confluence, and every two branches eventually merge (`confluentFrom_of_branchPairCausalInvariant`, `branches_merge_of_branchPairCausalInvariant`). System Four shows the termination hypothesis cannot be dropped.

A rule that moves every `"A"` before every `"B"`:

```wl
sorting = {"BA" -> "AB"}
```

<!-- => {"BA" -> "AB"} -->

It terminates from `"BABA"`:

```wl
TerminatingQ[sorting, "BABA"]
```

<!-- => True -->

Every branch pair resolves:

```wl
LocallyConfluentQ[sorting, "BABA"]
```

<!-- => True -->

So by Newman's lemma it is confluent:

```wl
ConfluentQ[sorting, "BABA"]
```

<!-- => True -->

And every updating order ends at the one normal form:

```wl
StringRewritingReachableNormalForms[sorting, "BABA"]
```

<!-- => {"AABB"} -->

Newman's lemma, as the environment states it:

```wl
compact[env["WolframPhysics.newman"]]
```

Its proof joins the two reducts of a state by well-founded induction on the terminating relation:

```wl
compact[env["WolframPhysics.newman"]["Term"]]
```

## Binary Operations

A binary operation *f* on an alphabet gives the string system with a rule `xy -> f(x, y)` for every two letters, each event joining two adjacent letters into one. The Function Repository page of [`CausalInvariantQ`](https://resources.wolframcloud.com/FunctionRepository/resources/CausalInvariantQ/) says "Prove that the Xor and And functions are causal invariant (due to associativity)", and "On the other hand, the Nand function is not associative, so it is not causal invariant". With the letters `"T"` and `"F"`, the operation <code>[Xor]()</code> is the system:

```wl
xorSystem = {"TT" -> "F", "TF" -> "T", "FT" -> "T", "FF" -> "F"}
```

<!-- => {"TT" -> "F", "TF" -> "T", "FT" -> "T", "FF" -> "F"} -->

<code>[And]()</code> is:

```wl
andSystem = {"TT" -> "T", "TF" -> "F", "FT" -> "F", "FF" -> "F"}
```

<!-- => {"TT" -> "T", "TF" -> "F", "FT" -> "F", "FF" -> "F"} -->

<code>[Nand]()</code> is:

```wl
nandSystem = {"TT" -> "F", "TF" -> "T", "FT" -> "T", "FF" -> "T"}
```

<!-- => {"TT" -> "F", "TF" -> "T", "FT" -> "T", "FF" -> "T"} -->

Every event shortens the string by one letter, so these systems terminate from every string (`binopSystem_terminating`). Their critical pairs are the overlaps of two pairs of letters on three letters `xyz`, whose reducts end at `f(f(x, y), z)` and `f(x, f(y, z))`, so such a system resolves every branch pair of every string exactly when its operation is associative (`binopSystem_total_iff`). Xor is associative:

```wl
TotalBranchPairCausalInvariantQ[xorSystem]
```

<!-- => True -->

So is And (`xor_and_nand`):

```wl
TotalBranchPairCausalInvariantQ[andSystem]
```

<!-- => True -->

Nand is not: joining `"TTF"` from the left gives `"FF"` and then `"T"`, and joining it from the right gives `"TT"` and then `"F"`, so `"TTF"` reaches two normal forms:

```wl
StringRewritingReachableNormalForms[nandSystem, "TTF"]
```

<!-- => {"T", "F"} -->

So Nand is not totally branch-pair causal invariant (`xor_and_nand`):

```wl
TotalBranchPairCausalInvariantQ[nandSystem]
```

<!-- => False -->

Under the graph reading the claim fails for every operation, associative or not. From `"TTTT"`, every complete run has three events, one for each join:

```wl
StringRewritingCompleteRuns[xorSystem, "TTTT"]
```

<!-- => {{{1, 1}, {1, 2}, {4, 1}}, {{1, 1}, {3, 1}, {1, 1}}, {{1, 2}, {2, 1}, {1, 1}}, {{1, 2}, {3, 2}, {1, 1}}, {{1, 3}, {1, 1}, {4, 1}}, {{1, 3}, {2, 2}, {1, 1}}} -->

Reducing left to right joins the first two letters, then the result with the third letter, then with the fourth:

```wl
xorLeftToRight = {{1, 1}, {3, 1}, {1, 1}}
```

<!-- => {{1, 1}, {3, 1}, {1, 1}} -->

Reducing in pairs first joins the first two letters and the last two, then the two results:

```wl
xorPairsFirst = {{1, 1}, {1, 2}, {4, 1}}
```

<!-- => {{1, 1}, {1, 2}, {4, 1}} -->

Left to right, each event consumes the letter the event before it made, and the causal graph is a chain:

```wl
xorChain = StringRewritingCausalGraph[xorSystem, "TTTT", xorLeftToRight]
```

In pairs first, the last event consumes the letters the first two made, and the causal graph is a V:

```wl
xorVee = StringRewritingCausalGraph[xorSystem, "TTTT", xorPairsFirst]
```

The two are not isomorphic:

```wl
IsomorphicGraphQ[xorChain, xorVee]
```

<!-- => False -->

So Xor is not graph causal invariant from `"TTTT"` (`xor_and_nand`), and no binary operation is graph causal invariant from any string of four letters (`binopSystem_not_graphCausalInvariant`), System B' being the case of one letter:

```wl
GraphCausalInvariantQ[xorSystem, "TTTT"]
```

<!-- => False -->

And is not either:

```wl
GraphCausalInvariantQ[andSystem, "TTTT"]
```

<!-- => False -->

The theorems of this section, as the environment states them. Every branch pair of the string system of a binary operation resolves exactly when the operation is associative:

```wl
compact[env["WolframPhysics.binopSystem_total_iff"]]
```

For no operation is that system graph causal invariant from a string of four letters:

```wl
compact[env["WolframPhysics.binopSystem_not_graphCausalInvariant"]]
```

And for the three operations above: every branch pair resolves under the systems of Xor and And and not under that of Nand, and neither the system of Xor nor that of And is graph causal invariant from `"TTTT"`:

```wl
compact[env["WolframPhysics.xor_and_nand"]]
```

## Completion

A completion adds rules that make an unresolved branch pair resolve. The sources present it as a way to reach causal invariance: the glossary, in its entry Completion, says "Some multiway systems can be made causal invariant by adding a finite number of completions", and section 5.20 of the Technical Introduction says "If a particular multiway graph terminates after a finite number of steps, then it is always possible to add enough completion rules to the system to ensure causal invariance". The branch pair of System A, `"B"` and `"C"`, resolves once the rule `"B" -> "C"` is added:

```wl
systemACompleted = Append[systemA, "B" -> "C"]
```

<!-- => {"A" -> "B", "A" -> "C", "B" -> "C"} -->

Every path from `"A"` now ends at `"C"`:

```wl
StringRewritingStateGraph[systemACompleted, "A"]
```

The completed system terminates and resolves its branch pair, so it is confluent (`systemACompleted_confluentFrom`):

```wl
ConfluentQ[systemACompleted, "A"]
```

<!-- => True -->

Its complete runs are the single event that makes `"C"` and the two events through `"B"`:

```wl
StringRewritingCompleteRuns[systemACompleted, "A"]
```

<!-- => {{{1, 1}, {3, 1}}, {{2, 1}}} -->

Causal graphs of one and two events are not isomorphic, so the completion has destroyed the graph causal invariance of System A (`systemACompleted_not_graphCausalInvariant`, `systemA_completion_not_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[systemACompleted, "A"]
```

<!-- => False -->

System A' completed by `"BA" -> "AB"` behaves the same way from `"AAA"`:

```wl
systemAPrimeCompleted = Append[systemAPrime, "BA" -> "AB"]
```

<!-- => {"AA" -> "B", "BA" -> "AB"} -->

It is confluent (`systemA'Completed_confluentFrom`):

```wl
ConfluentQ[systemAPrimeCompleted, "AAA"]
```

<!-- => True -->

And its complete runs, `"AAA"` to `"AB"` in one event and through `"BA"` in two, give causal graphs that are not isomorphic (`systemA'_completion_not_graphCausalInvariant`):

```wl
GraphCausalInvariantQ[systemAPrimeCompleted, "AAA"]
```

<!-- => False -->

The theorem of this section, as the environment states it: System A is graph causal invariant and not confluent, while System A completed by `"B" -> "C"` is confluent and not graph causal invariant:

```wl
compact[env["WolframPhysics.systemA_completion_not_graphCausalInvariant"]]
```

## The Critical Pair Test

Total causal invariance quantifies over every string, infinitely many. Section 5.5 of the Technical Introduction proposes testing it on a finite set of core branch pairs, and for string rewriting this is the critical pair lemma: events whose left-hand sides do not overlap commute, so every branch pair of every string resolves exactly when each critical pair joins (`totalBranchPairCausalInvariant_iff_criticalPairsJoinable`). A critical pair is an overlap of two left-hand sides, with the two strings their events make of it. For hypergraph rewriting, which section 6.4 discusses, the corresponding statement is open, and for double-pushout rewriting joinable critical pairs are not enough (Plump).

The rule of System B' overlaps itself on `"AAA"`, and the two events make the same string (`systemB'_criticalPairs`):

```wl
StringRewritingCriticalOverlaps[systemBPrime]
```

<!-- => {<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"AA", "AA"}|>} -->

The critical pairs of System Four are its two rules on `"B"` and its two rules on `"C"`, and each pair joins after a few steps (`systemFour_criticalPairs`):

```wl
StringRewritingCriticalOverlaps[systemFour]
```

<!-- => {<|"Overlap" -> "B", "Events" -> {{1, 1}, {2, 1}}, "Reducts" -> {"A", "C"}|>, <|"Overlap" -> "C", "Events" -> {{3, 1}, {4, 1}}, "Reducts" -> {"B", "X"}|>} -->

The rule of System A' overlaps itself the same way, but its reducts are distinct normal forms:

```wl
StringRewritingCriticalOverlaps[systemAPrime]
```

<!-- => {<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"BA", "AB"}|>} -->

So System A' is not totally branch-pair causal invariant:

```wl
TotalBranchPairCausalInvariantQ[systemAPrime]
```

<!-- => False -->

The sorting rule has no critical pair at all, since `"BA"` cannot overlap itself:

```wl
StringRewritingCriticalOverlaps[sorting]
```

<!-- => {} -->

So every branch pair of every string resolves under it, and with termination, by Newman's lemma, it is confluent from every string:

```wl
TotalBranchPairCausalInvariantQ[sorting]
```

<!-- => True -->

The critical pair lemma for string rewriting, as the environment states it: every branch pair of every string resolves exactly when every critical pair is joinable:

```wl
compact[env["WolframPhysics.StringSystem.totalBranchPairCausalInvariant_iff_criticalPairsJoinable"]]
```
