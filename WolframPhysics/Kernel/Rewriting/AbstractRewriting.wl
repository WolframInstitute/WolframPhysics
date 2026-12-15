(* ::Package:: *)

(* WolframInstitute`WolframPhysics` :: Rewriting :: AbstractRewriting

   Termination, local confluence and confluence of a finite rewriting relation, decided exactly. The
   predicates compute the definitions of formal/WolframPhysicsProofs/Rewriting.lean: Terminating and
   TerminatingFrom, LocallyConfluent and LocallyConfluentFrom, Confluent and ConfluentFrom.

   A Graph is taken as a rewriting relation: its vertices are the objects, a directed edge a -> b is a
   step from a to b, an undirected edge is a step each way, and an edge tag is ignored. The string
   rewriting forms of the same predicates are defined in StringRewriting.wl, on the finite relation of
   the states reachable from a string; both forms reduce to the finite relation helpers here.

   Design: docs/notes/Formalization.md, "Wolfram Language interface", and docs/notes/CausalInvariance.md. *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[TerminatingQ]
PackageExported[LocallyConfluentQ]
PackageExported[ConfluentQ]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[relationGraph]
PackageScoped[relationTerminatingQ]
PackageScoped[relationLocallyConfluentQ]
PackageScoped[relationConfluentQ]
PackageScoped[relationUnresolvedBranchPairs]
PackageScoped[rewritingArgumentsQ]


(* ::Section:: *)
(*UsageMessages*)


TerminatingQ::usage = "TerminatingQ[rules, s] gives True when no infinite run of the string rewriting rules starts at the string s, and \
False when one does: the formal definition TerminatingFrom.\n\
TerminatingQ[g, v] gives True when no infinite path of steps of the graph g starts at its vertex v, and False otherwise.\n\
TerminatingQ[g] gives True when no infinite path of steps of g exists: the formal definition Terminating.\n\
The rules are a list of string rules lhs -> rhs. A graph is a rewriting relation: a directed edge is a step, an undirected edge a step each way. \
On a graph the answer is exact. TerminatingQ[rules, s] explores the states reachable from s: it gives True when the exploration completes \
without a cycle, False when it finds a cycle, \
and otherwise issues a message and returns unevaluated. The option \"StateLimit\" (default 1000) is the number of states explored before it gives up."

LocallyConfluentQ::usage = "LocallyConfluentQ[rules, s] gives True when every branch pair of every state reachable from the string s joins \
under the string rewriting rules, and False otherwise: the formal definition LocallyConfluentFrom.\n\
LocallyConfluentQ[g, v] gives True when any two one-step reducts of any vertex reachable from v in the graph g have a common reduct.\n\
LocallyConfluentQ[g] gives True when any two one-step reducts of any vertex of g have a common reduct: the formal definition LocallyConfluent.\n\
The rules are a list of string rules lhs -> rhs. A graph is a rewriting relation: a directed edge is a step, an undirected edge a step each way. \
On a graph the answer is exact. LocallyConfluentQ[rules, s] decides once the states reachable from s are all found, and otherwise issues a \
message and returns unevaluated. \
The option \"StateLimit\" (default 1000) is the number of states explored before it gives up."

ConfluentQ::usage = "ConfluentQ[rules, s] gives True when any two states reachable from a state reachable from the string s have a common \
reduct under the string rewriting rules, and False otherwise: the formal definition ConfluentFrom.\n\
ConfluentQ[g, v] gives True when any two vertices reachable from a vertex reachable from v in the graph g have a common reduct.\n\
ConfluentQ[g] gives True when any two vertices reachable from one vertex of g have a common reduct: the formal definition Confluent.\n\
The rules are a list of string rules lhs -> rhs. A graph is a rewriting relation: a directed edge is a step, an undirected edge a step each way. \
On a graph the answer is exact. ConfluentQ[rules, s] decides once the states reachable from s are all found, and otherwise issues a message \
and returns unevaluated. \
The option \"StateLimit\" (default 1000) is the number of states explored before it gives up."


(* ::Section:: *)
(*Options*)


(* The rules forms explore the reachable states up to this many (StringRewriting.wl); a graph is finite
   and the option has no effect on it. *)
Options[TerminatingQ] = {"StateLimit" -> 1000}

Options[LocallyConfluentQ] = {"StateLimit" -> 1000}

Options[ConfluentQ] = {"StateLimit" -> 1000}


(* ::Section:: *)
(*Function Definitions*)


(* ::Subsection:: *)
(*Finite relations*)


(* === finite relations === *)

(* A finite relation is an association from each object to the list of its distinct one-step reducts,
   in which every reduct is itself a key; an object with no reduct is a normal form. The four-object
   relation of Rewriting.lean: <|"b" -> {"a", "c"}, "c" -> {"b", "d"}, "a" -> {}, "d" -> {}|>. *)

(* the relation of a graph: a directed edge is a step, an undirected edge a step each way, a tag is ignored *)
graphRelation[g_?GraphQ] := Merge[
	{
		AssociationThread[VertexList[g], ConstantArray[{}, VertexCount[g]]],
		GroupBy[Catenate[Map[edgeSteps, EdgeList[g]]], First -> Last]
	},
	Composition[DeleteDuplicates, Catenate]
]

edgeSteps[DirectedEdge[a_, b_, ___]] := {{a, b}}
edgeSteps[UndirectedEdge[a_, b_, ___]] := {{a, b}, {b, a}}

(* the relation as a simple directed graph, for the built-in reachability and component functions; a
   reduct that is not a key (the unexplored states of a partial exploration) becomes a vertex too *)
relationGraph[relation_Association] := Graph[Keys[relation], Catenate[KeyValueMap[stepEdges, relation]]]

stepEdges[a_, reducts_List] := Map[Function[b, DirectedEdge[a, b]], reducts]

(* The relation restricted to the objects reachable from v. It is closed under steps, so each property
   "from v" of Rewriting.lean (TerminatingFrom, LocallyConfluentFrom, ConfluentFrom) is the same
   property of this restriction: ConfluentFrom quantifies over the objects reachable from v and the
   reducts of those, which are reachable from v too. *)
relationFrom[relation_Association, v_] := KeyTake[relation, VertexOutComponent[relationGraph[relation], {v}]]


(* === the decisions === *)

(* No infinite chain of steps. The relation is finite, so (Konig's lemma) an infinite chain exists
   exactly when a cycle does, a self-loop included. *)
relationTerminatingQ[relation_Association] := With[{graph = relationGraph[relation]},
	LoopFreeGraphQ[graph] && AcyclicGraphQ[graph]
]

(* The bottom components: the strongly connected components that no step leaves. *)
bottomComponents[graph_Graph] := Select[ConnectedComponents[graph], closedComponentQ[graph]]

closedComponentQ[graph_Graph][component_List] := Length[VertexOutComponent[graph, component, 1]] === Length[component]

(* For each object, the indices of the bottom components it reaches. Every object of a finite relation
   reaches one. Two objects have a common reduct exactly when they reach a common bottom component: a
   common reduct reaches some bottom component, which both then reach, and any object of a bottom
   component that both reach is a common reduct. *)
bottomComponentIndex[relation_Association] := With[{graph = relationGraph[relation]},
	Merge[
		MapIndexed[
			Function[{component, index}, Association[Map[Function[v, v -> First[index]], VertexInComponent[graph, component]]]],
			bottomComponents[graph]
		],
		Identity
	]
]

joinableQ[index_Association][{b_, c_}] := IntersectingQ[index[b], index[c]]

(* the branch pairs of an object: its pairs of distinct one-step reducts *)
branchPairs[relation_Association, a_] := Subsets[relation[a], {2}]

(* Any two one-step reducts of any object are joinable (LocallyConfluent). *)
relationLocallyConfluentQ[relation_Association] := With[{index = bottomComponentIndex[relation]},
	AllTrue[Keys[relation], Function[a, AllTrue[branchPairs[relation, a], joinableQ[index]]]]
]

(* Any two reducts of any object are joinable (Confluent). The reducts of an object reach exactly the
   bottom components it reaches, so all of them join exactly when it reaches only one; and an object
   reaching two cannot be confluent, since one object from each bottom component has no common reduct. *)
relationConfluentQ[relation_Association] := AllTrue[Values[bottomComponentIndex[relation]], Function[reached, Length[reached] === 1]]

(* The branch pairs that never join, the witnesses of a False of relationLocallyConfluentQ, each as
   <|"State" -> a, "Reducts" -> {b, c}|> with b and c in the order of the reducts of a. *)
relationUnresolvedBranchPairs[relation_Association] := With[{index = bottomComponentIndex[relation]},
	Catenate @ Map[
		Function[a, Map[Function[pair, <|"State" -> a, "Reducts" -> pair|>], Select[branchPairs[relation, a], Not @* joinableQ[index]]]],
		Keys[relation]
	]
]


(* ::Subsection:: *)
(*Well-typed arguments*)


(* The argument forms the predicates read as a rewriting question: string rules with or without a
   starting string, a graph with or without a starting vertex, each with options. A predicate answers
   False on any other arguments, and returns unevaluated on these when it has no definition for them
   or cannot decide: TerminatingQ[rules] and ConfluentQ[rules] (every string as a start) are not
   decided, and an answer of False there would be a guess. *)
rewritingArgumentsQ[rules_?stringRulesQ, OptionsPattern[]] := True
rewritingArgumentsQ[rules_?stringRulesQ, s_String, OptionsPattern[]] := True
rewritingArgumentsQ[g_?GraphQ, OptionsPattern[]] := True
rewritingArgumentsQ[g_?GraphQ, v_, OptionsPattern[]] := VertexQ[g, v]
rewritingArgumentsQ[___] := False


(* ::Subsection:: *)
(*TerminatingQ*)


(* the graph forms; the rules form is in StringRewriting.wl *)
TerminatingQ[g_?GraphQ, OptionsPattern[]] := relationTerminatingQ[graphRelation[g]]

TerminatingQ[g_?GraphQ, v_, OptionsPattern[]] := relationTerminatingQ[relationFrom[graphRelation[g], v]] /; VertexQ[g, v]

TerminatingQ[arguments___] := False /; ! rewritingArgumentsQ[arguments]


(* ::Subsection:: *)
(*LocallyConfluentQ*)


LocallyConfluentQ[g_?GraphQ, OptionsPattern[]] := relationLocallyConfluentQ[graphRelation[g]]

LocallyConfluentQ[g_?GraphQ, v_, OptionsPattern[]] := relationLocallyConfluentQ[relationFrom[graphRelation[g], v]] /; VertexQ[g, v]

LocallyConfluentQ[arguments___] := False /; ! rewritingArgumentsQ[arguments]


(* ::Subsection:: *)
(*ConfluentQ*)


ConfluentQ[g_?GraphQ, OptionsPattern[]] := relationConfluentQ[graphRelation[g]]

ConfluentQ[g_?GraphQ, v_, OptionsPattern[]] := relationConfluentQ[relationFrom[graphRelation[g], v]] /; VertexQ[g, v]

ConfluentQ[arguments___] := False /; ! rewritingArgumentsQ[arguments]
