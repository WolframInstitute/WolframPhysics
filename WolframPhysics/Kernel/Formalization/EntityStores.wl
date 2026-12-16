(* ::Package:: *)

(* WolframInstitute`WolframPhysics` :: Formalization :: EntityStores

   The entity types of docs/notes/Formalization.md, layer 4, registered when the paclet loads, their data read on the
   first query: "WolframPhysicsClaim", a published claim with its readings, their verdicts, the Lean theorems that settle
   them and their witness systems; "WolframPhysicsConcept", a notion with its quoted definitions; "WolframPhysicsSource",
   a paper, page or bulletin; "WolframPhysicsSystem", a witness system. Their data is Data/WolframPhysicsClaims.wl, which
   tools/dev/claims_data.py generates from the catalog docs/research/wpp-formal-claims.md and the Settles lines of the
   Lean library formal/, and which is never edited by hand.

   The data file is one Wolfram Language association of strings, integers, booleans, lists and associations, read with
   Get. Measured on wl-build34 in fresh kernels, Get reads it in 0.07 s (the median of five), and the same data as JSON
   with Import[file, "RawJSON"] in 0.14 s; the entity values written out in full (Entity, URL and rules in the file) took
   0.9 s to read, so the file holds the plain data and the conversion, 0.09 s, is done here. Our call, revisitable.

   Registering a store loads the built-in entity framework, and building the whole store from the data took 0.25 s
   more: measured on wl-build34 in fresh kernels, Needs took 1.65 s with the whole store registered at load, of which
   0.08 s is GeneralUtilities, 0.8 s the framework and 0.25 s the store. The store registered at load is therefore a
   small one: its types name their properties, list their entities through "EntityListFunction", check a name through
   "EntityValidationFunction" and give every value through a property's "DefaultFunction", so the data file is read on
   the first query that needs it, in 0.13 s, and each type's values are converted on the first query of that type, once
   a session. Registering it takes under a millisecond, and Needs 1.4 s, the framework's 0.8 s and the paclet's own code
   0.5 s. Entity, EntityValue, EntityList and EntityClass work right after Needs, with no symbol of ours to call first.
   Decided on 2026-12-16 over registering on the first call of data functions of our own, which would have spared Needs
   the framework too but left Entity unusable until one of them ran. Neither registering nor any query reaches the
   network. Registering first unregisters every store that defines one of the four types, so a second load leaves one
   store, not two.

   The decision properties of a string rewriting system, "Terminating", "LocallyConfluent", "Confluent",
   "GraphCausalInvariant", "BranchPairCausalInvariant" and "TotalBranchPairCausalInvariant", are not data: each is
   computed when asked, through the property's "DefaultFunction", by the paclet's own predicate on the system's rules
   and initial state. A predicate that cannot decide within its limits stays unevaluated with a message, and that
   unevaluated expression is the property's value, never False. EntityValue does not keep an unevaluated value, so
   each query of an undecided property computes it again and issues its message again. "ProvedProperties" is data:
   what the theorems about the system state, each property with its value and the theorems, and "FormalDefinitions"
   names the definitions of the system in the environment WolframPhysicsEnvironment gives, which may name its letters
   otherwise. The data file keeps the generator's keys, "Mathlib" and "LeanDefinitions", for "LibraryNotions" and
   "FormalDefinitions": the user-facing names speak of the environment, not of the proof assistant the formalization
   was written in (decided 2026-12-16). A decision property that does not apply to a system, one that is no
   string rewriting system or that needs an initial state the system lacks, is Missing["NotApplicable"].

   No symbol is exported. Entity, EntityValue, EntityList and EntityClass reach every value, and a function of our own,
   as PureMath's StandardModelData has, would only repeat them. Our call, revisitable. *)


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[$wolframPhysicsEntityTypes]
PackageScoped[wolframPhysicsEntityStore]
PackageScoped[registerWolframPhysicsEntityStores]
PackageScoped[wolframPhysicsEntityDataReadQ]
PackageScoped[clearWolframPhysicsEntityData]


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

(* the data, read on the first query that needs it and kept for the session, and the values of every entity of a type,
   keyed by name, converted on the first query of the type and kept for the session; no entities when the data file is
   missing or unreadable *)
$claimsDataRead = False
$claimsData = None
$typeValues = <||>

claimsData[] := If[$claimsDataRead,
	$claimsData,
	$claimsData = readClaimsData[$claimsDataFile];
	$claimsDataRead = True;
	$claimsData
]

typeValues[type_String] := If[KeyExistsQ[$typeValues, type],
	$typeValues[type],
	$typeValues[type] = With[{data = claimsData[]}, If[AssociationQ[data], Map[$valueFunctions[type], data[type]], <||>]]
]

(* whether the data file has been read this session, for the tests *)
wolframPhysicsEntityDataReadQ[] := $claimsDataRead

(* forgets the data read and the values converted, so that the next query reads the file again *)
clearWolframPhysicsEntityData[] := ($claimsDataRead = False; $claimsData = None; $typeValues = <||>;)


(* ::Subsection:: *)
(*Entity values*)


entityList[type_String, names_List] := Map[Function[name, Entity[type, name]], names]

(* a reading: its number, its text, its verdict (provable, refutable, definitional, open or hole), the assessment after
   the verdict, its witness systems and the full names of the theorems that settle it, constants of the environment
   WolframPhysicsEnvironment gives *)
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
		"LibraryNotions" -> claim["Mathlib"],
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
		"FormalDefinitions" -> system["LeanDefinitions"],
		"Claims" -> entityList["WolframPhysicsClaim", system["Claims"]]
	|>,
	If[KeyExistsQ[system, "Rules"], <|"Rules" -> Apply[Rule, system["Rules"], {1}]|>, <||>],
	If[KeyExistsQ[system, "InitialState"], <|"InitialState" -> system["InitialState"]|>, <||>]
]


