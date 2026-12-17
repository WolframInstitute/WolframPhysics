# Formalization of the Wolfram Physics Project

Status, 2026-12-17:
- Layer 1: the Lean library proves milestone 1 of [CausalInvariance.md](CausalInvariance.md),
  the critical pair lemma and the completion results below.
- Layer 2: `WolframPhysicsEnvironment[]` reads the checked TypeTheory environment.
  `WolframPhysics/FormalProofs/Manifest.wl` records its size, pins and source hash.
- Layer 3: the string rewriting functions are in the paclet, version 0.2.0.
- Layer 4: the four entity types register when the paclet loads, from
  `WolframPhysics/Data/WolframPhysicsClaims.wl`, which `tools/dev/claims_data.py` generates
  from the catalog `docs/research/wpp-formal-claims.md` and the `Settles:` lines of `formal/`,
  version 0.3.0.
- Layer 5: the Formal Claims tutorial follows both readings of the glossary's completion
  claim to their checked proofs.

## Goal

The paclet holds the Wolfram Physics Project's notions as formal definitions, its published
claims as formal statements, each proved, refuted, or left as a hole that cites its source,
and Wolfram Language functions that compute exactly what the definitions say. A reader can ask
what a claim says, under which reading it holds, which theorem settles it and which small
system witnesses it, and compute that system's properties directly.

The notions come from the papers, the Technical Introduction, the glossary and the bulletins,
never from an implementation. MultiwaySystem, CausalInvariantQ and the other functions the
guides index are described by what they compute and are not the specification of anything
here.

## Five layers

1. Lean library, `formal/`, on Mathlib v4.36.0: the definitions and the proofs. Build on
   the pod host before starting the import in the Wolfram 15 container.
