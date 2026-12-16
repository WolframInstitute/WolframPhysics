(* ::Package:: *)

(* WolframInstitute`WolframPhysics` :: Formalization :: EntityStores

   The entity types of docs/notes/Formalization.md, layer 4, registered when the paclet loads:
   "WolframPhysicsClaim", a published claim with its readings, their verdicts, the Lean theorems that settle them and
   their witness systems; "WolframPhysicsConcept", a notion with its quoted definitions; "WolframPhysicsSource", a paper,
   page or bulletin; "WolframPhysicsSystem", a witness system. Their data is Data/WolframPhysicsClaims.wl, which
   tools/dev/claims_data.py generates from the catalog docs/research/wpp-formal-claims.md and the Settles lines of the
   Lean library formal/, and which is never edited by hand.

   The data file is one Wolfram Language association of strings, integers, booleans, lists and associations, read with
   Get. Measured on wl-build34 in fresh kernels, Get reads it in 0.07 s (the median of five), and the same data as JSON
   with Import[file, "RawJSON"] in 0.14 s; the entity values written out in full (Entity, URL and rules in the file) took
   0.9 s to read, so the file holds the plain data and the conversion, 0.09 s, is done here. Our call, revisitable.

   The store follows PureMath's StandardModelData: one EntityStore, built once a session, registered at load, every value
   a literal, so that neither registering nor any query reaches the network. Where StandardModelData guards its
   registration with a flag, which a second Get of the paclet resets, registering here first unregisters every store
   that defines one of the four types, so a second load leaves one store, not two.

   The decision properties of a string rewriting system, "Terminating", "LocallyConfluent", "Confluent",
   "GraphCausalInvariant", "BranchPairCausalInvariant" and "TotalBranchPairCausalInvariant", are not data: each is
   computed when asked, through the property's "DefaultFunction", by the paclet's own predicate on the system's rules
   and initial state. A predicate that cannot decide within its limits stays unevaluated with a message, and that
   unevaluated expression is the property's value, never False. EntityValue does not keep an unevaluated value, so
   each query of an undecided property computes it again and issues its message again. "ProvedProperties" is data: what the Lean theorems about the
   system state, each property with its value and the theorems, and "LeanDefinitions" names the Lean definitions of the
   system, which may name its letters otherwise. A decision property that does not apply to a system, one that is no
   string rewriting system or that needs an initial state the system lacks, is Missing["NotApplicable"].

   No symbol is exported. Entity, EntityValue, EntityList and EntityClass reach every value, and a function of our own,
   as StandardModelData has, would only repeat them. Our call, revisitable. *)


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[$wolframPhysicsEntityTypes]
PackageScoped[wolframPhysicsEntityStore]
PackageScoped[registerWolframPhysicsEntityStores]


(* ::Section:: *)
(*Function Definitions*)


(* ::Subsection:: *)
(*The data*)


$wolframPhysicsEntityTypes = {"WolframPhysicsClaim", "WolframPhysicsConcept", "WolframPhysicsSource", "WolframPhysicsSystem"}

(* the data file, in the Data directory beside the Kernel directory of the loaded paclet *)
$claimsDataFile = Replace[
	FindFile["WolframInstitute`WolframPhysics`"],
	{file_String :> FileNameJoin[{ParentDirectory[DirectoryName[file]], "Data", "WolframPhysicsClaims.wl"}], _ -> None}
]

(* the data as the generator wrote it: one association per type, keyed by entity name, of strings, integers, booleans,
   lists and associations only; None when the file is missing or unreadable, and then the types are registered with no
   entities *)
readClaimsData[file_String] := If[FileExistsQ[file],
	Replace[
		Quiet[Get[file]],
		Except[KeyValuePattern[Map[Function[type, type -> _Association], $wolframPhysicsEntityTypes]]] -> None
	],
	None
]

readClaimsData[_] := None


(* ::Subsection:: *)
(*Entity values*)


entityList[type_String, names_List] := Map[Function[name, Entity[type, name]], names]

(* a reading: its number, its text, its verdict (provable, refutable, definitional, open or hole), the assessment after
   the verdict, its witness systems and the full names of the Lean theorems that settle it *)
readingValue[reading_Association] := <|
	"Number" -> reading["Number"],
	"Reading" -> reading["Reading"],
	"Verdict" -> reading["Verdict"],
	"Assessment" -> reading["Assessment"],
	"WitnessSystems" -> entityList["WolframPhysicsSystem", reading["WitnessSystems"]],
	"Theorems" -> reading["Theorems"]
|>

