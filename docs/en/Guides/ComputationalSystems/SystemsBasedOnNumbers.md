---
Template: Guide
Name: SystemsBasedOnNumbers
Title: Systems Based on Numbers
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/SystemsBasedOnNumbers
Description: Arithmetic systems and the digit sequences they produce, iterated maps and nested recurrences, FRACTRAN programs and primitive recursive functions, and the rule spaces of each
Keywords: [systems based on numbers, arithmetic system, 3n+1, Collatz, digit sequence, reversal addition, run-length encoding, iterated map, piecewise-linear map, nested recurrence, recurrence, FRACTRAN, vector addition system, primitive recursive function, rule space, ruliology]
RelatedGuides: [ComputationalSystems, RuleSpace, EmulationAndUniversality, AutomataAndMachines, CellularAutomataAndSubstitutionSystems, TuringMachines]
Links: ["[Systems Based on Numbers, A New Kind of Science, chapter 4](https://www.wolframscience.com/nks/chap-4--systems-based-on-numbers/)", "[Number systems in the Ruliology paclet](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/guide/NumberSystems.html)"]
---

## Abstract

A number updated by a simple arithmetic rule behaves as any other simple program does: an
arithmetic system multiplies or adds by an amount its residue chooses, and its orbit can settle,
cycle or wander; reversal addition and the 3/2 rule act on digit sequences; an iterated map
updates a real number, and a nested recurrence feeds earlier values back as arguments; a
FRACTRAN program multiplies one integer by fractions, a register machine written in prime
exponents; and primitive recursive functions build arithmetic from zero, successor,
composition and recursion. Each has a rule space, enumerated, sampled, mutated and searched
like the rule space of any other system.

## Functions

### Arithmetic Systems and Digit Sequences

- `NestList` (WL) the successive values of a number under a map applied again and again, the run of an arithmetic system
- [`NumberSystemEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/NumberSystemEvolution.html) (WolframInstitute/Ruliology) the successive values or digits of a number under the 3/2 rule, reversal addition, an arithmetic system or any function
- `IntegerDigits` (WL) the digits of an integer in a given base, the sequence a digit rule acts on
- `IntegerReverse` (WL) the integer with the digits of a given integer reversed, one half of a reversal-addition step
- [`IteratedRunLengthEncoding`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/IteratedRunLengthEncoding.html) (WolframInstitute/Ruliology) the successive lists, each giving the length and value of every run in the one before
- `FindTransientRepeat` (WL) the transient and the repeating part of an orbit, where an arithmetic system falls into a cycle

- `FromDigits` (WL), `DigitCount` (WL), `Mod` (WL), `NestWhileList` (WL), `FixedPointList` (WL), …

### Iterated Maps and Nested Recurrences

- [`IteratedMapEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/IteratedMapEvolution.html) (WolframInstitute/Ruliology) the exact or approximate values of a number updated again and again by a map
- `RealDigits` (WL) the digits of a real number, the orbit of a shift map read off one digit at a time
- `RecurrenceTable` (WL) the values of an ordinary recurrence, whose arguments are fixed offsets
- [`NestedRecurrenceTable`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/NestedRecurrenceTable.html) (WolframInstitute/Ruliology) the values of a recurrence whose arguments themselves contain earlier values

- `Rationalize` (WL), `Floor` (WL), `FractionalPart` (WL), `ListLinePlot` (WL), …

### FRACTRAN and Primitive Recursive Functions

