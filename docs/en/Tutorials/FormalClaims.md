---
Template: TechNote
Name: FormalClaims
Title: Formal Claims of the Wolfram Physics Project
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/tutorial/FormalClaims
Keywords: [claim, claims catalog, reading, verdict, provable, refutable, definitional, open, hole, witness system, concept, definition, source, theorem, proof, formal environment, TypeTheory, entity, entity class, dataset]
RelatedGuides: [FormalFoundations, CausalInvariance, RewritingAndConfluence]
RelatedTutorials: [CausalInvarianceAndConfluence]
---

The published claims of the Wolfram Physics Project are data: each claim is quoted from its source, read in every way its wording allows, and given a verdict for each reading, with the theorems that settle a reading where the formal environment proves one. Four entity types hold that data, the claims, the concepts they use, the sources that state them and the small witness systems that decide them. They are registered when the paclet loads, so the built-in <code>[Entity]()</code>, <code>[EntityValue]()</code>, <code>[EntityList]()</code> and <code>[EntityClass]()</code> reach every value, and <code>[EntityValue]()</code> with `"Dataset"` gives many of them at once as a table. The theorems are those of the environment <code>[WolframPhysicsEnvironment]()</code> gives, which states each one and holds its proof, checked by TypeTheory's kernel.

## Four Entity Types

Each type has its own reference page, which lists its properties and the structure of its values: [WolframPhysicsClaim](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsClaim), [WolframPhysicsConcept](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsConcept), [WolframPhysicsSource](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsSource) and [WolframPhysicsSystem](paclet:WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsSystem). The four types and how many entities each has:

```wl
Dataset[AssociationMap[EntityValue[#, "EntityCount"] &,
    {"WolframPhysicsClaim", "WolframPhysicsConcept", "WolframPhysicsSource", "WolframPhysicsSystem"}]]
```

The types point at each other:

|   |   |
| --- | --- |
| a claim | is quoted from a source, is about concepts, and names the witness systems and the theorems that decide its readings |
| a concept | is defined in sources, each definition quoted, and lists the claims about it |
| a source | lists the claims quoted from it |
| a witness system | lists the claims it decides, and holds the properties the theorems prove about it |

## A Claim

The glossary of wolframphysics.org says, in its entry Completion, that completions can make a multiway system causal invariant. That claim is the entity:

```wl
completions = Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"]
```

<!-- => Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"] -->

The properties of the claim, as the keys of its record:

```wl
Dataset[Keys[EntityValue[completions, "PropertyAssociation"]]]
```

The quotation, its source and location, the topic and kind of claim, and the concepts it uses:

```wl
Dataset[EntityValue[completions, {"Quote", "Source", "Location", "Topic", "Kind", "Concepts"}, "PropertyAssociation"]]
```

### Readings and Verdicts

A claim in prose often admits more than one mathematical statement. Causal invariance itself is read in two ways in the project's own texts, every updating order giving an isomorphic causal graph or every branch pair resolving, and the two are not equivalent. So each claim carries the readings its wording allows, each a statement precise enough to prove or refute, and a verdict for each reading:

- provable: the reading is a theorem;
- refutable: a small witness system makes it false;
- definitional: the reading defines a notion rather than asserting something about one, flagged when the definition is ill-formed;
- open: no proof or refutation is known;
- hole: proving it needs mathematics not yet formalized, such as Lorentzian manifolds, continuum limits of graph sequences, Fubini-Study geometry, the path integral or point processes.

A verdict is the mathematical judgment of the catalog's readers, with the reason in the reading's assessment. A reading is settled only when a theorem of the formal environment proves it or refutes it, and then the reading names that theorem.

The readings of the completion claim, one row each:

```wl
Dataset[KeyTake[completions["Readings"], {"Number", "Reading", "Verdict"}],
    ItemDisplayFunction -> (If[StringQ[#],
        Column[StringCases[#, RegularExpression["\\S.{0,44}(?=\\s|$)|\\S+"]], Spacings -> 0], #] &)]
```

