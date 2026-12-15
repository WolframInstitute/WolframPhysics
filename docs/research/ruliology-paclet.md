# The Ruliology paclet, and the PureMath entries it and TypeTheory replace

Survey of WolframInstitute/Ruliology for the guide tree, 2026-12-15, with the replacement of
the PureMath lambda-calculus, combinator and proof-theory entries that no longer exist.

## Summary

- Source: Ruliology main at 17a5f6f7 (0.32.0, released 2026-12-15), 399 public symbols in 16
  areas, with 399 reference pages, one for each exported symbol (the folder also holds eight
  .gitkeep placeholders and two pictures of rule sets). Reference pages are at
  `https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/<Symbol>.html`,
  guides at `.../Documentation/guide/<Guide>.html`; both serve anonymously.
- 285 distinct Ruliology symbols are now indexed, in 353 entries across 17 guides. Before
  this pass none were.
- The guide tree gained two leaves, `SystemsBasedOnNumbers` and `EmulationAndUniversality`;
  `RuleSpace` moved from the HypergraphRewriting area to ComputationalSystems and widened to
  the rule spaces of every system; the ComputationalSystems hub is now titled
  "Computational Systems and Ruliology", its `Name` unchanged.
- 42 links to PureMath reference pages were dead: the lambda-calculus, combinator and
  proof-theory symbols PureMath dropped when TypeTheory became an optional library. Each was
  replaced by a living equivalent from Ruliology or TypeTheory where one exists, and dropped
  otherwise.
- The `"CausalInvariantQ"` property of Wolfram/Multicomputation's `MultiwaySystem` tests
  confluence, not causal invariance; the guide now says so. Piskunov's bulletin on the
  difference is indexed on the causal-graph and multiway pages.
- The wolframphysics.org bulletins (`https://bulletins.wolframphysics.org/`) are an unsurveyed
  source: the index carries the one bulletin above and none of the rest.

## Method

1. The Ruliology session, working read-only on Ruliology main, sent two lists: a page-by-page
   assignment of its exports to the guide tree with a one-line description each, and a
   follow-up with the systems based on numbers, the emulation set, the spatial, network and
   measurement sections, the entries that move under the new layout, and the provenance of
   its ZX functions. Both were adopted as sent, with the corrections below.
2. Every Ruliology name written into a guide was checked against the reference-page tree of
   origin/main (`git ls-tree origin/main -- docs/en/ReferencePages/Symbols` in a Ruliology
   checkout); a name not in that tree could not be written, so the closing lists of each
   family (Enumerate, Random, Mutate, EquivalentRules, Canonical, Adaptive, and the compilers
   named `<System>To<System>`) were drawn from the tree rather than typed.
3. Descriptions not in the lists were taken from the Usage section of the reference page on
   origin/main (`git show origin/main:<page>`).
4. Every PureMath reference link in the guides (374 distinct URLs) was fetched with curl
   following redirects; 39 answered 404. The three links whose name starts with `$`
   (written `%24` in the URL) were missed by the first pattern and fetched separately: all
   three answered 404 too.
5. The TypeTheory reference-page pattern was fetched for 13 symbols (200 each) and for a
   name that does not exist (404), so the pattern distinguishes a page from a missing one.
6. The link gate, `tools/dev/doc_links_check.py`, ran over the whole tree after the edits.

## Where the Ruliology entries went

A page with eight or more entries carries a `### WolframInstitute/Ruliology` section with
untagged bullets; a page with fewer carries tagged bullets in its thematic sections.

