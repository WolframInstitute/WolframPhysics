---
Template: TechNote
Name: FormalClaims
Title: Formal Claims of the Wolfram Physics Project
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/tutorial/FormalClaims
Keywords: [claim, claims catalog, reading, verdict, provable, refutable, definitional, open, hole, witness system, concept, definition, source, Lean, theorem, formalization, entity, entity class]
RelatedGuides: [FormalFoundations, CausalInvariance, RewritingAndConfluence]
RelatedTutorials: [CausalInvarianceAndConfluence]
---

The published claims of the Wolfram Physics Project are data: each claim is quoted from its source, read in every way its wording allows, and given a verdict for each reading, with the Lean theorems that settle a reading where the formalization has proved one. Four entity types hold that data, the claims, the concepts they use, the sources that state them and the small witness systems that decide them, and they are registered when the paclet loads, so the built-in <code>[Entity]()</code>, <code>[EntityValue]()</code>, <code>[EntityList]()</code> and <code>[EntityClass]()</code> reach every value.

## Four Entity Types

The four types:

```wl
types = {"WolframPhysicsClaim", "WolframPhysicsConcept", "WolframPhysicsSource", "WolframPhysicsSystem"}
```

<!-- => {"WolframPhysicsClaim", "WolframPhysicsConcept", "WolframPhysicsSource", "WolframPhysicsSystem"} -->

The number of entities of each type:

```wl
AssociationMap[EntityValue[#, "EntityCount"] &, types]
```

<!-- => <|"WolframPhysicsClaim" -> 1158, "WolframPhysicsConcept" -> 278, "WolframPhysicsSource" -> 32, "WolframPhysicsSystem" -> 36|> -->

An entity is named by its type and an identifier. The first three claims:

```wl
Take[EntityList["WolframPhysicsClaim"], 3]
```

