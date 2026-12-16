# Causal invariance and confluence: design of the formalization

Status, 2026-12-15: the string part of the first milestone is in `formal/` and builds on
Mathlib v4.36.0 with no `sorry` and no axioms beyond `propext`, `Classical.choice` and
`Quot.sound`: the rewriting notions and Newman's lemma, string runs and causal graphs, both
definitions, systems A, B, A', B' and Four (B' and Four from every string), the critical pair
lemma for string rewriting with a computable check of the critical pairs, the causal order of a
run as a partial order, the causal set statement, and every row of the table. Not yet done: the
TypeTheory import. The note is to be
reviewed by the TypeTheory session and by whoever owns the physics claims.

## Why

The Wolfram Physics Project literature uses "causal invariance" for two properties that are not
equivalent, and its published claims about causal invariance and confluence hold under one
reading and fail under the other. The formalization states both properties precisely, proves
which claims hold, and refutes the others with small counterexamples. The notions come from
the documents and papers listed below and from standard rewriting and order theory, never from
an implementation: the multiway functions in circulation compute bounded tests whose behavior
is not a definition.

## The two definitions in the sources

Graph causal invariance: every updating order yields an isomorphic causal graph.

- wolframphysics.org glossary, Causal Invariance: "A property of multiway graphs whereby all
  possible paths yield the isomorphic causal graphs."
- Gorard, Some Relativistic and Gravitational Properties of the Wolfram Model (arXiv 2004.14810),
  Definition 9: the causal graphs of every path of the multiway graph "are all, eventually,
  isomorphic as directed, acyclic graphs".
- Piskunov, Confluence and Causal Invariance (Wolfram Physics bulletin, 2020): "the causal graphs
  for singleway evolutions with any possible event ordering functions are isomorphic", for
  evolutions that terminate.

Branch-pair causal invariance: every branch pair resolves.

- Wolfram, A Class of Models with the Potential to Represent Fundamental Physics (the Technical
  Introduction), section 5.5: "the question of whether a system is causal invariant is then
  equivalent to the question of whether all branch pairs that can be generated will eventually
  resolve, in the sense that there is a common successor for both members of the pair".
- wolframphysics.org glossary, Branch Pair: "A pair of edges from a single node in the multiway
  graph." A branch pair is therefore a one-step divergence, and "every branch pair resolves" is
  local confluence on the states reachable from the initial condition.
- Total causal invariance (section 5.2): causal invariance "for all possible initial conditions",
  which section 5.2 calls "essentially the confluence property discussed in the theory of
  term-rewriting systems". Read as branch pairs, it is local confluence of the whole rewriting
  relation, which is confluence only with termination (Newman); System Four is the witness.
- Section 6.3 says that, "as implied by causal invariance, every pair of paths that diverge must
  reconverge". Read literally that is confluence, a stronger property than branch pairs
  resolving, and it is implied only with termination.

The causal graph, in both readings: its vertices are the events of one evolution, with an edge
from event A to event B when B's input contains output of A: Technical Introduction 5.7, "all or
part of its input comes from the output of the other event"; glossary, Causal Graph; Gorard
Definition 4. Section 6.1 states a different relation for hypergraphs, dependence by a shared
element, under which two events can depend on each other without either consuming the other's
output; the formal definition follows 5.7.

## Formal notions

Rewriting, from Mathlib (v4.36.0), imported with its proofs:

- `Relation.ReflTransGen` (reflexive-transitive closure), `Relation.TransGen`, `Relation.Join`
  (joinability), `Acc` and `WellFounded` (termination, as well-foundedness of the converse).
- `Relation.church_rosser` and `Relation.equivalence_join_reflTransGen` as they stand.

Rewriting that Mathlib lacks, written in Lean against it (a search of current Mathlib on
2026-12-15 found no Newman's lemma, no confluence predicate and no critical pair lemma):

- confluent R: any two reducts of one object are joinable under `ReflTransGen R`.
- locallyConfluent R: any two one-step reducts of one object are joinable under `ReflTransGen R`.
- Newman's lemma: a terminating, locally confluent relation is confluent.
- joinableWithin R k a b: a common reduct in at most k steps from each side.
- Restriction to the states reachable from an initial condition, so that a property can hold
  for one initial condition and fail for another (the Technical Introduction's AA -> AAB example).

Events and causal graphs, in WolframPhysics:

- A token-event system: a state is a finite collection of tokens, each with an identity, and an
  event consumes some tokens and produces fresh ones. String rewriting is the first instance: a
  token is one character of the string, and an event is a rule applied at a position.
- A run is a finite sequence of events, each enabled in the state the previous one leaves. A
  complete run ends in a state where no event is enabled.
- The causal graph of a run is the direct dependency relation on its event indices (`Fin n`):
  i precedes j when event j consumes a token produced by event i. It is not transitively closed;
  its reflexive-transitive closure is a finite partial order on the events, and the causal set
  row of the table depends on keeping the two apart.
- Branch pairs of strings resolve up to equality of strings. The Technical Introduction states
  branch pairs on events and, for hypergraphs, resolves them up to isomorphism of states, so the
  hypergraph case will need a quotient of states.
- Two causal graphs are isomorphic when a `RelIso` (Mathlib's isomorphism of relations) exists
  between them.
- graphCausalInvariant S s: every complete run of S from s has an isomorphic causal graph. This
  is Piskunov's reading, meaningful for terminating systems.
- branchPairCausalInvariant S s: the rewriting relation of S is locally confluent on the states
  reachable from s. totalBranchPairCausalInvariant S: locally confluent on every state.

Causal sets, from Mathlib's orders:

- A causal set is a locally finite partial order (Bombelli, Lee, Meyer and Sorkin 1987):
  `PartialOrder` with `LocallyFiniteOrder`.
- The transitive reduction of a causal network is the covering relation `CovBy`, and in a locally
  finite order the order is recovered as `ReflTransGen` of `CovBy` (`le_iff_reflTransGen_covBy`).

## Claims and their status under each definition

Two finite string systems decide most of the table:

- System A: rules A -> B and A -> C, from A. Each complete run is one event, so all causal graphs
  are one vertex. Graph causal invariant. Not confluent and not locally confluent: the branch
  pair (B, C) never resolves.
- System B: rules A -> X, B -> Y and AB -> XY, from AB. It terminates, and every branch pair
  resolves at XY, so it is locally confluent and confluent. Not graph causal invariant: the
  complete run AB -> XY has one event, the run through XB has two.

Two single-rule systems, from the Physics session's review, answer the objection that A and B
need two rules or a redundant composite rule:

- System A': rule AA -> B, from AAA. The complete runs are AAA -> BA and AAA -> AB, one event
  each, so the causal graphs are one vertex even with the rule as a label: graph causal
  invariant. BA and AB are distinct normal forms: not locally confluent, not confluent.
- System B': rule AA -> A, from AAAA. It terminates and is confluent from every string, and
  every branch pair resolves from every string: two events at one place give the same string,
  one place apart (AAA) they give AA either way, and further apart they commute. So it is totally
  branch-pair causal invariant. Reduced left to right, its
  causal graph is the chain e0 -> e1 -> e2; reduced in pairs first, it is e0 -> e2 <- e1. Both
  runs have three events, and even the transitive closures differ (a total order against a V),
  so the two updating orders give different causal sets.

A standard four-object relation (b -> a, b -> c, c -> b, c -> d) is locally confluent and not
confluent, since it does not terminate. As strings, System Four (rules B -> A, B -> C, C -> B and
C -> X, from B) resolves every branch pair and reaches the two normal forms A and X.

| Claim | Source | Graph reading | Branch-pair reading |
| --- | --- | --- | --- |
| Confluence is necessary for causal invariance | Gorard 2004.14810 pp. 9 and 12; Gorard 2011.12174 p. 22 | false, system A | false without termination (the four-object relation, and System Four as strings); true with it (Newman) |
| Causal invariance is a sufficient condition for confluence | Function Repository, CausalInvariantQ documentation | false, system A | as above |
| Confluence is not sufficient for causal invariance | Gorard 2011.12174 p. 22 | true, system B | false: confluence implies local confluence |
| In a terminating system, branch-pair convergence is necessary and sufficient for causal invariance | Gorard, Some Quantum Mechanical Properties of the Wolfram Model (Complex Systems 29(2), 2020), preprint p. 12 | false both ways: systems A and B | a tautology if causal invariance is local confluence; Newman's lemma if it is read as confluence |
| In a terminating system, causal invariance makes the answer the same whatever path is taken | glossary, Causal Invariance | false, system A | true, Newman |
| When causal invariance exists, every branch must eventually merge | glossary, Causal Invariance | false, system A | true of branch pairs by definition; of arbitrary branches only with termination |
| Causal invariant rules produce the same causal graph whatever the updating order | Technical Introduction 6.5 | the definition | false, systems B and B', and B' even under total causal invariance |
| Total causal invariance can be tested on a finite set of core branch pairs | Technical Introduction 5.5 for strings, 6.4 for hypergraphs | not addressed | for strings, proved: the critical pair lemma, by which B' and System Four are decided; for hypergraphs, open, and false for double-pushout hypergraph rewriting, where joinable critical pairs are not enough (Plump) |
| The transitive reduction of a causal network is exactly a causal set | Gorard 2011.12174 pp. 8 and 10 | false: the reduction of a 3-chain is not transitive; the causal set is its closure | not about causal invariance |

On the last row: a causal graph as the sources define it is neither transitively closed nor
transitively reduced. If e0 produces tokens a and b, e1 consumes a and produces c, and e2
consumes b and c, then e0 -> e1, e1 -> e2 and e0 -> e2 are all edges. The causal set is the
closure; the transitive reduction, `CovBy`, is its Hasse diagram.

The row from the Technical Introduction 6.5 is the one the physics rests on: branch-pair
resolution is what the project tests, and isomorphic causal graphs are what relativity needs.
Systems B and B' show that the first does not give the second, so a theorem that does connect
them needs a stronger hypothesis. The second milestone, as the Physics review proposes:

- Reachable non-overlap: no two distinct events enabled in a reachable state share a token.
  Under it any two enabled events commute (Mazurkiewicz independence, a conflict-free event
  structure in Winskel's sense), every complete run is a permutation of the same events, and the
  causal graphs agree up to re-indexing; so do the causal sets.
- Orthogonality, no overlap between left-hand sides including a rule with itself, is its
  decidable sufficient condition. AA -> A fails it by self-overlap, as B' shows it must.
- Non-overlap is sufficient, not necessary: the braid rules BA -> AB, CB -> BC and CA -> AC on
  CBA overlap, yet both complete runs give a 3-chain.

## Where it lives

Everything lives in WolframPhysics; TypeTheory gains no library, since it names no Lean
constant and depends on neither Lean nor Mathlib.

- `formal/`: a Lean project pinned to Mathlib v4.36.0 (the version of TypeTheory's hosted
  statement archive and of LeanLink's verification runs). It holds the rewriting notions Mathlib
  lacks (confluent, locallyConfluent, joinableWithin, restriction to reachable states, Newman's
  lemma, the critical pair lemma for strings), token-event systems, string rewriting,
  causal graphs, the two causal invariance definitions, systems A and B decided by `decide`, the
  theorems and refutations of the table, and the causal set statement.
- At build, LeanLink's LeanToTypeTheory imports the cone those statements need, with every
  proof, and TypeTheory's kernel checks each declaration; the result is saved as a .tte file the
  paclet ships, as PureMath ships PureMathProofs. The cone stays small: `PartialOrder` and
  above all `LocallyFiniteOrder` pull in `Finset` and `Multiset`, so a statement imports only
  what it uses.
- `WolframPhysicsEnvironment[]` reads that file with `TypeTheoryEnvironment[File[...]]`. At load
  the paclet needs TypeTheory and no Lean: it returns a Failure naming the install when
  TypeTheory is absent, in the pattern of LeanLink's TypeTheory bridge.
- Nothing shipped rests on TypeTheory's hosted Mathlib statement archive, whose theorems are
  axioms checked by Lean and not by TypeTheory; the tests check that the environment's axioms are
  only those Lean's own proofs use.
- Informal physics claims (causal invariance gives discrete Lorentz covariance; Gorard
  2004.14810, Wolfram Technical Introduction 8) are stated as TypeTheoryHole with their
  citations, never as theorems.
- A tech note, Causal Invariance and Confluence, walks through the table with the declarations.

## Nonterminating systems

The catalog interprets "eventually isomorphic" by comparing all fair maximal runs from the
same initial state. These include every finite run ending in a normal form and every infinite
run in which each enabled match is eventually taken or disabled. A match follows its tokens
through changes of position. Any two runs in this class must have isomorphic directed causal
graphs, including a finite run paired with an infinite one. Such a pair refutes invariance.
The graph of an infinite run is the union of the graphs of its finite prefixes.

The shipped `GraphCausalInvariant` still quantifies over complete finite runs. The extension
agrees with it for terminating systems. The empty-left-side issue in `InfiniteRun.Starved`
is tracked separately in item 5 of the formalization roadmap.

## Open questions

- Lorentz covariance: causal invariance gives independence of the foliation, a discrete general
  covariance of the updating order, not continuous Lorentz symmetry (Physics review): the diamond lattice of Z^2 is
  causal invariant and has preferred directions, and statistical Lorentz invariance needs
  Poisson sprinkling (Bombelli, Henson and Sorkin 2009). The conjecture is stated with that
  caveat.
- Hypergraph rewriting needs states up to isomorphism, which string rewriting avoids; it is the
  third milestone, after strings.
- The build host is wl-build12:/root/WolframPhysics-formal, which holds the Lean v4.36.0
  toolchain and a built Mathlib v4.36.0 copied from LeanLink's; builds run on its slot 0 under a
  timeout, a 12G memory scope and the slot's processors, never on the Mac.

## Roadmap

The order the Physics review proposes, after the first milestone (rewriting, string causal
graphs, the two definitions, systems A, B, A' and B', the causal set statement):

1. The positive theorem under reachable non-overlap, with orthogonality as its decidable
   condition, and the definition of fair infinite runs.
2. The unsoundness of the completion rule of Gorard, Namuduri and Arsiwalla, ZX I (arXiv
   2010.02752), equation 103: its two sides denote the states 00 and ++, which are not
   proportional. A small exact matrix computation.
3. Causal set geometry on locally finite partial orders: the Myrheim-Meyer dimension estimator
   and the Benincasa-Dowker discrete d'Alembertian and action.
4. Branchial graphs: the common-ancestry graph of a multiway slice and its combinatorics, with
   "branchial distance is the Fubini-Study angle" as a TypeTheoryHole.
5. Discrete Lorentz covariance as a TypeTheoryHole with its citations and the caveat above.

MathematicalPhysics (v0.3.1) has no overlap with any of these. Its Relativity, QuantumInformation
and ExperimentalPhysics notions are the ones to reuse when items 3 to 5 reach them, rather than
defining manifolds, quantum states or empirical tests again.
