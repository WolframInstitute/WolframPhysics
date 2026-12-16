---
Template: Paclet
ResourceType: Paclet
Name: WolframInstitute/WolframPhysics
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
Description: An aggregation of Wolfram Physics Project functionality
ContributedBy: Wolfram Institute
Keywords: [hypergraph, multiway, causal graph, branchial graph, rulial, Wolfram physics, multicomputation, string rewriting, causal invariance, confluence, termination, claims catalog, formal proof, TypeTheory]
MainGuide: Documentation/English/Guides/WolframPhysics.nb
License: MIT
WolframVersion: 15.0+
Categories: [Graphs & Networks, Scientific and Medical Data & Computation]
SourceControlURL: https://github.com/WolframInstitute/WolframPhysics
Links: ["[The Wolfram Physics Project](https://www.wolframphysics.org/)", "[The Wolfram Institute](https://wolframinstitute.org/)"]
---

## Usage

The paclet gathers the functionality of the Wolfram Physics Project into one library: hypergraph rewriting and Wolfram models, multiway systems, causal and branchial graphs, rulial space and multicomputation. That functionality is spread today across the built-in language, the Wolfram Function Repository, published paclets and the project's own site, and this paclet is the one place it is collected.

Its own functions decide the properties of rewriting that the project's claims rest on: termination, local confluence and confluence, of a graph's steps or of a string rewriting system from a string, and for a string rewriting system the two readings of causal invariance, that every complete run gives an isomorphic causal graph and that every branch pair resolves. They give as well what those properties are decided from: the events, runs, causal graphs, state graphs, normal forms, critical overlaps and unresolved branch pairs of a string rewriting system. The project's published claims are entity types: each claim quoted from its source, read in every way its wording allows and given a verdict for each reading, with the concepts, sources and witness systems it involves. The definitions and theorems of the project's formalization are a TypeTheory environment, every declaration checked by TypeTheory's kernel.

The rest of the documentation is a tree of guide pages: a root over eight area guides and two topic pages of its own, each area guide over the topic pages of its area, which together survey the ecosystem: every relevant function that already exists, where it lives and what it does, each linked to its own page.

## Details & Options

- The tree covers hypergraph rewriting, multicomputation, formal foundations, discrete geometry, discrete spacetime, computational systems, metamathematics, categorical structures, graphs and networks, and visualization. A function of this paclet appears with no tag and links to its reference page. A built-in such as [Graph]() keeps its (WL) marker wherever it appears. An entry in a thematic subsection carries its provenance tag: a Function Repository function such as [WolframModel](https://resources.wolframcloud.com/FunctionRepository/resources/WolframModel/) is marked (WFR), and a paclet function such as [HGEvolve](https://www.wolframcloud.com/obj/nikm/DeployedResources/Paclet/WolframInstitute/HypergraphRewriteEngine/Documentation/ref/HGEvolve.html) carries the name of its paclet. An entry under a per-source heading (WolframInstitute/Infrageometry, Wolfram Function Repository, …) carries no tag, because the heading names the source.
- The paclet exports sixteen functions, each with its reference page. `TerminatingQ`, `LocallyConfluentQ` and `ConfluentQ` decide the properties of a graph's steps or of string rewriting rules from a string. `GraphCausalInvariantQ`, `BranchPairCausalInvariantQ` and `TotalBranchPairCausalInvariantQ` decide the readings of causal invariance of string rewriting rules, from what `StringRewritingEvents`, `StringRewritingSuccessors`, `StringRewritingRun`, `StringRewritingCausalGraph`, `StringRewritingCompleteRuns`, `StringRewritingStateGraph`, `StringRewritingReachableNormalForms`, `StringRewritingCriticalOverlaps` and `StringRewritingUnresolvedBranchPairs` give. `WolframPhysicsEnvironment` gives the formal environment.
- Loading the paclet registers four entity types, `"WolframPhysicsClaim"`, `"WolframPhysicsConcept"`, `"WolframPhysicsSource"` and `"WolframPhysicsSystem"`, which [Entity](), [EntityValue]() and [EntityClass]() reach with no function of the paclet's own; their data is read on the first query. Each type has its own page.
- `WolframPhysicsEnvironment` needs the paclet WolframInstitute/TypeTheory, an optional dependency the paclet declares, and reads the environment the paclet carries, checked once when the paclet was built.
- `$WolframInstituteWolframPhysicsVersion` is an association giving the paclet's version, its Wolfram Language version and its author.
- Install it with <code>[PacletInstall]()[[ResourceObject]()["https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/WolframPhysics"]]</code>, then load it with `` Needs["WolframInstitute`WolframPhysics`"] ``.

## Author Notes

The documentation of this paclet, this definition included, was drafted with Anthropic's Claude and reviewed and edited by Nikolay Murzin at the Wolfram Institute. The guides survey the paclet's own functions and those that exist elsewhere in the ecosystem; every entry from elsewhere links to its source's own page, named by its tag or by the section it sits in.
