---
Template: Entity
Name: WolframPhysicsSystem
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/entity/WolframPhysicsSystem
Description: The witness systems of the claims of the Wolfram Physics Project: small rewriting systems, graphs and lattices that decide a reading, with the properties the theorems of the formal environment prove and those the paclet's predicates compute.
Keywords: [witness system, counterexample, string rewriting system, termination, confluence, causal invariance, branch pair, theorem, Wolfram Physics Project]
SeeAlso: [TerminatingQ, ConfluentQ, GraphCausalInvariantQ, BranchPairCausalInvariantQ, WolframPhysicsEnvironment]
RelatedEntities: [WolframPhysicsClaim, WolframPhysicsConcept, WolframPhysicsSource]
RelatedGuides: [FormalFoundations]
RelatedTutorials: [FormalClaims, CausalInvarianceAndConfluence]
---

# WolframPhysicsSystem

"WolframPhysicsSystem" entities are the witness systems of the catalog: small systems that decide a reading of a claim, most often by refuting it. Most are string rewriting systems with an initial string, and the others are hypergraph rewriting systems, abstract rewriting relations, causal graphs, graphs, lattices and one quantum system. A system holds the properties the theorems of the formal environment prove about it, and a string rewriting system computes the six decision properties with the paclet's predicates, so the proved and the computed values can be compared.

## Sample Entities

- `"A"` - System A, `A -> B`, `A -> C` from `A`: graph causal invariant and not confluent
- `"B"` - System B: confluent and not graph causal invariant
- `"BPrime"` - System B', `AA -> A` from `AAAA`: every branch pair resolves, yet two updating orders give a chain and a V
- `"Four"` - System Four: locally confluent and not confluent
- `"ACompletion"` - System A with the completion `B -> C`: confluent and no longer graph causal invariant
- `"L7"` - a lattice

## Properties

|   |   |
| --- | --- |
| `"Label"` | the system's name, as the tutorials and the claims use it |
| `"Kind"` | `"StringRewriting"`, `"HypergraphRewriting"`, `"AbstractRewriting"`, `"CausalGraph"`, `"Graph"`, `"Lattice"` or `"QuantumSystem"` |
| `"Specification"` | the system in one line |
| `"Rules"` | the string rewriting rules, for a string rewriting system |
| `"InitialState"` | the initial string, for a string rewriting system that has one |
| `"Description"` | what it witnesses |
| `"ProvedProperties"` | what the theorems prove about it, a record described below |
| `"FormalDefinitions"` | the names of its definitions in the formal environment |
| `"Claims"` | the claims it decides a reading of, `"WolframPhysicsClaim"` entities |
| `"Terminating"` | whether no infinite chain of steps starts at the initial string, by <code>[TerminatingQ]()</code> |
| `"LocallyConfluent"` | by <code>[LocallyConfluentQ]()</code> |
| `"Confluent"` | by <code>[ConfluentQ]()</code> |
| `"GraphCausalInvariant"` | by <code>[GraphCausalInvariantQ]()</code> |
| `"BranchPairCausalInvariant"` | by <code>[BranchPairCausalInvariantQ]()</code> |
| `"TotalBranchPairCausalInvariant"` | by <code>[TotalBranchPairCausalInvariantQ]()</code> |

## Details

- Entities are canonically named by strings such as `"A"`, `"BPrime"` and `"L7"`; the names are case sensitive.
- `"ProvedProperties"` is an association from a decision property to a record of two keys: `"Value"`, the value the theorems prove, and `"Theorems"`, their names in the formal environment. A property no theorem states is absent.
- The six decision properties are not data: each is computed when asked, by the paclet's predicate on `"Rules"` and `"InitialState"`, and `"TotalBranchPairCausalInvariant"` on `"Rules"` alone.
- A predicate that cannot decide within its limits stays unevaluated with a message, and that is the property's value: it is never <code>[False]()</code> for want of an answer.
- A decision property of a system that is no string rewriting system, or that needs an initial state the system lacks, is `Missing["NotApplicable"]`.
- `"FormalDefinitions"` names the system's definitions in the environment, where the letters of its strings may have other names.
- <code>[EntityValue]()</code>, <code>[EntityList]()</code> and <code>[EntityClass]()</code> reach every value, and <code>[EntityValue]()</code> with `"Dataset"` gives many entities and properties as one table.
- The data is read on the first query, and no query reaches the network.

## Examples

### Basic Examples

The number of witness systems:

```wl
EntityValue["WolframPhysicsSystem", "EntityCount"]
```

<!-- => 36 -->

The kind and specification of each witness system:

```wl
Dataset[Normal[EntityValue["WolframPhysicsSystem", {"Kind", "Specification"}, "Dataset"]],
    MaxItems -> 8, ItemDisplayFunction -> (If[StringQ[#],
        Column[StringCases[#, RegularExpression["\\S.{0,36}(?=\\s|$)|\\S+"]], Spacings -> 0], #] &)]
```

Confluence and the two readings of causal invariance for five terminating string rewriting systems:

```wl
EntityValue[Map[Entity["WolframPhysicsSystem", #] &, {"A", "APrime", "B", "BPrime", "ACompletion"}],
    {"Confluent", "GraphCausalInvariant", "BranchPairCausalInvariant"}, "Dataset"]
```

### Scope

The proved value of each property of System B' and the number of theorems that establish it:

```wl
Dataset[Entity["WolframPhysicsSystem", "BPrime"]["ProvedProperties"]][All, {"Value" -> Identity, "Theorems" -> Length}]
```

The systems with proved properties, an implicit entity class, with the proved value of each property:

```wl
Dataset[Map[Map[#["Value"] &], EntityValue[EntityClass["WolframPhysicsSystem", "ProvedProperties" -> (Length[#] > 0 &)], "ProvedProperties", "EntityAssociation"]]]
```

The systems by kind:

```wl
Dataset[Counts[EntityValue["WolframPhysicsSystem", "Kind"]]]
```

### Properties and Relations

Every proved property of System B' is computed with the proved value:

```wl
With[{system = Entity["WolframPhysicsSystem", "BPrime"]}, Map[#["Value"] &, system["ProvedProperties"]] === EntityValue[system, Keys[system["ProvedProperties"]], "PropertyAssociation"]]
```

<!-- => True -->

The theorem that System B' is not graph causal invariant, as the formal environment states it:

```wl
WolframPhysicsEnvironment[][First[Entity["WolframPhysicsSystem", "BPrime"]["ProvedProperties"]["GraphCausalInvariant", "Theorems"]]]
```

System B' as the environment defines it:

```wl
WolframPhysicsEnvironment[][First[Entity["WolframPhysicsSystem", "BPrime"]["FormalDefinitions"]]]
```

### Possible Issues

A predicate that cannot decide leaves the property unevaluated. The rules of Flip never terminate, and the graph reading compares complete runs only:

```wl
Entity["WolframPhysicsSystem", "Flip"]["GraphCausalInvariant"]
```

<!-- => GraphCausalInvariantQ[{"A" -> "B", "B" -> "A"}, "A"]; the message GraphCausalInvariantQ::nonterm is issued and the expression returns unevaluated -->
