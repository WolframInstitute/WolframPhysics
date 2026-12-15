---
Template: Guide
Name: ComputationalSystems
Title: Computational Systems and Ruliology
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/ComputationalSystems
Description: Combinators and their reduction, lambda calculus and expression evaluation, Turing machines, cellular automata, substitution and tag systems, the finite automata, register machines, Petri nets and network systems beside them, systems based on numbers, the rule spaces of every system and the measurement of their behavior, and emulation and universality
Keywords: [computational system, combinator, combinatory logic, lambda calculus, beta reduction, turing machine, cellular automaton, substitution system, tag system, finite automaton, register machine, Petri net, network system, ruliology, rule space, rule enumeration, behavior classification, systems based on numbers, arithmetic system, iterated map, nested recurrence, FRACTRAN, emulation, compiler, universality]
RelatedGuides: [WolframPhysics, Combinators, LambdaCalculus, TuringMachines, CellularAutomataAndSubstitutionSystems, AutomataAndMachines, SystemsBasedOnNumbers, RuleSpace, EmulationAndUniversality, HypergraphRewriting, RulialSpace]
Links: ["[The Wolfram Physics Project](https://www.wolframphysics.org/)", "[The Ruliology paclet](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/guide/Ruliology.html)", "[A New Kind of Science](https://www.wolframscience.com/nks/)"]
---

## Abstract

Simple computational systems produce the same range of behavior hypergraph rewriting does, and are studied with the same constructions: combinator expressions and their reduction to normal form; lambda terms, beta reduction and the causal graph of an expression evaluation; Turing machines, their rules and busy beaver searches; cellular automata, substitution and tag systems, and the spatial systems beside them; the finite automata, register machines, Petri nets and network systems; and the systems based on numbers. Ruliology studies all of them the same way: it runs every rule of a rule space, measures and classifies what each one does, and compiles one system into another to show which can emulate which. Each area has its own guide.

## Functions

### [Combinators](paclet:WolframInstitute/WolframPhysics/guide/Combinators)