| Page | Entries | Form |
| --- | --- | --- |
| ComputationalSystems (hub) | 16 | tagged bullets under the three new child headings, and one each under Combinators and Lambda Calculus |
| CellularAutomataAndSubstitutionSystems | 65 | a Ruliology section of 31, the four rule 110 functions among them, and two thematic sections of spatial systems: constraint systems and lattice aggregation; block gases, lattice gases and rule arrays |
| TuringMachines | 13 | Ruliology section |
| AutomataAndMachines | 18 | Ruliology section |
| Combinators | 18 | Ruliology section, and `LambdaTerm` and `LambdaTermToCombinator` tagged in the thematic sections |
| LambdaCalculus | 7 | tagged: `LambdaTerm`, `LambdaTermMutations`, `AdaptiveLambdaTerm`, `LambdaTermToCombinator`, `LambdaTermToInteractionNet`, `LambdaTermToConcatenativeCombinator`, `LambdaTermToPiProcess` |
| SystemsBasedOnNumbers (new) | 30 | three thematic sections with built-ins and the runs, and a Ruliology section of the rule spaces |
| RuleSpace (moved) | 66 | rule-space core tagged in the thematic sections, a new thematic section Measuring and Classifying Behavior, and a Ruliology section with the family lists |
| EmulationAndUniversality (new) | 52 | thematic sections for the compiler map, the universal systems and the rule 110 chain (with `Rule110Glider` and `Rule110InitialCondition`), and a Ruliology section of the other compilers |
| GraphsAndNetworks | 26 | a thematic section Network Dynamics, and a Ruliology section |
| MultiwaySystems | 11 | Ruliology section |
| RulialSpace | 2 | tagged: `RuleSystemCompilerGraph` and `RuleSystemCompilerChain`, its link to the computational side |
| ProofSystems | 6 | tagged: `RuleProof`, `RuleProofQ`, `RuleProofVerify`, `ProofStepGraph`, `TheoremDependencyGraph`, `FindEntailmentProof` |
| AxiomSystemsAndEntailment | 9 | Ruliology section |
| StringDiagrams | 8 | Ruliology section |
| Visualization | 5 | tagged |
| WolframPhysics (root) | 1 | `EnumerateCellularAutomata` under the retitled hub heading |

Moves the Ruliology session proposed and the pages now follow: encodings into another family
of systems sit on EmulationAndUniversality, and a system page keeps only the encodings
within its own family (`TagSystemToCyclicTagSystem`, `TuringMachineToTwoColorTuringMachine`,
`RegisterMachineToTwoRegisters`, `ShiftRegisterToFiniteStateMachine`,
`LambdaTermToCombinator`, `LambdaTermToConcatenativeCombinator`); `FractranEvolution` sits on
SystemsBasedOnNumbers; `NetworkSubstitutionSystem` and `BooleanNetworkAutomaton` on
GraphsAndNetworks. One departure: the lambda page carries all seven lambda entries, the two
that compile a term into interaction nets and the pi calculus included, because they are
reductions of a lambda term; both are listed on EmulationAndUniversality as well.

## Names shared with another source

Each description says how the two relate, without a parenthesis.

| Name | Other source | How the guide describes the Ruliology function |
| --- | --- | --- |
| `CellularAutomatonFromNumber` | WFR | extends the Function Repository function to totalistic, outer totalistic, offset and higher-order rule numbers |
| `ProbabilisticCellularAutomaton` | WFR | a separate implementation under the same name, taking a probability table |
| `TagSystemCausalGraph` | the PostTagSystem programs among the writings | computed from the tag system and a starting word, where the program reads the graph off a list of states |
| `BranchialGraph` | Wolfram/Multicomputation | a separate function with the same name, read from a multiway graph |
| `CellularAutomatonPlot` | WolframInstitute/CellularAutomaton | a separate function under the same name |
| `FiniteModelQ` | WolframInstitute/PureMath | tests one finite operator against equations, where PureMath's asks whether a theory has a model |
| `LambdaTerm` | WolframInstitute/PureMath, until 2026-11-14 | now the only `LambdaTerm`: PureMath's page is gone |

`PiChoice` (also in WolframInstitute/PiMachine) and `SequentialCellularAutomaton` (also on the
Function Repository) share a name too, but neither is placed on a guide page, so the index
shows no collision.

## ZX: two implementations

Ruliology's ZX functions are its own, in pure Wolfram Language (Ruliology's
`Kernel/HypergraphRewriting/ZX*.wl`); they load neither QuantumFramework nor
DiagrammaticComputation. A diagram is an association of nodes, inputs and outputs, a spider
`{{"Z" | "X", phase}, legs}`, a Hadamard box `{"H", {leg1, leg2}}`, and a wire an id that occurs
twice. `ZXDiagramRewrite`, `ZXDiagramRewriteList` and `ZXDiagramSimplify` implement the rules,
the graph-like form and Clifford simplification after Duncan, Kissinger, Perdrix and van de
Wetering (arXiv 1902.03178); `ZXDiagramMatrix` contracts the tensors itself; `MultiwayEvolution`
takes `{"ZXCalculus", rules}`. `QuantumCircuitToZXDiagram` reads gates in QuantumFramework's
notation without calling it. QuantumFramework's `ZXTensorNetwork`, `ZXExpression` and
`ZXTensorNetworkQuantumCircuit` export QASM and simplify through PyZX in Python. The
StringDiagrams page describes the two as separate systems.

