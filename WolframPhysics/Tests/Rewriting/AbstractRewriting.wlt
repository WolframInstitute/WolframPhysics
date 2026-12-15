(* ::Package:: *)

(* Tests for Kernel/Rewriting/AbstractRewriting.wl: TerminatingQ, LocallyConfluentQ and ConfluentQ on a
   finite Graph taken as a rewriting relation. The four-object relation is the one of
   formal/WolframPhysicsProofs/Rewriting.lean (fourStep_locallyConfluent, fourStep_not_confluent).
   The random graphs check the decisions against the definitions computed pair by pair, and Newman's
   lemma (newman, newman_from) as a property of the answers.
   Run with: wolframscript -file scripts/run_tests.wls WolframPhysics/Tests/Rewriting/AbstractRewriting.wlt *)

Scan[
	PacletDirectoryLoad,
	Select[
		{Directory[], FileNameJoin[{Directory[], "WolframPhysics"}]},
		FileExistsQ[FileNameJoin[{#, "PacletInfo.wl"}]] &
	]
]

Needs["WolframInstitute`WolframPhysics`"]


(* === the four-object relation b -> a, b -> c, c -> b, c -> d === *)

fourObjects = Graph[{"b" -> "a", "b" -> "c", "c" -> "b", "c" -> "d"}]

VerificationTest[
	LocallyConfluentQ[fourObjects],
	True,
	TestID -> "FourObjects-locally-confluent"
]

VerificationTest[
	ConfluentQ[fourObjects],
	False,
	TestID -> "FourObjects-not-confluent"
]

VerificationTest[
	TerminatingQ[fourObjects],
	False,
	TestID -> "FourObjects-not-terminating"
]

VerificationTest[
	{LocallyConfluentQ[fourObjects, "b"], ConfluentQ[fourObjects, "b"], TerminatingQ[fourObjects, "b"]},
	{True, False, False},
	TestID -> "FourObjects-from-b"
]

(* a and d are normal forms: from either, nothing happens *)
VerificationTest[
	{LocallyConfluentQ[fourObjects, "a"], ConfluentQ[fourObjects, "a"], TerminatingQ[fourObjects, "d"]},
	{True, True, True},
	TestID -> "FourObjects-from-a-normal-form"
]


(* === small relations === *)

diamond = Graph[{1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4}]

VerificationTest[
	{TerminatingQ[diamond], LocallyConfluentQ[diamond], ConfluentQ[diamond]},
	{True, True, True},
	TestID -> "Diamond-terminating-confluent"
]

fork = Graph[{1 -> 2, 1 -> 3}]

VerificationTest[
	{TerminatingQ[fork], LocallyConfluentQ[fork], ConfluentQ[fork]},
	{True, False, False},
	TestID -> "Fork-not-locally-confluent"
]

(* the fork from a leaf: the relation restricted to what is reachable from the start *)
VerificationTest[
	{LocallyConfluentQ[fork, 2], ConfluentQ[fork, 3]},
	{True, True},
	TestID -> "Fork-from-a-leaf"
]

VerificationTest[
	{TerminatingQ[Graph[{1 -> 1}]], ConfluentQ[Graph[{1 -> 1}]], LocallyConfluentQ[Graph[{1 -> 1}]]},
	{False, True, True},
	TestID -> "Self-loop-not-terminating"
]

(* an undirected edge is a step each way *)
VerificationTest[
	{TerminatingQ[Graph[{1 <-> 2}]], ConfluentQ[Graph[{1 <-> 2}]], TerminatingQ[Graph[{1 <-> 2, 2 -> 3}], 3]},
	{False, True, True},
	TestID -> "Undirected-edge-both-ways"
]

(* tags and parallel edges are ignored: two steps 1 -> 2 are one relation *)
VerificationTest[
	{TerminatingQ[Graph[{DirectedEdge[1, 2, "x"], DirectedEdge[1, 2, "y"]}]], LocallyConfluentQ[Graph[{DirectedEdge[1, 2, "x"], DirectedEdge[1, 2, "y"]}]]},
	{True, True},
	TestID -> "Tagged-parallel-edges"
]

VerificationTest[
	{TerminatingQ[Graph[{}]], LocallyConfluentQ[Graph[{}]], ConfluentQ[Graph[{}]]},
	{True, True, True},
	TestID -> "Empty-graph-vacuous"
]

(* a two-cycle with an exit on each side: locally confluent, not confluent, not terminating *)
VerificationTest[
	With[{g = Graph[{1 -> 2, 2 -> 1, 1 -> "x", 2 -> "y"}]}, {LocallyConfluentQ[g], ConfluentQ[g], TerminatingQ[g]}],
	{True, False, False},
	TestID -> "Two-cycle-with-exits"
]

(* a terminal cycle is a single bottom component: confluent though not terminating *)
VerificationTest[
	With[{g = Graph[{0 -> 1, 0 -> 2, 1 -> 2, 2 -> 1}]}, {ConfluentQ[g], TerminatingQ[g]}],
	{True, False},
	TestID -> "Terminal-cycle-confluent"
]

(* vertices that are lists are vertices, not lists of vertices *)
VerificationTest[
	With[{g = Graph[{DirectedEdge[{1, 2}, {3}], DirectedEdge[{1, 2}, {4}]}]}, {ConfluentQ[g, {1, 2}], ConfluentQ[g, {3}], TerminatingQ[g, {1, 2}]}],
	{False, True, True},
	TestID -> "List-vertices"
]

VerificationTest[
	ConfluentQ[Graph[{1 -> 2}], "StateLimit" -> 5],
	True,
	TestID -> "Graph-form-ignores-the-option"
]


(* === arguments that are not a rewriting question === *)

VerificationTest[
	{TerminatingQ[5], ConfluentQ["a"], LocallyConfluentQ[], TerminatingQ[{1, 2}, 1]},
	{False, False, False, False},
	TestID -> "Ill-typed-gives-False"
]

VerificationTest[
	{TerminatingQ[diamond, 7], ConfluentQ[diamond, "b"], LocallyConfluentQ[diamond, 1, 2]},
	{False, False, False},
	TestID -> "Start-not-a-vertex-gives-False"
]


(* === against the definitions === *)

(* The definitions, pair by pair, from the reachable sets: a and b join when their reachable sets
   meet; Confluent asks it of any two objects reachable from one, LocallyConfluent of any two one-step
   reducts. *)
reachable[g_, v_] := VertexOutComponent[g, {v}]

joinQ[g_, a_, b_] := IntersectingQ[reachable[g, a], reachable[g, b]]

successorsOf[g_, v_] := DeleteDuplicates[Cases[EdgeList[g], DirectedEdge[v, w_] :> w]]

definitionConfluentQ[g_] := AllTrue[VertexList[g], Function[a, AllTrue[Tuples[reachable[g, a], 2], Function[pair, joinQ[g, First[pair], Last[pair]]]]]]

definitionLocallyConfluentQ[g_] := AllTrue[VertexList[g], Function[a, AllTrue[Tuples[successorsOf[g, a], 2], Function[pair, joinQ[g, First[pair], Last[pair]]]]]]

definitionConfluentFromQ[g_, v_] := AllTrue[Tuples[reachable[g, v], 2], Function[pair, joinQ[g, First[pair], Last[pair]]]]

(* no infinite path: no vertex lies on a cycle, a self-loop included *)
definitionTerminatingQ[g_] := NoneTrue[VertexList[g], Function[a, MemberQ[Catenate[Map[Function[b, reachable[g, b]], successorsOf[g, a]]], a]]]

(* random relations on up to 7 objects, self-loops and parallel steps included, after the fixed ones above *)
randomGraph[] := With[{n = RandomInteger[{1, 7}]},
	Graph[Range[n], Map[Apply[DirectedEdge], RandomChoice[Tuples[Range[n], 2], RandomInteger[{0, 10}]]]]
]

randomGraphs = Join[
	{fourObjects, diamond, fork, Graph[{1 -> 1}], Graph[{1 -> 2, 2 -> 1, 1 -> "x", 2 -> "y"}]},
	BlockRandom[Table[randomGraph[], 300], RandomSeeding -> 20261215]
]

VerificationTest[
	Select[randomGraphs, Function[g, ConfluentQ[g] =!= definitionConfluentQ[g]]],
	{},
	TestID -> "Random-ConfluentQ-matches-definition"
]

VerificationTest[
	Select[randomGraphs, Function[g, LocallyConfluentQ[g] =!= definitionLocallyConfluentQ[g]]],
	{},
	TestID -> "Random-LocallyConfluentQ-matches-definition"
]

VerificationTest[
	Select[randomGraphs, Function[g, TerminatingQ[g] =!= definitionTerminatingQ[g]]],
	{},
	TestID -> "Random-TerminatingQ-matches-definition"
]

VerificationTest[
	Select[randomGraphs, Function[g, AnyTrue[VertexList[g], Function[v, ConfluentQ[g, v] =!= definitionConfluentFromQ[g, v]]]]],
	{},
	TestID -> "Random-ConfluentQ-from-a-vertex-matches-definition"
]

VerificationTest[
	AllTrue[randomGraphs, Function[g, AllTrue[VertexList[g], Function[v, AllTrue[{TerminatingQ[g, v], LocallyConfluentQ[g, v], ConfluentQ[g, v]}, BooleanQ]]]]],
	True,
	TestID -> "Random-answers-are-Booleans"
]

(* Newman's lemma: terminating and locally confluent from a vertex gives confluent from it *)
VerificationTest[
	Select[
		randomGraphs,
		Function[g, AnyTrue[VertexList[g], Function[v, TerminatingQ[g, v] && LocallyConfluentQ[g, v] && ! ConfluentQ[g, v]]]]
	],
	{},
	TestID -> "Random-Newman"
]

(* confluent gives locally confluent *)
VerificationTest[
	Select[randomGraphs, Function[g, ConfluentQ[g] && ! LocallyConfluentQ[g]]],
	{},
	TestID -> "Random-confluent-gives-locally-confluent"
]

(* the sample holds every combination that can occur, so the tests above are not vacuous *)
VerificationTest[
	Sort[DeleteDuplicates[Map[Function[g, {TerminatingQ[g], LocallyConfluentQ[g], ConfluentQ[g]}], randomGraphs]]],
	{{False, False, False}, {False, True, False}, {False, True, True}, {True, False, False}, {True, True, True}},
	TestID -> "Random-sample-covers-the-cases"
]
