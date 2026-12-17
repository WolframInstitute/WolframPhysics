(* ::Package:: *)

(* Tests for Kernel/Formalization/Environment.wl: the saved environment of formal/ loads, the headline theorems are
   theorems in it, the axioms they rest on pass the gate scripts/import_formal.wls applies, and the manifest's source hash
   is the hash of formal/ now, which fails when formal/ has changed since the proofs were imported (run the import again).
   The tests that read the environment need TypeTheory; without it WolframPhysicsEnvironment[] must give a Failure tagged
   "TypeTheoryNotInstalled", and that is tested in their place. The optional dependency on TypeTheory that PacletInfo.wl
   declares pins the release the manifest records, and its readiness check agrees with WolframPhysicsEnvironment[].
   Run with: wolframscript -file scripts/run_tests.wls WolframPhysics/Tests/Formalization/Environment.wlt *)

Scan[
	PacletDirectoryLoad,
	Select[
		{Directory[], FileNameJoin[{Directory[], "WolframPhysics"}]},
		FileExistsQ[FileNameJoin[{#, "PacletInfo.wl"}]] &
	]
]

Needs["WolframInstitute`WolframPhysics`"]

pacletDirectory = PacletObject["WolframInstitute/WolframPhysics"]["Location"]

formalDirectory = FileNameJoin[{ParentDirectory[pacletDirectory], "formal"}]

manifest = Quiet[Get[FileNameJoin[{pacletDirectory, "FormalProofs", "Manifest.wl"}]]]

typeTheoryInstalled = PacletFind["WolframInstitute/TypeTheory"] =!= {}

(* The source hash, as scripts/import_formal.wls defines it: the SHA-256 of the listing sha256sum writes for formal/'s
   sources, by their paths from the repository root in byte order. The key of a path is its character codes written
   with three digits each, whose order as strings is the paths' byte order. *)
formalSourcesHash[formal_String] := With[
	{
		files = Join[
			FileNameJoin[{formal, #}] & /@ {"WolframPhysicsProofs.lean", "lakefile.toml", "lean-toolchain", "lake-manifest.json"},
			FileNames["*.lean", FileNameJoin[{formal, "WolframPhysicsProofs"}], Infinity]
		]
	},
	Hash[
		StringToByteArray[
			StringJoin[Map[
				Function[{entry}, FileHash[Last[entry], "SHA256", All, "HexString"] <> "  " <> First[entry] <> "\n"],
				SortBy[
					Map[
						Function[{file}, {StringRiffle[Prepend[FileNameSplit[FileNameDrop[file, FileNameDepth[formal]]], "formal"], "/"], file}],
						files
					],
					Function[{entry}, StringJoin[IntegerString[ToCharacterCode[First[entry]], 10, 3]]]
				]
			]],
			"UTF-8"
		],
		"SHA256",
		"HexString"
	]
]

(* the gate of scripts/import_formal.wls, written again here so that the test does not take it from what it tests *)
allowedAxiomQ[name_String, kind_String] := Or[
	MemberQ[Lookup[<|"propext" -> {"Proposition"}, "Classical.choice" -> {"Signature"}, "Quot.sound" -> {"Proposition"}|>, name, {}], kind],
	And[
		kind === "Registration",
		MemberQ[
			{
				"Nat.add", "Nat.sub", "Nat.mul", "Nat.div", "Nat.mod", "Nat.gcd", "Nat.beq", "Nat.ble", "Nat.land", "Nat.lor",
				"Nat.xor", "Nat.shiftLeft", "Nat.shiftRight", "Nat.pow", "Nat.log2"
			},
			name
		]
	]
]

headlines = {
	"WolframPhysics.causalOrder_depends_on_updatingOrder_of_total",
	"WolframPhysics.StringSystem.totalBranchPairCausalInvariant_iff_criticalPairsJoinable",
	"WolframPhysics.completionAddsBToAA",
	"WolframPhysics.twoRuleCompletion_not_total",
	"WolframPhysics.StringSystem.symmetric_peak_closures",
	"WolframPhysics.newman"
}

VerificationTest[
	MatchQ[manifest, KeyValuePattern[{"Sources" -> KeyValuePattern["SHA256" -> _String], "Environment" -> KeyValuePattern["SHA256" -> _String]}]],
	True,
	TestID -> "Manifest-reads"
]

VerificationTest[
	formalSourcesHash[formalDirectory],
	manifest["Sources", "SHA256"],
	TestID -> "Proofs-are-current-with-formal"
]

(* loading the paclet creates none of TypeTheory's symbols; only reading the environment loads TypeTheory *)
VerificationTest[
	MemberQ[$Packages, "WolframInstitute`TypeTheory`"] || Names["WolframInstitute`TypeTheory`*"] === {},
	True,
	TestID -> "Paclet-load-creates-no-TypeTheory-symbol"
]

(* the dependency PacletInfo.wl declares for PacletPage's dependency manager: optional, of the manifest's release or
   later, pinned to the manifest's archive for the builds, with a readiness check that is a function of this paclet *)
typeTheoryDependency = SelectFirst[
	Lookup[PacletObject["WolframInstitute/WolframPhysics"]["PacletInfo"], "Dependencies", {}],
	MatchQ[KeyValuePattern["Name" -> "WolframInstitute/TypeTheory"]],
	None
]

VerificationTest[
	{
		typeTheoryDependency["Optional"],
		typeTheoryDependency["Version"] === manifest["TypeTheory", "Version"] <> "+",
		typeTheoryDependency["Pin"] === <|
			"Version" -> manifest["TypeTheory", "Version"],
			"Archive" -> manifest["TypeTheory", "ArchiveURL"],
			"SHA256" -> manifest["TypeTheory", "ArchiveSHA256"]
		|>,
		NameQ[typeTheoryDependency["Check"]]
	},
	{True, True, True, True},
	TestID -> "Dependency-pins-the-manifest-release"
]

environment = WolframPhysicsEnvironment[]

(* the readiness check gives True exactly when the environment reads, and otherwise the same Failure *)
VerificationTest[
	With[{ready = Symbol[typeTheoryDependency["Check"]][]}, If[FailureQ[environment], ready === environment, ready]],
	True,
	TestID -> "Readiness-check-agrees-with-the-environment"
]

If[ ! typeTheoryInstalled,
	VerificationTest[
		MatchQ[environment, Failure["TypeTheoryNotInstalled", _]],
		True,
		TestID -> "Environment-without-TypeTheory-is-a-Failure"
	]
]

If[ typeTheoryInstalled,
	VerificationTest[
		MatchQ[environment, head_Symbol[_Symbol] /; Context[head] === "WolframInstitute`TypeTheory`" && SymbolName[head] === "TypeTheoryEnvironment"],
		True,
		TestID -> "Environment-loads"
	]
]

If[ typeTheoryInstalled,
	VerificationTest[
		WolframPhysicsEnvironment[] === environment,
		True,
		TestID -> "Environment-is-read-once"
	]
]

If[ typeTheoryInstalled,
	VerificationTest[
		FileHash[FileNameJoin[{pacletDirectory, "FormalProofs", manifest["Environment", "File"]}], "SHA256", All, "HexString"],
		manifest["Environment", "SHA256"],
		TestID -> "Environment-file-is-the-pinned-one"
	]
]

(* TypeTheory's context is on $ContextPath once the environment is read, so its names below are TypeTheory's *)
If[ typeTheoryInstalled,
	VerificationTest[
		Select[
			AssociationMap[Function[{name}, Head[environment[name]]], headlines],
			Function[{head}, head =!= TypeTheoryTheorem]
		],
		<||>,
		TestID -> "Headline-theorems-are-theorems"
	]
]

(* each headline's closure, with only what the gate refuses kept: an empty association for each *)
If[ typeTheoryInstalled,
	VerificationTest[
		Select[
			AssociationMap[
				Function[{name},
					Replace[
						(* TypeTheoryTerm holds its arguments, so the name and the environment go in with With *)
						With[{constant = name, saved = environment}, TypeTheoryAxiomClosure[TypeTheoryTerm[constant, saved]]],
						closure_Association :> KeySelect[closure, Function[{axiom}, ! allowedAxiomQ[axiom, closure[axiom]]]]
					]
				],
				headlines
			],
			Function[{refused}, refused =!= <||>]
		],
		<||>,
		TestID -> "Headline-axioms-pass-the-gate"
	]
]