- [`Fractran`](https://resources.wolframcloud.com/FunctionRepository/resources/Fractran/) (WFR) the FRACTRAN language interpreted, a program written as a list of fractions applied to one integer
- [`FractranEvolution`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/FractranEvolution.html) (WolframInstitute/Ruliology) the run of a FRACTRAN program, one integer multiplied by the first fraction that keeps it whole; MultiwayEvolution follows every applicable fraction instead, which makes the program a vector addition system on prime exponents
- `FactorInteger` (WL) the prime factorization of an integer, the register contents of a FRACTRAN state read as prime exponents
- [`FractranToArithmeticSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/FractranToArithmeticSystem.html) (WolframInstitute/Ruliology) an arithmetic system that emulates a FRACTRAN program, one integer multiplied by the fraction its residue chooses
- [`PrimitiveRecursiveFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/PrimitiveRecursiveFunction.html) (WolframInstitute/Ruliology) a function built from zero, successor, projection, composition and recursion, evaluated within bounds
- [`CanonicalPrimitiveRecursiveFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/CanonicalPrimitiveRecursiveFunction.html) (WolframInstitute/Ruliology) the normal form of a primitive recursive term under five rewrites that shrink it

### WolframInstitute/Ruliology

- [WolframInstitute/Ruliology](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/guide/NumberSystems.html) the systematic study of simple rules, whose number systems each come with a rule space
- [`EnumerateArithmeticSystems`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateArithmeticSystems.html) the arithmetic systems with a given modulus, multipliers and offsets, listed in order or counted
- [`RandomArithmeticSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomArithmeticSystem.html) random arithmetic systems with a given modulus, multipliers and offsets, drawn uniformly
- [`MutateArithmeticSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutateArithmeticSystem.html) the arithmetic systems of a space that differ from a rule in the pair of one residue
- [`ArithmeticSystemEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/ArithmeticSystemEquivalentRules.html) the arithmetic systems equivalent under the negation of n, such as 3n + 1 and 3n - 1
- [`AdaptiveArithmeticSystem`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptiveArithmeticSystem.html) an adaptive search for arithmetic systems whose orbit takes longer to repeat a value
- [`EnumerateIteratedMaps`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateIteratedMaps.html) the continuous piecewise-linear maps of the unit interval with values on a grid, in order, with counts
- [`RandomIteratedMap`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomIteratedMap.html) a random piecewise-linear map from a space of maps, with a seed
- [`MutateIteratedMap`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutateIteratedMap.html) the maps that differ from a map in the value at one breakpoint
- [`IteratedMapEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/IteratedMapEquivalentRules.html) the maps equivalent under conjugacy by the reflection of the unit interval
- [`AdaptiveIteratedMap`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptiveIteratedMap.html) an adaptive search for maps whose orbit takes longer to repeat a value
- [`EnumerateNestedRecurrences`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateNestedRecurrences.html) the nested recurrences with bounded terms, listed in order or counted
- [`RandomNestedRecurrence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomNestedRecurrence.html) random nested recurrences with bounded terms, drawn uniformly
- [`MutateNestedRecurrence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutateNestedRecurrence.html) the nested recurrences that differ from a rule by one step in one number
- [`NestedRecurrenceEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/NestedRecurrenceEquivalentRules.html) the nested recurrences whose sequences differ from a rule's by a constant
- [`AdaptiveNestedRecurrence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptiveNestedRecurrence.html) an adaptive search for nested recurrences that stay defined longer before they fail
- [`EnumerateFractranPrograms`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumerateFractranPrograms.html) the FRACTRAN programs of one size, as the busy beaver challenge measures it, listed in order or counted
- [`RandomFractranProgram`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomFractranProgram.html) random FRACTRAN programs of one size, drawn uniformly
- [`FractranEquivalentRules`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/FractranEquivalentRules.html) the FRACTRAN programs that differ from a program by a permutation of the primes other than 2
- [`EnumeratePrimitiveRecursiveFunctions`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/EnumeratePrimitiveRecursiveFunctions.html) the primitive recursive terms by size, in the order of A New Kind of Science, with counts
- [`RandomPrimitiveRecursiveFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/RandomPrimitiveRecursiveFunction.html) a random primitive recursive term from a space of terms, with a seed
- [`MutatePrimitiveRecursiveFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/MutatePrimitiveRecursiveFunction.html) the random or all primitive recursive terms one edit away, valid for a number of arguments
- [`AdaptivePrimitiveRecursiveFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/Ruliology/Documentation/ref/AdaptivePrimitiveRecursiveFunction.html) an adaptive search for primitive recursive terms with larger values at given arguments