claimValues[claim_Association] := Join[
	<|
		"Label" -> claim["Label"],
		"Source" -> Entity["WolframPhysicsSource", claim["Source"]],
		"Location" -> claim["Location"],
		"URL" -> URL[claim["URL"]],
		"Quote" -> claim["Quote"],
		"Also" -> Lookup[claim, "Also", {}],
		"Kind" -> claim["Kind"],
		"Topic" -> claim["Topic"],
		"Concepts" -> entityList["WolframPhysicsConcept", claim["Concepts"]],
		"OtherConcepts" -> claim["OtherConcepts"],
		"Readings" -> Map[readingValue, claim["Readings"]],
		"Verdicts" -> Map[Function[reading, reading["Verdict"]], claim["Readings"]],
		"WitnessSystems" -> entityList["WolframPhysicsSystem", DeleteDuplicates[Catenate[Lookup[claim["Readings"], "WitnessSystems"]]]],
		"Theorems" -> DeleteDuplicates[Catenate[Lookup[claim["Readings"], "Theorems"]]],
		"Mathlib" -> claim["Mathlib"],
		"Difficulty" -> claim["Difficulty"]
	|>,
	KeyTake[claim, {"Notes"}]
]

definitionValue[definition_Association] := Join[
	<|
		"Source" -> Entity["WolframPhysicsSource", definition["Source"]],
		"Location" -> definition["Location"],
		"Quote" -> definition["Quote"]
	|>,
	KeyTake[definition, {"Remark"}]
]

(* the paclet's function that computes the concept, a symbol of this paclet's context; the generator has checked that
   the paclet exports it *)
conceptFunction[name_String] := With[{full = "WolframInstitute`WolframPhysics`" <> name},
	If[NameQ[full], Symbol[full], Missing["NotAvailable"]]
]

conceptValues[concept_Association] := Join[
	<|
		"Label" -> concept["Label"],
		"Definitions" -> Map[definitionValue, Lookup[concept, "Definitions", {}]],
		"FormalNotions" -> Lookup[concept, "FormalNotions", {}],
		"Claims" -> entityList["WolframPhysicsClaim", concept["Claims"]]
	|>,
	KeyTake[concept, {"DefinitionNote"}],
	If[KeyExistsQ[concept, "Function"], <|"Function" -> conceptFunction[concept["Function"]]|>, <||>]
]

sourceValues[source_Association] := Join[
	<|
		"Label" -> source["Label"],
		"Role" -> source["Role"],
		"Authors" -> Lookup[source, "Authors", {}],
		"Title" -> source["Title"],
		"URLs" -> Map[URL, source["URLs"]],
		"Provenance" -> source["Provenance"],
		"Claims" -> entityList["WolframPhysicsClaim", source["Claims"]]
	|>,
	KeyTake[source, {"Year", "Venue", "ArXivIdentifier"}]
]

(* the six decision properties, in the order of the predicates of docs/notes/Formalization.md *)
$decisionProperties = {
	"Terminating", "LocallyConfluent", "Confluent", "GraphCausalInvariant", "BranchPairCausalInvariant", "TotalBranchPairCausalInvariant"
}

systemValues[system_Association] := Join[
	<|
		"Label" -> system["Label"],
		"Kind" -> system["Kind"],
		"Specification" -> system["Specification"],
		"Description" -> system["Description"],
		"ProvedProperties" -> KeyTake[system["ProvedProperties"], $decisionProperties],
		"LeanDefinitions" -> system["LeanDefinitions"],
		"Claims" -> entityList["WolframPhysicsClaim", system["Claims"]]
	|>,
	If[KeyExistsQ[system, "Rules"], <|"Rules" -> Apply[Rule, system["Rules"], {1}]|>, <||>],
	If[KeyExistsQ[system, "InitialState"], <|"InitialState" -> system["InitialState"]|>, <||>]
]


(* ::Subsection:: *)
(*The decision properties*)


