---
Template: Entity
Name: WolframPhysicsConcept
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsConcept
Description: The notions the claims of the Wolfram Physics Project are about, each with the definitions its sources give, quoted, the formal notions that state it and the function that computes it.
Keywords: [concept, definition, notion, causal invariance, confluence, causal graph, branchial graph, Wolfram Physics Project]
SeeAlso: [WolframPhysicsEnvironment]
RelatedEntities: [WolframPhysicsClaim, WolframPhysicsSource, WolframPhysicsSystem]
RelatedGuides: [FormalFoundations]
RelatedTutorials: [FormalClaims]
---

# WolframPhysicsConcept

"WolframPhysicsConcept" entities are the notions the published claims of the Wolfram Physics Project are about: causal invariance, confluence, causal graphs, branchial graphs and the others. A concept holds every definition its sources give, each quoted with where it stands, so that two sources that define one word differently show side by side. Where the paclet computes the notion, the concept names the function.

## Sample Entities

- `"CausalInvariance"` - every updating order giving an isomorphic causal graph, or every branch pair resolving
- `"Confluence"` - any two reducts of an object having a common reduct
- `"CausalGraph"` - the events of a run and which of them each one depends on
- `"BranchPair"` - two states that one state rewrites to in one step each
- `"AbstractRewritingSystem"` - a set with a rewrite relation

## Properties

|   |   |
| --- | --- |
| `"Label"` | the concept's name, the same as its canonical name |
| `"Definitions"` | the definitions its sources give, a list of records described below |
| `"DefinitionNote"` | a remark on how the definitions differ, when they do |
| `"FormalNotions"` | the formal notions that state the concept, in words and by the names of constants |
| `"Function"` | the paclet's function that computes it, when there is one |
| `"Claims"` | the claims about it, `"WolframPhysicsClaim"` entities |

## Details

- Entities are canonically named by CamelCase strings such as `"CausalInvariance"`; the names are case sensitive.
- Each of the `"Definitions"` is a record:

|   |   |
| --- | --- |
| `"Source"` | the source of the definition, a `"WolframPhysicsSource"` entity |
| `"Location"` | where in the source: a section, an entry or a page |
| `"Quote"` | the definition, quoted word for word |
| `"Remark"` | the readers' remark on it, when there is one |

- `"Function"` is a symbol of this paclet, such as <code>[ConfluentQ]()</code>, and applies to rules and a string as its reference page says.
- A concept's `"Claims"` are the claims whose `"Concepts"` name it, so the two types point at each other.
- <code>[EntityValue]()</code>, <code>[EntityList]()</code> and <code>[EntityClass]()</code> reach every value, and <code>[EntityValue]()</code> with `"Dataset"` gives many entities and properties as one table.
- The data is read on the first query, and no query reaches the network.

## Examples

### Basic Examples

The number of concepts:

```wl
EntityValue["WolframPhysicsConcept", "EntityCount"]
```

<!-- => 278 -->

Every concept with the number of its definitions and of the claims about it, as a dataset:

```wl
EntityValue["WolframPhysicsConcept", {"Definitions", "Claims"}, "Dataset"][All, {"Definitions" -> Length, "Claims" -> Length}]
```

The definitions of causal invariance, with the source of each quotation:

```wl
Dataset[Map[<|"Source" -> Last[#["Source"]], "Quote" -> #["Quote"]|> &,
    Entity["WolframPhysicsConcept", "CausalInvariance"]["Definitions"]], MaxItems -> 4,
    ItemSize -> {"Source" -> 23, "Quote" -> 44},
    ItemDisplayFunction -> (If[StringQ[#],
        Column[StringCases[#, RegularExpression["\\S.{0,39}(?=\\s|$)|\\S+"]], Spacings -> 0], #] &)]
```

### Scope

The concepts the paclet computes, with their functions:

```wl
EntityValue[EntityClass["WolframPhysicsConcept", "Function" -> (! MissingQ[#] &)], "Function", "Dataset"]
```

The concepts with more than one definition in the sources, and how many each has:

```wl
Dataset[Select[Map[Length, EntityValue["WolframPhysicsConcept", "Definitions", "EntityAssociation"]], GreaterThan[1]]]
```

### Properties and Relations

The function of a concept applies to string rewriting rules and a string:

```wl
Entity["WolframPhysicsConcept", "Confluence"]["Function"][{"AA" -> "A"}, "AAAA"]
```

<!-- => True -->

The claims about confluence, with their kinds and verdicts:

```wl
EntityValue[Entity["WolframPhysicsConcept", "Confluence"]["Claims"], {"Kind", "Verdicts"}, "Dataset"]
```
