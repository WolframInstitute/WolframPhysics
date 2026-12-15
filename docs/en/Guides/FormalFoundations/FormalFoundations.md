---
Template: Guide
Name: FormalFoundations
Title: Formal Foundations
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/FormalFoundations
Description: Termination, local confluence and confluence of rewriting relations, string rewriting systems and their normal forms, and the graph and branch-pair readings of causal invariance with the runs, causal graphs and critical pairs that decide them
Keywords: [formalization, formal definition, termination, confluence, local confluence, Newman's lemma, normal form, string rewriting, causal invariance, total causal invariance, branch pair, critical pair, causal graph, complete run, updating order]
RelatedGuides: [WolframPhysics, RewritingAndConfluence, CausalInvariance, MultiwaySystems, CausalGraphs]
RelatedTutorials: [CausalInvarianceAndConfluence]
---

## Abstract

The formal foundations state the notions of rewriting and causal invariance as exact definitions, decided on finite cases and proved about in a Lean formalization: termination, local confluence and confluence of a rewriting relation, the string rewriting systems that generate one, and their states and normal forms; and the two readings of causal invariance, every updating order giving an isomorphic causal graph or every branch pair resolving, with the runs, causal graphs and critical pairs that decide them. Each area has its own guide.

## Functions

### [Rewriting and Confluence](paclet:WolframInstitute/WolframPhysics/guide/RewritingAndConfluence)

- `TerminatingQ` whether no infinite chain of steps starts at a string, or anywhere in a graph read as a rewriting relation
- `LocallyConfluentQ` whether every two one-step reducts of every reachable state have a common reduct
- `ConfluentQ` whether every two reducts of every reachable state have a common reduct
- `StringRewritingStateGraph` the graph of the strings reachable under string rewriting rules, an edge for each event
- `StringRewritingNormalForms` the strings reachable from a start to which no rule applies

### [Causal Invariance](paclet:WolframInstitute/WolframPhysics/guide/CausalInvariance)

- `GraphCausalInvariantQ` whether every complete run from a string has an isomorphic causal graph
- `BranchPairCausalInvariantQ` whether every branch pair of every state reachable from a string resolves
- `TotalBranchPairCausalInvariantQ` whether every branch pair of every string resolves, decided through the critical pairs
- `StringRewritingCausalGraph` the causal graph of a run, an edge where one event consumed what another produced
- `StringRewritingCriticalPairs` the overlaps of left-hand sides with the two strings their events make