2. TypeTheory environment: the library imported at build time with LeanLink's
   LeanToTypeTheory, checked once with the compiled TypeTheoryCheck, and exported from that
   live environment as `WolframPhysics/FormalProofs/WolframPhysicsProofs.wxf`, as PureMath ships
   PureMathProofs.wxf. `WolframPhysicsEnvironment[]` reads it.
   - The pins: the file's SHA-256 and TypeTheory's soundness epoch (1), never TypeTheory's kernel hash, which changes between releases.
   - Without TypeTheory, `WolframPhysicsEnvironment[]` returns a `Failure`.
   - TypeTheory is an optional dependency in `PacletInfo.wl`, managed by PacletPage (decided 2026-12-16): a reader installs `0.94.1+` with `InstallPacletDependencies`, whose readiness check `formalProofsReadyQ` runs the environment's own checks, and the builds and tests install the `"Pin"`, the release the manifest records, into `build/dependencies`.
   - The axiom gate: the main theorems may rest on propext, Classical.choice and Quot.sound, plus, by exact name and kind "Registration", the Lean Nat operations LeanToTypeTheory registers as trusted builtins (Nat.div, Nat.mod, Nat.land, Nat.shiftRight and Nat.gcd so far, the operations Lean's kernel itself computes with GMP). Anything else fails the build.
   - The build also writes the `.tte` and records its hash. A `.tte` reads lazily, and on TypeTheory 0.94 every walk of a read-back file is slow: the pilot's checked read of 950 KB passed 1,800 s. The paclet can switch to the `.tte` once TypeTheory's lazy-read fix is released.
   - The trial on 2026-12-15 used LeanLink 1.3.0 and TypeTheory 0.94.0. Refutations' 127 declarations became 2,843 constants, converted and checked in 4.9 s.
3. Wolfram Language functions, `WolframPhysics/Kernel/<Category>/<Topic>.wl`: the computable
   counterparts of the definitions. Each function's usage and reference page name the Lean
   definition it computes, and its tests check it against the theorems (the systems the
   theorems settle must come out as the theorems say).
4. Entity stores, registered at load and read on the first query: the curated catalog as data a reader queries with the
   built-in entity functions.
5. Documentation: a guide area, tutorials and a reference page for every exported symbol.

## Wolfram Language interface

A string rewriting system is a list of string rules, `{"AA" -> "A"}`, and a state is a string.
An event is `{rule, position}`: the index of the rule in the list and the position where its
left-hand side starts, both counted from 1. A run is a list of events applied in turn. These
are the Lean definitions of `formal/WolframPhysicsProofs/StringRewriting.lean` with indices
from 1 instead of 0.

| Symbol | Computes | Lean |
| --- | --- | --- |
| `StringRewritingEvents[rules, s]` | the events that apply to `s`, by rule then position | `enabled` |
| `StringRewritingSuccessors[rules, s]` | the distinct strings one event makes of `s` | `successors`, `Step` |
| `StringRewritingRun[rules, s, events]` | the states of the run and, for each event, the events whose output it consumed (0 for the initial string); a `Failure` naming the first event that does not apply | `runFrom`, `applyTagged` |
| `StringRewritingCausalGraph[rules, s, events]` | the direct dependency graph on the events `1..n`; `"InitialEvent" -> True` adds an event 0 that produced the initial string | `causalGraph` |
| `StringRewritingCompleteRuns[rules, s]` | every complete run from `s` | `IsCompleteRun` |
| `StringRewritingStateGraph[rules, s]`, `[rules, s, n]` | the states reachable from `s` (within `n` steps) with an edge for each event, labeled by it | `Step` |
| `StringRewritingReachableNormalForms[rules, s]` | the normal forms reachable from `s` | `NormalForm` |
| `TerminatingQ[rules, s]`, `TerminatingQ[g, v]` | no infinite run from `s` | `TerminatingFrom` |
| `LocallyConfluentQ[rules, s]`, `[g, v]`, `[g]` | every branch pair of a state reachable from `s` joins | `LocallyConfluentFrom`, `LocallyConfluent` |
| `ConfluentQ[rules, s]`, `[g, v]`, `[g]` | any two states reachable from a reachable state join | `ConfluentFrom`, `Confluent` |
| `GraphCausalInvariantQ[rules, s]` | every complete run from `s` has an isomorphic causal graph | `GraphCausalInvariant` |
| `BranchPairCausalInvariantQ[rules, s]` | local confluence on the states reachable from `s` | `BranchPairCausalInvariant` |
| `TotalBranchPairCausalInvariantQ[rules]` | local confluence on every string, decided through the critical pairs | `TotalBranchPairCausalInvariant`, the critical pair lemma |
| `StringRewritingCriticalOverlaps[rules]` | the overlaps of left-hand sides with their two reducts | critical pairs |
| `StringRewritingUnresolvedBranchPairs[rules, s]` | the branch pairs that never join, the witnesses of a `False` | |

Two names keep clear of WolframInstitute/PureMath, which exports `StringRewritingCriticalPairs` and
`StringRewritingNormalForms` with other results and other limits: ours are
`StringRewritingCriticalOverlaps` and `StringRewritingReachableNormalForms`, so that the two paclets
load together and neither shadows the other (decided 2026-12-16, before 0.3.0 was published).

The transitive closure of a causal graph, the causal order, is the built-in
`TransitiveClosureGraph`, and two causal graphs are compared with `IsomorphicGraphQ`; the
documentation teaches those rather than wrapping them.

The predicates follow GUIDE.md, "A predicate answers True or False": each decides exactly, on
the reachable states, and stays unevaluated with a message when it cannot. A string system is
finitely branching, so by Konig's lemma it terminates from `s` exactly when the states
reachable from `s` are finite and hold no cycle. The predicates explore up to a state limit
(an option); past it they stay unevaluated, because confluence and termination are undecidable
in general. `GraphCausalInvariantQ` requires termination, since the definition compares complete
runs only and says nothing about infinite ones: on a system that does not terminate it stays
unevaluated and says so.

The graph forms take any finite `Graph` as a rewriting relation, its edges the steps, so the
abstract notions apply to any multiway graph, not only to strings.

Hypergraph rewriting follows the same pattern once the Lean definitions exist.

## Formal layer and entity stores

- `WolframPhysicsEnvironment[]`: the TypeTheory environment of the shipped `.wxf`.
- Entity types, registered at load, their data read on the first query
  (`Kernel/Formalization/EntityStores.wl`), named as the
  catalog names them; no symbol is exported, since `Entity`, `EntityValue` and `EntityList`
  reach every value:
  - `"WolframPhysicsClaim"`: a published claim. Its statement is quoted exactly, with its source, page or section and URL, its topic and the concepts it uses. Each reading has a verdict (provable, refutable, definitional, open or hole), the declarations that settle it, and its witness systems. Properties: `"Source"`, `"Location"`, `"URL"`, `"Quote"`, `"Also"`, `"Kind"`, `"Topic"`, `"Concepts"`, `"OtherConcepts"`, `"Readings"` (associations with the keys `"Number"`, `"Reading"`, `"Verdict"`, `"Assessment"`, `"WitnessSystems"` and `"Theorems"`), `"Verdicts"`, `"WitnessSystems"`, `"Theorems"`, `"LibraryNotions"`, `"Difficulty"`, `"Notes"`.
  - `"WolframPhysicsConcept"`: a notion. It has its definitions in the sources, quoted, the formal notions it corresponds to, in the formal environment and the library survey, and the paclet function that computes it. Properties: `"Definitions"`, `"DefinitionNote"`, `"FormalNotions"`, `"Function"`, `"Claims"`.
  - `"WolframPhysicsSystem"`: a witness system, the catalog's table. It has its kind, its rules and initial state as string rules and a string for a string rewriting system, its proved properties with their theorems, its formal definitions, and the claims it decides. Properties: `"Kind"`, `"Specification"`, `"Rules"`, `"InitialState"`, `"Description"`, `"ProvedProperties"`, `"FormalDefinitions"`, `"Claims"`, and the six decision properties `"Terminating"`, `"LocallyConfluent"`, `"Confluent"`, `"GraphCausalInvariant"`, `"BranchPairCausalInvariant"` and `"TotalBranchPairCausalInvariant"`, computed when asked by the paclet's predicates; an undecided predicate stays unevaluated, and so does the property.
  - `"WolframPhysicsSource"`: a paper, book, page or bulletin. Properties: `"Role"`, `"Authors"`, `"Title"`, `"Year"`, `"Venue"`, `"ArXivIdentifier"`, `"URLs"`, `"Provenance"`, `"Claims"`.
- The data lives in one Wolfram Language file, `Data/WolframPhysicsClaims.wl`, an association
  the kernel reads with `Get`: 0.07 s on wl-build34, against 0.14 s for the same data as JSON
  read with `Import`. The store registered at load holds no data: its types list their
  entities and give every property through functions, so the file is read on the first
  query, once a session. Registering it costs `Needs` the first use of the built-in entity
  framework, 0.8 s; the whole store built at load cost 0.25 s more (decided 2026-12-16:
  `Entity` works right after `Needs`, with no function of ours to call first). The file is generated, never edited:
  `tools/dev/claims_data.py` reads the catalog strictly and the `Settles: Claim (n)` lines of
  the Lean doc comments, and CI fails when the file is not what they give now. A Lean string
  system is a catalog system when its rules are the same up to the names of the letters, and
  the theorems about it from the system's initial state give its proved properties.
- A test checks that every Lean name the data cites exists in the environment and that every
  witness system's computed properties agree with its proved ones.

The catalog is curated in `docs/research/wpp-formal-claims.md` first: every formalizable claim
of the sources, quoted with its location, with its candidate readings and an assessment. The
entity store is built from it.

## Lean roadmap

In order, each module reviewed by the Physics and TypeTheory sessions before it ships:

1. `CriticalPairs.lean`: the critical pair lemma for string rewriting (Technical
   Introduction 5.5) and a computable check of every critical pair, so that total causal
   invariance of a finite system is decided by `decide`.
2. `Hypergraphs.lean`, `HypergraphRewriting.lean`: hypergraphs as multisets of hyperedges,
   rules with pattern variables and fresh vertices, matches, events, runs and causal graphs,
   states up to isomorphism; string systems embedded as path hypergraphs, so the refutations
   carry over to Wolfram models.
3. `Multiway.lean`: the multiway graph, the multiway evolution graph and branchial graphs as
   the Technical Introduction defines them.
4. The claims the catalog finds next: the ZX unsoundness (Gorard, ZX I eq. 103), causal set
   dimension estimators (Myrheim-Meyer, Benincasa-Dowker), graph growth dimension, branchial
   geometry with a Fubini-Study hole, Lorentz covariance with a hole. MathematicalPhysics'
   Relativity, QuantumInformation and ExperimentalPhysics are reused where they fit.
5. Fairness for empty left-hand sides. The catalog compares all fair maximal runs from the
   same initial state, including complete finite runs ending in normal forms and fair
   infinite runs. The extension to prove for orthogonal systems is pairwise isomorphism of
   their causal graphs. The finite case is already covered by reachable non-overlap.
   - Independently, `InfiniteRun.Starved` asks that the match be enabled at `n` and that every
     later event be disjoint from it, but not that it stay enabled. With an empty left-hand
     side, an insertion strictly inside the match has an empty span, so it is disjoint from the
     match, yet it splits the match without consuming a token, and the run counts as unfair.
     Requiring the match to stay enabled at every `m ≥ n` closes it. The theorems shipped so
     far are about systems with no empty left-hand side, and they stand.
6. Completion. `CompletionTheory.lean` proves that adding a rule between reducts
   of one word preserves the equational theory in every string context. Adding both
   directions changes joinability for an unresolved pair and introduces a cycle.
   `EffectiveCausalInvariance.lean` proves the first reading of
   `CompletionsCanMakeCausalInvariant` by the example of Technical Introduction 5.20.
   Adding `B -> AA` to `A -> AA`, `A -> B` gives global confluence by expansion
   to a common block of As. For the two additions in the next example, the
   counterexample at `AA` leaves `TwoRuleCompletionFromAAA` reading 1 open. A proof
   from `AAA` must control the reachable states, including which peaks they admit.

## Documentation

- A guide area, `docs/en/Guides/FormalFoundations/`. Its hub carries leaves for rewriting
  and confluence, causal invariance, causal sets and the claims catalog. The root guide
  gets its heading, and the multiway system and causal graph guides cross-list the new
  functions as this paclet's own chips.
- Tutorials:
  - "Causal Invariance and Confluence": the two readings, the separating systems and the
    theorems, computed live;
  - "Formal Claims of the Wolfram Physics Project": the entity store and the environment;
  - "Critical Pairs", once the lemma is proved.
- A reference page for every exported symbol, its examples the ones the tests check, and
  a reference page for every entity type (`docs/en/ReferencePages/Entities/`,
  `Template: Entity`), its examples datasets over the whole type and the structure of its
  records explained.
- The documentation shows the formal layer only through `WolframPhysicsEnvironment`: a
  theorem as the environment states it, `env[name]`, and its proof, `env[name]["Term"]`.
  It never names the Lean library, which is how the environment is made, not what a reader
  uses. The catalog distinguishes library survey leads from checked declarations.
  The generator and the store use the same property names, `"LibraryNotions"` and
  `"FormalDefinitions"`.
- Pictures stay within one screen: the graphs default to `{UpTo[360], UpTo[300]}` in the
  project's style (`WolframPhysicsProjectStyleData`), and the pages set no numeric
  `ImageSize`, which on a vertical chain sets the width and lets the height run to
  thousands of points.
- The first release with code is 0.2.0.

## Working rules

- Run provers, Wolfram tests and documentation builds on an approved pod slot through
  `w15-slots.sh`. Keep the toolchain and the project in the same workspace so the W15
  container can read the compiled modules.
- Each finished piece is committed as it lands, and pushed only on request.
