---
Template: Guide
Name: RewritingAndConfluence
Title: Rewriting and Confluence
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/RewritingAndConfluence
Description: String rewriting systems, their events, successors and states graphs; termination and normal forms; local confluence, confluence and the branch pairs that fail them; and rewriting relations read as graphs
Keywords: [rewriting, rewriting relation, abstract rewriting system, string rewriting, semi-Thue system, event, successor, states graph, termination, normal form, local confluence, confluence, Church-Rosser, Newman's lemma, branch pair, joinable, common reduct]
RelatedGuides: [FormalFoundations, CausalInvariance, MultiwaySystems]
RelatedTutorials: [CausalInvarianceAndConfluence, FormalClaims]
Links: ["[The technical introduction to the Wolfram Physics Project](https://www.wolframphysics.org/technical-introduction/)"]
---

## Abstract

A rewriting relation takes a state to the states one step away, and its properties are about every chain of steps at once: the string rewriting systems that generate such a relation, with the events that apply a rule at one place, the successors they make and the graph of the states reachable from a start; termination, the absence of an infinite chain, and the normal forms where chains end; local confluence and confluence, every branch or every two reducts meeting again, and the branch pairs that fail them; and rewriting relations given directly as graphs, with the reachability, components and isomorphism that decide those properties.

## Functions

### String Rewriting Systems

- `StringRewritingEvents` the events of string rewriting rules on a string, each a rule and the position where its left-hand side starts
- `StringRewritingSuccessors` the distinct strings one event makes of a string, its one-step reducts
- `StringRewritingStateGraph` the graph of the strings reachable from a start, an edge for each event
- `StringReplaceList` (WL) every string made by replacing one occurrence of a left-hand side, one string for each replacement
- `StringPosition` (WL) the positions of a left-hand side in a string, overlapping occurrences included with `Overlaps -> All`
- `StringReplace` (WL), `StringCases` (WL), `StringTake` (WL), …

### Termination and Normal Forms

- `TerminatingQ` whether no infinite chain of steps starts at a string, or in a graph read as a rewriting relation
- `StringRewritingReachableNormalForms` the strings reachable from a start to which no rule applies
- `AcyclicGraphQ` (WL) whether a graph has no cycle, a self-loop not counted as one
- `LoopFreeGraphQ` (WL) whether a graph has no self-loop, the cycle of one step
- `TopologicalSort` (WL) an order of the states of a terminating relation in which every step goes forward
- `FindCycle` (WL), `VertexOutDegree` (WL), `VertexCount` (WL), …

### Confluence and Branch Pairs

- `LocallyConfluentQ` whether every two one-step reducts of every reachable state have a common reduct
- `ConfluentQ` whether every two reducts of every reachable state have a common reduct
- `StringRewritingUnresolvedBranchPairs` the branch pairs of the reachable strings whose two strings never meet again
- [`StringRewritingConfluentQ`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/StringRewritingConfluentQ.html) (WolframInstitute/PureMath) whether a string rewriting system is confluent, decided by sound criteria on its critical pairs
- [`BranchPairResolutions`](https://resources.wolframcloud.com/FunctionRepository/resources/BranchPairResolutions/) (WFR) the branch pairs of a multiway system after a number of steps sorted into resolved and unresolved
- [`KnuthBendixCompletion`](https://resources.wolframcloud.com/FunctionRepository/resources/KnuthBendixCompletion/) (WFR) the rewrite rules that would resolve the branch pairs of a multiway system after a number of steps
- [Confluence and Causal Invariance](https://bulletins.wolframphysics.org/2020/11/confluence-and-causal-invariance/) (wolframphysics.org) confluence and causal invariance shown to be distinct properties of a multiway system

### Rewriting Relations as Graphs

- `Graph` (WL) a rewriting relation on its vertices, a directed edge a step and an undirected edge a step each way
- `VertexOutComponent` (WL) the states reachable from a state, the reducts the definitions quantify over
- `TransitiveClosureGraph` (WL) the reachability relation, a step from each state to each of its reducts
- `ConnectedComponents` (WL) the strongly connected components of a relation, a terminal one being where chains settle
- `IsomorphicGraphQ` (WL) whether two relations are the same up to renaming their states
- `VertexInComponent` (WL), `TransitiveReductionGraph` (WL), `EdgeList` (WL), …