(* the systems' data, kept from the data file when the store is built, for the decision properties *)
$systemData = <||>

(* the rules and the initial state of a string rewriting system, the initial state None when the system has none;
   None for any other system *)
stringSystem[name_String] := With[{system = Lookup[$systemData, name, None]},
	If[AssociationQ[system] && system["Kind"] === "StringRewriting",
		{Apply[Rule, system["Rules"], {1}], Lookup[system, "InitialState", None]},
		None
	]
]

$initialStatePredicates = <|
	"Terminating" -> TerminatingQ,
	"LocallyConfluent" -> LocallyConfluentQ,
	"Confluent" -> ConfluentQ,
	"GraphCausalInvariant" -> GraphCausalInvariantQ,
	"BranchPairCausalInvariant" -> BranchPairCausalInvariantQ
|>

(* A decision property of a system: the predicate's answer, True, False or the predicate unevaluated. The answer is
   returned as the predicate gives it, so an undecided predicate passes through with its message. *)
decision[property_String, Entity["WolframPhysicsSystem", name_String]] := With[{system = stringSystem[name]},
	Which[
		system === None,
			Missing["NotApplicable"],
		property === "TotalBranchPairCausalInvariant",
			TotalBranchPairCausalInvariantQ[First[system]],
		StringQ[Last[system]] && KeyExistsQ[$initialStatePredicates, property],
			$initialStatePredicates[property][First[system], Last[system]],
		True,
			Missing["NotApplicable"]
	]
]

decision[_, _] := Missing["NotApplicable"]


(* ::Subsection:: *)
(*The store*)


$decisionPropertyLabels = <|
	"Terminating" -> "terminating from the initial state",
	"LocallyConfluent" -> "locally confluent from the initial state",
	"Confluent" -> "confluent from the initial state",
	"GraphCausalInvariant" -> "graph causal invariant from the initial state",
	"BranchPairCausalInvariant" -> "branch-pair causal invariant from the initial state",
	"TotalBranchPairCausalInvariant" -> "branch-pair causal invariant from every string"
|>

$propertyLabels = <|
	"WolframPhysicsClaim" -> <|
		"Source" -> "source", "Location" -> "location in the source", "URL" -> "URL", "Quote" -> "quotation",
		"Also" -> "other statements of the claim", "Kind" -> "kind", "Topic" -> "topic", "Concepts" -> "concepts",
		"OtherConcepts" -> "other concepts", "Readings" -> "readings", "Verdicts" -> "verdicts of the readings",
		"WitnessSystems" -> "witness systems", "Theorems" -> "Lean theorems", "Mathlib" -> "Mathlib", "Difficulty" -> "difficulty",
		"Notes" -> "notes"
	|>,
	"WolframPhysicsConcept" -> <|
		"Definitions" -> "definitions in the sources", "DefinitionNote" -> "note on the definition", "FormalNotions" -> "formal notions",
		"Function" -> "function", "Claims" -> "claims"
	|>,
	"WolframPhysicsSource" -> <|
		"Role" -> "role", "Authors" -> "authors", "Title" -> "title", "Year" -> "year", "Venue" -> "venue",
		"ArXivIdentifier" -> "arXiv identifier", "URLs" -> "URLs", "Provenance" -> "provenance", "Claims" -> "claims"
	|>,
	"WolframPhysicsSystem" -> Join[
		<|
			"Kind" -> "kind", "Specification" -> "specification", "Rules" -> "rules", "InitialState" -> "initial state",
			"Description" -> "what it witnesses", "ProvedProperties" -> "proved properties", "LeanDefinitions" -> "Lean definitions",
			"Claims" -> "claims"
		|>,
		$decisionPropertyLabels
	]
|>

$typeLabels = <|
	"WolframPhysicsClaim" -> {"Wolfram Physics claim", "Wolfram Physics claims"},
	"WolframPhysicsConcept" -> {"Wolfram Physics concept", "Wolfram Physics concepts"},
	"WolframPhysicsSource" -> {"Wolfram Physics source", "Wolfram Physics sources"},
	"WolframPhysicsSystem" -> {"Wolfram Physics witness system", "Wolfram Physics witness systems"}
|>

$valueFunctions = <|
	"WolframPhysicsClaim" -> claimValues,
	"WolframPhysicsConcept" -> conceptValues,
	"WolframPhysicsSource" -> sourceValues,
	"WolframPhysicsSystem" -> systemValues
|>

propertyMetadata[type_String] := Join[
	Map[Function[label, <|"Label" -> label|>], $propertyLabels[type]],
	If[type === "WolframPhysicsSystem",
		AssociationMap[
			Function[property, <|"Label" -> $decisionPropertyLabels[property], "DefaultFunction" -> Function[entity, decision[property, entity]]|>],
			$decisionProperties
		],
		<||>
	]
]

typeData[type_String, data_] := <|
	"Label" -> First[$typeLabels[type]],
	"LabelPlural" -> Last[$typeLabels[type]],
	"Entities" -> If[AssociationQ[data], Map[$valueFunctions[type], data[type]], <||>],
	"Properties" -> propertyMetadata[type]
|>

(* the store, built once a session from the data file; EntityStore's first argument is a list of type -> data rules *)
wolframPhysicsEntityStore[] := wolframPhysicsEntityStore[] = With[{data = readClaimsData[$claimsDataFile]},
	If[AssociationQ[data], $systemData = data["WolframPhysicsSystem"]];
	EntityStore[
		Map[Function[type, type -> typeData[type, data]], $wolframPhysicsEntityTypes],
		MetaInformation -> <|
			"Source" -> "docs/research/wpp-formal-claims.md and the Lean library formal/ of WolframInstitute/WolframPhysics",
			"Description" -> "The claims, concepts, sources and witness systems of the formalization of the Wolfram Physics Project"
		|>
	]
]

(* Registers the store, first unregistering every registered store that defines one of its types, so that registering
   again, as a second load of the paclet does, leaves exactly one; quiet, so that loading never prints. Gives the store. *)
registerWolframPhysicsEntityStores[] := With[{store = wolframPhysicsEntityStore[]},
	Quiet[
		Scan[
			Function[registered, If[IntersectingQ[storeTypes[registered], $wolframPhysicsEntityTypes], EntityUnregister[registered]]],
			EntityStores[]
		];
		EntityRegister[store]
	];
	store
]

storeTypes[store_EntityStore] := Replace[Quiet[store["Types"]], {types_List :> types, types_Association :> Keys[types], _ -> {}}]

storeTypes[_] := {}


(* ::Subsection:: *)
(*Registration at load*)


registerWolframPhysicsEntityStores[]