## Function Repository functions Ruliology uses

- Ruliology 0.10.0 (Brian Mboya, 2026-10-13) removed five functions in favor of Function
  Repository ones: `CellularAutomatonRuleTable` for `CellularAutomatonFromNumber`,
  `CellularAutomatonRuleNumber` for `CellularAutomatonNumber`, `GeneralizedMobileAutomaton` for
  `MobileAutomaton`, `TuringMachineRule` for `TuringMachineFromNumber`, `TuringMachineRuleNumber`
  for `TuringMachineToNumber`. All five were already indexed. `MobileAutomaton` was described as
  "a single active cell moving along the line"; it also runs block and generalized mobile
  automata, which is why it replaced `GeneralizedMobileAutomaton`, so the description is now
  "the evolution of an ordinary, block or generalized mobile automaton".
- Ruliology added its own `CellularAutomatonFromNumber` again on 2026-11-25, as an extension.
- The kernel calls ten Function Repository functions: `TuringMachineFromNumber`,
  `TagSystemEvolveList`, `PerturbedCellularAutomaton`, `MultiReplace`, `HypergraphToGraph`,
  `CombinatorStep`, `CombinatorMatches`, `CombinatorEvolutionPlot`, `BranchialHypergraph`,
  `BlockCellularAutomaton`. All ten are indexed.
- Not compared: the 226 Function Repository functions Ruliology's guides link as related tools.

## What Ruliology does not have

No Ruliology function assigns Wolfram's four classes of behavior; two tutorials discuss them
in prose. The RuleSpace page's Measuring and Classifying Behavior section therefore takes the
class from `ComputeWolframClass` (Obando/CAGenetics) and the ProgramGames classifiers, and
from Ruliology the measurements: lifetimes, transients, attractors, block entropy,
Lempel-Ziv phrases, persistent structures, conserved quantities, Langton's lambda, the
monotone-automaton class and density classification.

## PureMath entries replaced

PureMath commit eb5a009e1 ("TypeTheory as an optional library", 2026-11-14) removed 79
exported symbols: the FormalProof family and the type theory, homotopy type theory and proof
theory fields, with their reference pages. TypeTheory (WolframInstitute/TypeTheory, a proof
engine for the Calculus of Inductive Constructions) is where that work continues. The 42 dead
links in the guides:

`BetaNormalForm`, `BetaNormalFormQ`, `BracketAbstraction`, `ChurchMult`, `ChurchPlus`,
`ChurchSucc`, `Combinator`, `CombinatorNormalForm`, `CombinatorReduce`, `CurryHoward`,
`CutEliminate`, `CutFreeQ`, `FromCombinator`, `InferenceRule`, `InferType`, `Judgment`,
`LambdaAbstraction`, `LambdaAlphaEquivalentQ`, `LambdaApply`, `LambdaBoundVariables`,
`LambdaCombinatorY`, `LambdaTerm`, `LambdaTermQ`, `LambdaVariable`, `NaturalDeductionProof`,
`ProofCheckQ`, `ProofTree`, `ProofTreeQ`, `PropositionToType`, `SequentProof`, `SequentProofQ`,
`SequentRule`, `SimpleType`, `SubstituteLambdaTerm`, `ToCombinator`, `TypeArrow`, `TypeCheckQ`,
`TypeContext`, `WellTypedQ`, `$NaturalDeductionRules`, `$ReductionLimit`,
`$SequentCalculusRules`.

