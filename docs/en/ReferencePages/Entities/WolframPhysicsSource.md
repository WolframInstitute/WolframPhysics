---
Template: Entity
Name: WolframPhysicsSource
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsSource
Description: The papers, pages, bulletins and Function Repository entries the claims of the Wolfram Physics Project are quoted from, each with its bibliographic record and how that record was verified.
Keywords: [source, bibliography, paper, arXiv, Technical Introduction, glossary, bulletin, Wolfram Physics Project]
RelatedEntities: [WolframPhysicsClaim, WolframPhysicsConcept, WolframPhysicsSystem]
RelatedGuides: [FormalFoundations]
RelatedTutorials: [FormalClaims]
---

# WolframPhysicsSource

"WolframPhysicsSource" entities are the documents the claims of the Wolfram Physics Project are quoted from: the Technical Introduction, the glossary of wolframphysics.org, the project's papers and bulletins, and a few works of rewriting theory and geometry they are compared with. Each source is a bibliographic record, with a note on where each field was read, and lists the claims quoted from it.

## Sample Entities

- `"WolframTI"` - Stephen Wolfram's Technical Introduction, A Class of Models with the Potential to Represent Fundamental Physics
- `"WPPGlossary"` - the glossary of wolframphysics.org
- `"Gorard2004.14810"` - Jonathan Gorard, Some Relativistic and Gravitational Properties of the Wolfram Model
- `"PiskunovConfluence2020"` - Piskunov's bulletin on confluence and causal invariance
- `"WFRCausalInvariantQ"` - the Function Repository page of CausalInvariantQ

## Properties

|   |   |
| --- | --- |
| `"Label"` | the title, or the name the catalog gives the source |
| `"Role"` | `"primary"`, a source of the project; `"comparison"`, a work compared with it; or `"auxiliary"` |
| `"Authors"` | the authors, a list of strings |
| `"Title"` | the title |
| `"Year"` | the year of publication |
| `"Venue"` | the journal, the bulletin or the site |
| `"ArXivIdentifier"` | the arXiv identifier and version, for a paper on arXiv |
| `"URLs"` | the addresses of the source, a list of URL objects |
| `"Provenance"` | where each field of the record was read |
| `"Claims"` | the claims quoted from it, `"WolframPhysicsClaim"` entities |

## Details

- Entities are canonically named by strings such as `"WolframTI"` and `"Gorard2004.14810"`; the names are case sensitive.
- `"Year"`, `"Venue"` and `"ArXivIdentifier"` are present only where the source has them; elsewhere the value is `Missing["NotAvailable"]`.
- A claim's `"Source"` and a concept's definition's `"Source"` are entities of this type, and a source's `"Claims"` lists the claims back.
- <code>[EntityValue]()</code>, <code>[EntityList]()</code> and <code>[EntityClass]()</code> reach every value, and <code>[EntityValue]()</code> with `"Dataset"` gives many entities and properties as one table.
- The data is read on the first query, and no query reaches the network.

## Examples

### Basic Examples

The number of sources:

```wl
EntityValue["WolframPhysicsSource", "EntityCount"]
```

<!-- => 32 -->

The authors, year and role of each source, keyed by its canonical name:

```wl
Dataset[KeyMap[Last, Normal[EntityValue["WolframPhysicsSource", {"Authors", "Year", "Role"}, "Dataset"]]]]
```

The bibliographic record of Gorard's paper on relativity and gravitation:

```wl
Dataset[EntityValue[Entity["WolframPhysicsSource", "Gorard2004.14810"],
    {"Title", "Authors", "Year", "Venue", "ArXivIdentifier", "URLs"}, "PropertyAssociation"]]
```

### Scope

The sources by the number of claims quoted from each, most first:

```wl
Dataset[KeyMap[Last, ReverseSort[Map[Length, EntityValue["WolframPhysicsSource", "Claims", "EntityAssociation"]]]]]
```

The sources compared with the project, an implicit entity class:

```wl
EntityValue[EntityClass["WolframPhysicsSource", "Role" -> "comparison"], {"Authors", "Year"}, "Dataset"]
```

### Properties and Relations

The claims quoted from the glossary, by topic:

```wl
Dataset[Counts[EntityValue[Entity["WolframPhysicsSource", "WPPGlossary"]["Claims"], "Topic"]]]
```
