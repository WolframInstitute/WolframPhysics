(* ::Package:: *)

(* WolframInstitute`WolframPhysics` :: Rewriting :: StringRewriting

   String rewriting systems, their runs and causal graphs, and the two readings of causal invariance.
   Each function computes a definition of formal/WolframPhysicsProofs/StringRewriting.lean, with indices
   counted from 1 instead of 0; the witness systems A, B, A', B' and Four, and what is proved about
   them, are in Refutations.lean, and the tests check every one.

   Conventions (docs/notes/Formalization.md, "Wolfram Language interface"):
   - rules are a list of string rules {lhs -> rhs, ...}; a single rule lhs -> rhs stands for a list of
     one, as in StringReplace;
   - a state is a string;
   - an event is {rule, position}: the index of the rule in the list and the position where its
     left-hand side starts in the state, both counted from 1. An empty left-hand side occurs at every
     position from 1 to StringLength[s] + 1;
   - a run is a list of events applied in turn; its causal graph has the events 1 .. n as vertices and
     an edge i -> j when event j consumed a character that event i produced: the direct dependency, not
     its transitive closure.

   The predicates decide on the states reachable from the start, explored breadth first up to the
   option "StateLimit". They decide exactly when the exploration completes, or, for termination, when
   it finds a cycle; past the limit they issue a message and return unevaluated, never guess. The
   functions that are not predicates give a Failure there instead. Termination and confluence are
   undecidable in general, so no limit can be dropped. *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[StringRewritingEvents]
PackageExported[StringRewritingSuccessors]
PackageExported[StringRewritingRun]
PackageExported[StringRewritingCausalGraph]
PackageExported[StringRewritingCompleteRuns]
PackageExported[StringRewritingStateGraph]
PackageExported[StringRewritingReachableNormalForms]
PackageExported[GraphCausalInvariantQ]
PackageExported[BranchPairCausalInvariantQ]
PackageExported[TotalBranchPairCausalInvariantQ]
PackageExported[StringRewritingCriticalOverlaps]
PackageExported[StringRewritingUnresolvedBranchPairs]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[stringRulesQ]


(* ::Section:: *)
(*UsageMessages*)


StringRewritingEvents::usage = "StringRewritingEvents[rules, s] gives the events of the string rewriting rules that apply to the string s, \
by rule and then by position: the formal definition enabled.\n\
The rules are a list of string rules lhs -> rhs. An event is {rule, position}: the index of a rule and the position where its left-hand \
side starts in s, both counted from 1."

StringRewritingSuccessors::usage = "StringRewritingSuccessors[rules, s] gives the distinct strings that one event of the string rewriting \
rules makes of the string s, in the order of the events: the formal definitions successors and Step."

StringRewritingRun::usage = "StringRewritingRun[rules, s, {event1, event2, ...}] applies the events to the string s in turn and gives an \
association: \"States\", the strings of the run from s to its end, \
and \"ConsumedFrom\", for each event the events that produced the characters it consumed, one entry per character in order, 0 for a \
character of s: the formal definitions run and applyTagged.\n\
An event is {rule, position}, both counted from 1. When an event does not apply, StringRewritingRun gives a Failure that names the first such event."

StringRewritingCausalGraph::usage = "StringRewritingCausalGraph[rules, s, {event1, event2, ...}] gives the causal graph of the run of the \
events from the string s: the events 1, 2, ... as vertices and an edge i -> j when event j consumed a character that event i produced: the \
formal definition causalGraph.\n\
The edges are the direct dependencies, not their transitive closure, which is TransitiveClosureGraph of the result. \
With the option \"InitialEvent\" -> True the graph has an event 0 that produced s, with an edge 0 -> j when event j consumed a character of s. \
The graph is drawn as the Wolfram Physics Project draws causal graphs, its events orange and the initial event blue, within 360 by 300 points. \
Other options are those of Graph, and they take precedence. When an event does not apply, the result is the Failure of StringRewritingRun."

StringRewritingCompleteRuns::usage = "StringRewritingCompleteRuns[rules, s] gives every complete run from the string s, the runs whose last \
state has no event that applies: the formal definition IsCompleteRun. Each run is a list of events {rule, position}.\n\
The runs are in the order of their events. The rules must terminate from s: the function gives a Failure when the states reachable from s \
hold a cycle, \
more than \"StateLimit\" states (default 1000) are reachable, or there are more than \"RunLimit\" complete runs (default 10000)."

StringRewritingStateGraph::usage = "StringRewritingStateGraph[rules, s] gives the graph of the states reachable from the string s, with an \
edge for each event of the string rewriting rules, tagged and labeled by the event {rule, position}: the formal definition Step.\n\
StringRewritingStateGraph[rules, s, n] gives the states reached within n steps, with an edge for each event applied in the first n steps.\n\
The graph is drawn as the Wolfram Physics Project draws states graphs, each state its string in a blue frame, within 360 by 300 points. \
The option \"StateLimit\" (default 1000) is the number of states explored before the function gives up with a Failure. Other options are \
those of Graph, and they take precedence."

StringRewritingReachableNormalForms::usage = "StringRewritingReachableNormalForms[rules, s] gives the normal forms reachable from the string s, the states to \
which no event applies, in the order they are found: the formal definition NormalForm.\n\
The option \"StateLimit\" (default 1000) is the number of states explored; past it the function gives a Failure."

GraphCausalInvariantQ::usage = "GraphCausalInvariantQ[rules, s] gives True when every complete run from the string s has an isomorphic \
causal graph, and False otherwise: the formal definition GraphCausalInvariant, causal invariance as the glossary and Gorard's Definition 9 \
state it.\n\
The definition compares complete runs only, so GraphCausalInvariantQ decides only rules that terminate from s: when a cycle of states is \
reachable from s, \
when more than \"StateLimit\" states are reachable (default 1000), or when there are more than \"RunLimit\" complete runs (default 10000), \
it issues a message and returns unevaluated. \
The causal graphs are compared as directed graphs with IsomorphicGraphQ."

BranchPairCausalInvariantQ::usage = "BranchPairCausalInvariantQ[rules, s] gives True when every branch pair of every state reachable from \
the string s resolves, and False otherwise: the formal definition BranchPairCausalInvariant, causal invariance as the Technical \
Introduction 5.5 states it, \
which is local confluence on the reachable states, LocallyConfluentQ[rules, s].\n\
It decides once the states reachable from s are all found, and otherwise issues a message and returns unevaluated. The option \
\"StateLimit\" (default 1000) is the number of states explored."

TotalBranchPairCausalInvariantQ::usage = "TotalBranchPairCausalInvariantQ[rules] gives True when every branch pair of every string resolves \
under the string rewriting rules, and False otherwise: the formal definition TotalBranchPairCausalInvariant, total causal invariance as the \
Technical Introduction 5.2 states it.\n\
It decides through the critical pairs, StringRewritingCriticalOverlaps[rules]: every branch pair resolves exactly when each critical pair joins. \
Whether a critical pair joins is searched from both of its reducts up to \"StateLimit\" states each (default 1000); when that search cannot \
decide a pair and no other pair is found not to join, \
TotalBranchPairCausalInvariantQ issues a message and returns unevaluated."

StringRewritingCriticalOverlaps::usage = "StringRewritingCriticalOverlaps[rules] gives the critical overlaps of the string rewriting rules, with their critical pairs: each \
overlap of two left-hand sides, a rule with itself at a nonzero shift included, and each left-hand side inside another, \
as an association with the \"Overlap\", the shortest string holding both, the two \"Events\" on it and their two \"Reducts\"."

StringRewritingUnresolvedBranchPairs::usage = "StringRewritingUnresolvedBranchPairs[rules, s] gives the branch pairs of the states \
reachable from the string s that never resolve, the witnesses of a False of LocallyConfluentQ[rules, s], \
each as an association with the \"State\" and its two \"Reducts\", which have no common reduct.\n\
The option \"StateLimit\" (default 1000) is the number of states explored; past it the function gives a Failure."


(* ::Section:: *)
(*Options and messages*)


Options[StringRewritingCausalGraph] = {"InitialEvent" -> False}

Options[StringRewritingCompleteRuns] = {"StateLimit" -> 1000, "RunLimit" -> 10000}

Options[StringRewritingStateGraph] = {"StateLimit" -> 1000}

Options[StringRewritingReachableNormalForms] = {"StateLimit" -> 1000}

Options[GraphCausalInvariantQ] = {"StateLimit" -> 1000, "RunLimit" -> 10000}

Options[BranchPairCausalInvariantQ] = {"StateLimit" -> 1000}

Options[TotalBranchPairCausalInvariantQ] = {"StateLimit" -> 1000}

Options[StringRewritingUnresolvedBranchPairs] = {"StateLimit" -> 1000}

(* One text per reason, shared by every symbol that can give it. *)
Scan[
	Function[symbol,
		MessageName[symbol, "statelimit"] = "More than `2` states are reachable from `1`, and the exploration stopped at that limit before it completed; a larger \"StateLimit\" explores further.";
		MessageName[symbol, "optlimit"] = "The value of the option `1` should be a positive integer or Infinity, not `2`."
	],
	{
		TerminatingQ, LocallyConfluentQ, ConfluentQ, GraphCausalInvariantQ, BranchPairCausalInvariantQ, TotalBranchPairCausalInvariantQ,
		StringRewritingCompleteRuns, StringRewritingStateGraph, StringRewritingReachableNormalForms, StringRewritingUnresolvedBranchPairs
	}
]

Scan[
	Function[symbol,
		MessageName[symbol, "nonterm"] = "The rules do not terminate from `1`: a cycle of states is reachable from it. Complete runs are taken only from a start where the rules terminate.";
		MessageName[symbol, "runlimit"] = "There are `1` complete runs from `2`, more than the run limit of `3`; a larger \"RunLimit\" takes them all."
	],
	{GraphCausalInvariantQ, StringRewritingCompleteRuns}
]

Scan[
	Function[symbol, MessageName[symbol, "noevent"] = "Event `1` of the run, `2`, does not apply to `3`."],
	{StringRewritingRun, StringRewritingCausalGraph}
]

TotalBranchPairCausalInvariantQ::joinlimit = "Whether the reducts `2` and `3` of the critical pair on `1` have a common reduct is not \
decided within `4` states from each; a larger \"StateLimit\" explores further."


(* ::Section:: *)
(*Function Definitions*)


(* ::Subsection:: *)
(*Rules, events and steps*)


(* === rules, events and steps === *)

stringRulesQ[rules_] := MatchQ[rules, {(_String -> _String) ...} | (_String -> _String)]

ruleList[rule : (_String -> _String)] := {rule}
ruleList[rules_List] := rules

(* The positions where lhs starts in s, overlapping occurrences included. The empty left-hand side
   occurs before every character and at the end. This is Lean's applyEvent condition, e.2 <= s.length
   and lhs at e.2, with positions from 1. *)
leftHandSidePositions["", s_String] := Range[StringLength[s] + 1]
leftHandSidePositions[lhs_String, s_String] := Map[First, StringPosition[s, lhs, Overlaps -> All]]

(* the events that apply to s, by rule and then by position (Lean's enabled) *)
stringEvents[rules_List, s_String] := Catenate @ MapIndexed[
	Function[{rule, index}, Map[Function[position, {First[index], position}], leftHandSidePositions[First[rule], s]]],
	rules
]

(* whether an event applies to s: its rule exists and the rule's left-hand side starts at its position *)
eventAppliesQ[rules_List, s_String, {rule_Integer, position_Integer}] :=
	rule <= Length[rules] && leftHandSideAtQ[First[rules[[rule]]], s, position]

leftHandSideAtQ[lhs_String, s_String, position_Integer] :=
	position + StringLength[lhs] - 1 <= StringLength[s] && StringTake[s, {position, position + StringLength[lhs] - 1}] === lhs

(* the string an event that applies makes of s: the left-hand side replaced by the right-hand side
   (Lean's applyEvent, s.take e.2 ++ r ++ s.drop (e.2 + l.length)) *)
applyEvent[rules_List, s_String, {rule_Integer, position_Integer}] := With[{lhs = First[rules[[rule]]], rhs = Last[rules[[rule]]]},
	StringJoin[StringTake[s, position - 1], rhs, StringDrop[s, position - 1 + StringLength[lhs]]]
]

(* Each event that applies to s, with the string it makes: {{event, successor}, ...}. Equal successors
   are kept as one string: the n events of A -> AA on a string of n letters all make the same string,
   and n copies of it would make an exploration quadratic in memory. *)
labeledSteps[rules_List, s_String] := With[
	{events = stringEvents[rules, s]},
	{successors = Map[Function[event, applyEvent[rules, s, event]], events]},
	{distinct = AssociationThread[DeleteDuplicates[successors], DeleteDuplicates[successors]]},
	MapThread[List, {events, Lookup[distinct, successors]}]
]


(* ::Subsection:: *)
(*Runs and causal graphs*)


(* === runs and causal graphs === *)

(* A string of a run as tokens {character, origin}: the origin is the place in the run of the event
   that produced the character, 0 for a character of the initial string (Lean's Token, with none as 0
   and the places counted from 1). *)
initialTokens[s_String] := Map[Function[character, {character, 0}], Characters[s]]

tokenString[tokens_List] := StringJoin[Map[First, tokens]]

(* The event at place k of a run applied to the tokens, when it applies: the new tokens, whose produced
   characters carry k, and the origins of the tokens it consumed, in order (Lean's applyTagged). *)
applyTaggedEvent[rules_List, {rule_Integer, position_Integer}, k_Integer, tokens_List] := With[
	{lhsLength = StringLength[First[rules[[rule]]]], produced = Map[Function[character, {character, k}], Characters[Last[rules[[rule]]]]]},
	{
		Join[Take[tokens, position - 1], produced, Drop[tokens, position - 1 + lhsLength]],
		Map[Last, Take[tokens, {position, position + lhsLength - 1}]]
	}
]

(* The run of the events from s (Lean's run and runFrom): <|"States" -> {s, ...}, "ConsumedFrom" -> {...}|>,
   or the Failure of the first event that does not apply, whose message is sym's. *)
stringRun[sym_Symbol, rules_List, s_String, events_List] := Catch[
	With[
		{
			steps = FoldList[
				Function[{previous, placedEvent}, runStep[sym, rules, First[previous], placedEvent]],
				{initialTokens[s], {}},
				MapThread[List, {Range[Length[events]], events}]
			]
		},
		<|"States" -> Map[Composition[tokenString, First], steps], "ConsumedFrom" -> Map[Last, Rest[steps]]|>
	],
	"eventNotApplicable"
]

runStep[sym_Symbol, rules_List, tokens_List, {k_Integer, event_List}] := If[
	eventAppliesQ[rules, tokenString[tokens], event],
	applyTaggedEvent[rules, event, k, tokens],
	Throw[
		Failure["EventNotApplicable", <|
			"MessageTemplate" :> MessageName[sym, "noevent"],
			"MessageParameters" -> {k, event, tokenString[tokens]},
			"Event" -> event,
			"State" -> tokenString[tokens]
		|>],
		"eventNotApplicable"
	]
]

(* The direct dependencies of a run, from what each event consumed: an edge i -> j when event j
   consumed a character event i produced, 0 -> j when it consumed one of the initial string (Lean's
   causalEdge). *)
causalEdges[consumedFrom_List] := Catenate @ MapIndexed[
	Function[{origins, index}, Map[Function[origin, DirectedEdge[origin, First[index]]], DeleteDuplicates[origins]]],
	consumedFrom
]

(* the causal graph of a run on its events 1 .. n, as the bare graph that GraphCausalInvariantQ compares *)
runCausalGraph[consumedFrom_List] := Graph[Range[Length[consumedFrom]], DeleteCases[causalEdges[consumedFrom], DirectedEdge[0, _]]]


(* ::Subsection:: *)
(*The styles of the pictures*)


(* The styles of the Wolfram Physics Project's states graphs and causal graphs, as the Function Repository's
   WolframPhysicsProjectStyleData gives them under "StatesGraph" and "CausalGraph" (read on 2026-12-16),
   copied here so that drawing a graph reaches no network: a state is its string framed in blue, an event
   an orange disc, the initial event a blue one. *)
$statesGraphVertexStyle = Directive[Opacity[0.7], Hue[0.62, 0.45, 0.87]]
$statesGraphEdgeStyle = Hue[0.75, 0, 0.35]
$statesGraphVertexShape = Function[{position, state, size}, Inset[
	Framed[
		Style[state, Hue[0.62, 1, 0.48]],
		Background -> Directive[Opacity[0.2], Hue[0.62, 0.45, 0.87]],
		FrameMargins -> {{2, 2}, {0, 0}},
		FrameStyle -> Directive[Opacity[0.5], Hue[0.62, 0.52, 0.82]],
		RoundingRadius -> 0
	],
	position,
	{0, 0}
]]
$causalGraphVertexStyle = Directive[Hue[0.11, 1, 0.97], EdgeForm[{Hue[0.11, 1, 0.97], Opacity[1]}]]
$causalGraphInitialVertexStyle = Directive[RGBColor[0.259, 0.576, 1], EdgeForm[{RGBColor[0.259, 0.576, 1], Opacity[1]}]]
$causalGraphEdgeStyle = Hue[0, 1, 0.56]

(* A picture fits a documentation page or a notebook window whatever the graph's shape: a size given as
   one number is a width, and a chain drawn in layers, being much taller than wide, would then be
   thousands of points tall, so the default bounds both sides. *)
$graphImageSize = {UpTo[360], UpTo[300]}


(* ::Subsection:: *)
(*Exploring the reachable states*)


(* === exploring the reachable states === *)

(* Breadth first from s, a layer at a time: every state of the frontier is expanded, its labeled steps
   recorded, and the states it makes that are new form the next frontier. The exploration stops when
   the frontier is empty (it is complete: every reachable state is expanded), after depth layers, or
   once more than limit states are known. It is
   <|"Steps" -> <|state -> {{event, successor}, ...}, ...|>, "Frontier" -> {...}, "Depth" -> layers|>,
   the expanded states in the order found. *)
exploreStates[rules_List, s_String, depth_, limit_] := NestWhile[
	expandLayer[rules],
	<|"Steps" -> <||>, "Frontier" -> {s}, "Depth" -> 0|>,
	Function[exploration,
		And[
			exploration["Frontier"] =!= {},
			exploration["Depth"] < depth,
			Length[exploration["Steps"]] + Length[exploration["Frontier"]] <= limit
		]
	]
]

expandLayer[rules_List][exploration_Association] := With[
	{layerSteps = AssociationMap[Function[state, labeledSteps[rules, state]], exploration["Frontier"]]},
	{known = Join[exploration["Steps"], layerSteps]},
	<|
		"Steps" -> known,
		"Frontier" -> DeleteDuplicates[Select[Map[Last, Catenate[Values[layerSteps]]], Function[state, ! KeyExistsQ[known, state]]]],
		"Depth" -> exploration["Depth"] + 1
	|>
]

explorationCompleteQ[exploration_Association] := exploration["Frontier"] === {}

(* the states an exploration found, expanded or not, all reachable from its start *)
explorationStates[exploration_Association] := Join[Keys[exploration["Steps"]], exploration["Frontier"]]

(* the finite relation of the expanded states, each with its distinct successors (AbstractRewriting.wl) *)
explorationRelation[exploration_Association] := Map[Function[steps, DeleteDuplicates[Map[Last, steps]]], exploration["Steps"]]

(* The relation of every state reachable from s, or undecided past the state limit. *)
reachableRelation[rules_List, s_String, limit_] := With[{exploration = exploreStates[rules, s, Infinity, limit]},
	If[explorationCompleteQ[exploration], explorationRelation[exploration], undecided["statelimit", {s, limit}]]
]

(* The complete exploration from s of rules that terminate from s, or the reason it is not one: a
   cycle among the states found (an infinite run), or the state limit. *)
terminatingExploration[rules_List, s_String, limit_] := With[{exploration = exploreStates[rules, s, Infinity, limit]},
	Which[
		! relationTerminatingQ[explorationRelation[exploration]],
			undecided["nonterm", {s}],
		! explorationCompleteQ[exploration],
			undecided["statelimit", {s, limit}],
		True,
			exploration
	]
]


(* ::Subsection:: *)
(*Undecided questions*)


(* === undecided questions === *)

(* undecided[tag, parameters] is the inert reason a question is not decided: the tag of its message and
   the message's parameters. A predicate issues the message and returns unevaluated; any other function
   gives a Failure carrying the message. *)

failureTags = <|"statelimit" -> "StateLimitReached", "nonterm" -> "NotTerminating", "runlimit" -> "RunLimitReached"|>

predicateAnswer[sym_Symbol, answer : True | False] := answer

predicateAnswer[sym_Symbol, reason : undecided[tag_String, parameters_List]] := (
	Message[MessageName[sym, tag], Sequence @@ parameters];
	reason
)

functionResult[sym_Symbol, undecided[tag_String, parameters_List]] := Failure[failureTags[tag], <|
	"MessageTemplate" :> MessageName[sym, tag],
	"MessageParameters" -> parameters
|>]

functionResult[sym_Symbol, value_] := value

(* A limit option is a positive integer or Infinity; any other value issues sym::optlimit. *)
limitValidQ[sym_Symbol][name_String -> value_] := If[
	MatchQ[value, _Integer?Positive | Infinity],
	True,
	Message[MessageName[sym, "optlimit"], name, value];
	False
]

(* The answer of a rules-form predicate: True or False as decide finds, given the values of the limit
   options; otherwise a non-Boolean after a message, so that the predicate returns unevaluated. *)
rulesPredicateAnswer[sym_Symbol, limits_List, decide_] := If[
	AllTrue[limits, limitValidQ[sym]],
	predicateAnswer[sym, decide @@ Map[Last, limits]]
]


(* ::Subsection:: *)
(*Complete runs*)


(* === complete runs === *)

(* The number of complete runs from each state of a terminating exploration, each event a run of its
   own: 1 at a normal form, and otherwise the total over the steps of the state of the runs from the
   state each makes. The states are taken successors first, in reverse topological order. *)
completeRunCounts[exploration_Association] := With[{steps = exploration["Steps"]},
	Fold[
		Function[{counts, state},
			Append[counts, state -> If[steps[state] === {}, 1, Total[Lookup[counts, Map[Last, steps[state]]]]]]
		],
		<||>,
		Reverse[TopologicalSort[relationGraph[explorationRelation[exploration]]]]
	]
]

(* The complete run of rank k, counted from 0, among those from s in the order of their events: at each
   state the runs through its first step come first, then those through its second, and so on. *)
rankedCompleteRun[steps_Association, counts_Association, s_String, k_Integer] := Last @ NestWhile[
	rankedStep[steps, counts],
	{s, k, {}},
	Function[walk, steps[First[walk]] =!= {}]
]

(* one step of the walk {state, rank, events}: the step whose runs hold the rank, and the rank among them *)
rankedStep[steps_Association, counts_Association][{state_String, rank_Integer, events_List}] := With[
	{choices = MapThread[List, {steps[state], Most[FoldList[Plus, 0, Lookup[counts, Map[Last, steps[state]]]]]}]},
	{chosen = Last[Select[choices, Function[choice, Last[choice] <= rank]]]},
	{Last[First[chosen]], rank - Last[chosen], Append[events, First[First[chosen]]]}
]

(* Every complete run from s, or the reason they are not listed. *)
completeRuns[rules_List, s_String, stateLimit_, runLimit_] := With[{exploration = terminatingExploration[rules, s, stateLimit]},
	If[MatchQ[exploration, _undecided],
		exploration,
		With[{counts = completeRunCounts[exploration]},
			If[counts[s] > runLimit,
				undecided["runlimit", {counts[s], s, runLimit}],
				Table[rankedCompleteRun[exploration["Steps"], counts, s, k], {k, 0, counts[s] - 1}]
			]
		]
	]
]


(* ::Subsection:: *)
(*Critical pairs*)


(* === critical pairs === *)

(* A critical pair is a string on which two events of the rules overlap, with the two strings they make
   of it. Two events whose left-hand sides do not overlap, including an empty left-hand side at either
   end of the other, commute: each makes a string on which the other still applies, and both orders
   make the same string. So every branch pair of every string resolves exactly when every critical pair
   joins, since a branch pair of an overlap is a critical pair inside a context, and steps are closed
   under contexts (the critical pair lemma for strings, Technical Introduction 5.5). *)

(* The candidate overlaps of rules i and j: the left-hand side of j starts shift places after that of i,
   the two occupying intervals that properly intersect. A rule with itself takes positive shifts only:
   shift 0 is one event, and shifts -d and d are the same overlap. *)
overlapShifts[rules_List, i_Integer, j_Integer] := With[
	{iLength = StringLength[First[rules[[i]]]], jLength = StringLength[First[rules[[j]]]]},
	If[i === j, Range[1, iLength - 1], Range[1 - jLength, iLength - 1]]
]

(* the shortest string holding both left-hand sides at the shift, with the two events on it; it is an
   overlap when both events apply, that is when the two sides agree where they meet *)
overlapCandidate[rules_List, i_Integer, j_Integer, shift_Integer] := With[
	{iSide = First[rules[[i]]], jSide = First[rules[[j]]]},
	If[shift >= 0,
		{StringJoin[iSide, StringDrop[jSide, Min[StringLength[jSide], StringLength[iSide] - shift]]], {{i, 1}, {j, shift + 1}}},
		{StringJoin[jSide, StringDrop[iSide, Min[StringLength[iSide], StringLength[jSide] + shift]]], {{i, 1 - shift}, {j, 1}}}
	]
]

criticalPairs[rules_List] := Map[
	Function[candidate,
		<|
			"Overlap" -> First[candidate],
			"Events" -> Last[candidate],
			"Reducts" -> Map[Function[event, applyEvent[rules, First[candidate], event]], Last[candidate]]
		|>
	],
	Select[
		Catenate @ Catenate @ Table[
			Map[Function[shift, overlapCandidate[rules, i, j, shift]], overlapShifts[rules, i, j]],
			{i, Length[rules]},
			{j, i, Length[rules]}
		],
		Function[candidate, AllTrue[Last[candidate], Function[event, eventAppliesQ[rules, First[candidate], event]]]]
	]
]

(* Whether b and c have a common reduct: True once the states found from each meet, False once both
   explorations complete apart, and Indeterminate otherwise. *)
joinDecision[rules_List, b_String, c_String, limit_] := With[
	{fromB = exploreStates[rules, b, Infinity, limit], fromC = exploreStates[rules, c, Infinity, limit]},
	Which[
		IntersectingQ[explorationStates[fromB], explorationStates[fromC]],
			True,
		explorationCompleteQ[fromB] && explorationCompleteQ[fromC],
			False,
		True,
			Indeterminate
	]
]

(* Every critical pair joins: False when one is found not to join, whatever the others, True when all
   join, and otherwise undecided, naming the first pair not decided. *)
totalBranchPairDecision[rules_List, limit_] := With[
	{pairs = criticalPairs[rules]},
	{decisions = Map[Function[pair, joinDecision[rules, First[pair["Reducts"]], Last[pair["Reducts"]], limit]], pairs]},
	Which[
		MemberQ[decisions, False],
			False,
		AllTrue[decisions, TrueQ],
			True,
		True,
			With[{pair = First[Pick[pairs, decisions, Indeterminate]]},
				undecided["joinlimit", {pair["Overlap"], First[pair["Reducts"]], Last[pair["Reducts"]], limit}]
			]
	]
]


(* ::Subsection:: *)
(*StringRewritingEvents, StringRewritingSuccessors*)


StringRewritingEvents[rules_?stringRulesQ, s_String] := stringEvents[ruleList[rules], s]

StringRewritingSuccessors[rules_?stringRulesQ, s_String] := DeleteDuplicates[Map[Last, labeledSteps[ruleList[rules], s]]]


(* ::Subsection:: *)
(*StringRewritingRun, StringRewritingCausalGraph*)


StringRewritingRun[rules_?stringRulesQ, s_String, events : {{_Integer?Positive, _Integer?Positive} ...}] :=
	stringRun[StringRewritingRun, ruleList[rules], s, events]

StringRewritingCausalGraph[
	rules_?stringRulesQ,
	s_String,
	events : {{_Integer?Positive, _Integer?Positive} ...},
	opts : OptionsPattern[{StringRewritingCausalGraph, Graph}]
] := With[
	{run = stringRun[StringRewritingCausalGraph, ruleList[rules], s, events], initialEventQ = TrueQ[OptionValue["InitialEvent"]]},
	If[FailureQ[run],
		run,
		Graph[
			If[initialEventQ, Range[0, Length[events]], Range[Length[events]]],
			If[initialEventQ, causalEdges[run["ConsumedFrom"]], DeleteCases[causalEdges[run["ConsumedFrom"]], DirectedEdge[0, _]]],
			Sequence @@ FilterRules[{opts}, Options[Graph]],
			VertexStyle -> If[initialEventQ,
				Prepend[Thread[Range[Length[events]] -> $causalGraphVertexStyle], 0 -> $causalGraphInitialVertexStyle],
				$causalGraphVertexStyle
			],
			EdgeStyle -> $causalGraphEdgeStyle,
			VertexLabels -> Automatic,
			GraphLayout -> "LayeredDigraphEmbedding",
			ImageSize -> $graphImageSize
		]
	]
]


(* ::Subsection:: *)
(*StringRewritingCompleteRuns*)


StringRewritingCompleteRuns[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{stateLimit = OptionValue["StateLimit"], runLimit = OptionValue["RunLimit"]},
	functionResult[StringRewritingCompleteRuns, completeRuns[ruleList[rules], s, stateLimit, runLimit]] /;
		AllTrue[{"StateLimit" -> stateLimit, "RunLimit" -> runLimit}, limitValidQ[StringRewritingCompleteRuns]]
]


(* ::Subsection:: *)
(*StringRewritingStateGraph*)


(* the graph of an exploration: its states, and an edge for each step of an expanded state, tagged by its event *)
explorationGraph[exploration_Association, opts_List] := Graph[
	explorationStates[exploration],
	Catenate[KeyValueMap[taggedStepEdges, exploration["Steps"]]],
	Sequence @@ FilterRules[opts, Options[Graph]],
	VertexStyle -> $statesGraphVertexStyle,
	VertexShapeFunction -> $statesGraphVertexShape,
	EdgeStyle -> $statesGraphEdgeStyle,
	EdgeLabels -> "EdgeTag",
	EdgeLabelStyle -> Directive[GrayLevel[0.45], FontSize -> 9],
	GraphLayout -> "LayeredDigraphEmbedding",
	ImageSize -> $graphImageSize
]

taggedStepEdges[state_String, steps_List] := Map[Function[step, DirectedEdge[state, Last[step], First[step]]], steps]

(* the states within depth steps, or every reachable state for depth Infinity, unless the state limit
   stops the exploration first *)
stateGraph[rules_List, s_String, depth_, limit_, opts_List] := With[{exploration = exploreStates[rules, s, depth, limit]},
	If[explorationCompleteQ[exploration] || exploration["Depth"] >= depth,
		explorationGraph[exploration, opts],
		undecided["statelimit", {s, limit}]
	]
]

StringRewritingStateGraph[rules_?stringRulesQ, s_String, opts : OptionsPattern[{StringRewritingStateGraph, Graph}]] := With[
	{limit = OptionValue["StateLimit"]},
	functionResult[StringRewritingStateGraph, stateGraph[ruleList[rules], s, Infinity, limit, {opts}]] /;
		limitValidQ[StringRewritingStateGraph]["StateLimit" -> limit]
]

StringRewritingStateGraph[rules_?stringRulesQ, s_String, n_Integer?NonNegative, opts : OptionsPattern[{StringRewritingStateGraph, Graph}]] := With[
	{limit = OptionValue["StateLimit"]},
	functionResult[StringRewritingStateGraph, stateGraph[ruleList[rules], s, n, limit, {opts}]] /;
		limitValidQ[StringRewritingStateGraph]["StateLimit" -> limit]
]


(* ::Subsection:: *)
(*StringRewritingReachableNormalForms, StringRewritingUnresolvedBranchPairs*)


(* the value of compute on the relation of the states reachable from s, or the reason it is undecided *)
onReachableRelation[rules_List, s_String, limit_, compute_] := With[{relation = reachableRelation[rules, s, limit]},
	If[AssociationQ[relation], compute[relation], relation]
]

normalForms[relation_Association] := Keys[Select[relation, Function[reducts, reducts === {}]]]

StringRewritingReachableNormalForms[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{limit = OptionValue["StateLimit"]},
	functionResult[StringRewritingReachableNormalForms, onReachableRelation[ruleList[rules], s, limit, normalForms]] /;
		limitValidQ[StringRewritingReachableNormalForms]["StateLimit" -> limit]
]

StringRewritingUnresolvedBranchPairs[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{limit = OptionValue["StateLimit"]},
	functionResult[StringRewritingUnresolvedBranchPairs, onReachableRelation[ruleList[rules], s, limit, relationUnresolvedBranchPairs]] /;
		limitValidQ[StringRewritingUnresolvedBranchPairs]["StateLimit" -> limit]
]


(* ::Subsection:: *)
(*StringRewritingCriticalOverlaps*)


StringRewritingCriticalOverlaps[rules_?stringRulesQ] := criticalPairs[ruleList[rules]]


(* ::Subsection:: *)
(*TerminatingQ, LocallyConfluentQ, ConfluentQ: the rules forms*)


(* No infinite run from s: False as soon as the states found hold a cycle, which is an infinite run;
   True when the exploration completes without one, since the reachable states are then finite and a
   finitely branching relation on them with no cycle has no infinite run. *)
terminationDecision[rules_List, s_String, limit_] := With[{exploration = exploreStates[rules, s, Infinity, limit]},
	Which[
		! relationTerminatingQ[explorationRelation[exploration]],
			False,
		explorationCompleteQ[exploration],
			True,
		True,
			undecided["statelimit", {s, limit}]
	]
]

TerminatingQ[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{answer = rulesPredicateAnswer[TerminatingQ, {"StateLimit" -> OptionValue["StateLimit"]}, Function[limit, terminationDecision[ruleList[rules], s, limit]]]},
	answer /; BooleanQ[answer]
]

LocallyConfluentQ[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{answer = rulesPredicateAnswer[LocallyConfluentQ, {"StateLimit" -> OptionValue["StateLimit"]}, Function[limit, onReachableRelation[ruleList[rules], s, limit, relationLocallyConfluentQ]]]},
	answer /; BooleanQ[answer]
]

ConfluentQ[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{answer = rulesPredicateAnswer[ConfluentQ, {"StateLimit" -> OptionValue["StateLimit"]}, Function[limit, onReachableRelation[ruleList[rules], s, limit, relationConfluentQ]]]},
	answer /; BooleanQ[answer]
]


(* ::Subsection:: *)
(*GraphCausalInvariantQ*)


(* Every complete run has an isomorphic causal graph. The causal graphs are taken once each, then
   compared with the first; a run's events are not part of its graph, only their dependencies. *)
graphCausalInvarianceDecision[rules_List, s_String, stateLimit_, runLimit_] := With[{runs = completeRuns[rules, s, stateLimit, runLimit]},
	If[MatchQ[runs, _undecided],
		runs,
		With[{graphs = DeleteDuplicates[Map[Function[run, runCausalGraph[stringRun[GraphCausalInvariantQ, rules, s, run]["ConsumedFrom"]]], runs]]},
			AllTrue[Rest[graphs], Function[graph, IsomorphicGraphQ[First[graphs], graph]]]
		]
	]
]

GraphCausalInvariantQ[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{
		answer = rulesPredicateAnswer[
			GraphCausalInvariantQ,
			{"StateLimit" -> OptionValue["StateLimit"], "RunLimit" -> OptionValue["RunLimit"]},
			Function[{stateLimit, runLimit}, graphCausalInvarianceDecision[ruleList[rules], s, stateLimit, runLimit]]
		]
	},
	answer /; BooleanQ[answer]
]

GraphCausalInvariantQ[arguments___] := False /; ! rewritingArgumentsQ[arguments]


(* ::Subsection:: *)
(*BranchPairCausalInvariantQ*)


(* By definition local confluence on the reachable states (Lean: BranchPairCausalInvariant S s :=
   LocallyConfluentFrom S.Step s); a symbol of its own so that the two readings of causal invariance
   stand side by side, with messages under its own name. *)
BranchPairCausalInvariantQ[rules_?stringRulesQ, s_String, opts : OptionsPattern[]] := With[
	{answer = rulesPredicateAnswer[BranchPairCausalInvariantQ, {"StateLimit" -> OptionValue["StateLimit"]}, Function[limit, onReachableRelation[ruleList[rules], s, limit, relationLocallyConfluentQ]]]},
	answer /; BooleanQ[answer]
]

BranchPairCausalInvariantQ[arguments___] := False /; ! rewritingArgumentsQ[arguments]


(* ::Subsection:: *)
(*TotalBranchPairCausalInvariantQ*)


TotalBranchPairCausalInvariantQ[rules_?stringRulesQ, opts : OptionsPattern[]] := With[
	{answer = rulesPredicateAnswer[TotalBranchPairCausalInvariantQ, {"StateLimit" -> OptionValue["StateLimit"]}, Function[limit, totalBranchPairDecision[ruleList[rules], limit]]]},
	answer /; BooleanQ[answer]
]

TotalBranchPairCausalInvariantQ[arguments___] := False /; ! rewritingArgumentsQ[arguments]
