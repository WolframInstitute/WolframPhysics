---
Template: Guide
Name: CellularAutomataAndSubstitutionSystems
Title: Cellular Automata and Substitution Systems
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/CellularAutomataAndSubstitutionSystems
Description: Cellular automaton rules and evolution, rule numbering, enumeration and classification, substitution systems and L-systems, tag and cyclic tag systems, the multiway and causal versions of these systems, the spatial systems beside cellular automata, constraint systems, lattice aggregation, block and lattice gases and rule arrays, and the encodings that turn them into hypergraph rewriting
Keywords: [cellular automaton, elementary cellular automaton, rule icon, rule number, rule space, rule enumeration, wolfram class, reversible cellular automaton, block cellular automaton, probabilistic cellular automaton, mobile automaton, substitution system, sequential substitution system, l-system, tag system, cyclic tag system, post tag system, multiway system, causal graph, aggregation system, growth, tiling, ruliology, encoding, hypergraph rewriting, constraint system, forced pattern, lattice aggregation, block gas, lattice gas, rule array, asynchronous cellular automaton, preimage, number-conserving rule, lag system]
RelatedGuides: [ComputationalSystems, Combinators, LambdaCalculus, TuringMachines, AutomataAndMachines, SystemsBasedOnNumbers, RuleSpace, EmulationAndUniversality, Visualization, GraphsAndNetworks, ProofSystems]
Links: ["[WolframInstitute/CellularAutomaton on GitHub](https://github.com/WolframInstitute/CellularAutomaton)", "[maxitg/PostTagSystem on GitHub](https://github.com/maxitg/PostTagSystem)", "[Obando/CAGenetics paclet](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/)", "[KlausSutner/Automata paclet](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/)"]
---

## Abstract

A cellular automaton updates every cell of an array at once from the colors in its neighborhood,
a substitution system replaces each element by a block, and a tag system deletes elements from
the front of a string and appends a block at the back: the rules of these families and the
evolutions they produce, drawn as rule icons and as arrays of colored cells; the numbering,
enumeration, sampling and classification that organize a whole family of rules; substitution
systems and the L-systems whose strings are read as turtle paths; tag and cyclic tag systems;
the multiway versions in which every applicable replacement is followed at once, and the causal
graphs of the replacement events; the spatial systems beside cellular automata, in which local
constraints force a pattern, clusters grow one allowed cell at a time, particles move and
collide on a lattice, or each cell follows the rule assigned to its own position; and the
encodings that carry any of these systems into hypergraph rewriting or into a finite-state
machine.

## Functions

### Cellular Automata

