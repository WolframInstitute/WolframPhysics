---
Template: Symbol
Name: WolframPhysicsEnvironment
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/ref/WolframPhysicsEnvironment
Keywords: [formalization, formal proof, proof term, derivation, TypeTheory, type theory, environment, theorem, definition, axiom, Newman's lemma, critical pair lemma, causal invariance, confluence, termination]
SeeAlso: [TotalBranchPairCausalInvariantQ, BranchPairCausalInvariantQ, ConfluentQ, LocallyConfluentQ, TerminatingQ]
RelatedGuides: [FormalFoundations]
---

## Usage

<code>[WolframPhysicsEnvironment]()[]</code> gives the TypeTheory environment of the Wolfram Physics Project's formalization: its definitions and its theorems with their proofs, with every constant of the mathematical library they rest on, checked by TypeTheory's kernel.

<!-- #| annotation: 26.12.16: Design review - WolframPhysicsEnvironment reads the saved environment the paclet ships, checked once by TypeTheory's compiled kernel when the paclet was built. It pins the file's SHA-256 and TypeTheory's soundness epoch, never TypeTheory's kernel hash, which changes between releases of one epoch, and no Failure falls back to reading with "Check" -> True, which checks every declaration again and is the reader's decision to make. TypeTheory stays optional: the paclet loads without it, and its context goes at the end of $ContextPath so that no name of this paclet or of System changes meaning. Prior art: TypeTheory's own library environments, TypeTheoryEnvironment["Integers"] and the others, are saved environments read the same way. This one ships the formalization already checked, so reading it needs TypeTheory alone. Alternative considered: a named library environment of TypeTheory, TypeTheoryEnvironment["WolframPhysics"], which would make TypeTheory hold this paclet's data. -->

## Details & Options

- <code>[WolframPhysicsEnvironment]()[]</code> gives a [`TypeTheoryEnvironment`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryEnvironment.html) that holds the project's formalization, its definitions, inductive types and theorems, together with every constant of the mathematical library they rest on. Each constant has its full name, its namespaces included: `"WolframPhysics.newman"` is Newman's lemma, and `"WolframPhysics.StringSystem.GraphCausalInvariant"` the graph reading of causal invariance.
- Every declaration was checked once by TypeTheory's kernel when the paclet was built, and the paclet carries the checked environment as a saved file. Reading it takes the declarations as checked and checks none of them again.
- A theorem displays as its statement. Its proof is <code>*env*[*name*]["Term"]</code>, the term TypeTheory's kernel checked against the statement, and [`TypeTheoryProofTree`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryProofTree.html) draws that term as a derivation. A definition displays with its value, the term that defines it.
- The paclet pins what it reads: the SHA-256 of the saved file, the release of TypeTheory that saved it, and TypeTheory's soundness epoch, which moves only when a release of TypeTheory fixes a soundness bug or changes what saved records mean. The environment is read only when the file has the pinned SHA-256 and the loaded TypeTheory is the pinned release or a later one of the same soundness epoch.
- <code>[WolframPhysicsEnvironment]()[]</code> needs the paclet WolframInstitute/TypeTheory, which is not on the Paclet Repository. It loads TypeTheory and puts its context last on the context path, so that TypeTheory's functions, such as [`TypeTheoryType`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryType.html) and [`TypeTheoryAxiomClosure`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryAxiomClosure.html), apply to the environment by their short names once it has been read.
- The paclet declares TypeTheory as an optional dependency, of the release that saved the environment or a later one, so PacletPage's [`InstallPacletDependencies`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PacletPage/Documentation/ref/InstallPacletDependencies.html) installs it, and the declaration's readiness check reports whether <code>[WolframPhysicsEnvironment]()[]</code> can read the environment, giving the same [Failure]() otherwise.
- The environment is read once a session, and every later evaluation gives the same environment.
- The environment behaves like an [Association]() of its constants: <code>*env*[*name*]</code> gives the declaration of the constant *name*, and [Keys](), [Length]() and [KeyExistsQ]() work as for an [Association]().
- Where the environment cannot be read, the result is a [Failure]() whose message says what to do, tagged as follows; none reads the file by checking its declarations again:

|   |   |
|---|---|
| `"TypeTheoryNotInstalled"` | TypeTheory is not installed, or does not load |
| `"TypeTheoryUpdateRequired"` | the loaded TypeTheory is older than the release that saved the environment |
| `"SoundnessEpochMismatch"` | the loaded TypeTheory is of another soundness epoch, which reads the saved environment only by checking it again |
| `"FormalProofsChanged"` | the saved file is not the one the paclet pins: its SHA-256 differs |
| `"FormalProofsMissing"` | this copy of the paclet carries no saved environment |

## Basic Examples

The environment of the Wolfram Physics Project's formalization:

```wl
WolframPhysicsEnvironment[]
```

---

Newman's lemma as the environment declares it, a terminating and locally confluent relation being confluent:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.newman"]
```

Its proof, the term TypeTheory's kernel checked against the statement: given a terminating relation, a locally confluent one and two reducts of an object, the lemma `WolframPhysics.join_of_acc` joins them by well-founded induction from that object:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.newman"]["Term"]
```

The proof drawn as a derivation, which [`TypeTheoryProofTree`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryProofTree.html) gives:

```wl
TypeTheoryProofTree[TypeTheoryTerm["WolframPhysics.newman", WolframPhysicsEnvironment[]]]
```

Its statement alone, a term of the environment, which [`TypeTheoryType`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryType.html) gives as the type of the theorem:

```wl
TypeTheoryType[TypeTheoryTerm["WolframPhysics.newman", WolframPhysicsEnvironment[]]]
```

The axioms its proof rests on, through every theorem it uses, which [`TypeTheoryAxiomClosure`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory/Documentation/ref/TypeTheoryAxiomClosure.html) gives:

```wl
TypeTheoryAxiomClosure[TypeTheoryTerm["WolframPhysics.newman", WolframPhysicsEnvironment[]]]
```

<!-- => <|"propext" -> "Proposition", "Classical.choice" -> "Signature", "Quot.sound" -> "Proposition"|> -->

## Scope

The definition [TerminatingQ]() decides, no infinite chain of steps, as the well-foundedness of the converse relation:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.Terminating"]
```

---

The definition [LocallyConfluentQ]() decides, every two one-step reducts of an object having a common reduct:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.LocallyConfluent"]
```

---

The definition [ConfluentQ]() decides, every two reducts of an object having a common reduct:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.Confluent"]
```

---

Newman's lemma from a start, which relates the three on the objects reachable from it:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.newman_from"]
```

---

The definition [BranchPairCausalInvariantQ]() decides, local confluence of a string system's steps on the strings reachable from a string:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.BranchPairCausalInvariant"]
```

---

The definition [TotalBranchPairCausalInvariantQ]() decides, local confluence of a string system's steps on every string:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.TotalBranchPairCausalInvariant"]
```

---

The critical pair lemma, through which [TotalBranchPairCausalInvariantQ]() decides it: every branch pair of every string resolves exactly when every critical pair joins:

```wl
WolframPhysicsEnvironment[]["WolframPhysics.StringSystem.totalBranchPairCausalInvariant_iff_criticalPairsJoinable"]
```

Its proof rests also on operations on natural numbers that TypeTheory's kernel computes natively, listed as `"Registration"`:

```wl
TypeTheoryAxiomClosure[TypeTheoryTerm["WolframPhysics.StringSystem.totalBranchPairCausalInvariant_iff_criticalPairsJoinable", WolframPhysicsEnvironment[]]]
```

<!-- => <|"Nat.div" -> "Registration", "Nat.mod" -> "Registration", "propext" -> "Proposition", "Nat.land" -> "Registration", "Nat.shiftRight" -> "Registration", "Quot.sound" -> "Proposition", "Nat.gcd" -> "Registration", "Classical.choice" -> "Signature"|> -->

## Properties and Relations

The environment declares three axioms, propositional extensionality, the soundness of quotients and choice:

```wl
Information[WolframPhysicsEnvironment[], "Axioms"]
```

<!-- => {"propext", "Quot.sound", "Classical.choice"} -->

---

The environment was read from the saved file without its declarations checked again:

```wl
Information[WolframPhysicsEnvironment[], "Provenance"]["Checked"]
```

<!-- => False -->

---

It is read once a session, and a later evaluation gives the same environment:

```wl
WolframPhysicsEnvironment[] === WolframPhysicsEnvironment[]
```

<!-- => True -->

---

The number of constants it holds, as for an [Association]():

```wl
Length[WolframPhysicsEnvironment[]]
```

---

The claims catalog names the theorems that settle a claim by their names in the environment, here those that settle Newman's lemma:

```wl
EntityValue[Entity["WolframPhysicsClaim", "NewmansLemma"], "Theorems"]
```

Their declarations in the environment:

```wl
Map[WolframPhysicsEnvironment[], EntityValue[Entity["WolframPhysicsClaim", "NewmansLemma"], "Theorems"]]
```

## Possible Issues

Without TypeTheory the result is a [Failure]() tagged `"TypeTheoryNotInstalled"`, whose message names the archive to install; the release the paclet pins, with that archive:

```wl
Get[PacletObject["WolframInstitute/WolframPhysics"]["AssetLocation", "WolframPhysicsProofsManifest"]]["TypeTheory"]
```

---

A saved file that is not the one the paclet pins gives a [Failure]() tagged `"FormalProofsChanged"` in place of the environment; the file this copy of the paclet carries has the pinned SHA-256:

```wl
FileHash[PacletObject["WolframInstitute/WolframPhysics"]["AssetLocation", "WolframPhysicsProofs"], "SHA256", All, "HexString"] === Get[PacletObject["WolframInstitute/WolframPhysics"]["AssetLocation", "WolframPhysicsProofsManifest"]]["Environment", "SHA256"]
```

<!-- => True -->

---

A constant is named in full, its namespaces included; a name the environment does not hold gives a [Missing]():

```wl
WolframPhysicsEnvironment[]["newman"]
```

<!-- => Missing["KeyAbsent", "newman"] -->
