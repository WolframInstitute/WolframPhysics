---
Template: Guide
Name: FormalFoundations
Title: Formal Foundations
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/FormalFoundations
Description: Termination, local confluence and confluence of rewriting relations, string rewriting systems and their normal forms, the graph and branch-pair readings of causal invariance with the runs, causal graphs and critical pairs that decide them, the published claims of the project with their readings, verdicts and theorems, and the formalization's definitions, theorems and proofs as a checked TypeTheory environment
Keywords: [formalization, formal definition, formal proof, proof term, TypeTheory, axiom, termination, confluence, local confluence, Newman's lemma, normal form, string rewriting, causal invariance, total causal invariance, branch pair, critical pair, causal graph, complete run, updating order, claim, reading, verdict, witness system, entity]
RelatedGuides: [WolframPhysics, RewritingAndConfluence, CausalInvariance, MultiwaySystems, CausalGraphs]
RelatedTutorials: [CausalInvarianceAndConfluence, FormalClaims]
---

## Abstract

The formal foundations state the notions of rewriting and causal invariance as exact definitions, decided on finite cases and proved about in a formalization: termination, local confluence and confluence of a rewriting relation, the string rewriting systems that generate one, and their states and normal forms; the two readings of causal invariance, every updating order giving an isomorphic causal graph or every branch pair resolving, with the runs, causal graphs and critical pairs that decide them, these two areas each with its own guide; the published claims of the project as data, each quoted with its readings, their verdicts and the theorems that settle them, with the concepts, sources and witness systems they refer to; and the formalization itself, its definitions and its theorems with their proofs, with every constant of the mathematical library they rest on, as an environment of a type theory whose kernel checked every proof.

## Functions

### [Rewriting and Confluence](paclet:WolframInstitute/WolframPhysics/guide/RewritingAndConfluence)

- `TerminatingQ` whether no infinite chain of steps starts at a string, or anywhere in a graph read as a rewriting relation
- `LocallyConfluentQ` whether every two one-step reducts of every reachable state have a common reduct
- `ConfluentQ` whether every two reducts of every reachable state have a common reduct
- `StringRewritingStateGraph` the graph of the strings reachable under string rewriting rules, an edge for each event
- `StringRewritingReachableNormalForms` the strings reachable from a start to which no rule applies

### [Causal Invariance](paclet:WolframInstitute/WolframPhysics/guide/CausalInvariance)

- `GraphCausalInvariantQ` whether every complete run from a string has an isomorphic causal graph
- `BranchPairCausalInvariantQ` whether every branch pair of every state reachable from a string resolves
- `TotalBranchPairCausalInvariantQ` whether every branch pair of every string resolves, decided through the critical pairs
- `StringRewritingCausalGraph` the causal graph of a run, an edge where one event consumed what another produced
- `StringRewritingCriticalOverlaps` the overlaps of left-hand sides with the two strings their events make

### Claims Catalog

- [`"WolframPhysicsClaim"`](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsClaim) the published claims, each quoted from its source with its readings, their verdicts and the theorems that settle them
- [`"WolframPhysicsConcept"`](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsConcept) the notions the claims are about, each with its quoted definitions and the function that computes it
- [`"WolframPhysicsSource"`](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsSource) the papers, pages and bulletins the claims are quoted from
- [`"WolframPhysicsSystem"`](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsSystem) the witness systems, with the properties the theorems prove and those the functions compute
- `EntityValue` (WL) a claim's quotation, readings, verdicts and theorems, a concept's quoted definitions and the function that computes it, a source's bibliographic record, or a witness system's proved and computed properties
- `EntityList` (WL), `EntityClass` (WL), `EntityProperty` (WL), …

### Formal Proofs

- `WolframPhysicsEnvironment` the definitions, theorems and proofs of the formalization, with every constant of the mathematical library they rest on, each checked by TypeTheory's kernel
- [`TypeTheoryType`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryType.html) (WolframInstitute/TypeTheory) the statement a theorem of the environment proves
- [`TypeTheoryProofTree`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryProofTree.html) (WolframInstitute/TypeTheory) a theorem's proof drawn as a derivation
- [`TypeTheoryAxiomClosure`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryAxiomClosure.html) (WolframInstitute/TypeTheory) the axioms a theorem rests on, traced through every theorem it uses
