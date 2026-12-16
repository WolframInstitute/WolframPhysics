---
Template: Entity
Name: WolframPhysicsClaim
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsClaim
Description: The published claims of the Wolfram Physics Project, each quoted from its source, read in every way its wording allows and given a verdict for each reading, with the theorems that settle a reading.
Keywords: [claim, claims catalog, reading, verdict, provable, refutable, definitional, open, hole, theorem, witness system, Wolfram Physics Project]
SeeAlso: [WolframPhysicsEnvironment]
RelatedEntities: [WolframPhysicsConcept, WolframPhysicsSource, WolframPhysicsSystem]
RelatedGuides: [FormalFoundations]
RelatedTutorials: [FormalClaims]
---

# WolframPhysicsClaim

"WolframPhysicsClaim" entities are the published claims of the Wolfram Physics Project: statements of its papers, its Technical Introduction, its glossary and its bulletins, each quoted word for word. A claim's wording often allows more than one mathematical statement, so each claim holds its readings, and each reading a verdict: provable, refutable, definitional, open, or a hole where the mathematics it needs is not formalized. A reading is settled when a theorem of the formal environment proves it or proves its negation, and then the reading names that theorem.

## Sample Entities

- `"NewmansLemma"` - a terminating and locally confluent rewriting system is confluent
- `"CausalInvarianceVersusConfluence"` - how causal invariance and confluence relate
- `"CompletionsCanMakeCausalInvariant"` - adding rules can make a system causal invariant
- `"XorAndRulesCausalInvariant"` - the rules of Xor and And are causal invariant
- `"GlossaryCausalInvarianceDefinition"` - the glossary's definition of causal invariance

## Properties

|   |   |
| --- | --- |
| `"Label"` | the claim's name, the same as its canonical name |
| `"Source"` | the source it is quoted from, a `"WolframPhysicsSource"` entity |
| `"Location"` | where in the source: a section, an entry or a page |
| `"URL"` | the address of the source or of the section |
| `"Quote"` | the claim, quoted word for word |
| `"Also"` | other places that state the same claim, each quoted |
| `"Kind"` | definition, theorem-like, implication, equivalence, property of a system or derivation step |
| `"Topic"` | one of fourteen topics, from rewriting and confluence to the ZX calculus |
| `"Concepts"` | the notions the claim is about, `"WolframPhysicsConcept"` entities |
| `"OtherConcepts"` | notions it names that the catalog does not define |
| `"Readings"` | the readings, a list of records described below |
| `"Verdicts"` | the verdict of each reading, in order |
| `"Theorems"` | the theorems that settle any of its readings, by their names in the formal environment |
| `"WitnessSystems"` | the systems that decide any of its readings, `"WolframPhysicsSystem"` entities |
| `"LibraryNotions"` | related notions and gaps identified in the library survey |
| `"Difficulty"` | how hard settling the open readings is judged to be |
| `"Notes"` | the readers' remarks |

## Details

- Entities are canonically named by CamelCase strings such as `"NewmansLemma"`; the names are case sensitive.
- A claim is one record of text, links and lists. Its `"Readings"` are records of their own, each with six keys:

|   |   |
| --- | --- |
| `"Number"` | its number, from 1 |
| `"Reading"` | the mathematical statement, in words |
| `"Verdict"` | `"provable"`, `"refutable"`, `"definitional"`, `"open"` or `"hole"` |
| `"Assessment"` | the verdict with its reason, and for a refutable reading the system that refutes it |
| `"WitnessSystems"` | the systems that decide this reading |
| `"Theorems"` | the theorems that settle this reading, empty when none does yet |

- A verdict is the readers' mathematical judgment. A reading is settled only when it names a theorem: a provable reading is then proved, and a refutable one disproved. <code>[WolframPhysicsEnvironment]()[][*name*]</code> gives the statement of a theorem a reading names, and its proof.
- `"Verdicts"`, `"Theorems"` and `"WitnessSystems"` gather what the readings hold, so that an entity class can select on them.
- A name in `"LibraryNotions"` may be absent from the shipped environment. The names in `"Theorems"` identify checked declarations in that environment.
- `"Source"`, `"Concepts"` and `"WitnessSystems"` are entities of the other three types, so a query goes from a claim to its source, its concepts and its witnesses, and back through their `"Claims"`.
- <code>[EntityValue]()</code>, <code>[EntityList]()</code> and <code>[EntityClass]()</code> reach every value, and <code>[EntityValue]()</code> with `"Dataset"` gives many entities and properties as one table.
- Implicit entity classes are formed by property restriction, as in `EntityClass["WolframPhysicsClaim", "Topic" -> "causal invariance"]`, or by a function of a value, as in `EntityClass["WolframPhysicsClaim", "Theorems" -> (Length[#] > 0 &)]`.
- The data is read on the first query, and no query reaches the network.

## Examples

### Basic Examples

The number of claims:

```wl
EntityValue["WolframPhysicsClaim", "EntityCount"]
```

<!-- => 1158 -->

The kind of statement each claim makes and the verdicts of its readings:

```wl
EntityValue["WolframPhysicsClaim", {"Kind", "Verdicts"}, "Dataset"]
```

The completion claim, with the wording and location of the original statement:

```wl
Dataset[EntityValue[Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"],
    {"Quote", "Source", "Location", "Topic", "Kind", "Verdicts"}, "PropertyAssociation"]]
```

The two readings of the claim relating causal invariance to confluence:

```wl
Dataset[KeyTake[Entity["WolframPhysicsClaim", "CausalInvarianceVersusConfluence"]["Readings"],
    {"Number", "Reading", "Verdict"}], ItemDisplayFunction -> (If[StringQ[#],
        Column[StringCases[#, RegularExpression["\\S.{0,44}(?=\\s|$)|\\S+"]], Spacings -> 0], #] &)]
```

### Scope

The claims of each topic by kind, a table of counts:

```wl
Dataset[GroupBy[EntityValue["WolframPhysicsClaim", {"Topic", "Kind"}], First -> Last, Counts]]
```

The readings of the whole catalog by verdict, each reading a row:

```wl
Dataset[Catenate[EntityValue["WolframPhysicsClaim", "Readings"]]][Counts, "Verdict"]
```

The claims about causal invariance, an implicit entity class, with the verdicts of their readings:

```wl
EntityValue[EntityClass["WolframPhysicsClaim", "Topic" -> "causal invariance"], {"Kind", "Verdicts"}, "Dataset"]
```

The claims with at least one settled reading, with counts of readings and distinct theorems:

```wl
EntityValue[EntityClass["WolframPhysicsClaim", "Theorems" -> (Length[#] > 0 &)],
    {"Readings", "Theorems"}, "Dataset"][All, {"Readings" -> Length, "Theorems" -> Length}]
```

### Properties and Relations

A claim's source is an entity of `"WolframPhysicsSource"`, here with its title and year:

```wl
Dataset[EntityValue[Entity["WolframPhysicsClaim", "NewmansLemma"]["Source"], {"Title", "Year"}, "PropertyAssociation"]]
```

The statement of a theorem a reading names, as the formal environment states it:

```wl
WolframPhysicsEnvironment[][First[Entity["WolframPhysicsClaim", "NewmansLemma"]["Theorems"]]]
```

The witness systems for the two readings, with the rules and initial string of each:

```wl
EntityValue[Entity["WolframPhysicsClaim", "CausalInvarianceVersusConfluence"]["WitnessSystems"],
    {"Rules", "InitialState"}, "Dataset"]
```