The assessment of the second reading, that a completion preserves graph causal invariance, names the systems that refute it:

```wl
Last[completions["Readings"]]["Assessment"]
```

The two systems differ by one rule. Compare their rules, confluence and graph causal invariance:

```wl
EntityValue[completions["WitnessSystems"], {"Rules", "Confluent", "GraphCausalInvariant"}, "Dataset"]
```

### The Theorems for the Two Readings

The environment of the formalization:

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
        HoldPattern["inst" -> ("WolframPhysics.instDecidableEqLetter" |
            "WolframPhysics.instDecidableEqBinaryLetter" | "instDecidableEqBool")], Infinity];
    display = display /. {
        HoldPattern[Construct[h_, "WolframPhysics.Letter",
            "WolframPhysics.instDecidableEqLetter", args__]] :> h[args],
        HoldPattern[Construct[h_, "WolframPhysics.BinaryLetter",
            "WolframPhysics.instDecidableEqBinaryLetter", args__]] :> h[args]};
    Interpretation[display /. Thread[names -> labels] /.
        {"Eq" -> Equal, "And" -> And, "Not" -> Not, "Iff" -> Equivalent,
         "Relation.ReflTransGen" -> "Reachable"}, expression]
]
```

The theorem that refutes the second reading, as the environment states it: System A is graph causal invariant and not confluent, while System A with the completion `B -> C` is confluent and not graph causal invariant:

```wl
compact[env["WolframPhysics.systemA_completion_not_graphCausalInvariant"]]
```

Its proof, the term TypeTheory's kernel checked against that statement: the four parts of the conjunction, each a theorem of its own:

```wl
compact[env["WolframPhysics.systemA_completion_not_graphCausalInvariant"]["Term"]]
```

The last part, that the completed system has two complete runs whose causal graphs are not isomorphic:

```wl
compact[env["WolframPhysics.systemACompleted_not_graphCausalInvariant"]]
```

The first reading asks whether adding finitely many rules can make every branch pair resolve. The example in section 5.20 of [A Technical Introduction to the Wolfram Physics Project](https://www.wolframphysics.org/technical-introduction/the-updating-process-for-string-substitution-systems/effective-causal-invariance/) gives a positive answer. Find its theorem by following the first reading:

```wl
completionTheorem = First[First[completions["Readings"]]["Theorems"]]
```

<!-- => "WolframPhysics.completionAddsBToAA" -->

With the rules `A -> AA` and `A -> B`, the two branches from `A` cannot meet. The word `B` is a normal form and no step shortens `AA`. Adding `B -> AA` joins this pair at `AA`. The theorem also gives confluence on all strings over `A` and `B` and says that the equivalence generated by the rules (`EqvGen`) stays the same:

```wl
compact[env[completionTheorem]]
```

Why do all the other branches meet? Each letter can now expand to `AA`, so a word of length *m* can reach a block of 2*m* copies of `A`. A nonempty block can grow one letter at a time. Two nonempty words of lengths *m* and *n* can therefore both reach a block of 2*m* + 2*n* copies of `A`. The empty word has no successors. The proof uses this construction even though the system can run forever:

```wl
compact[env[completionTheorem]["Term"]]
```

## Claims by Topic and by Verdict

The number of claims in each topic, fewest first:

```wl
BarChart[Sort[Counts[EntityValue["WolframPhysicsClaim", "Topic"]]], ChartLabels -> Automatic, LabelingFunction -> After, BarOrigin -> Left, ImagePadding -> {{210, 30}, {25, 5}}, ImageSize -> 460]
```

The readings of each topic by verdict, a table with a row for each topic:

```wl
Dataset[GroupBy[EntityValue["WolframPhysicsClaim", {"Topic", "Verdicts"}], First -> Last, Counts[Catenate[#]] &]]
```

The claims of one topic are an entity class:

```wl
causalInvariance = EntityClass["WolframPhysicsClaim", "Topic" -> "causal invariance"]
```

<!-- => EntityClass["WolframPhysicsClaim", "Topic" -> "causal invariance"] -->

Each claim in the class, with the kind of statement it makes and the verdicts of its readings:

```wl
EntityValue[causalInvariance, {"Kind", "Verdicts"}, "Dataset"]
```

A condition on a property may be an operator such as <code>[ContainsAny]()</code>, and conditions on several properties combine. The claims about causal invariance with a refutable reading, with their witness systems:

```wl
Dataset[Map[Map[Last], EntityValue[
    EntityClass["WolframPhysicsClaim", {"Topic" -> "causal invariance", "Verdicts" -> ContainsAny[{"refutable"}]}],
    "WitnessSystems", "EntityAssociation"]]]
```

## The Claims the Theorems Settle

A condition may also be any function of the property's value. The claims with at least one theorem:

```wl
settled = EntityClass["WolframPhysicsClaim", "Theorems" -> (Length[#] > 0 &)]
```

<!-- => EntityClass["WolframPhysicsClaim", "Theorems" -> (Length[#1] > 0 & )] -->

The number of readings and the number of distinct theorems for each claim in the class:

```wl
EntityValue[settled, {"Readings", "Theorems"}, "Dataset"][All, {"Readings" -> Length, "Theorems" -> Length}]
```

A theorem settles a reading by proving it, when the reading is provable, or by proving its negation, when the reading is refutable. The readings settled so far, by verdict:

```wl
Counts[Lookup[Select[Catenate[EntityValue[settled, "Readings"]], Length[#["Theorems"]] > 0 &], "Verdict"]]
```

One settled claim comes from the Function Repository page of [`CausalInvariantQ`](https://resources.wolframcloud.com/FunctionRepository/resources/CausalInvariantQ/), about two binary operations:

```wl
xorAnd = Entity["WolframPhysicsClaim", "XorAndRulesCausalInvariant"]
```

The original wording:

```wl
xorAnd["Quote"]
```

<!-- => "Prove that the Xor and And functions are causal invariant (due to associativity)" -->

Under the branch-pair reading the claim is a theorem for every associative operation, and under the graph reading it is false for every operation:

```wl
Dataset[KeyTake[xorAnd["Readings"], {"Number", "Reading", "Verdict"}],
    ItemDisplayFunction -> (If[StringQ[#],
        Column[StringCases[#, RegularExpression["\\S.{0,44}(?=\\s|$)|\\S+"]], Spacings -> 0], #] &)]
```

The names of the theorems that settle the readings:

```wl
Dataset[xorAnd["Theorems"]]
```

Every branch pair of the string system of a binary operation resolves exactly when the operation is associative:

```wl
compact[env["WolframPhysics.binopSystem_total_iff"]]
```

And for no operation is that system graph causal invariant:

```wl
compact[env["WolframPhysics.binopSystem_not_graphCausalInvariant"]]
```

The tutorial [Causal Invariance and Confluence](paclet:WolframInstitute/WolframPhysics/tutorial/CausalInvarianceAndConfluence) computes both readings for the systems of <code>[Xor]()</code>, <code>[And]()</code> and <code>[Nand]()</code>.

## A Witness System

A witness system is a small system that decides a reading, most often by refuting it. One such system is System B':

```wl
systemBPrime = Entity["WolframPhysicsSystem", "BPrime"]
```

Its single rule replaces two adjacent copies of the letter A with one:

```wl
Dataset[EntityValue[systemBPrime, {"Specification", "Rules", "InitialState", "Description"}, "PropertyAssociation"]]
```

The theorems of the environment prove properties of it from its initial state, and the paclet's predicates compute the six decision properties from its rules and its initial state. The two side by side, a property no theorem states being missing from the first column:

```wl
proved = Map[#["Value"] &, systemBPrime["ProvedProperties"]];
computed = EntityValue[systemBPrime, {"Terminating", "LocallyConfluent", "Confluent", "GraphCausalInvariant", "BranchPairCausalInvariant", "TotalBranchPairCausalInvariant"}, "PropertyAssociation"];
Dataset[AssociationMap[<|"Proved" -> Lookup[proved, #, Missing["NotProved"]], "Computed" -> computed[#]|> &, Keys[computed]]]
```

Every proved property is computed with the proved value:

```wl
KeyTake[computed, Keys[proved]] === proved
```

<!-- => True -->

The theorem that System B' is not graph causal invariant, as the environment states it:

```wl
compact[env["WolframPhysics.systemB'_not_graphCausalInvariant"]]
```

Its proof, the term TypeTheory's kernel checked: two complete runs, one rewriting left to right and the other the pairs first, whose causal graphs, a chain and a V, are not isomorphic:

```wl
compact[env["WolframPhysics.systemB'_not_graphCausalInvariant"]["Term"]]
```

For each witness system with at least one proved property, its kind and the number of properties proved:

```wl
EntityValue[EntityClass["WolframPhysicsSystem", "ProvedProperties" -> (Length[#] > 0 &)],
    {"Kind", "ProvedProperties"}, "Dataset"][All, {"Kind" -> Identity, "ProvedProperties" -> Length}]
```

The decision properties belong to string rewriting systems. L7 is a lattice, so for it they do not apply:

```wl
EntityValue[Entity["WolframPhysicsSystem", "L7"], {"Kind", "Confluent"}, "PropertyAssociation"]
```

<!-- => <|"Kind" -> "Lattice", "Confluent" -> Missing["NotApplicable"]|> -->

A predicate that cannot decide stays unevaluated, and so does the property, which is never <code>[False]()</code> for want of an answer. The rules of Flip, `"A" -> "B"` and `"B" -> "A"`, never terminate, and the graph reading compares complete runs only:

```wl
Entity["WolframPhysicsSystem", "Flip"]["GraphCausalInvariant"]
```

<!-- => GraphCausalInvariantQ[{"A" -> "B", "B" -> "A"}, "A"]; the message GraphCausalInvariantQ::nonterm is issued and the expression returns unevaluated -->

## A Concept

A concept holds the definitions of a notion that appears in the claims. One such notion is confluence:

```wl
confluence = Entity["WolframPhysicsConcept", "Confluence"]
```

The definitions of confluence, with the source of each quotation:

```wl
Dataset[Map[<|"Source" -> Last[#["Source"]], "Quote" -> #["Quote"]|> &,
    confluence["Definitions"]], MaxItems -> 4,
    ItemSize -> {"Source" -> 23, "Quote" -> 44},
    ItemDisplayFunction -> (If[StringQ[#],
        Column[StringCases[#, RegularExpression["\\S.{0,39}(?=\\s|$)|\\S+"]], Spacings -> 0], #] &)]
```

The function of the paclet that computes it, applied to the sorting rule `"BA" -> "AB"` from `"BABA"`:

```wl
confluence["Function"][{"BA" -> "AB"}, "BABA"]
```

<!-- => True -->

The concepts a function of the paclet computes, each with its function and the number of claims about it:

```wl
EntityValue[EntityClass["WolframPhysicsConcept", "Function" -> (! MissingQ[#] &)], {"Function", "Claims"}, "Dataset"][All, {"Function" -> Identity, "Claims" -> Length}]
```

## A Source

A source is a paper, book, web page or bulletin. The Technical Introduction, its bibliographic record:

```wl
Dataset[EntityValue[Entity["WolframPhysicsSource", "WolframTI"],
    {"Title", "Authors", "Year", "Venue", "ArXivIdentifier", "URLs"}, "PropertyAssociation"]]
```

The five sources with the most claims:

```wl
Dataset[Take[ReverseSort[Counts[EntityValue["WolframPhysicsClaim", "Source"]]], 5]]
```

A source's role is primary for a source of the Wolfram Physics Project, comparison for a text outside the project cited to check a standard result, and auxiliary for a page read for data that no claim is quoted from:

```wl
Counts[EntityValue["WolframPhysicsSource", "Role"]]
```

<!-- => <|"primary" -> 25, "comparison" -> 6, "auxiliary" -> 1|> -->
