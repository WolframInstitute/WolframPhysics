---
Template: Guide
Name: CausalInvariance
Title: Causal Invariance
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/CausalInvariance
Description: The graph and branch-pair readings of causal invariance, total causal invariance, runs, complete runs and their causal graphs and orders, and the branch pairs and critical pairs that decide the branch-pair reading
Keywords: [causal invariance, total causal invariance, graph causal invariance, branch pair, branch pair resolution, critical pair, critical pair lemma, updating order, run, complete run, causal graph, causal order, causal set, transitive closure, string rewriting]
RelatedGuides: [FormalFoundations, RewritingAndConfluence, CausalGraphs, MultiwaySystems]
RelatedTutorials: [CausalInvarianceAndConfluence, FormalClaims]
Links: ["[The technical introduction to the Wolfram Physics Project](https://www.wolframphysics.org/technical-introduction/)"]
---

## Abstract

Causal invariance has two readings in the literature, and they are not equivalent: every updating order giving an isomorphic causal graph, and every branch pair resolving, from one initial condition or from all of them; the runs that apply events in an updating order, the complete runs that end where no event applies, and the causal graphs and causal orders of the events of a run; and the branch pairs and critical pairs that decide the branch-pair reading, finitely for string rewriting.

## Functions

### Two Readings of Causal Invariance

- `GraphCausalInvariantQ` whether every complete run from a string has an isomorphic causal graph, every updating order giving the same causal graph
- `BranchPairCausalInvariantQ` whether every branch pair of every state reachable from a string resolves
- `TotalBranchPairCausalInvariantQ` whether every branch pair of every string resolves, causal invariance for all initial conditions
- [`CausalInvariantQ`](https://resources.wolframcloud.com/FunctionRepository/resources/CausalInvariantQ/) (WFR) whether a multiway system is causal invariant after a number of steps from an initial condition
- [`TotalCausalInvariantQ`](https://resources.wolframcloud.com/FunctionRepository/resources/TotalCausalInvariantQ/) (WFR) whether a multiway system is total causal invariant after a number of steps, from its rules alone
- [Confluence and Causal Invariance](https://bulletins.wolframphysics.org/2020/11/confluence-and-causal-invariance/) (wolframphysics.org) causal invariance and confluence shown to be distinct, neither implying the other

### Runs and Causal Graphs

- `StringRewritingRun` the strings of a run of events and, for each event, the events that produced what it consumed
- `StringRewritingCompleteRuns` every run from a string that ends where no event applies, the updating orders causal invariance compares
- `StringRewritingCausalGraph` the causal graph of a run, an edge where one event consumed what another produced
- `IsomorphicGraphQ` (WL) whether two causal graphs are the same up to renaming their events
- `TransitiveClosureGraph` (WL) the causal order of a run, the transitive closure of its causal graph
- `TransitiveReductionGraph` (WL) the covering relation of a causal order, its Hasse diagram
- `EdgeQ` (WL), `EdgeList` (WL), `FindGraphIsomorphism` (WL), …

### Branch Pairs and Critical Pairs

- `StringRewritingCriticalOverlaps` the overlaps of the left-hand sides of string rewriting rules with the two strings their events make
- `StringRewritingUnresolvedBranchPairs` the branch pairs of the reachable strings that never resolve, the witnesses against the branch-pair reading
- [`BranchPairs`](https://resources.wolframcloud.com/FunctionRepository/resources/BranchPairs/) (WFR) the branch pairs of a multiway system after a number of steps
- [`CanonicalBranchPairs`](https://resources.wolframcloud.com/FunctionRepository/resources/CanonicalBranchPairs/) (WFR) the canonical branch pairs of a set of rules, sorted into resolved and unresolved after a number of steps
- [`StringRewritingBranchPairs`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/StringRewritingBranchPairs.html) (WolframInstitute/PureMath) the branch pairs of a string under a string rewriting system, with whether their redexes overlap
- [`KnuthBendixCompletion`](https://resources.wolframcloud.com/FunctionRepository/resources/KnuthBendixCompletion/) (WFR) the rewrite rules that would resolve the branch pairs of a multiway system after a number of steps