- `CombinatorS` (WL), `CombinatorK` (WL) the Schönfinkel basic combinators, the basis in which every combinator expression can be written
- [`CombinatorStep`](https://resources.wolframcloud.com/FunctionRepository/resources/CombinatorStep/) (WFR) one update of a combinator expression under a given evaluation scheme, a single reduction step
- [`CombinatorEvolve`](https://resources.wolframcloud.com/FunctionRepository/resources/CombinatorEvolve/) (WFR) the evolution of a combinator expression for a number of steps under given rules and an evaluation scheme
- [`MultiwayCombinator`](https://resources.wolframcloud.com/FunctionRepository/resources/MultiwayCombinator/) (WFR) the states graph of a combinator expression under every choice of redex, the evaluation orders of the expression as branches
- [`LambdaTermToCombinator`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LambdaTermToCombinator.html) (WolframInstitute/Ruliology) a lambda term compiled to a combinator term in a chosen basis by bracket abstraction

### [Lambda Calculus](paclet:WolframInstitute/WolframPhysics/guide/LambdaCalculus)

- `Function` (WL) an anonymous function of named parameters or numbered slots, the lambda abstraction the language itself provides
- [`LambdaTerm`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LambdaTerm.html) (WolframInstitute/Ruliology) a lambda term as an object, with its beta reductions, normal form and diagrams
- [`BetaReduce`](https://resources.wolframcloud.com/PacletRepository/resources/Wolfram/Lambda/ref/BetaReduce.html) (Wolfram/Lambda) iterated beta reduction of every reducible subexpression of a lambda term
- [`TraceCausalGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/TraceCausalGraph/) (WFR) the causal graph of an expression evaluation, built from its evaluation trace, with the evaluation path and its events graph as further properties
- [`LambdaDiagram`](https://resources.wolframcloud.com/PacletRepository/resources/Wolfram/Lambda/ref/LambdaDiagram.html) (Wolfram/Lambda) a lambda term drawn as Tromp's lambda diagram

### [Turing Machines](paclet:WolframInstitute/WolframPhysics/guide/TuringMachines)

- `TuringMachine` (WL) the evolution of a Turing machine with a given rule from an initial condition for a number of steps
- `RulePlot` (WL) the rule of a Turing machine and its evolution drawn as icons
- [`MultiwayTuringMachine`](https://resources.wolframcloud.com/FunctionRepository/resources/MultiwayTuringMachine/) (WFR) a Turing machine with several rules for one state and color, every choice followed as a branch of the evolution
- [`TuringMachineCausalGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/TuringMachineCausalGraph/) (WFR) the causal graph of the updating events of a Turing machine evolution
- [`TuringMachineFromNumber`](https://resources.wolframcloud.com/FunctionRepository/resources/TuringMachineFromNumber/) (WFR), [`TuringMachineToNumber`](https://resources.wolframcloud.com/FunctionRepository/resources/TuringMachineToNumber/) (WFR) the explicit rules of a numbered Turing machine, and the number of an explicit list of rules

### [Cellular Automata and Substitution Systems](paclet:WolframInstitute/WolframPhysics/guide/CellularAutomataAndSubstitutionSystems)

- `CellularAutomaton` (WL) the evolution of a cellular automaton with a given rule from an initial condition, in any number of dimensions
- [`CellularAutomatonFromNumber`](https://resources.wolframcloud.com/FunctionRepository/resources/CellularAutomatonFromNumber/) (WFR) the explicit list of rules a cellular automaton number stands for
- `SubstitutionSystem` (WL) the evolution of a string or list substitution system with a given rule from an initial condition
- [`TagSystem`](https://resources.wolframcloud.com/FunctionRepository/resources/TagSystem/) (WFR) the evolution of a tag system, a fixed number of elements deleted from the front and a block appended at the back
- [`SubstitutionSystemCausalGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/SubstitutionSystemCausalGraph/) (WFR) the causal graph of a string substitution system, its events the individual replacements

### [Automata and Other Machines](paclet:WolframInstitute/WolframPhysics/guide/AutomataAndMachines)

- [`FiniteAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/FiniteAutomaton.html) (WolframInstitute/PureMath) a finite automaton as a first-class object
- [`EpsilonMachine`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/EpsilonMachine.html) (WolframInstitute/PureMath) the minimal unifilar predictor of a stationary process, its causal states and transitions
- [`MultiwayRegisterMachine`](https://resources.wolframcloud.com/FunctionRepository/resources/MultiwayRegisterMachine/) (WFR) a nondeterministic register machine evolved as a multiway system
- [`MakePetriNet`](https://resources.wolframcloud.com/FunctionRepository/resources/MakePetriNet/) (WFR) an abstract representation of a Petri net configuration, its places, transitions and tokens
- [`NetworkSystemRule`](https://resources.wolframcloud.com/PacletRepository/resources/WolframInstitute/NetworkSystem/ref/NetworkSystemRule.html) (WolframInstitute/NetworkSystem) the rule of a network system, numbered by index over the transformations up to a given distance

### [Systems Based on Numbers](paclet:WolframInstitute/WolframPhysics/guide/SystemsBasedOnNumbers)

- `NestList` (WL) the successive values of a number under a map applied again and again, the run of an arithmetic system or an iterated map
- [`NumberSystemEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/NumberSystemEvolution.html) (WolframInstitute/Ruliology) the successive values or digits of a number under the 3/2 rule, reversal addition, an arithmetic system or any function
- [`NestedRecurrenceTable`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/NestedRecurrenceTable.html) (WolframInstitute/Ruliology) the values of a recurrence whose arguments contain earlier values
- [`FractranEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/FractranEvolution.html) (WolframInstitute/Ruliology) the run of a FRACTRAN program, one integer multiplied by the first fraction that keeps it whole
- [`PrimitiveRecursiveFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/PrimitiveRecursiveFunction.html) (WolframInstitute/Ruliology) a function built from zero, successor, projection, composition and recursion

### [Rule Space](paclet:WolframInstitute/WolframPhysics/guide/RuleSpace)

- [`EnumerateCellularAutomata`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateCellularAutomata.html) (WolframInstitute/Ruliology) the rules of a cellular automaton rule space in rule-number order, with their count
- [`EnumerateWolframModelRules`](https://resources.wolframcloud.com/FunctionRepository/resources/EnumerateWolframModelRules/) (WFR) the canonical Wolfram model rules with a given signature
- [`RandomTuringMachine`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomTuringMachine.html) (WolframInstitute/Ruliology) numbered Turing machines drawn uniformly from those with given states, colors and head moves
- [`CellularAutomatonEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CellularAutomatonEquivalentRules.html) (WolframInstitute/Ruliology) the rules equivalent to a rule under reflection, rotation and color exchange
- [`LifetimeSurvey`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/LifetimeSurvey.html) (WolframInstitute/Ruliology) the steps until many rules or initial states reach a fixed point or a cycle, a rule space measured in one pass
- [`AdaptiveEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptiveEvolution.html) (WolframInstitute/Ruliology) an adaptive search over rules of any form, from a mutation function and a fitness function

### [Emulation and Universality](paclet:WolframInstitute/WolframPhysics/guide/EmulationAndUniversality)

- [`RuleSystemCompilerGraph`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleSystemCompilerGraph.html) (WolframInstitute/Ruliology) the graph of the rule systems that compile into one another, one edge per compiler
- [`RuleSystemCompilerChain`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RuleSystemCompilerChain.html) (WolframInstitute/Ruliology) compilers composed into one, with the maps between their states
- [`UniversalCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/UniversalCellularAutomaton.html) (WolframInstitute/Ruliology) any one-dimensional rule encoded in one universal cellular automaton of 19 colors
- [`TuringMachineToTagSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/TuringMachineToTagSystem.html) (WolframInstitute/Ruliology) a tag system that emulates a binary Turing machine, the first link of the chain to rule 110
- [`CyclicTagSystemToCellularAutomaton`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CyclicTagSystemToCellularAutomaton.html) (WolframInstitute/Ruliology) rule 110, or rule 54, and the ring of cells that run a cyclic tag system for a given number of steps
