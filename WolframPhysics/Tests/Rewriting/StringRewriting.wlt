(* ::Package:: *)

(* Tests for Kernel/Rewriting/StringRewriting.wl. Each witness system of
   formal/WolframPhysicsProofs/Refutations.lean must come out as proved there (the theorem names are
   in the comments; Lean counts rules and positions from 0, these tests from 1), the edge cases hold,
   and random systems agree with the definitions computed directly.
   Run with: wolframscript -file scripts/run_tests.wls WolframPhysics/Tests/Rewriting/StringRewriting.wlt *)

Scan[
	PacletDirectoryLoad,
	Select[
		{Directory[], FileNameJoin[{Directory[], "WolframPhysics"}]},
		FileExistsQ[FileNameJoin[{#, "PacletInfo.wl"}]] &
	]
]

Needs["WolframInstitute`WolframPhysics`"]

systemA = {"A" -> "B", "A" -> "C"}

systemB = {"A" -> "X", "B" -> "Y", "AB" -> "XY"}

systemAPrime = {"AA" -> "B"}

systemBPrime = {"AA" -> "A"}

systemFour = {"B" -> "A", "B" -> "C", "C" -> "B", "C" -> "X"}

growth = {"A" -> "AA"}

(* the two updating orders of B' from AAAA (Refutations.lean, leftToRight and pairsFirst) *)
leftToRight = {{1, 1}, {1, 1}, {1, 1}}

pairsFirst = {{1, 1}, {1, 2}, {1, 1}}


(* === System A: rules A -> B and A -> C, from A === *)

(* systemA_graphCausalInvariant *)
VerificationTest[
	GraphCausalInvariantQ[systemA, "A"],
	True,
	TestID -> "SystemA-graph-causal-invariant"
]

(* systemA_not_confluentFrom *)
VerificationTest[
	ConfluentQ[systemA, "A"],
	False,
	TestID -> "SystemA-not-confluent"
]

(* systemA_not_branchPairCausalInvariant *)
VerificationTest[
	{BranchPairCausalInvariantQ[systemA, "A"], LocallyConfluentQ[systemA, "A"]},
	{False, False},
	TestID -> "SystemA-not-branch-pair-causal-invariant"
]

VerificationTest[
	{TerminatingQ[systemA, "A"], StringRewritingReachableNormalForms[systemA, "A"]},
	{True, {"B", "C"}},
	TestID -> "SystemA-terminating-two-normal-forms"
]

(* the branch pair (B, C) never resolves *)
VerificationTest[
	StringRewritingUnresolvedBranchPairs[systemA, "A"],
	{<|"State" -> "A", "Reducts" -> {"B", "C"}|>},
	TestID -> "SystemA-unresolved-branch-pair"
]

(* each complete run is one event that consumes only the initial string (graphCausalInvariant_of_single_events) *)
VerificationTest[
	Map[Function[run, {run, EdgeList[StringRewritingCausalGraph[systemA, "A", run]]}], StringRewritingCompleteRuns[systemA, "A"]],
	{{{{1, 1}}, {}}, {{{2, 1}}, {}}},
	TestID -> "SystemA-complete-runs-single-events"
]

VerificationTest[
	{StringRewritingCriticalOverlaps[systemA], TotalBranchPairCausalInvariantQ[systemA]},
	{{<|"Overlap" -> "A", "Events" -> {{1, 1}, {2, 1}}, "Reducts" -> {"B", "C"}|>}, False},
	TestID -> "SystemA-critical-pair-not-total"
]


(* === System B: rules A -> X, B -> Y and AB -> XY, from AB === *)

(* systemB_terminatingFrom, systemB_confluentFrom, systemB_branchPairCausalInvariant *)
VerificationTest[
	{TerminatingQ[systemB, "AB"], ConfluentQ[systemB, "AB"], BranchPairCausalInvariantQ[systemB, "AB"], LocallyConfluentQ[systemB, "AB"]},
	{True, True, True, True},
	TestID -> "SystemB-terminating-confluent-branch-pair"
]

(* systemB_not_graphCausalInvariant *)
VerificationTest[
	GraphCausalInvariantQ[systemB, "AB"],
	False,
	TestID -> "SystemB-not-graph-causal-invariant"
]

(* the complete run AB -> XY has one event, the run through XB two (Lean's [(2, 0)] and [(0, 0), (1, 1)]) *)
VerificationTest[
	StringRewritingCompleteRuns[systemB, "AB"],
	{{{1, 1}, {2, 2}}, {{2, 2}, {1, 1}}, {{3, 1}}},
	TestID -> "SystemB-complete-runs"
]

VerificationTest[
	{StringRewritingRun[systemB, "AB", {{3, 1}}], StringRewritingRun[systemB, "AB", {{1, 1}, {2, 2}}]},
	{
		<|"States" -> {"AB", "XY"}, "ConsumedFrom" -> {{0, 0}}|>,
		<|"States" -> {"AB", "XB", "XY"}, "ConsumedFrom" -> {{0}, {0}}|>
	},
	TestID -> "SystemB-the-two-runs"
]

VerificationTest[
	{StringRewritingReachableNormalForms[systemB, "AB"], StringRewritingUnresolvedBranchPairs[systemB, "AB"]},
	{{"XY"}, {}},
	TestID -> "SystemB-one-normal-form"
]

VerificationTest[
	StringRewritingCriticalOverlaps[systemB],
	{
		<|"Overlap" -> "AB", "Events" -> {{1, 1}, {3, 1}}, "Reducts" -> {"XB", "XY"}|>,
		<|"Overlap" -> "AB", "Events" -> {{2, 2}, {3, 1}}, "Reducts" -> {"AY", "XY"}|>
	},
	TestID -> "SystemB-critical-pairs"
]

VerificationTest[
	TotalBranchPairCausalInvariantQ[systemB],
	True,
	TestID -> "SystemB-totally-branch-pair-causal-invariant"
]


(* === System A': the rule AA -> B, from AAA === *)

(* systemA'_terminatingFrom, systemA'_graphCausalInvariant *)
VerificationTest[
	{TerminatingQ[systemAPrime, "AAA"], GraphCausalInvariantQ[systemAPrime, "AAA"]},
	{True, True},
	TestID -> "SystemA'-terminating-graph-causal-invariant"
]

(* not_graphCausalInvariant_unique_normalForm: the normal forms BA and AB *)
VerificationTest[
	StringRewritingReachableNormalForms[systemAPrime, "AAA"],
	{"BA", "AB"},
	TestID -> "SystemA'-normal-forms"
]

(* systemA'_not_confluentFrom, systemA'_not_branchPairCausalInvariant *)
VerificationTest[
	{ConfluentQ[systemAPrime, "AAA"], BranchPairCausalInvariantQ[systemAPrime, "AAA"], TotalBranchPairCausalInvariantQ[systemAPrime]},
	{False, False, False},
	TestID -> "SystemA'-not-confluent"
]

VerificationTest[
	StringRewritingCriticalOverlaps[systemAPrime],
	{<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"BA", "AB"}|>},
	TestID -> "SystemA'-self-overlap"
]


(* === System B': the rule AA -> A, from AAAA === *)

(* systemB'_terminatingFrom, systemB'_confluentFrom, systemB'_branchPairCausalInvariant *)
VerificationTest[
	{TerminatingQ[systemBPrime, "AAAA"], ConfluentQ[systemBPrime, "AAAA"], BranchPairCausalInvariantQ[systemBPrime, "AAAA"]},
	{True, True, True},
	TestID -> "SystemB'-terminating-confluent"
]

(* systemB'_totalBranchPairCausalInvariant: every branch pair of every string resolves *)
VerificationTest[
	TotalBranchPairCausalInvariantQ[systemBPrime],
	True,
	TestID -> "SystemB'-totally-branch-pair-causal-invariant"
]

VerificationTest[
	StringRewritingCriticalOverlaps[systemBPrime],
	{<|"Overlap" -> "AAA", "Events" -> {{1, 1}, {1, 2}}, "Reducts" -> {"AA", "AA"}|>},
	TestID -> "SystemB'-self-overlap-joins-at-once"
]

(* systemB'_leftToRight_complete, systemB'_pairsFirst_complete *)
VerificationTest[
	{
		SubsetQ[StringRewritingCompleteRuns[systemBPrime, "AAAA"], {leftToRight, pairsFirst}],
		Map[Function[run, StringRewritingEvents[systemBPrime, Last[StringRewritingRun[systemBPrime, "AAAA", run]["States"]]]], {leftToRight, pairsFirst}]
	},
	{True, {{}, {}}},
	TestID -> "SystemB'-two-complete-runs"
]

VerificationTest[
	Length[StringRewritingCompleteRuns[systemBPrime, "AAAA"]],
	6,
	TestID -> "SystemB'-six-complete-runs"
]

VerificationTest[
	{StringRewritingRun[systemBPrime, "AAAA", leftToRight], StringRewritingRun[systemBPrime, "AAAA", pairsFirst]},
	{
		<|"States" -> {"AAAA", "AAA", "AA", "A"}, "ConsumedFrom" -> {{0, 0}, {1, 0}, {2, 0}}|>,
		<|"States" -> {"AAAA", "AAA", "AA", "A"}, "ConsumedFrom" -> {{0, 0}, {0, 0}, {1, 2}}|>
	},
	TestID -> "SystemB'-runs-consumed-from"
]

(* systemB'_leftToRight_path, systemB'_pairsFirst_no_path: the chain 1 -> 2 -> 3 and the V 1 -> 3 <- 2 *)
VerificationTest[
	{EdgeList[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight]], EdgeList[StringRewritingCausalGraph[systemBPrime, "AAAA", pairsFirst]]},
	{{DirectedEdge[1, 2], DirectedEdge[2, 3]}, {DirectedEdge[1, 3], DirectedEdge[2, 3]}},
	TestID -> "SystemB'-chain-and-V"
]

(* systemB'_causalGraphs_not_iso *)
VerificationTest[
	IsomorphicGraphQ[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight], StringRewritingCausalGraph[systemBPrime, "AAAA", pairsFirst]],
	False,
	TestID -> "SystemB'-causal-graphs-not-isomorphic"
]

(* systemB'_causalOrders_not_iso *)
VerificationTest[
	IsomorphicGraphQ[
		TransitiveClosureGraph[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight]],
		TransitiveClosureGraph[StringRewritingCausalGraph[systemBPrime, "AAAA", pairsFirst]]
	],
	False,
	TestID -> "SystemB'-causal-orders-not-isomorphic"
]

(* systemB'_leftToRight_not_transitive: 1 -> 2 and 2 -> 3, but not 1 -> 3 *)
VerificationTest[
	EdgeQ[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight], DirectedEdge[1, 3]],
	False,
	TestID -> "SystemB'-direct-dependency-not-transitive"
]

(* systemB'_not_graphCausalInvariant *)
VerificationTest[
	GraphCausalInvariantQ[systemBPrime, "AAAA"],
	False,
	TestID -> "SystemB'-not-graph-causal-invariant"
]

VerificationTest[
	Sort[EdgeList[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight, "InitialEvent" -> True]]],
	Sort[{DirectedEdge[0, 1], DirectedEdge[0, 2], DirectedEdge[1, 2], DirectedEdge[0, 3], DirectedEdge[2, 3]}],
	TestID -> "SystemB'-initial-event"
]

VerificationTest[
	VertexList[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight, "InitialEvent" -> True]],
	{0, 1, 2, 3},
	TestID -> "SystemB'-initial-event-vertices"
]


(* === System Four: rules B -> A, B -> C, C -> B and C -> X, from B === *)

(* systemFour_branchPairCausalInvariant *)
VerificationTest[
	{LocallyConfluentQ[systemFour, "B"], BranchPairCausalInvariantQ[systemFour, "B"]},
	{True, True},
	TestID -> "SystemFour-locally-confluent"
]

(* systemFour_not_confluentFrom *)
VerificationTest[
	{ConfluentQ[systemFour, "B"], StringRewritingReachableNormalForms[systemFour, "B"]},
	{False, {"A", "X"}},
	TestID -> "SystemFour-not-confluent"
]

VerificationTest[
	TerminatingQ[systemFour, "B"],
	False,
	TestID -> "SystemFour-not-terminating"
]

(* its state graph is the four-object relation of Rewriting.lean *)
VerificationTest[
	IsomorphicGraphQ[
		Graph[Replace[EdgeList[StringRewritingStateGraph[systemFour, "B"]], DirectedEdge[a_, b_, _] :> DirectedEdge[a, b], {1}]],
		Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}]
	],
	True,
	TestID -> "SystemFour-state-graph-is-the-four-objects"
]

VerificationTest[
	TotalBranchPairCausalInvariantQ[systemFour],
	True,
	TestID -> "SystemFour-totally-branch-pair-causal-invariant"
]

(* graph causal invariance compares complete runs only, and is decided only where the rules terminate *)
VerificationTest[
	MatchQ[GraphCausalInvariantQ[systemFour, "B"], _GraphCausalInvariantQ],
	True,
	{GraphCausalInvariantQ::nonterm},
	TestID -> "SystemFour-graph-causal-invariance-not-decided"
]

VerificationTest[
	MatchQ[StringRewritingCompleteRuns[systemFour, "B"], Failure["NotTerminating", _]],
	True,
	TestID -> "SystemFour-complete-runs-Failure"
]


(* === A system that does not terminate and never cycles: A -> AA, from A === *)

VerificationTest[
	MatchQ[TerminatingQ[growth, "A", "StateLimit" -> 50], _TerminatingQ],
	True,
	{TerminatingQ::statelimit},
	TestID -> "Growth-TerminatingQ-unevaluated"
]

VerificationTest[
	MatchQ[ConfluentQ[growth, "A", "StateLimit" -> 50], _ConfluentQ],
	True,
	{ConfluentQ::statelimit},
	TestID -> "Growth-ConfluentQ-unevaluated"
]

VerificationTest[
	MatchQ[LocallyConfluentQ[growth, "A", "StateLimit" -> 50], _LocallyConfluentQ],
	True,
	{LocallyConfluentQ::statelimit},
	TestID -> "Growth-LocallyConfluentQ-unevaluated"
]

VerificationTest[
	MatchQ[BranchPairCausalInvariantQ[growth, "A", "StateLimit" -> 50], _BranchPairCausalInvariantQ],
	True,
	{BranchPairCausalInvariantQ::statelimit},
	TestID -> "Growth-BranchPairCausalInvariantQ-unevaluated"
]

VerificationTest[
	MatchQ[GraphCausalInvariantQ[growth, "A", "StateLimit" -> 50], _GraphCausalInvariantQ],
	True,
	{GraphCausalInvariantQ::statelimit},
	TestID -> "Growth-GraphCausalInvariantQ-unevaluated"
]

(* the default limit gives up in reasonable time too *)
VerificationTest[
	MatchQ[TerminatingQ[growth, "A"], _TerminatingQ],
	True,
	{TerminatingQ::statelimit},
	TestID -> "Growth-default-limit",
	TimeConstraint -> 120
]

VerificationTest[
	{
		MatchQ[StringRewritingReachableNormalForms[growth, "A", "StateLimit" -> 50], Failure["StateLimitReached", _]],
		MatchQ[StringRewritingStateGraph[growth, "A", "StateLimit" -> 50], Failure["StateLimitReached", _]],
		MatchQ[StringRewritingUnresolvedBranchPairs[growth, "A", "StateLimit" -> 50], Failure["StateLimitReached", _]]
	},
	{True, True, True},
	TestID -> "Growth-functions-give-Failure"
]

VerificationTest[
	With[{graph = StringRewritingStateGraph[growth, "A", 3]}, {VertexList[graph], EdgeCount[graph]}],
	{{"A", "AA", "AAA", "AAAA"}, 6},
	TestID -> "Growth-state-graph-within-3-steps"
]

(* no two left-hand sides overlap, so every branch pair commutes: decided through the critical pairs *)
VerificationTest[
	{StringRewritingCriticalOverlaps[growth], TotalBranchPairCausalInvariantQ[growth]},
	{{}, True},
	TestID -> "Growth-totally-branch-pair-causal-invariant"
]

(* the critical pair (AA, B) on A: B is a normal form, and AA never reaches it, but its states never end *)
VerificationTest[
	MatchQ[TotalBranchPairCausalInvariantQ[{"A" -> "AA", "A" -> "B"}, "StateLimit" -> 30], _TotalBranchPairCausalInvariantQ],
	True,
	{TotalBranchPairCausalInvariantQ::joinlimit},
	TestID -> "Critical-pair-join-not-decided"
]


(* === events, successors and state graphs === *)

VerificationTest[
	{StringRewritingEvents[systemBPrime, "AAAA"], StringRewritingSuccessors[systemBPrime, "AAAA"]},
	{{{1, 1}, {1, 2}, {1, 3}}, {"AAA"}},
	TestID -> "Events-overlapping-occurrences"
]

VerificationTest[
	{StringRewritingEvents[systemB, "AB"], StringRewritingSuccessors[systemB, "AB"]},
	{{{1, 1}, {2, 2}, {3, 1}}, {"XB", "AY", "XY"}},
	TestID -> "Events-by-rule-then-position"
]

VerificationTest[
	With[{graph = StringRewritingStateGraph[systemBPrime, "AAAA"]}, {VertexList[graph], EdgeCount[graph], MemberQ[EdgeList[graph], DirectedEdge["AAAA", "AAA", {1, 2}]]}],
	{{"AAAA", "AAA", "AA", "A"}, 6, True},
	TestID -> "State-graph-an-edge-per-event"
]

VerificationTest[
	With[{graph = StringRewritingStateGraph[systemBPrime, "AAAA", 1]}, {VertexList[graph], EdgeList[graph]}],
	{{"AAAA", "AAA"}, {DirectedEdge["AAAA", "AAA", {1, 1}], DirectedEdge["AAAA", "AAA", {1, 2}], DirectedEdge["AAAA", "AAA", {1, 3}]}},
	TestID -> "State-graph-within-1-step"
]

VerificationTest[
	With[{graph = StringRewritingStateGraph[systemBPrime, "AAAA", 0]}, {VertexList[graph], EdgeCount[graph]}],
	{{"AAAA"}, 0},
	TestID -> "State-graph-within-0-steps"
]

(* the predicates on a state graph agree with the rules forms *)
VerificationTest[
	With[{graph = StringRewritingStateGraph[systemFour, "B"]}, {TerminatingQ[graph, "B"], LocallyConfluentQ[graph, "B"], ConfluentQ[graph, "B"]}],
	{False, True, False},
	TestID -> "State-graph-as-a-relation"
]

(* the pictures: the Wolfram Physics Project's styles (the Function Repository's WolframPhysicsProjectStyleData,
   "StatesGraph" and "CausalGraph"), a size bounded on both sides, and the options of Graph taking precedence *)
VerificationTest[
	With[{graph = StringRewritingStateGraph[{"AA" -> "A"}, "AAAA"]},
		{
			AnnotationValue[{graph, "AAA"}, VertexStyle],
			Options[graph, EdgeStyle],
			MatchQ[Options[graph, VertexShapeFunction], {VertexShapeFunction -> {_Function}}],
			Options[graph, ImageSize]
		}
	],
	{
		Directive[Opacity[0.7], Hue[0.62, 0.45, 0.87]],
		{EdgeStyle -> {Hue[0.75, 0, 0.35]}},
		True,
		{ImageSize -> {UpTo[360], UpTo[300]}}
	},
	TestID -> "State-graph-in-the-project-style"
]

VerificationTest[
	With[{graph = StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight, "InitialEvent" -> True]},
		{
			AnnotationValue[{graph, 0}, VertexStyle],
			AnnotationValue[{graph, 2}, VertexStyle],
			Options[graph, EdgeStyle],
			Options[graph, ImageSize]
		}
	],
	{
		Directive[RGBColor[0.259, 0.576, 1], EdgeForm[{RGBColor[0.259, 0.576, 1], Opacity[1]}]],
		Directive[Hue[0.11, 1, 0.97], EdgeForm[{Hue[0.11, 1, 0.97], Opacity[1]}]],
		{EdgeStyle -> {Hue[0, 1, 0.56]}},
		{ImageSize -> {UpTo[360], UpTo[300]}}
	},
	TestID -> "Causal-graph-in-the-project-style"
]

VerificationTest[
	{
		Options[StringRewritingCausalGraph[systemBPrime, "AAAA", leftToRight, VertexStyle -> Red, ImageSize -> 120], {VertexStyle, ImageSize}],
		Options[StringRewritingStateGraph[{"AA" -> "A"}, "AAAA", EdgeStyle -> Gray, ImageSize -> {UpTo[200], UpTo[200]}], {EdgeStyle, ImageSize}]
	},
	{
		{VertexStyle -> {Red}, ImageSize -> 120},
		{EdgeStyle -> {Gray}, ImageSize -> {UpTo[200], UpTo[200]}}
	},
	TestID -> "Graph-options-take-precedence"
]

VerificationTest[
	{StringRewritingEvents["AA" -> "A", "AAA"], TerminatingQ["AA" -> "A", "AAAA"]},
	{{{1, 1}, {1, 2}}, True},
	TestID -> "A-single-rule-is-a-list-of-one"
]


(* === edge cases === *)

(* an event that does not apply *)
VerificationTest[
	With[{failure = StringRewritingRun[systemBPrime, "A", {{1, 1}}]}, {FailureQ[failure], failure["Tag"], failure["MessageParameters"]}],
	{True, "EventNotApplicable", {1, {1, 1}, "A"}},
	TestID -> "Run-event-does-not-apply"
]

VerificationTest[
	{
		StringRewritingRun[systemBPrime, "AAAA", {{1, 1}, {2, 1}}]["MessageParameters"],
		StringRewritingRun[systemBPrime, "AAAA", {{1, 4}}]["MessageParameters"],
		StringRewritingRun[systemBPrime, "AAAA", {{1, 3}, {1, 3}}]["MessageParameters"]
	},
	{{2, {2, 1}, "AAA"}, {1, {1, 4}, "AAAA"}, {2, {1, 3}, "AAA"}},
	TestID -> "Run-names-the-first-event-that-does-not-apply"
]

VerificationTest[
	MatchQ[StringRewritingCausalGraph[systemBPrime, "AA", {{1, 1}, {1, 1}}], Failure["EventNotApplicable", _]],
	True,
	TestID -> "Causal-graph-event-does-not-apply"
]

VerificationTest[
	StringRewritingRun[systemBPrime, "AAAA", {}],
	<|"States" -> {"AAAA"}, "ConsumedFrom" -> {}|>,
	TestID -> "Run-of-no-events"
]

(* the empty rule list: no event applies anywhere *)
VerificationTest[
	{
		StringRewritingEvents[{}, "AB"],
		StringRewritingSuccessors[{}, "AB"],
		StringRewritingReachableNormalForms[{}, "AB"],
		StringRewritingCompleteRuns[{}, "AB"],
		StringRewritingCriticalOverlaps[{}]
	},
	{{}, {}, {"AB"}, {{}}, {}},
	TestID -> "Empty-rules-functions"
]

VerificationTest[
	{
		TerminatingQ[{}, "AB"],
		LocallyConfluentQ[{}, "AB"],
		ConfluentQ[{}, "AB"],
		GraphCausalInvariantQ[{}, "AB"],
		BranchPairCausalInvariantQ[{}, "AB"],
		TotalBranchPairCausalInvariantQ[{}]
	},
	{True, True, True, True, True, True},
	TestID -> "Empty-rules-predicates"
]

VerificationTest[
	{VertexList[StringRewritingStateGraph[{}, "AB"]], EdgeCount[StringRewritingStateGraph[{}, "AB"]], EdgeCount[StringRewritingCausalGraph[{}, "AB", {}]]},
	{{"AB"}, 0, 0},
	TestID -> "Empty-rules-graphs"
]

(* a rule with an empty right-hand side, down to the empty string *)
VerificationTest[
	{
		StringRewritingEvents[{"A" -> ""}, "AA"],
		StringRewritingSuccessors[{"A" -> ""}, "AA"],
		StringRewritingReachableNormalForms[{"A" -> ""}, "AA"],
		StringRewritingCompleteRuns[{"A" -> ""}, "AA"],
		StringRewritingRun[{"A" -> ""}, "AA", {{1, 2}, {1, 1}}]
	},
	{
		{{1, 1}, {1, 2}},
		{"A"},
		{""},
		{{{1, 1}, {1, 1}}, {{1, 2}, {1, 1}}},
		<|"States" -> {"AA", "A", ""}, "ConsumedFrom" -> {{0}, {0}}|>
	},
	TestID -> "Empty-right-hand-side"
]

VerificationTest[
	{TerminatingQ[{"A" -> ""}, "AA"], ConfluentQ[{"A" -> ""}, "AA"], GraphCausalInvariantQ[{"A" -> ""}, "AA"], TotalBranchPairCausalInvariantQ[{"A" -> ""}]},
	{True, True, True, True},
	TestID -> "Empty-right-hand-side-predicates"
]

(* a rule with an empty left-hand side applies at every position, the end included *)
VerificationTest[
	{StringRewritingEvents[{"" -> "B"}, "A"], StringRewritingSuccessors[{"" -> "B"}, "A"], StringRewritingRun[{"" -> "B"}, "A", {{1, 2}}]},
	{{{1, 1}, {1, 2}}, {"BA", "AB"}, <|"States" -> {"A", "AB"}, "ConsumedFrom" -> {{}}|>},
	TestID -> "Empty-left-hand-side"
]

VerificationTest[
	{TerminatingQ[{"" -> ""}, "A"], StringRewritingCriticalOverlaps[{"" -> "B", "AC" -> "D"}]},
	{False, {<|"Overlap" -> "AC", "Events" -> {{1, 2}, {2, 1}}, "Reducts" -> {"ABC", "D"}|>}},
	TestID -> "Empty-left-hand-side-cycle-and-critical-pair"
]

(* the run limit *)
VerificationTest[
	MatchQ[GraphCausalInvariantQ[systemBPrime, "AAAA", "RunLimit" -> 5], _GraphCausalInvariantQ],
	True,
	{GraphCausalInvariantQ::runlimit},
	TestID -> "Run-limit-predicate-unevaluated"
]

VerificationTest[
	MatchQ[StringRewritingCompleteRuns[systemBPrime, "AAAA", "RunLimit" -> 5], Failure["RunLimitReached", _]],
	True,
	TestID -> "Run-limit-Failure"
]

(* an invalid limit *)
VerificationTest[
	MatchQ[ConfluentQ[systemA, "A", "StateLimit" -> -1], _ConfluentQ],
	True,
	{ConfluentQ::optlimit},
	TestID -> "Invalid-limit-predicate-unevaluated"
]

VerificationTest[
	MatchQ[StringRewritingReachableNormalForms[systemA, "A", "StateLimit" -> "many"], _StringRewritingReachableNormalForms],
	True,
	{StringRewritingReachableNormalForms::optlimit},
	TestID -> "Invalid-limit-function-unevaluated"
]

(* arguments that are not a rewriting question: False from a predicate, unevaluated from a function *)
VerificationTest[
	{TerminatingQ[{"A" -> 1}, "A"], GraphCausalInvariantQ[5], BranchPairCausalInvariantQ[systemA, 1], TotalBranchPairCausalInvariantQ[systemA, 3]},
	{False, False, False, False},
	TestID -> "Ill-typed-predicates-give-False"
]

(* well-typed questions without a definition here return unevaluated, never False *)
VerificationTest[
	{
		MatchQ[TerminatingQ[systemBPrime], _TerminatingQ],
		MatchQ[ConfluentQ[systemBPrime], _ConfluentQ],
		MatchQ[TotalBranchPairCausalInvariantQ[systemBPrime, "AAAA"], _TotalBranchPairCausalInvariantQ],
		MatchQ[GraphCausalInvariantQ[Graph[{1 -> 2}], 1], _GraphCausalInvariantQ]
	},
	{True, True, True, True},
	TestID -> "Undefined-forms-unevaluated"
]

VerificationTest[
	{
		MatchQ[StringRewritingEvents[5, "A"], _StringRewritingEvents],
		MatchQ[StringRewritingRun[systemA, "A", {{0, 1}}], _StringRewritingRun],
		MatchQ[StringRewritingRun[systemA, "A", {1, 1}], _StringRewritingRun],
		MatchQ[StringRewritingStateGraph[systemA, "A", -1], _StringRewritingStateGraph],
		MatchQ[StringRewritingCriticalOverlaps[{"A" :> "B"}], _StringRewritingCriticalOverlaps]
	},
	{True, True, True, True, True},
	TestID -> "Non-matching-functions-unevaluated"
]


(* === random systems against the definitions === *)

randomWord[shortest_Integer, longest_Integer] := StringJoin[RandomChoice[{"A", "B"}, RandomInteger[{shortest, longest}]]]

(* any rules, empty sides included *)
randomRules[] := Table[randomWord[0, 2] -> randomWord[0, 2], RandomInteger[{1, 3}]]

(* rules that shorten the string, so every system terminates from every string (terminating_of_length_lt) *)
shorteningRules[] := Table[With[{lhs = randomWord[1, 3]}, lhs -> randomWord[0, StringLength[lhs] - 1]], RandomInteger[{1, 3}]]

{randomSystems, shorteningSystems} = BlockRandom[
	{Table[randomRules[], 100], Table[shorteningRules[], 60]},
	RandomSeeding -> 20261215
]

shortStrings = Catenate[Table[Map[StringJoin, Tuples[{"A", "B"}, n]], {n, 0, 5}]]

(* the events by the definition, position by position (Lean's enabled and applyEvent) *)
definitionEvents[rules_, s_] := Catenate @ Catenate @ Table[
	With[{lhs = First[rules[[i]]]},
		If[p + StringLength[lhs] - 1 <= StringLength[s] && StringTake[s, {p, p + StringLength[lhs] - 1}] === lhs, {{i, p}}, {}]
	],
	{i, Length[rules]},
	{p, StringLength[s] + 1}
]

definitionApply[rules_, s_, {i_, p_}] := StringJoin[StringTake[s, p - 1], Last[rules[[i]]], StringDrop[s, p - 1 + StringLength[First[rules[[i]]]]]]

(* every complete run, depth first in the order of the events (Lean's runsUpTo and IsCompleteRun) *)
definitionCompleteRuns[rules_, s_] := With[{events = definitionEvents[rules, s]},
	If[events === {},
		{{}},
		Catenate[Map[Function[event, Map[Function[run, Prepend[run, event]], definitionCompleteRuns[rules, definitionApply[rules, s, event]]]], events]]
	]
]

VerificationTest[
	Select[
		Tuples[{randomSystems, Take[shortStrings, 31]}],
		Function[case, StringRewritingEvents[First[case], Last[case]] =!= definitionEvents[First[case], Last[case]]]
	],
	{},
	TestID -> "Random-events-match-definition"
]

VerificationTest[
	Select[
		Tuples[{randomSystems, Take[shortStrings, 31]}],
		Function[case,
			StringRewritingSuccessors[First[case], Last[case]] =!=
				DeleteDuplicates[Map[Function[event, definitionApply[First[case], Last[case], event]], definitionEvents[First[case], Last[case]]]]
		]
	],
	{},
	TestID -> "Random-successors-match-definition"
]

VerificationTest[
	Select[
		Tuples[{shorteningSystems, Take[shortStrings, 15]}],
		Function[case, StringRewritingCompleteRuns[First[case], Last[case]] =!= definitionCompleteRuns[First[case], Last[case]]]
	],
	{},
	TestID -> "Random-complete-runs-match-definition"
]

(* the critical pair lemma: every branch pair of every string resolves exactly when every branch pair of
   every string up to length 5 does, which holds every overlap of left-hand sides of length 3 or less *)
VerificationTest[
	Select[
		shorteningSystems,
		Function[rules, TotalBranchPairCausalInvariantQ[rules] =!= AllTrue[shortStrings, Function[s, LocallyConfluentQ[rules, s]]]]
	],
	{},
	TestID -> "Random-total-branch-pair-matches-every-string"
]

VerificationTest[
	Union[Map[TotalBranchPairCausalInvariantQ, shorteningSystems]],
	{False, True},
	TestID -> "Random-total-branch-pair-both-answers"
]

(* Newman's lemma on terminating systems: locally confluent and confluent agree *)
VerificationTest[
	Select[
		Tuples[{shorteningSystems, Take[shortStrings, 31]}],
		Function[case, ! TerminatingQ[First[case], Last[case]] || LocallyConfluentQ[First[case], Last[case]] =!= ConfluentQ[First[case], Last[case]]]
	],
	{},
	TestID -> "Random-Newman"
]

(* graph causal invariance as the public functions compute it: the causal graphs of the complete runs *)
VerificationTest[
	Select[
		Tuples[{shorteningSystems, Take[shortStrings, 15]}],
		Function[case,
			With[{graphs = Map[Function[run, StringRewritingCausalGraph[First[case], Last[case], run]], StringRewritingCompleteRuns[First[case], Last[case]]]},
				GraphCausalInvariantQ[First[case], Last[case]] =!= AllTrue[graphs, Function[graph, IsomorphicGraphQ[First[graphs], graph]]]
			]
		]
	],
	{},
	TestID -> "Random-graph-causal-invariance-matches-causal-graphs"
]

VerificationTest[
	AllTrue[
		Tuples[{shorteningSystems, Take[shortStrings, 15]}],
		Function[case,
			AllTrue[
				{
					TerminatingQ[First[case], Last[case]],
					LocallyConfluentQ[First[case], Last[case]],
					ConfluentQ[First[case], Last[case]],
					GraphCausalInvariantQ[First[case], Last[case]],
					BranchPairCausalInvariantQ[First[case], Last[case]]
				},
				BooleanQ
			]
		]
	],
	True,
	TestID -> "Random-terminating-answers-are-Booleans"
]

(* on any rules a predicate gives a Boolean or returns unevaluated, never anything else *)
VerificationTest[
	AllTrue[
		Tuples[{randomSystems, Take[shortStrings, 7]}],
		Function[case,
			AllTrue[
				Quiet[
					{
						TerminatingQ[First[case], Last[case], "StateLimit" -> 40],
						ConfluentQ[First[case], Last[case], "StateLimit" -> 40],
						GraphCausalInvariantQ[First[case], Last[case], "StateLimit" -> 40]
					},
					{TerminatingQ::statelimit, ConfluentQ::statelimit, GraphCausalInvariantQ::statelimit, GraphCausalInvariantQ::nonterm, GraphCausalInvariantQ::runlimit}
				],
				Function[answer, BooleanQ[answer] || MatchQ[answer, _TerminatingQ | _ConfluentQ | _GraphCausalInvariantQ]]
			]
		]
	],
	True,
	TestID -> "Random-answers-Boolean-or-unevaluated"
]
