(* ::Package:: *)

(* Tests for Kernel/Formalization/EntityStores.wl: the four entity types register when the paclet loads, with no network
   access and no message, and their data is read on the first query, not at load; they hold every entity of the catalog docs/research/wpp-formal-claims.md; their values are the
   catalog's; every witness system's computed properties agree with the properties the Lean theorems prove, and an
   undecided predicate passes through unevaluated; registering again leaves one store; and every Lean name the store
   cites is a constant of WolframPhysicsEnvironment[], which is tested only when TypeTheory is installed, as
   Environment.wlt does.
   The internet is off only inside a Block on $AllowInternet, never for the session.
   Run with: wolframscript -file scripts/run_tests.wls WolframPhysics/Tests/Formalization/EntityStores.wlt *)

Scan[
	PacletDirectoryLoad,
	Select[
		{Directory[], FileNameJoin[{Directory[], "WolframPhysics"}]},
		FileExistsQ[FileNameJoin[{#, "PacletInfo.wl"}]] &
	]
]

loading = Block[{$AllowInternet = False}, EvaluationData[Needs["WolframInstitute`WolframPhysics`"]]]

Needs["WolframInstitute`WolframPhysics`PackageScope`"]

typeTheoryInstalled = PacletFind["WolframInstitute/TypeTheory"] =!= {}

(* the registered stores that define one of the four types *)
wolframPhysicsStores[] := Select[
	EntityStores[],
	Function[store, IntersectingQ[Replace[Quiet[store["Types"]], {types_Association :> Keys[types], Except[_List] -> {}}], $wolframPhysicsEntityTypes]]
]

(* a list of queries with the internet off: their values and the messages they issued *)
offline[queries_] := Block[{$AllowInternet = False}, With[{data = EvaluationData[queries]}, {data["Result"], data["MessagesText"]}]]

SetAttributes[offline, HoldFirst]


(* ::Section:: *)
(*Loading and registering*)


VerificationTest[
	loading["MessagesText"],
	{},
	TestID -> "EntityStores-load-offline-with-no-message"
]

VerificationTest[
	With[{before = Length[EntityStores[]]},
		{
			Head[registerWolframPhysicsEntityStores[]],
			Head[registerWolframPhysicsEntityStores[]],
			Length[EntityStores[]] - before,
			Length[wolframPhysicsStores[]]
		}
	],
	{EntityStore, EntityStore, 0, 1},
	TestID -> "EntityStores-registering-twice-stacks-nothing"
]

(* the whole paclet loaded a second time, the internet off: no message, and still one store *)
VerificationTest[
	{
		Block[{$AllowInternet = False}, EvaluationData[Get["WolframInstitute`WolframPhysics`"]]["MessagesText"]],
		Length[wolframPhysicsStores[]],
		WolframInstitute`WolframPhysics`PackageScope`wolframPhysicsEntityDataReadQ[]
	},
	{{}, 1, False},
	TestID -> "EntityStores-reload-offline-leaves-one-store-and-reads-no-data"
]

(* a load takes the package scope off $ContextPath again, and Needs puts it back *)
Needs["WolframInstitute`WolframPhysics`PackageScope`"]

(* registering reads nothing; the first query reads the data file, once *)
VerificationTest[
	clearWolframPhysicsEntityData[];
	registerWolframPhysicsEntityStores[];
	{wolframPhysicsEntityDataReadQ[], offline[Entity["WolframPhysicsSource", "WolframTI"]["Year"]], wolframPhysicsEntityDataReadQ[]},
	{False, {2020, {}}, True},
	TestID -> "EntityStores-data-read-on-the-first-query"
]


(* ::Section:: *)
(*Counts*)


(* the catalog states 1158 claims, 278 concepts and 32 sources, and tools/dev/claims_data.py checks its entries against
   those counts; its witness systems table has 36 rows *)
VerificationTest[
	offline[Map[Function[type, Length[EntityList[type]]], $wolframPhysicsEntityTypes]],
	{{1158, 278, 32, 36}, {}},
	TestID -> "EntityStores-counts"
]


(* ::Section:: *)
(*Values*)


VerificationTest[
	offline[With[{claim = Entity["WolframPhysicsClaim", "GlossaryTerminationIsNoRuleApplies"]},
		{claim["Source"], claim["Location"], claim["URL"], claim["Kind"], claim["Topic"], claim["Concepts"], claim["Verdicts"], claim["Quote"]}
	]],
	{
		{
			Entity["WolframPhysicsSource", "WPPGlossary"],
			"entry Termination",
			URL["https://www.wolframphysics.org/glossary/"],
			"definition",
			"rewriting and confluence",
			{Entity["WolframPhysicsConcept", "Termination"], Entity["WolframPhysicsConcept", "NormalForm"]},
			{"definitional", "definitional", "definitional"},
			"The phenomenon whereby no rules apply to a particular state of the system, so the evolution of the system can be said to have terminated."
		},
		{}
	},
	TestID -> "EntityStores-claim-GlossaryTerminationIsNoRuleApplies"
]

VerificationTest[
	offline[Entity["WolframPhysicsClaim", "GorardConfluenceDefinitions"]["LibraryNotions"]],
	{"`Relation.ReflTransGen`, `Relation.Join`", {}},
	TestID -> "EntityStores-claim-library-notions"
]

(* A counterexample at AA leaves the question about AAA open. *)
VerificationTest[
	offline[{
		First[Entity["WolframPhysicsClaim", "CompletionsCanMakeCausalInvariant"]["Readings"]]["Theorems"],
		Lookup[Entity["WolframPhysicsClaim", "TwoRuleCompletionFromAAA"]["Readings"], "Theorems"]
	}],
	{{{"WolframPhysics.completionAddsBToAA"}, {{}, {"WolframPhysics.twoRuleCompletion_not_total"}, {}}}, {}},
	TestID -> "EntityStores-completion-theorems-attach-to-the-exact-reading"
]

(* a reading's witness systems, and a claim's, which are those of all its readings *)
VerificationTest[
	offline[With[{claim = Entity["WolframPhysicsClaim", "SortingRuleUniqueFinalResult"]},
		{KeyTake[First[claim["Readings"]], {"Number", "Verdict", "WitnessSystems", "Theorems"}], claim["WitnessSystems"]}
	]],
	{
		{
			<|"Number" -> 1, "Verdict" -> "provable", "WitnessSystems" -> {Entity["WolframPhysicsSystem", "Sort"]}, "Theorems" -> {}|>,
			{Entity["WolframPhysicsSystem", "Sort"], Entity["WolframPhysicsSystem", "A"]}
		},
		{}
	},
	TestID -> "EntityStores-claim-readings"
]

VerificationTest[
	offline[With[{claim = Entity["WolframPhysicsClaim", "OneRelationRulesCount"]}, {claim["Verdicts"], claim["Concepts"], claim["OtherConcepts"]}]],
	{
		{
			{"refutable", "refutable"},
			{Entity["WolframPhysicsConcept", "CanonicalRule"], Entity["WolframPhysicsConcept", "LeftConnectedRule"]},
			{"BellNumber"}
		},
		{}
	},
	TestID -> "EntityStores-claim-OneRelationRulesCount"
]

VerificationTest[
	offline[With[{concept = Entity["WolframPhysicsConcept", "Confluence"]},
		{concept["Function"], Length[concept["Definitions"]], First[concept["Definitions"]]}
	]],
	{
		{
			ConfluentQ,
			8,
			<|
				"Source" -> Entity["WolframPhysicsSource", "WPPGlossary"],
				"Location" -> "entry Confluence",
				"Quote" -> "A simplified form of causal invariance considered in term rewriting systems such as ones that reach fixed points."
			|>
		},
		{}
	},
	TestID -> "EntityStores-concept-Confluence"
]

VerificationTest[
	offline[With[{concept = Entity["WolframPhysicsConcept", "FreeGroupoid"]}, {concept["DefinitionNote"], concept["Definitions"], MissingQ[concept["Function"]]}]],
	{{"not stated in the sources", {}, True}, {}},
	TestID -> "EntityStores-concept-FreeGroupoid"
]

VerificationTest[
	offline[With[{source = Entity["WolframPhysicsSource", "WolframTI"]},
		{source["Authors"], source["Year"], source["ArXivIdentifier"], source["Role"], source["URLs"]}
	]],
	{
		{
			{"Stephen Wolfram"},
			2020,
			"2004.08210v2",
			"primary",
			{URL["https://www.wolframphysics.org/technical-introduction/"], URL["https://arxiv.org/abs/2004.08210"]}
		},
		{}
	},
	TestID -> "EntityStores-source-WolframTI"
]

VerificationTest[
	offline[{
		Entity["WolframPhysicsSource", "WFREnumerateSubstitutionSystemRules"]["Role"],
		Entity["WolframPhysicsSource", "WFREnumerateSubstitutionSystemRules"]["Claims"],
		MissingQ[Entity["WolframPhysicsSource", "WPPGlossary"]["Year"]],
		Entity["WolframPhysicsSource", "GibbonsSolodukhin2007"]["ArXivIdentifier"]
	}],
	{{"auxiliary", {}, True, "hep-th/0703098"}, {}},
	TestID -> "EntityStores-source-roles-and-missing-values"
]

VerificationTest[
	offline[With[{system = Entity["WolframPhysicsSystem", "APrime"]}, {system["Label"], system["Kind"], system["Rules"], system["InitialState"]}]],
	{{"System A'", "StringRewriting", {"AA" -> "B"}, "AAA"}, {}},
	TestID -> "EntityStores-system-APrime"
]

(* a string system with no initial state has only the property of every string; any other kind of system has none *)
VerificationTest[
	offline[{
		Entity["WolframPhysicsSystem", "EmptyInsertion"]["Rules"],
		Entity["WolframPhysicsSystem", "EmptyInsertion"]["Terminating"],
		BooleanQ[Entity["WolframPhysicsSystem", "EmptyInsertion"]["TotalBranchPairCausalInvariant"]],
		Entity["WolframPhysicsSystem", "L7"]["Kind"],
		Entity["WolframPhysicsSystem", "L7"]["Confluent"],
		Entity["WolframPhysicsSystem", "L7"]["TotalBranchPairCausalInvariant"]
	}],
	{{{"A" -> "BC", "" -> "D"}, Missing["NotApplicable"], True, "Lattice", Missing["NotApplicable"], Missing["NotApplicable"]}, {}},
	TestID -> "EntityStores-system-properties-that-do-not-apply"
]

VerificationTest[
	offline[{Entity["WolframPhysicsSystem", "Flip"]["Terminating"], Entity["WolframPhysicsSystem", "Flip"]["Confluent"]}],
	{{False, True}, {}},
	TestID -> "EntityStores-system-Flip-decided"
]


(* ::Section:: *)
(*Undecided properties*)


(* the predicate stays unevaluated with its message, and so does the property: never False *)
VerificationTest[
	Head[Entity["WolframPhysicsSystem", "LeftmostRun"]["Terminating"]],
	TerminatingQ,
	{TerminatingQ::statelimit},
	TestID -> "EntityStores-undecided-Terminating-passes-through"
]

VerificationTest[
	MatchQ[EntityValue[Entity["WolframPhysicsSystem", "Flip"], "GraphCausalInvariant"], HoldPattern[GraphCausalInvariantQ[{"A" -> "B", "B" -> "A"}, "A"]]],
	True,
	{GraphCausalInvariantQ::nonterm},
	TestID -> "EntityStores-undecided-GraphCausalInvariant-passes-through"
]


(* ::Section:: *)
(*Proved and computed properties*)


(* every property a Lean theorem proves of a system, against the paclet's computation: the contradictions, none. A
   predicate that stays unevaluated contradicts nothing (GraphCausalInvariantQ decides only from a terminating start,
   and a Lean theorem may refute graph causal invariance of a system that does not terminate). *)
VerificationTest[
	Quiet[Cases[
		Catenate[Map[
			Function[system,
				KeyValueMap[
					Function[{property, proved}, {system, property, proved["Value"], EntityValue[system, property]}],
					system["ProvedProperties"]
				]
			],
			EntityList["WolframPhysicsSystem"]
		]],
		{_, _, proved_, computed_?BooleanQ} /; proved =!= computed
	]],
	{},
	TestID -> "EntityStores-computed-properties-agree-with-proved"
]

(* the five systems of formal/WolframPhysicsProofs/Refutations.lean: every property proved of them is decided by the
   paclet, with the proved value *)
VerificationTest[
	Catenate[Map[
		Function[name,
			With[{system = Entity["WolframPhysicsSystem", name]},
				KeyValueMap[
					Function[{property, proved}, If[EntityValue[system, property] === proved["Value"], Nothing, {name, property}]],
					system["ProvedProperties"]
				]
			]
		],
		{"A", "APrime", "B", "BPrime", "Four"}
	]],
	{},
	TestID -> "EntityStores-Refutations-systems-decided-as-proved"
]

VerificationTest[
	Map[
		Function[name, {Entity["WolframPhysicsSystem", name]["FormalDefinitions"], KeyExistsQ[Entity["WolframPhysicsSystem", name]["ProvedProperties"], "Confluent"]}],
		{"A", "APrime", "B", "BPrime", "Four"}
	],
	{
		{{"WolframPhysics.systemA"}, True},
		{{"WolframPhysics.systemA'"}, True},
		{{"WolframPhysics.systemB"}, True},
		{{"WolframPhysics.systemB'"}, True},
		{{"WolframPhysics.systemFour"}, True}
	},
	TestID -> "EntityStores-Refutations-systems-carry-their-Lean-definitions"
]


(* ::Section:: *)
(*The Lean names*)


(* every Lean name the store cites: the declarations that settle the claims' readings, the theorems of the systems'
   proved properties and the systems' Lean definitions *)
citedLeanNames = Union[
	Catenate[Map[Function[claim, claim["Theorems"]], EntityList["WolframPhysicsClaim"]]],
	Catenate[Map[
		Function[system, Catenate[Cases[Values[system["ProvedProperties"]], KeyValuePattern["Theorems" -> theorems_List] :> theorems]]],
		EntityList["WolframPhysicsSystem"]
	]],
	Catenate[Map[Function[system, system["FormalDefinitions"]], EntityList["WolframPhysicsSystem"]]]
]

VerificationTest[
	AllTrue[citedLeanNames, StringQ[#] && StringStartsQ[#, "WolframPhysics."] &] && Length[citedLeanNames] > 0,
	True,
	TestID -> "EntityStores-cited-Lean-names-are-full-names"
]

If[ typeTheoryInstalled,
	VerificationTest[
		With[{environment = WolframPhysicsEnvironment[]},
			(* a constant of the environment is an expression with a head of TypeTheory's, TypeTheoryTheorem for a theorem;
			   a name that is not one gives anything else *)
			Select[
				citedLeanNames,
				Function[name, ! MatchQ[environment[name], head_Symbol[___] /; Context[head] === "WolframInstitute`TypeTheory`"]]
			]
		],
		{},
		TestID -> "EntityStores-cited-Lean-names-exist-in-the-environment"
	]
]