(* ::Subsection:: *)
(*The decision properties*)


(* the rules and the initial state of a string rewriting system, the initial state None when the system has none;
   None for any other system *)
stringSystem[name_String] := With[{system = Lookup[Replace[claimsData[], {data_Association :> data["WolframPhysicsSystem"], _ -> <||>}], name, None]},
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
		"WitnessSystems" -> "witness systems", "Theorems" -> "theorems", "LibraryNotions" -> "notions of the mathematical library", "Difficulty" -> "difficulty",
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
			"Description" -> "what it witnesses", "ProvedProperties" -> "proved properties", "FormalDefinitions" -> "formal definitions",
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

(* the value of a property of an entity, from the type's values; Missing["NotAvailable"] for a property the entity lacks,
   as an entity of a full store gives *)
propertyValue[type_String, property_String, Entity[type_String, name_String]] :=
	Lookup[Lookup[typeValues[type], name, <||>], property, Missing["NotAvailable"]]

propertyValue[_, _, _] := Missing["NotAvailable"]

(* every property of a type, with its label and the function that gives its value: "Label" and the catalog's properties
   from the type's values, and a system's decision properties computed by the predicates *)
propertyMetadata[type_String] := Join[
	AssociationMap[
		Function[property, <|
			"Label" -> Lookup[$propertyLabels[type], property, "label"],
			"DefaultFunction" -> Function[entity, propertyValue[type, property, entity]]
		|>],
		Prepend[Keys[$propertyLabels[type]], "Label"]
	],
	If[type === "WolframPhysicsSystem",
		AssociationMap[
			Function[property, <|"Label" -> $decisionPropertyLabels[property], "DefaultFunction" -> Function[entity, decision[property, entity]]|>],
			$decisionProperties
		],
		<||>
	]
]

(* a type with no values written in: its entities listed and checked, and each property given, from the data, which is
   read when one of these functions first runs *)
typeData[type_String] := <|
	"Label" -> First[$typeLabels[type]],
	"LabelPlural" -> Last[$typeLabels[type]],
	"EntityListFunction" -> Function[Keys[typeValues[type]]],
	"EntityValidationFunction" -> Function[name, StringQ[name] && KeyExistsQ[typeValues[type], name]],
	"Properties" -> propertyMetadata[type]
|>

(* the store, built once a session without the data; EntityStore's first argument is a list of type -> data rules *)
wolframPhysicsEntityStore[] := wolframPhysicsEntityStore[] = EntityStore[
	Map[Function[type, type -> typeData[type]], $wolframPhysicsEntityTypes],
	MetaInformation -> <|
		"Source" -> "docs/research/wpp-formal-claims.md and the Lean library formal/ of WolframInstitute/WolframPhysics",
		"Description" -> "The claims, concepts, sources and witness systems of the formalization of the Wolfram Physics Project"
	|>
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