<!-- => {Entity["WolframPhysicsClaim", "GlossaryConfluenceSimplifiedCausalInvariance"], Entity["WolframPhysicsClaim", "BranchPairsAreCriticalPairs"], Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"]} -->

The properties every claim has:

```wl
EntityValue["WolframPhysicsClaim", "PropertyCanonicalNames"]
```

<!-- => {"Also", "Concepts", "Difficulty", "Kind", "Label", "Location", "Mathlib", "Notes", "OtherConcepts", "Quote", "Readings", "Source", "Theorems", "Topic", "URL", "Verdicts", "WitnessSystems"} -->

## A Claim

The glossary of wolframphysics.org says, in its entry Completion, that completions can make a multiway system causal invariant. That claim is the entity:

```wl
completions = Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"]
```

<!-- => Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"] -->

Its statement, quoted exactly:

```wl
completions["Quote"]
```

<!-- => "Some multiway systems can be made causal invariant by adding a finite number of completions." -->

The source it is quoted from:

```wl
completions["Source"]
```

<!-- => Entity["WolframPhysicsSource", "WPPGlossary"] -->

And where in the source:

```wl
completions["Location"]
```

<!-- => "entry Completion" -->

Its topic, one of the fourteen the catalog sorts claims into:

```wl
completions["Topic"]
```

<!-- => "rewriting and confluence" -->

Its kind, one of definition, implication, equivalence, theorem-like, property of a system and derivation step:

```wl
completions["Kind"]
```

<!-- => "theorem-like" -->

The concepts it uses, each an entity of its own:

```wl
completions["Concepts"]
```

<!-- => {Entity["WolframPhysicsConcept", "Completion"], Entity["WolframPhysicsConcept", "CausalInvariance"]} -->

### Readings and Verdicts

A claim in prose often admits more than one mathematical statement. Causal invariance itself is read in two ways in the project's own texts, every updating order giving an isomorphic causal graph or every branch pair resolving, and the two are not equivalent. So each claim carries the readings its wording allows, each a statement precise enough to prove or refute, and a verdict for each reading:

- provable: the reading is a theorem;
- refutable: a small witness system makes it false;
- definitional: the reading defines a notion rather than asserting something about one, flagged when the definition is ill-formed;
- open: no proof or refutation is known;
- hole: proving it needs mathematics Mathlib lacks, such as Lorentzian manifolds, continuum limits of graph sequences, Fubini-Study geometry, the path integral or point processes.

A verdict is the mathematical judgment of the catalog's readers, with the reason in the reading's assessment. A reading is settled only when a theorem of the Lean formalization proves it or refutes it, and then the reading names that theorem.

The readings of the completion claim, with their numbers and verdicts, as a Dataset:

```wl
Dataset[completions["Readings"]][All, {"Number", "Reading", "Verdict"}]
```

The verdicts alone, in the order of the readings:

```wl
completions["Verdicts"]
```

<!-- => {"provable", "refutable"} -->

The assessment of the second reading, that a completion preserves graph causal invariance, names the system that refutes it:

```wl
Last[completions["Readings"]]["Assessment"]
```

<!-- => "refutable ; System A (A -> B, A -> C from A) is graph causal invariant; adding the completion B -> C gives System ACompletion, which is confluent, but its complete runs A -> C (one event) and A -> B -> C (two events) have non-isomorphic causal graphs." -->

The witness systems of all its readings:

```wl
completions["WitnessSystems"]
```

<!-- => {Entity["WolframPhysicsSystem", "A"], Entity["WolframPhysicsSystem", "ACompletion"]} -->

The Lean theorems that settle it, by their full names:

```wl
completions["Theorems"]
```

<!-- => {"WolframPhysics.systemA_completion_not_graphCausalInvariant", "WolframPhysics.systemA'_completion_not_graphCausalInvariant"} -->

Both settle the second reading. The first, that some system becomes branch-pair causal invariant once finitely many rules are added, is provable, and no theorem proves it yet:

```wl
First[completions["Readings"]]["Theorems"]
```

<!-- => {} -->

## Claims by Topic and by Verdict

The number of claims in each topic, fewest first:

```wl
BarChart[Sort[Counts[EntityValue["WolframPhysicsClaim", "Topic"]]], ChartLabels -> Automatic, LabelingFunction -> After, BarOrigin -> Left, ImagePadding -> {{230, 30}, {25, 5}}, ImageSize -> 540]
```

The claims of one topic are an entity class:

```wl
causalInvariance = EntityClass["WolframPhysicsClaim", "Topic" -> "causal invariance"]
```

<!-- => EntityClass["WolframPhysicsClaim", "Topic" -> "causal invariance"] -->

The number of claims it holds:

```wl
EntityValue[causalInvariance, "EntityCount"]
```

<!-- => 85 -->

The first two, with their quotations:

```wl
Take[EntityValue[causalInvariance, "Quote", "EntityAssociation"], 2]
```

<!-- => <|Entity["WolframPhysicsClaim", "GlossaryCausalInvarianceDefinition"] -> "A property of multiway graphs whereby all possible paths yield the isomorphic causal graphs.", Entity["WolframPhysicsClaim", "CausalInvarianceImpliesBranchesMerge"] -> "When causal invariance exists, every branch in the multiway system must eventually merge."|> -->

Each reading has one verdict, and over the whole catalog the readings fall into the five verdicts as follows:

```wl
Counts[Catenate[EntityValue["WolframPhysicsClaim", "Verdicts"]]]
```

<!-- => <|"refutable" -> 469, "provable" -> 855, "definitional" -> 418, "open" -> 135, "hole" -> 249|> -->

A condition on a property may be an operator such as <code>[ContainsAny]()</code>. The claims with an open reading:

```wl
openClaims = EntityClass["WolframPhysicsClaim", "Verdicts" -> ContainsAny[{"open"}]]
```

<!-- => EntityClass["WolframPhysicsClaim", "Verdicts" -> ContainsAny[{"open"}]] -->

How many there are:

```wl
EntityValue[openClaims, "EntityCount"]
```

<!-- => 125 -->

Conditions on several properties combine. The claims about causal invariance with a refutable reading:

```wl
EntityValue[EntityClass["WolframPhysicsClaim", {"Topic" -> "causal invariance", "Verdicts" -> ContainsAny[{"refutable"}]}], "EntityCount"]
```

<!-- => 55 -->

## The Claims the Lean Library Settles

A condition may also be any function of the property's value. The claims with at least one theorem:

```wl
settled = EntityClass["WolframPhysicsClaim", "Theorems" -> (Length[#] > 0 &)]
```

<!-- => EntityClass["WolframPhysicsClaim", "Theorems" -> (Length[#1] > 0 & )] -->

Their number:

```wl
EntityValue[settled, "EntityCount"]
```

<!-- => 87 -->

By topic:

```wl
Counts[EntityValue[settled, "Topic"]]
```

<!-- => <|"rewriting and confluence" -> 14, "causal invariance" -> 47, "causal graphs and causal sets" -> 19, "relativity and Lorentz covariance" -> 3, "quantum mechanics" -> 1, "rulial space" -> 2, "ZX calculus" -> 1|> -->

The distinct theorems they cite, the first five of them:

```wl
Take[Union[Catenate[EntityValue[settled, "Theorems"]]], 5]
```

<!-- => {"WolframPhysics.binopSystem_not_graphCausalInvariant", "WolframPhysics.binopSystem_total_iff", "WolframPhysics.branches_merge_of_branchPairCausalInvariant", "WolframPhysics.branchPairCausalInvariant_of_confluentFrom", "WolframPhysics.causalFuture_idempotent"} -->

And how many there are:

```wl
Length[Union[Catenate[EntityValue[settled, "Theorems"]]]]
```

<!-- => 57 -->

A theorem settles a reading by proving it, when the reading is provable, or by proving its negation, when the reading is refutable. The readings settled so far, by verdict:

```wl
Counts[Lookup[Select[Catenate[EntityValue[settled, "Readings"]], Length[#["Theorems"]] > 0 &], "Verdict"]]
```

<!-- => <|"refutable" -> 76, "provable" -> 55|> -->

One settled claim comes from the Function Repository page of [`CausalInvariantQ`](https://resources.wolframcloud.com/FunctionRepository/resources/CausalInvariantQ/), about two binary operations:

```wl
xorAnd = Entity["WolframPhysicsClaim", "XorAndRulesCausalInvariant"]
```

<!-- => Entity["WolframPhysicsClaim", "XorAndRulesCausalInvariant"] -->

Its quotation:

```wl
xorAnd["Quote"]
```

<!-- => "Prove that the Xor and And functions are causal invariant (due to associativity)" -->

Under the branch-pair reading the claim is a theorem for every associative operation, and under the graph reading it is false for every operation:

```wl
Dataset[xorAnd["Readings"]][All, {"Reading", "Verdict", "Theorems"}]
```

The tutorial [Causal Invariance and Confluence](paclet:WolframInstitute/WolframPhysics/tutorial/CausalInvarianceAndConfluence) computes both readings for the systems of <code>[Xor]()</code>, <code>[And]()</code> and <code>[Nand]()</code>.

## A Witness System

A witness system is a small system that decides a reading, most often by refuting it. System B', whose one rule halves a run of letters:

```wl
systemBPrime = Entity["WolframPhysicsSystem", "BPrime"]
```

<!-- => Entity["WolframPhysicsSystem", "BPrime"] -->

Its rules, as string rules:

```wl
systemBPrime["Rules"]
```

<!-- => {"AA" -> "A"} -->

Its initial state:

```wl
systemBPrime["InitialState"]
```

<!-- => "AAAA" -->

What it witnesses:

```wl
systemBPrime["Description"]
```

<!-- => "totally branch-pair causal invariant and confluent, causal graphs a chain and a V" -->

The theorems of the Lean library prove properties of it from its initial state. The record of one property, its value and the theorems that prove it:

```wl
systemBPrime["ProvedProperties"]["GraphCausalInvariant"]
```

<!-- => <|"Value" -> False, "Theorems" -> {"WolframPhysics.systemB'_not_graphCausalInvariant"}|> -->

The proved value of each property:

```wl
proved = Map[#["Value"] &, systemBPrime["ProvedProperties"]]
```

<!-- => <|"Terminating" -> True, "Confluent" -> True, "GraphCausalInvariant" -> False, "BranchPairCausalInvariant" -> True, "TotalBranchPairCausalInvariant" -> True|> -->

The paclet's predicates compute the six decision properties from the rules and the initial state, local confluence among them, though no theorem about System B' states it:

```wl
computed = EntityValue[systemBPrime, {"Terminating", "LocallyConfluent", "Confluent", "GraphCausalInvariant", "BranchPairCausalInvariant", "TotalBranchPairCausalInvariant"}, "PropertyAssociation"]
```

<!-- => <|"Terminating" -> True, "LocallyConfluent" -> True, "Confluent" -> True, "GraphCausalInvariant" -> False, "BranchPairCausalInvariant" -> True, "TotalBranchPairCausalInvariant" -> True|> -->

Every proved property is computed with the proved value:

```wl
KeyTake[computed, Keys[proved]] === proved
```

<!-- => True -->

Each computed property is a predicate applied to the rules and the initial state; graph causal invariance is <code>[GraphCausalInvariantQ]()</code>:

```wl
GraphCausalInvariantQ[systemBPrime["Rules"], systemBPrime["InitialState"]]
```

<!-- => False -->

The witness systems that have proved properties:

```wl
Select[EntityList["WolframPhysicsSystem"], Length[#["ProvedProperties"]] > 0 &]
```

<!-- => {Entity["WolframPhysicsSystem", "A"], Entity["WolframPhysicsSystem", "APrime"], Entity["WolframPhysicsSystem", "B"], Entity["WolframPhysicsSystem", "BPrime"], Entity["WolframPhysicsSystem", "Four"], Entity["WolframPhysicsSystem", "Xor"], Entity["WolframPhysicsSystem", "ACompletion"], Entity["WolframPhysicsSystem", "SymCompletion"], Entity["WolframPhysicsSystem", "LeftmostRun"], Entity["WolframPhysicsSystem", "Sort"], Entity["WolframPhysicsSystem", "RuleSpace22"], Entity["WolframPhysicsSystem", "Flip"]} -->

The decision properties belong to string rewriting systems. L7 is a lattice:

```wl
Entity["WolframPhysicsSystem", "L7"]["Kind"]
```

<!-- => "Lattice" -->

So the property does not apply:

```wl
Entity["WolframPhysicsSystem", "L7"]["Confluent"]
```

<!-- => Missing["NotApplicable"] -->

A predicate that cannot decide stays unevaluated, and so does the property, which is never <code>[False]()</code> for want of an answer. The rules of Flip, `"A" -> "B"` and `"B" -> "A"`, never terminate, and the graph reading compares complete runs only:

```wl
Entity["WolframPhysicsSystem", "Flip"]["GraphCausalInvariant"]
```

<!-- => GraphCausalInvariantQ[{"A" -> "B", "B" -> "A"}, "A"]; the message GraphCausalInvariantQ::nonterm is issued and the expression returns unevaluated -->

## A Concept

A concept is a notion the claims use, with its definitions quoted from the sources. Confluence:

```wl
confluence = Entity["WolframPhysicsConcept", "Confluence"]
```

<!-- => Entity["WolframPhysicsConcept", "Confluence"] -->

Where each of its definitions is stated, as a Dataset:

```wl
Dataset[confluence["Definitions"]][All, {"Source", "Location"}]
```

The definition in Piskunov's bulletin, which compares final states up to isomorphism:

```wl
confluence["Definitions"][[3]]["Quote"]
```

<!-- => "any pair of partial singleway evolutions starting from a particular state can be continued in such a way as to reach isomorphic final states" -->

The function that computes it:

```wl
confluence["Function"]
```

<!-- => ConfluentQ -->

The function applied to the sorting rule `"BA" -> "AB"` from `"BABA"`:

```wl
confluence["Function"][{"BA" -> "AB"}, "BABA"]
```

<!-- => True -->

The claims that use confluence:

```wl
Length[confluence["Claims"]]
```

<!-- => 82 -->

The concepts a function of the paclet computes, each with its function:

```wl
DeleteMissing[EntityValue["WolframPhysicsConcept", "Function", "EntityAssociation"]]
```

<!-- => <|Entity["WolframPhysicsConcept", "BranchPairCausalInvariance"] -> BranchPairCausalInvariantQ, Entity["WolframPhysicsConcept", "CausalGraph"] -> StringRewritingCausalGraph, Entity["WolframPhysicsConcept", "Confluence"] -> ConfluentQ, Entity["WolframPhysicsConcept", "CriticalPair"] -> StringRewritingCriticalOverlaps, Entity["WolframPhysicsConcept", "GraphCausalInvariance"] -> GraphCausalInvariantQ, Entity["WolframPhysicsConcept", "LocalConfluence"] -> LocallyConfluentQ, Entity["WolframPhysicsConcept", "MultiwayGraph"] -> StringRewritingStateGraph, Entity["WolframPhysicsConcept", "NormalForm"] -> StringRewritingReachableNormalForms, Entity["WolframPhysicsConcept", "Termination"] -> TerminatingQ, Entity["WolframPhysicsConcept", "TotalCausalInvariance"] -> TotalBranchPairCausalInvariantQ, Entity["WolframPhysicsConcept", "UpdatingEvent"] -> StringRewritingEvents|> -->

## A Source

A source is a paper, book, web page or bulletin. The Technical Introduction:

```wl
technicalIntroduction = Entity["WolframPhysicsSource", "WolframTI"]
```

<!-- => Entity["WolframPhysicsSource", "WolframTI"] -->

Its bibliographic record:

```wl
EntityValue[technicalIntroduction, {"Title", "Authors", "Year", "Venue", "ArXivIdentifier"}, "PropertyAssociation"]
```

<!-- => <|"Title" -> "A Class of Models with the Potential to Represent Fundamental Physics", "Authors" -> {"Stephen Wolfram"}, "Year" -> 2020, "Venue" -> "Complex Systems 29(2), 2020, pp. 107-536", "ArXivIdentifier" -> "2004.08210v2"|> -->

Its web and arXiv addresses:

```wl
technicalIntroduction["URLs"]
```

<!-- => {URL["https://www.wolframphysics.org/technical-introduction/"], URL["https://arxiv.org/abs/2004.08210"]} -->

The number of claims quoted from it:

```wl
Length[technicalIntroduction["Claims"]]
```

<!-- => 288 -->

The five sources with the most claims:

```wl
Take[ReverseSort[Counts[EntityValue["WolframPhysicsClaim", "Source"]]], 5]
```

<!-- => <|Entity["WolframPhysicsSource", "WolframTI"] -> 288, Entity["WolframPhysicsSource", "Gorard2011.12174"] -> 112, Entity["WolframPhysicsSource", "Gorard2004.14810"] -> 100, Entity["WolframPhysicsSource", "GorardQM"] -> 100, Entity["WolframPhysicsSource", "RulialTuringMachinesBulletin"] -> 52|> -->

A source's role is primary for a source of the Wolfram Physics Project, comparison for a text outside the project cited to check a standard result, and auxiliary for a page read for data that no claim is quoted from:

```wl
Counts[EntityValue["WolframPhysicsSource", "Role"]]
```

<!-- => <|"primary" -> 25, "comparison" -> 6, "auxiliary" -> 1|> -->