| Dead PureMath entry | Replaced by | Where |
| --- | --- | --- |
| `LambdaTerm` | `LambdaTerm` (Ruliology), a lambda term object with its reductions, normal form, diagrams and Lean proofs | LambdaCalculus, Combinators, the ComputationalSystems hub |
| `BracketAbstraction`, `ToCombinator` | `LambdaTermToCombinator` (Ruliology), bracket abstraction into a chosen basis | Combinators, LambdaCalculus, the hub |
| `CombinatorReduce` | `CombinatorStep` (WFR), one update under a traversal scheme | Combinators, the hub |
| `BetaNormalForm`, `CurryHoward`, `PropositionToType`, `InferType`, `SimpleType`, `TypeCheckQ`, `WellTypedQ` | TypeTheory's `TypeTheoryTerm`, `TypeTheoryType`, `TypeTheoryCheck`, `NormalForm`, `WeakHeadNormalForm`, `DefinitionallyEqualQ`: typed terms whose type is the proposition they prove | a new section of LambdaCalculus, Typed Lambda Terms and Curry-Howard |
| `ProofTree`, `NaturalDeductionProof`, `ProofCheckQ` | `TypeTheoryProofTree`, the natural-deduction derivation of a propositional proof; `TypeTheoryProof`, `TypeTheoryTactic`, `TypeTheoryCheck`, `TypeTheoryTheorem`, `TypeTheoryAxiomClosure` | the rebuilt ProofSystems section Natural Deduction, Type Theory and Curry-Howard, and the Metamathematics hub |
| proof graphs | `ProofStepGraph`, `TheoremDependencyGraph`, `FindEntailmentProof`, `RuleProof`, `RuleProofVerify` (Ruliology); `TypeTheoryDetermine` (TypeTheory) | ProofSystems |
| everything else | nothing: no living function computes a sequent-calculus derivation, a cut elimination, Church arithmetic as PureMath terms, or alpha equivalence of PureMath terms | dropped |

`Sequent` itself survives in PureMath (its page answers 200) and stays, tagged, in the rebuilt
ProofSystems section. The PureMath per-source sections of LambdaCalculus and ProofSystems held
nothing else alive, so both sections are gone.

## Causal invariance and confluence

- Piskunov's bulletin "Confluence and Causal Invariance"
  (`https://bulletins.wolframphysics.org/2020/11/confluence-and-causal-invariance/`) shows that
  causal invariance and confluence are distinct and that neither implies the other. It notes
  that the 2020 `MultiwaySystem` property `"CausalInvariantQ"` checked confluence despite its
  name. Indexed on CausalGraphs and on the confluence section of MultiwaySystems.
- Wolfram/Multicomputation's `MultiwaySystem` keeps that behavior. Its repository note
  `docs/MultiwaySystemRF.md` (origin/master at 66199a1) lists `"CausalInvariantQ"` as "Confluence check via
  branch pair resolution", and the kernel (`Multicomputation/Kernel/Multi/MultiwaySystemRF.m`)
  returns whether every branch pair unresolved at step ceiling(n/2) is resolved by step n. The
  published reference page does not mention the property. The CausalGraphs entry now
  describes it by what it computes.
- The Function Repository's `CausalInvariantQ` and `TotalCausalInvariantQ` are described by
  their own documentation, as causal invariance (isomorphic causal graphs on every branch),
  and nowhere as a confluence test.

## Review by the Ruliology session, 2026-12-15

The Ruliology session checked all 351 entries of the first pass against the Usage of each
reference page at Ruliology 17a5f6f7, read-only. Its corrections, all applied:

- The export count is 399, not 395: the four `Rule110` functions were missed by a symbol
  pattern that skipped names with digits. They are now on CellularAutomataAndSubstitutionSystems,
  and two of them on EmulationAndUniversality.
- Nine descriptions said less or other than the Usage: `FractranEvolution` (the vector
  addition system is the multiway reading, from `MultiwayEvolution`),
  `CyclicTagSystemToCellularAutomaton` (it returns the automaton, rule 110 or with
  `Method -> "Rule54"` rule 54, with the ring of cells), `CellularAutomatonToTuringMachine`
  (even elementary rules only), `TuringMachineAntRule` (a generalized Langton's ant first, a
  turmite table third), `ProofStepGraph` (TypeTheory proofs only), `TheoremDependencyGraph` (a TypeTheory environment,
  or any association of theorems to the theorems they use),
  `RuleProof` and `RuleProofVerify` (Lean proofs, checked through LeanLink),
  `FindEntailmentProof`, `LambdaTerm` (untyped, de Bruijn) and `LambdaTermToCombinator`.
- `UniversalCellularAutomaton`, `CellularAutomatonMutationGraph` and
  `CellularAutomatonEquivalentRules` left RulialSpace: the first is one rule emulating others,
  not a multiway system over rules, and the other two are rule-space tools already on
  RuleSpace. A duplicate tagged `ZXDiagramRewrite` left the thematic ZX section of
  StringDiagrams, where the Ruliology section already lists it.