- `CellularAutomaton` (WL) the evolution of a cellular automaton with a given rule from an initial condition, in any number of dimensions
- `CenterArray` (WL) a single colored cell in a background of zeros, the standard initial condition of a one-dimensional automaton
- `RulePlot` (WL) a cellular automaton, substitution system or Turing machine rule and its evolution drawn as icons
- `ArrayPlot` (WL) the values of an array shown as a discrete array of squares, the picture of a cellular automaton evolution
- [`BlockCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/BlockCellularAutomaton/) (WFR) the evolution of a cellular automaton whose rule updates fixed blocks of cells that shift between steps
- [`ReversibleCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/ReversibleCellularAutomaton/) (WFR) the evolution of a reversible cellular automaton, each step determined by the two that precede it
- [`ProbabilisticCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/ProbabilisticCellularAutomaton/) (WFR) the evolution of a cellular automaton whose cases fire with given probabilities
- [`QuantumTensorAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/QuantumTensorAutomaton/) (WFR) a quantum cellular automaton evolving a collection of qubits under compositions of unitary operators
- [`MobileAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/MobileAutomaton/) (WFR) the evolution of an ordinary, block or generalized mobile automaton
- [`CellularAutomatonEvolution`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the whole spacetime evolution of a rule with given colors and radius, computed on a Rust-accelerated engine
- [`CellularAutomatonOutput`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the final state such a rule reaches from an initial condition
- [`CellularAutomatonPlot`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the evolution of a one-dimensional rule drawn as an array of colored cells

- `ArrayPlot3D` (WL), `MatrixPlot` (WL), `FindRepeat` (WL), `ShiftRegisterSequence` (WL), …

### Rule Numbers, Enumeration and Classification

- [`CellularAutomatonFromNumber`](https://resources.wolframcloud.com/FunctionRepository/resources/CellularAutomatonFromNumber/) (WFR) the explicit list of rules a cellular automaton number stands for
- [`CellularAutomatonNumber`](https://resources.wolframcloud.com/FunctionRepository/resources/CellularAutomatonNumber/) (WFR) the rule number of an explicitly given list of cellular automaton cases
- [`RandomCellularAutomatonRule`](https://resources.wolframcloud.com/FunctionRepository/resources/RandomCellularAutomatonRule/) (WFR) a rule sampled at random from a cellular automaton rule space
- [`EnumerateSubstitutionSystemRules`](https://resources.wolframcloud.com/FunctionRepository/resources/EnumerateSubstitutionSystemRules/) (WFR) the inequivalent string substitution rules with a given signature
- [`RandomSubstitutionSystemRule`](https://resources.wolframcloud.com/FunctionRepository/resources/RandomSubstitutionSystemRule/) (WFR) a random string substitution rule
- [`ComputationalSystemRules`](https://resources.wolframcloud.com/FunctionRepository/resources/ComputationalSystemRules/) (WFR) explicit sets of rules for a computational system of a given kind
- `FindTransientRepeat` (WL) the transient and the repeating part of a finite-state evolution
- [`CellularAutomatonClassify`](https://github.com/WolframInstitute/ProgramGames/blob/main/ProgramGames/Kernel/CellularAutomata.wl) (WolframInstitute/ProgramGames) the behavior class a cellular automaton rule falls into
- [`AutomatonParticleDetect`](https://resources.wolframcloud.com/FunctionRepository/resources/AutomatonParticleDetect/) (WFR) the periodic structures moving through the evolution of a one-dimensional cellular automaton
- [`CellularAutomatonRuleCount`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the number of distinct rules for a given number of colors and radius
- [`CellularAutomatonSearch`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) every rule of a space taking an initial condition to a target or to an exact active width
- [`CellularAutomatonTest`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) whether a rule carries an initial condition to a target state within a number of steps
- [`CellularAutomatonStateWidth`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the active width of a state, the extent of its nonzero cells
- [`CellularAutomatonOutputTable`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the output of every rule of a rule space from one initial condition
- [`CellularAutomatonActiveWidths`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the greatest and the final active width reached by each rule of a rule space
- [`CellularAutomatonBoundedWidthSearch`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the rules whose active region never exceeds a given width
- [`CellularAutomatonWidthRatioSearch`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) the rules whose output width is a given multiple of the input width
- [`CARuleIterator`](https://github.com/WolframInstitute/CellularAutomaton/blob/main/CellularAutomaton/Kernel/Functions.wl) (WolframInstitute/CellularAutomaton) a compiled iterator over the rule numbers consistent with fixed pattern constraints

- `Tuples` (WL), `Subsets` (WL), `Permutations` (WL), `IntegerDigits` (WL), `FromDigits` (WL), …

### Substitution Systems and L-Systems

- `SubstitutionSystem` (WL) the evolution of a string or list substitution system with a given rule from an initial condition
- `StringReplace` (WL) a string with every substring matching a rule replaced, one step of a string substitution system
- `StringReplaceList` (WL) every string one rewrite produces, one per occurrence of a rule
- `SequenceReplace` (WL) a matching subsequence of a list replaced by the result of a rule, one step of a list substitution system
- [`MultiStringReplace`](https://github.com/WolframInstitute/Multicomputation/tree/master/Multicomputation/Kernel) (Wolfram/Multicomputation) every way of applying a string rule at non-overlapping positions, as an association
- [`SequentialSubstitutionSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/SequentialSubstitutionSystem/) (WFR) the evolution of a sequential substitution system, one replacement made per step at the first place a rule applies
- [`PrioritizedSubstitutionSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/PrioritizedSubstitutionSystem/) (WFR) the evolution of a substitution system whose replacements are taken in a given priority order
- [`SymbolicSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/SymbolicSystem/) (WFR) the evolution of a symbolic system, rules applied to a symbolic expression rather than a string
- [`LSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/LSystem/) (WFR) the string an L-system produces, its characters read as turtle instructions
- `AnglePath` (WL) the path traced by a sequence of turns, the turtle reading of an L-system string
- [`StringRewritingNormalForms`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/StringRewritingNormalForms.html) (WolframInstitute/PureMath) the normal forms reachable from a string under a string rewriting system, the irreducible strings found by breadth-first search over the one-step relation
- [`StringRewritingCriticalPairs`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/StringRewritingCriticalPairs.html) (WolframInstitute/PureMath) the shortest words carrying two overlapping redexes, together with their two one-step reducts
- [`StringRewritingConfluentQ`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/StringRewritingConfluentQ.html) (WolframInstitute/PureMath) whether a string rewriting system is confluent, decided by sound criteria on its critical pairs

- `ThueMorse` (WL), `RudinShapiro` (WL), `Nest` (WL), `NestList` (WL), …

### Tag Systems

- [`TagSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystem/) (WFR) the evolution of a tag system, a fixed number of elements deleted from the front and a block appended at the back
- [`TagSystemEvolveList`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystemEvolveList/) (WFR) the successive states of a tag system evolution
- [`TagSystemRulePlot`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystemRulePlot/) (WFR) the rule icon of a tag system
- [`CyclicTagSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/CyclicTagSystem/) (WFR) the evolution of a cyclic tag system, whose rules are used in rotation
- [`CyclicTagSystemEvolveList`](https://resources.wolframcloud.com/FunctionRepository/resources/CyclicTagSystemEvolveList/) (WFR) the successive states of a cyclic tag system evolution
- [`PostTagSystem`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/PostTagSystem.m) (PostTagSystem) the evolution of Post's tag system from a state given as a head and a tape, as an evolution object
- [`PostTagSystemEvolution`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/PostTagSystemEvolution.m) (PostTagSystem) that evolution object, queried by property for what the run produced
- [`PostTagSystemFinalState`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/PostTagSystemFinalState.m) (PostTagSystem) the state reached within a bounded number of events, or the short state reached first
- [`GeneratePostTagSystemHistory`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/GeneratePostTagSystemHistory.m) (PostTagSystem) an association recording the evolution from an initial state, stopping at a bound or at a checkpoint state
- [`GenerateTagSystemHistory`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/GenerateTagSystemHistory.m) (PostTagSystem) the same history for a named tag system other than Post's

- [`ToPackedTagSystemState`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/packing.m) (PostTagSystem), [`FromPackedTagSystemState`](https://github.com/maxitg/PostTagSystem/blob/master/Kernel/packing.m) (PostTagSystem), …

### Constraint Systems and Lattice Aggregation

- [`ConstraintPatterns`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintPatterns.html) (WolframInstitute/Ruliology) every periodic pattern of a given size whose windows are all allowed by a constraint
- [`ConstraintForcedPattern`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintForcedPattern.html) (WolframInstitute/Ruliology) the repeating part of the one pattern a one-dimensional constraint forces
- [`ConstraintDeBruijnGraph`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintDeBruijnGraph.html) (WolframInstitute/Ruliology) the graph whose edges are the allowed blocks of a one-dimensional constraint
- [`ConstraintTemplates`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintTemplates.html) (WolframInstitute/Ruliology) the templates allowed by the two-dimensional constraint with a given number
- [`ConstraintLocalSearch`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintLocalSearch.html) (WolframInstitute/Ruliology) a search that changes one random cell at a time, keeping the changes that add no violations
- [`ConstraintViolations`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintViolations.html) (WolframInstitute/Ruliology) the cells of a pattern whose block or neighborhood is not allowed
- [`PatternAvoidingSequences`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/PatternAvoidingSequences.html) (WolframInstitute/Ruliology) the sequences at each length that never contain a forbidden pattern
- [`LatticeAggregation`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LatticeAggregation.html) (WolframInstitute/Ruliology) one cluster grown by random additions that a neighborhood rule allows, in any dimension
- [`LatticeAggregationStep`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LatticeAggregationStep.html) (WolframInstitute/Ruliology) every state reached by one allowed cell addition, on a lattice in any dimension
- [`LatticeAggregationPredecessors`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LatticeAggregationPredecessors.html) (WolframInstitute/Ruliology) every state that reaches a given state by one allowed cell addition
- [`EnumerateLatticeAggregations`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateLatticeAggregations.html) (WolframInstitute/Ruliology) the aggregation rules of a neighborhood, numbered as in A New Kind of Science or totalistic, listed or counted

- [`ConstraintEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ConstraintEquivalentRules.html) (WolframInstitute/Ruliology), [`RandomConstraint`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomConstraint.html) (WolframInstitute/Ruliology), [`RandomLatticeAggregation`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomLatticeAggregation.html) (WolframInstitute/Ruliology), [`MutateLatticeAggregation`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutateLatticeAggregation.html) (WolframInstitute/Ruliology), [`LatticeAggregationEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LatticeAggregationEquivalentRules.html) (WolframInstitute/Ruliology), [`AdaptiveLatticeAggregation`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptiveLatticeAggregation.html) (WolframInstitute/Ruliology), …

### Block Gases, Lattice Gases and Rule Arrays

- [`BlockGas`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/BlockGas.html) (WolframInstitute/Ruliology) the evolution of the two-dimensional block gas, with walls and obstacles
- [`BlockGasPaddleForce`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/BlockGasPaddleForce.html) (WolframInstitute/Ruliology) the net flow of particles across a line of a block gas at each step
- [`HexagonalLatticeGas`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/HexagonalLatticeGas.html) (WolframInstitute/Ruliology) the evolution of the hexagonal lattice-gas fluid, with solid and source sites
- [`HexagonalLatticeGasPlot`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/HexagonalLatticeGasPlot.html) (WolframInstitute/Ruliology) the particles of a lattice gas drawn as arrows, or the mean flow velocities over blocks
- [`HardSquareSimulation`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/HardSquareSimulation.html) (WolframInstitute/Ruliology) the exact collision events of nonrotating squares in a box, stopping at ambiguous contacts
- [`RuleArray`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArray.html) (WolframInstitute/Ruliology) an evolution in which each cell is updated by the rule assigned to its position and step
- [`RuleArrayPlot`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArrayPlot.html) (WolframInstitute/Ruliology) the array of rule choices beside the evolution it produces
- [`FindRuleArray`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/FindRuleArray.html) (WolframInstitute/Ruliology) the rule arrays over two rules that compute a given Boolean function
- [`AdaptRuleArray`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptRuleArray.html) (WolframInstitute/Ruliology) the arrays and losses accepted under random mutation or steepest descent
- [`RuleArrayLoss`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArrayLoss.html) (WolframInstitute/Ruliology) the distance of a rule array from a lifetime, final state or function target
- [`RuleArrayBackwardScores`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArrayBackwardScores.html) (WolframInstitute/Ruliology) signed scores, computed backward from the output, for which rule changes lower the loss
- [`RuleArrayLifetime`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArrayLifetime.html) (WolframInstitute/Ruliology) the step at which the pattern of a rule array dies out

- [`EnumerateRuleArrays`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateRuleArrays.html) (WolframInstitute/Ruliology), [`RandomRuleArray`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomRuleArray.html) (WolframInstitute/Ruliology), [`MutateRuleArray`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutateRuleArray.html) (WolframInstitute/Ruliology), [`RuleArrayChangeMap`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArrayChangeMap.html) (WolframInstitute/Ruliology), [`RuleArrayMutationGraph`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleArrayMutationGraph.html) (WolframInstitute/Ruliology), …

### Multiway and Causal Versions

- [`MultiwaySystem`](https://resources.wolframcloud.com/FunctionRepository/resources/MultiwaySystem/) (WFR) the multiway system of a string substitution or cellular automaton rule, every applicable replacement followed as its own branch
- `NestGraph` (WL) the graph of the states reached by iterating a step function, the multiway graph of any successor function
- [`SubstitutionSystemCausalGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/SubstitutionSystemCausalGraph/) (WFR) the causal graph of a string substitution system, its events the individual replacements
- [`ApplyCARules`](https://github.com/WolframInstitute/Multicomputation/blob/master/Multicomputation/Kernel/LinkedHypergraph.m) (Wolfram/Multicomputation) cellular automaton rules applied to the linked hypergraph encoding of a cell array, one event per updated cell, the step behind a cellular automaton `Multi`
- [`CAMulti`](https://github.com/WolframInstitute/Multicomputation/blob/master/Multicomputation/Kernel/LinkedHypergraph.m) (Wolfram/Multicomputation) a cellular automaton as a Multi object, its evolution followed as a multiway system

### Encoding One System as Another

- [`encodeCARule`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/encodeCA.wl) (wolframphysics.org), [`encodeCAState`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/encodeCA.wl) (wolframphysics.org) Wolfram model rules emulating an elementary cellular automaton with a given background, and a list of cell colors encoded as a hypergraph
- [`StringRuleToWMRule`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/StringToWMSet.wl) (wolframphysics.org), [`StringToWMSet`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/StringToWMSet.wl) (wolframphysics.org) string substitution rules converted to Wolfram model hypergraph rules, and a string encoded as a hypergraph with one hyperedge per character
- [`CATransducerGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/CATransducerGraph/) (WFR) a cellular automaton rule as an annotated state transition graph, the automaton read as a transducer

- [`caRules`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/encodeCA.wl) (wolframphysics.org), [`decodeCAEvolution`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/encodeCA.wl) (wolframphysics.org), [`caCausalGraph`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/CausalGraph-Foliation.wl) (wolframphysics.org), …

### WolframInstitute/Ruliology

- [WolframInstitute/Ruliology](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/guide/CellularAutomata.html) the systematic study of simple rules, with cellular automata, substitution systems, tag systems and mobile automata among its rule systems
- [`EnumerateCellularAutomata`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateCellularAutomata.html) the rules of a cellular automaton rule space in rule-number order, with their count
- [`RandomCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomCellularAutomaton.html) cellular automaton rules drawn uniformly from a rule space, with a reproducible seed
- [`MutateCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutateCellularAutomaton.html) a rule with selected outputs changed, or every rule with a given number of outputs changed
- [`CellularAutomatonEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonEquivalentRules.html) the rules equivalent under reflection, rotation and color exchange
- [`CellularAutomatonFromNumber`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonFromNumber.html) the neighborhood rules of a rule number in any numbered form, totalistic, outer totalistic, with offsets or of higher order, extending the Function Repository function of the same name
- [`CellularAutomatonLifetime`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonLifetime.html) the step at which an active region dies out
- [`CellularAutomatonPreimages`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonPreimages.html) the states or blocks that evolve to a given one
- [`CellularAutomatonReversibleQ`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonReversibleQ.html) whether a rule is reversible
- [`CellularAutomatonAdditiveQ`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonAdditiveQ.html) whether a rule is additive
- [`CellularAutomatonNumberConservingRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonNumberConservingRules.html) all number-conserving rules of given colors and range
- [`CellularAutomatonFiniteAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonFiniteAutomaton.html) the smallest finite automaton for the sequences possible after a number of steps
- [`CellularAutomatonDifferencePattern`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonDifferencePattern.html) the cells where two evolutions differ after a one-cell change
- [`Rule110Glider`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/Rule110Glider.html) the period, speed, width and phases of a named glider of rule 110, and the list of glider names
- [`Rule110Ether`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/Rule110Ether.html) cells of the ether, the periodic background of rule 110
- [`Rule110EtherFilter`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/Rule110EtherFilter.html) a rule 110 evolution with the ether removed, leaving the gliders
- [`Rule110InitialCondition`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/Rule110InitialCondition.html) a rule 110 row with named gliders placed in order on the ether
- [`FiniteCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/FiniteCellularAutomaton.html) an evolution within bounds of time and space, stopping when activity ends
- [`AsynchronousCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AsynchronousCellularAutomaton.html) an evolution whose cells update at random, each with a fixed probability or one per step
- [`ProbabilisticCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ProbabilisticCellularAutomaton.html) the pseudorandom evolution of a rule given by its probability table, an implementation separate from the Function Repository function of the same name
- [`EnumerateSubstitutionSystems`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateSubstitutionSystems.html) the substitution rules with given colors and block lengths or two-dimensional block shapes, listed or counted
- [`NeighborDependentSubstitutionSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/NeighborDependentSubstitutionSystem.html) a substitution system that replaces each element according to its neighbors
- [`SubstitutionMatrix`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/SubstitutionMatrix.html) the alphabet and the matrix counting the letters in each replacement block
- [`GeometricSubstitutionSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/GeometricSubstitutionSystem.html) polygons or points replaced at each step by affine or complex images of themselves, in any dimension, with a box dimension
- [`EnumerateTagSystems`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateTagSystems.html) the tag or cyclic tag systems with given sizes, listed in order or counted
- [`TagSystemToCyclicTagSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/TagSystemToCyclicTagSystem.html) the cyclic tag system that emulates a tag system of k symbols whose words depend on the first, 2k updates per step
- [`LagSystemEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LagSystemEvolution.html) the run of a lag system, which reads several symbols but deletes only the first
- [`MobileAutomatonRule`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MobileAutomatonRule.html) the rule table of a pair of color and displacement numbers
- [`EnumerateMobileAutomata`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateMobileAutomata.html) the numbered mobile automaton rules with a given number of colors, listed in order or counted
- [`MobileAutomatonCausalGraph`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MobileAutomatonCausalGraph.html) the causal network linking each update of a mobile automaton to the updates that last changed its cells
- [`TagSystemCausalGraph`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/TagSystemCausalGraph.html) which updates of a tag system depend on symbols produced by earlier updates, computed from the tag system and a starting word, where the program of the same name in the writings reads the graph off a list of states
- [`CellularAutomatonEventGraph`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonEventGraph.html) the dependencies of single-cell updates in a given schedule

### Wolfram Function Repository

- [`SubstitutionSystemPlot`](https://resources.wolframcloud.com/FunctionRepository/resources/SubstitutionSystemPlot/) the evolution of a one-dimensional neighbor-independent substitution system drawn as nested cells
- [`SubstitutionSystemRulePlot`](https://resources.wolframcloud.com/FunctionRepository/resources/SubstitutionSystemRulePlot/) the rule icon of a one-dimensional neighbor-independent substitution system
- [`SequentialSubstitutionSystemPlot`](https://resources.wolframcloud.com/FunctionRepository/resources/SequentialSubstitutionSystemPlot/) the evolution of a sequential substitution system drawn step by step
- [`LSystemPlot`](https://resources.wolframcloud.com/FunctionRepository/resources/LSystemPlot/) an L-system drawn as the path its turtle instructions trace
- [`TagSystemEvolve`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystemEvolve/) the final outcome of a tag system evolution
- [`SequentialCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/SequentialCellularAutomaton/) a cellular automaton whose cells are updated one at a time in a specified order
- [`MobileAutomatonPlot`](https://resources.wolframcloud.com/FunctionRepository/resources/MobileAutomatonPlot/) the evolution of a mobile automaton drawn with the active cell marked
- [`MobileAutomatonRulePlot`](https://resources.wolframcloud.com/FunctionRepository/resources/MobileAutomatonRulePlot/) the rule icon of a mobile automaton
- [`AggregationSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/AggregationSystem/) a two-dimensional array grown by adding cells at random wherever the neighborhood matches
- [`GenerateTiling`](https://resources.wolframcloud.com/FunctionRepository/resources/GenerateTiling/) a tiling pattern grown from a set of local template constraints
- [`ArrayRotations`](https://resources.wolframcloud.com/FunctionRepository/resources/ArrayRotations/) the rotations and reflections of an array, the symmetry orbit of a two-dimensional pattern
- [`ArrayCrop`](https://resources.wolframcloud.com/FunctionRepository/resources/ArrayCrop/) an array with its padding removed
- [`StringGlocalMultiwaySystem`](https://resources.wolframcloud.com/FunctionRepository/resources/StringGlocalMultiwaySystem/) a string substitution system evolved as a glocal multiway system, global events over the individual tokens of a local one
- [`ListGlocalMultiwaySystem`](https://resources.wolframcloud.com/FunctionRepository/resources/ListGlocalMultiwaySystem/) a list substitution system evolved as a glocal multiway system
- [`SubstitutionSystemCausalEvolution`](https://resources.wolframcloud.com/FunctionRepository/resources/SubstitutionSystemCausalEvolution/) the evolution of a substitution system together with its causal structure, under a forward, backward, first or random updating scheme
- [`SubstitutionSystemCausalPlot`](https://resources.wolframcloud.com/FunctionRepository/resources/SubstitutionSystemCausalPlot/) a plot of the causal features of a substitution system evolution
- [`StringTuples`](https://resources.wolframcloud.com/FunctionRepository/resources/StringTuples/) all tuples of characters from a string, enumerating the initial conditions of a string substitution system
- [`EnumerateRuleSignatures`](https://resources.wolframcloud.com/FunctionRepository/resources/EnumerateRuleSignatures/) the possible rule signatures for substitution systems and Wolfram models with a given number of elements

- [`FindMinimalTilings`](https://resources.wolframcloud.com/FunctionRepository/resources/FindMinimalTilings/), [`CanonicalTilingMask`](https://resources.wolframcloud.com/FunctionRepository/resources/CanonicalTilingMask/), [`TilingPatternPlot`](https://resources.wolframcloud.com/FunctionRepository/resources/TilingPatternPlot/), [`GenerateHexagonalWangTiling`](https://resources.wolframcloud.com/FunctionRepository/resources/GenerateHexagonalWangTiling/), [`AlgebraicSubstitutionTiling`](https://resources.wolframcloud.com/FunctionRepository/resources/AlgebraicSubstitutionTiling/), [`PeriodicPatternGenerator`](https://resources.wolframcloud.com/FunctionRepository/resources/PeriodicPatternGenerator/), [`DynamicCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/DynamicCellularAutomaton/), [`DynamicCASelector`](https://resources.wolframcloud.com/FunctionRepository/resources/DynamicCASelector/), [`RandomCA`](https://resources.wolframcloud.com/FunctionRepository/resources/RandomCA/), [`SequentialSubstitutionSystemRulePlot`](https://resources.wolframcloud.com/FunctionRepository/resources/SequentialSubstitutionSystemRulePlot/), [`TagSystemConvert`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystemConvert/), [`PerturbedCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/PerturbedCellularAutomaton/), [`AdaptiveCellularAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/AdaptiveCellularAutomaton/), [`IsingModelCA`](https://resources.wolframcloud.com/FunctionRepository/resources/IsingModelCA/), [`BusyBoxesAutomaton`](https://resources.wolframcloud.com/FunctionRepository/resources/BusyBoxesAutomaton/), [`MobileAutomatonNonlocal`](https://resources.wolframcloud.com/FunctionRepository/resources/MobileAutomatonNonlocal/), [`MultiwayAggregationSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/MultiwayAggregationSystem/), [`GenerateWangTiling`](https://resources.wolframcloud.com/FunctionRepository/resources/GenerateWangTiling/), …

### Writings

- [Post tag system program file](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the package accompanying the Post tag system bulletin, holding the functions below
- [`TSEvolveList`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the successive states of an n-tag system evolution under given replacement rules, the published [`TagSystemEvolveList`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystemEvolveList/) covers it
- [`TSGenerationEvolveList`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the states of the Post tag system by generations, one generation processing the whole current state
- [`FindPostTagFate`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) whether an initial condition halts, falls into a cycle or grows
- [`FindPostTagDetails`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the event count and the cycle details of a Post tag evolution
- [`PhaseStepBackwards`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) all predecessors of a state in phase form, the system run backwards
- [`TagSystemCausalGraph`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the causal graph of a tag system evolution, read off its list of states
- [`CTEvolve`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`CTEvolveList`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the final state and the successive states of a cyclic tag system
- [`CTHalting`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the halting time of a cyclic tag system, or infinity when it never halts
- [`GCSSEvolve`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl) the evolution of a generalized cyclic sequential substitution system

- [`TSStep`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`CTStep`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`TSQueueEvolve`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`TagLengthFunction`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`ToPhaseForm`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`FromPhaseForm`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`AllInits`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`EnumerateInits`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), [`DistinctInits`](https://www.wolframcloud.com/obj/sw-blog/PostTagSystem/Programs-01.wl), …

### Obando/CAGenetics

- [Obando/CAGenetics](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/) a paclet that treats the cases of a cellular automaton rule as genes, for classifying rules and transforming them into one another
- [`GetWolframClass`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/GetWolframClass.html) the Wolfram class of an elementary cellular automaton rule
- [`ComputeWolframClass`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/ComputeWolframClass.html) the Wolfram class computed for a rule with given colors, radius and initial condition
- [`ComputeEntropy`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/ComputeEntropy.html) the entropy of the evolution of a rule from a given initial condition
- [`EquivalentClass`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/EquivalentClass.html) the rules equivalent to a given one in the rule space with given colors and radius
- [`CanonicalRule`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/CanonicalRule.html) the canonical representative of a rule
- [`ReflectRule`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/ReflectRule.html) the rule obtained by reflecting a rule left to right
- [`NegateRule`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/NegateRule.html) the rule obtained by exchanging the colors of a rule
- [`InverseRule`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/InverseRule.html) the inverse rule for a given number of colors and radius
- [`CAPlot`](https://resources.wolframcloud.com/PacletRepository/resources/Obando/CAGenetics/ref/CAPlot.html) the evolution of a rule drawn for given colors, radius and initial condition

### KlausSutner/Automata

- [KlausSutner/Automata](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/) an automata theory paclet whose cellular automaton functions treat a rule as a map on configurations
- [`CA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/CA.html) a cellular automaton of a given width, alphabet size and rule number
- [`ECA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/ECA.html) the elementary cellular automaton with a given rule number
- [`OrbitCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/OrbitCA.html) the orbit of a configuration under a cellular automaton for a number of steps
- [`GlobalMapCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/GlobalMapCA.html) the global map of a cellular automaton, assigned to a symbol ready to iterate on a configuration
- [`LocalMapCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/LocalMapCA.html) the local map of a cellular automaton, assigned to a symbol
- [`ConvertToCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/ConvertToCA.html) the cellular automaton defined by a local map on a given width and alphabet
- [`ClassifyCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/ClassifyCA.html) whether a cellular automaton is surjective, open or injective
- [`BalancedQCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/BalancedQCA.html) whether a cellular automaton is balanced
- [`InverseCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/InverseCA.html) the inverse of a reversible cellular automaton

- [`ComposeCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/ComposeCA.html), [`RuleCA`](https://resources.wolframcloud.com/PacletRepository/resources/KlausSutner/Automata/ref/RuleCA.html), …

### Wolfram Community

- [Unraveling Complexity: A Deep Dive into Multi-Way Tag Systems](https://community.wolfram.com/t/22199) Post's tag system explored as a multiway system
- [Growth and evolution of multi-way tag systems](https://community.wolfram.com/t/24289) a space of multiway tag systems enumerated and searched for the ones of intermediate growth
- [Confluence in multiway cellular automata](https://community.wolfram.com/t/18457) cellular automata evolved as multiway systems and tested for confluence
- [Study backtracking in cellular automata as a multiway system](https://community.wolfram.com/t/18439) the predecessors of a cellular automaton state explored as a multiway system
- [Non-possible blocks of a cellular automaton](https://community.wolfram.com/t/24224) the blocks a cellular automaton can never produce, characterized as a regular language
- [Exploration and characterization of mobile automata](https://community.wolfram.com/t/22416) mobile automata characterized through the graphs their head motion traces
- [Reversibility in mobile automata](https://community.wolfram.com/t/24236) a characterization of which mobile automata are reversible
- [Mobile automata with non-local rules](https://community.wolfram.com/t/24263) mobile automata whose active cell jumps to a distant position
- [Aggregation Systems: A stochastic approach to CA](https://community.wolfram.com/t/14354) aggregation systems run as cellular automata with a random component in a totalistic rule
- [Efficient discovery of halting paths in aggregation system multiway graphs](https://community.wolfram.com/t/22401) halting paths found in the multiway graph of a totalistic aggregation system
- [Multiway circular-string rewrite systems](https://community.wolfram.com/t/16379) string rewriting on circular strings, evolved as multiway systems in search of oscillating behavior and of a causal edge flux standing for energy
- [Exploring statistical mechanics in string substitution systems](https://community.wolfram.com/t/16368) the correspondence between statistical mechanics and multiway string substitution systems
- [Multi-way tag systems in coordinatized rulial space](https://community.wolfram.com/t/20348) tag systems of a rule space run together and placed in rulial coordinates
- [Compiling from a Turing machine to a cyclic tag system](https://community.wolfram.com/t/24633) a Turing machine compiled step by step into a cyclic tag system
- [Quantum teleportation in string substitution systems](https://community.wolfram.com/t/16348) quantum teleportation modeled in the multiway system of a string substitution system
- [The Ruliology of Network Mobile Automata](https://community.wolfram.com/t/22389) the rule space of network mobile automata enumerated in canonical form and surveyed by behavior

- [On chaos in aggregation systems](https://community.wolfram.com/t/24279), [Building blocks' aggregation systems](https://community.wolfram.com/t/24222), [Analyzing terminating behaviors of triangular aggregations using multiway systems](https://community.wolfram.com/t/25745), [Multi-way tag systems with symbolic rewriting, voxel transitions, and non-deterministic state graphs](https://community.wolfram.com/t/25373), [Analysis of multiway sequential cellular automata: class evolution and quad flex case](https://community.wolfram.com/t/25067), [Cyclic string substitution and multiway systems](https://community.wolfram.com/t/16412), [Multi-way Tiling Systems](https://community.wolfram.com/t/18427), [Multiway sandpile models with applications to LCFTs](https://community.wolfram.com/t/20387), [On the density and multiway spectral theory of aggregation systems](https://community.wolfram.com/t/25762), [Exploring neighbor dependent substitution systems using cluster size entropy and MSD](https://community.wolfram.com/t/22388), …
