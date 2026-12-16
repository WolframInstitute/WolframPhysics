(* ::Package:: *)

(* WolframInstitute`WolframPhysics` :: Formalization :: Environment

   WolframPhysicsEnvironment[] gives the TypeTheory environment of the Lean library formal/, the definitions and theorems
   of docs/notes/Formalization.md, layer 2: imported by scripts/import_formal.wls with LeanLink's LeanToTypeTheory,
   checked once by TypeTheory's compiled kernel, and exported from that live environment as
   FormalProofs/WolframPhysicsProofs.wxf, which the paclet ships with FormalProofs/Manifest.wl.

   A saved environment is read without its declarations checked again, which TypeTheory allows only into a kernel of the
   soundness epoch that wrote it. So the file is read only when its SHA-256 is the one the manifest pins and the loaded
   TypeTheory is of the manifest's epoch and no older than the release that wrote it; the pin is the epoch and never
   TypeTheory's kernel hash, which changes between releases of one epoch. Every mismatch gives a Failure whose message
   says what to do; none falls back to checking the file again ("Check" -> True), which takes minutes and is a decision
   for the reader, not for this function. Our call, revisitable.

   TypeTheory is optional, declared so in PacletInfo.wl for PacletPage's dependency manager, with formalProofsReadyQ as
   its readiness check. This file loads with the paclet, before TypeTheory, so it reaches TypeTheory's symbols by name
   once TypeTheory has loaded (typeTheorySymbol), as PureMath's FormalProof.wl does: a full name written here would
   create the symbol when WolframPhysics loads, and a bare one would be this paclet's own. *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[WolframPhysicsEnvironment]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[formalProofsReadyQ]


(* ::Section:: *)
(*UsageMessages*)


WolframPhysicsEnvironment::usage = "WolframPhysicsEnvironment[] gives the TypeTheory environment of the Wolfram Physics Project's \
formalization: the definitions and theorems proved in Lean on Mathlib, with every constant of Lean and Mathlib they rest on, each checked \
by TypeTheory's kernel and named as in Lean, as \"WolframPhysics.newman\".\n\
It needs the paclet WolframInstitute/TypeTheory, which it loads and whose context it puts at the end of $ContextPath. Without it, or when \
the saved environment or the loaded TypeTheory is not the one the paclet pins, it gives a Failure whose message says what to do. The \
environment is read once a session."


(* ::Section:: *)
(*Function Definitions*)


(* ::Subsection:: *)
(*TypeTheory*)


typeTheorySymbol[name_String] := Symbol["WolframInstitute`TypeTheory`" <> name]

(* TypeTheory loads, when installed, inside a Block on $ContextPath, so that Needs does not put its context first;
   typeTheoryContextOnPath puts it last. Nothing is ever installed. *)
typeTheoryLoadedQ[] := Or[
	MemberQ[$Packages, "WolframInstitute`TypeTheory`"],
	And[
		PacletFind["WolframInstitute/TypeTheory"] =!= {},
		! FailureQ[Quiet[Block[{$ContextPath = $ContextPath}, Needs["WolframInstitute`TypeTheory`"]]]],
		MemberQ[$Packages, "WolframInstitute`TypeTheory`"]
	]
]

(* TypeTheory's context at the end of $ContextPath, after this paclet's and System's, so that its functions apply to the
   environment by their short names and every other name keeps its meaning; a session's own symbol named as one of
   TypeTheory's keeps its meaning, so General::shdw is quieted *)
typeTheoryContextOnPath[] := If[
	MemberQ[$Packages, "WolframInstitute`TypeTheory`"] && ! MemberQ[$ContextPath, "WolframInstitute`TypeTheory`"],
	Quiet[$ContextPath = Append[$ContextPath, "WolframInstitute`TypeTheory`"], General::shdw]
]

typeTheoryVersion[] := PacletObject["WolframInstitute/TypeTheory"]["Version"]

(* the soundness epoch of the loaded TypeTheory, a symbol of its package scope, which a release without epochs lacks *)
typeTheorySoundnessEpoch[] := If[
	NameQ["WolframInstitute`TypeTheory`PackageScope`$soundnessEpoch"],
	Symbol["WolframInstitute`TypeTheory`PackageScope`$soundnessEpoch"],
	Missing["NotAvailable"]
]

(* "0.94.1" -> {0, 94, 1}; a version with a part that is no number compares as no version, never older *)
versionNumbers[version_String] := With[{parts = StringSplit[version, "."]},
	If[AllTrue[parts, StringMatchQ[DigitCharacter ..]], FromDigits /@ parts, None]
]

versionOlderQ[version_String, required_String] := With[
	{versionParts = versionNumbers[version], requiredParts = versionNumbers[required]},
	And[
		ListQ[versionParts],
		ListQ[requiredParts],
		With[{length = Max[Length[versionParts], Length[requiredParts]]},
			Order[PadRight[versionParts, length], PadRight[requiredParts, length]] === 1
		]
	]
]


(* ::Subsection:: *)
(*The shipped files*)


(* the directory of the shipped files, beside the Kernel directory of the loaded paclet *)
$formalProofsDirectory = Replace[
	FindFile["WolframInstitute`WolframPhysics`"],
	{file_String :> FileNameJoin[{ParentDirectory[DirectoryName[file]], "FormalProofs"}], _ -> None}
]

(* The manifest the import wrote, an association; only the keys read here are required of it:
   <|"Environment" -> <|"File" -> name, "SHA256" -> hex, ...|>,
     "TypeTheory" -> <|"Version" -> version, "SoundnessEpoch" -> epoch, "ArchiveURL" -> url, ...|>, ...|> *)
formalProofsManifest[] := With[
	{file = If[StringQ[$formalProofsDirectory], FileNameJoin[{$formalProofsDirectory, "Manifest.wl"}], None]},
	If[StringQ[file] && FileExistsQ[file],
		Replace[
			Quiet[Get[file]],
			Except[KeyValuePattern[{
				"Environment" -> KeyValuePattern[{"File" -> _String, "SHA256" -> _String}],
				"TypeTheory" -> KeyValuePattern[{"Version" -> _String, "SoundnessEpoch" -> _Integer, "ArchiveURL" -> _String}]
			}]] -> None
		],
		None
	]
]


(* ::Subsection:: *)
(*WolframPhysicsEnvironment*)


(* the environment once read, kept for the session; a Failure is never kept, so that installing TypeTheory and restarting
   is all a reader has to do *)
$environment = None

WolframPhysicsEnvironment[] := withTypeTheoryContext[Replace[
	$environment,
	None :> With[{environment = readFormalProofs[formalProofsManifest[]]},
		If[FailureQ[environment], environment, $environment = environment]
	]
]]

(* a result, with TypeTheory's context on $ContextPath if TypeTheory has loaded *)
withTypeTheoryContext[result_] := (typeTheoryContextOnPath[]; result)

(* The Failure the shipped proofs give before they are read, or None when they can be read: TypeTheory loads, is no older
   than the release that saved them and is of their soundness epoch, and the saved file is the one the manifest pins *)
formalProofsFailure[None] := Failure["FormalProofsMissing", <|
	"MessageTemplate" -> "This copy of WolframPhysics carries no formal proofs: install a release of the paclet, which ships them."
|>]

formalProofsFailure[manifest_Association] := With[
	{
		file = FileNameJoin[{$formalProofsDirectory, manifest["Environment", "File"]}],
		required = manifest["TypeTheory", "Version"],
		epoch = manifest["TypeTheory", "SoundnessEpoch"],
		url = manifest["TypeTheory", "ArchiveURL"]
	},
	Which[
		! typeTheoryLoadedQ[],
			Failure["TypeTheoryNotInstalled", <|
				"MessageTemplate" -> "WolframPhysicsEnvironment needs the paclet WolframInstitute/TypeTheory, `1` or a later release of soundness \
epoch `2`: install it with PacletInstall[\"`3`\"].",
				"MessageParameters" -> {required, epoch, url}
			|>],
		versionOlderQ[typeTheoryVersion[], required],
			Failure["TypeTheoryUpdateRequired", <|
				"MessageTemplate" -> "The formal proofs were saved by TypeTheory `1`, and the loaded TypeTheory is `2`: install TypeTheory `1` with \
PacletInstall[\"`3`\"], then restart the kernel.",
				"MessageParameters" -> {required, typeTheoryVersion[], url}
			|>],
		typeTheorySoundnessEpoch[] =!= epoch,
			Failure["SoundnessEpochMismatch", <|
				"MessageTemplate" -> "The formal proofs were checked under TypeTheory's soundness epoch `1`, and the loaded TypeTheory `2` is of \
epoch `3`, which does not read them without checking them again: install TypeTheory `4` with PacletInstall[\"`5`\"], then restart the \
kernel, or install the release of WolframPhysics built for this TypeTheory.",
				"MessageParameters" -> {epoch, typeTheoryVersion[], Replace[typeTheorySoundnessEpoch[], _Missing -> "unknown"], required, url}
			|>],
		! FileExistsQ[file],
			Failure["FormalProofsMissing", <|
				"MessageTemplate" -> "This copy of WolframPhysics carries the manifest of its formal proofs but not the proofs: install a release \
of the paclet, which ships them."
			|>],
		FileHash[file, "SHA256", All, "HexString"] =!= manifest["Environment", "SHA256"],
			Failure["FormalProofsChanged", <|
				"MessageTemplate" -> "The saved formal proofs are not the ones this copy of WolframPhysics pins: their SHA-256 differs from the \
manifest's. Install a release of the paclet again."
			|>],
		True,
			None
	]
]

readFormalProofs[manifest_] := Replace[
	formalProofsFailure[manifest],
	None :> typeTheorySymbol["TypeTheoryEnvironment"][File[FileNameJoin[{$formalProofsDirectory, manifest["Environment", "File"]}]]]
]

(* The readiness check PacletInfo.wl declares for the dependency on TypeTheory, which PacletPage's dependency manager runs
   by its full name: True when WolframPhysicsEnvironment can read the proofs, and otherwise the Failure it would give,
   whose message says what to do. It reads nothing but the manifest and the saved file's hash. *)
formalProofsReadyQ[] := Replace[formalProofsFailure[formalProofsManifest[]], None -> True]
