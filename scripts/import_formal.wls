#!/usr/bin/env wolframscript
(* ::Package:: *)

(* Import formal/, the Lean library of the Wolfram Physics Project's definitions and theorems, into TypeTheory, check it
   once, gate the axioms its theorems rest on, and write what the paclet ships in WolframPhysics/FormalProofs/
   (docs/notes/Formalization.md, layer 2):

     WolframPhysicsProofs.wxf   the checked environment, exported from the live environment the check passed, which
                                WolframPhysicsEnvironment[] reads
     WolframPhysicsProofs.tte   the same environment in TypeTheory's lazily read format, for when its lazy reads are fast
     Manifest.wl                the pins: both files' SHA-256, TypeTheory's version and soundness epoch, LeanLink's
                                version, the Lean and Mathlib pins, the counts, the check's time and formal/'s source hash

   Usage:
     wolframscript -file scripts/import_formal.wls

   It runs where formal/ is built, on wl-build12 slot 0 in the Wolfram 15 container (~/bin/w15, the tree at /work), and
   never on a shared desktop: ELAN_HOME names the elan directory holding the toolchain formal/lean-toolchain pins, that
   toolchain's bin directory is first on PATH (for lean), and LEAN_PATH is unset. formal/ must be built already (lake build
   in formal/ on the build host, where git is): the script builds nothing.

   The steps, each timed and capped in time and in the kernel's memory with MemoryConstrained; the container's own cap,
   W15_MEM, bounds the memory MemoryConstrained does not see, the Lean runtime's:
   1. the pins below: formal/lean-toolchain and Mathlib's revision in formal/lake-manifest.json, and the SHA-256 of the
      LeanLink and TypeTheory archives, each extracted into the work directory and loaded from there alone;
   2. the build is no older than the sources: every module of the library has its .olean, written no earlier than its
      .lean was. The container has no git, which lake needs to load the workspace, so lake build --no-build cannot say it
      there. A checkout that moves a source's time without changing it makes this check fail although lake build has
      nothing to do: once lake build has succeeded, touch that module's .olean;
   3. LeanImport of the umbrella module WolframPhysicsProofs; the library's declarations are those in the namespace
      WolframPhysics whose module is a module of the library, and every .lean file under formal/WolframPhysicsProofs must
      be a module the umbrella imports;
   4. LeanToTypeTheory of those declarations, with every constant of Lean and Mathlib they rest on;
   5. one TypeTheoryCheck of the whole environment with the compiled kernel;
   6. the axiom gate: the environment has no holes, every Lean theorem of the library is a theorem in it, and each rests
      only on propext, Classical.choice and Quot.sound and, by exact name and kind "Registration", on the operations on
      natural numbers Lean's kernel computes with GMP, which LeanToTypeTheory registers; anything else stops the script,
      naming the theorem and the axiom;
   7. the .wxf, exported from the live environment, then read back: the keys and the headline theorems' axioms must agree;
   8. the .tte, exported from the live environment;
   9. the manifest.
   The files are written to a staging directory and copied into the output directory only when every step passed. Each
   measurement is also written, as it is made, to import_report.wl in the work directory, so a run that dies leaves what
   it got.

   The source hash is the SHA-256 of the listing sha256sum writes for formal/'s sources, every .lean file under
   formal/WolframPhysicsProofs, formal/WolframPhysicsProofs.lean, formal/lakefile.toml, formal/lean-toolchain and
   formal/lake-manifest.json, by their paths from the repository root in byte order, which the shell gives as

     { ls formal/WolframPhysicsProofs.lean formal/lakefile.toml formal/lean-toolchain formal/lake-manifest.json;
       find formal/WolframPhysicsProofs -name '*.lean'; } | LC_ALL=C sort | xargs sha256sum | sha256sum

   so that the tests can tell when the shipped environment is older than formal/.

   Knobs, environment variables:
     WP_FORMAL_DIR            the Lean project (default formal/ of this checkout)
     WP_FORMAL_OUTPUT         the directory the three files go to (default WolframPhysics/FormalProofs/ of this checkout)
     WP_FORMAL_WORK           the work directory: archives, extracted paclets, staging, report (default build/formal-import/)
     WP_LEANLINK_ARCHIVE      the LeanLink archive (default Wolfram__LeanLink-1.3.0.paclet in the work directory); LeanLink
                              1.3.0 has no public download, so it is the build of LeanLink's tag v1.3.0
     WP_TYPETHEORY_ARCHIVE    the TypeTheory archive (default WolframInstitute__TypeTheory-0.94.1.paclet in the work
                              directory), downloaded from its pinned address when it is absent
     WP_FORMAL_MEMORY_GB      the kernel's memory cap for each step, in GB (default 9)
     WP_FORMAL_STEP_SECONDS   the time cap for each step, in seconds (default 3600)
   The pins are the constants below; a bump of formal/'s toolchain, of Mathlib or of either paclet changes them here.

   Exit status: 0 when the three files were written; 1 when a pin does not match, formal/ is not built, a step fails or
   runs out of its time or its memory, or the gate refuses an axiom. The output directory changes only on exit status 0. *)

$HistoryLength = 0;


(* ::Section:: *)
(*Pins*)


$leanToolchainPin = "leanprover/lean4:v4.36.0";

$mathlibRevisionPin = "fc4f59e577feb1a4956671bc04ac18aaaf8cd842";

$leanLinkPin = <|
	"Name" -> "Wolfram/LeanLink",
	"Version" -> "1.3.0",
	"Commit" -> "a384168cd78e811f6405a29263c1d94cb4b1bf4a",
	"Archive" -> "Wolfram__LeanLink-1.3.0.paclet",
	"ArchiveSHA256" -> "c217f8ee58c54cfb015fc0e5e5df4c5ccff74f866c0bab95ac51ef893be3a337"
|>;

$typeTheoryPin = <|
	"Name" -> "WolframInstitute/TypeTheory",
	"Version" -> "0.94.1",
	"SoundnessEpoch" -> 1,
	"Archive" -> "WolframInstitute__TypeTheory-0.94.1.paclet",
	"ArchiveSHA256" -> "c3cda70274dde89492397b61fd7df4b2c6de716ea4817ee7e23089510a02a84c",
	"ArchiveURL" -> "https://www.wolframcloud.com/obj/wolframinstitute/Paclets/WolframInstitute__TypeTheory-0.94.1.paclet"
|>;

(* the modules of the library, which the umbrella imports *)
$umbrella = "WolframPhysicsProofs";

(* the theorems the read-back check and the tests look at *)
$headlines = {
	"WolframPhysics.causalOrder_depends_on_updatingOrder_of_total",
	"WolframPhysics.StringSystem.totalBranchPairCausalInvariant_iff_criticalPairsJoinable",
	"WolframPhysics.completionAddsBToAA",
	"WolframPhysics.twoRuleCompletion_not_total",
	"WolframPhysics.StringSystem.symmetric_peak_closures",
	"WolframPhysics.newman"
};


(* ::Section:: *)
(*The axiom gate*)


(* the axioms a theorem may rest on, each with the kinds TypeTheoryAxiomClosure gives it *)
$allowedAxioms = <|"propext" -> {"Proposition"}, "Classical.choice" -> {"Signature"}, "Quot.sound" -> {"Proposition"}|>;

(* the operations on natural numbers Lean's kernel computes with GMP; LeanToTypeTheory registers each as a trusted
   builtin, of kind "Registration" in a closure *)
$natOperations = {
	"Nat.add", "Nat.sub", "Nat.mul", "Nat.div", "Nat.mod", "Nat.gcd", "Nat.beq", "Nat.ble", "Nat.land", "Nat.lor", "Nat.xor",
	"Nat.shiftLeft", "Nat.shiftRight", "Nat.pow", "Nat.log2"
};

allowedAxiomQ[name_String, kind_String] := Or[
	MemberQ[Lookup[$allowedAxioms, name, {}], kind],
	kind === "Registration" && MemberQ[$natOperations, name]
];


(* ::Section:: *)
(*Paths*)


$repository = ParentDirectory[DirectoryName[$InputFileName]];

knob[name_String, default_] := Replace[Environment[name], {value_String /; value =!= "" :> value, _ -> default}];

$formal = ExpandFileName[knob["WP_FORMAL_DIR", FileNameJoin[{$repository, "formal"}]]];

$output = ExpandFileName[knob["WP_FORMAL_OUTPUT", FileNameJoin[{$repository, "WolframPhysics", "FormalProofs"}]]];

$work = ExpandFileName[knob["WP_FORMAL_WORK", FileNameJoin[{$repository, "build", "formal-import"}]]];

$leanLinkArchive = ExpandFileName[knob["WP_LEANLINK_ARCHIVE", FileNameJoin[{$work, $leanLinkPin["Archive"]}]]];

$typeTheoryArchive = ExpandFileName[knob["WP_TYPETHEORY_ARCHIVE", FileNameJoin[{$work, $typeTheoryPin["Archive"]}]]];

$memoryLimit = Round[ToExpression[knob["WP_FORMAL_MEMORY_GB", "9"]] * 2^30];

$stepSeconds = ToExpression[knob["WP_FORMAL_STEP_SECONDS", "3600"]];

$staging = FileNameJoin[{$work, "staging"}];

$reportFile = FileNameJoin[{$work, "import_report.wl"}];

$environmentFile = "WolframPhysicsProofs.wxf";

$tteFile = "WolframPhysicsProofs.tte";

$manifestFile = "Manifest.wl";


(* ::Section:: *)
(*Reporting*)


$report = <||>;

say[parts___] := WriteString["stdout", DateString[{"Hour", ":", "Minute", ":", "Second"}], "  ", parts, "\n"];

record[key_String, value_] := (
	$report[key] = value;
	Put[$report, $reportFile];
	say[key, ": ", With[{text = ToString[value, InputForm]}, If[StringLength[text] > 3000, StringTake[text, 3000] <> " ...", text]]]
);

fatal[parts__] := (record["FATAL", StringJoin[ToString /@ {parts}]]; Exit[1]);

(* seconds to the hundredth, which InputForm writes as typed *)
seconds[time_?NumericQ] := N[Round[100 time] / 100];

gigabytes[bytes_Integer] := N[Round[1000 bytes / 2^30] / 1000];
gigabytes[_] := Missing["NotAvailable"];

cgroupBytes[file_String] := Quiet[Replace[
	Check[ReadString[FileNameJoin[{"/sys/fs/cgroup", file}]], $Failed],
	{text_String :> Replace[ToExpression[StringTrim[text]], Except[_Integer] -> Missing["NotAvailable"]], _ -> Missing["NotAvailable"]}
]];

memoryNow[] := <|
	"KernelMaxGB" -> gigabytes[MaxMemoryUsed[]],
	"ContainerPeakGB" -> gigabytes[cgroupBytes["memory.peak"]],
	"ContainerNowGB" -> gigabytes[cgroupBytes["memory.current"]]
|>;

describe[failure_Failure] := <|
	"Tag" -> First[failure],
	"Constant" -> Lookup[Last[failure], "Constant", Missing["NotAvailable"]],
	"Message" -> Quiet[Check[failure["Message"], Missing["NotAvailable"]]]
|>;
describe[other_] := With[{text = ToString[other, InputForm]}, If[StringLength[text] > 1000, StringTake[text, 1000] <> " ...", text]];

(* a step: timed, capped in time and in the kernel's memory, its wall time and memory recorded under its label; it gives
   {seconds, result} *)
SetAttributes[step, HoldRest];

step[label_String, body_] := Block[{wall, result},
	say["start ", label, " (at most ", $stepSeconds, " s and ", gigabytes[$memoryLimit], " GB)"];
	{wall, result} = AbsoluteTiming[TimeConstrained[
		MemoryConstrained[body, $memoryLimit, Failure["ResourceMemory", <|"MessageTemplate" -> "the step ran out of memory"|>]],
		$stepSeconds,
		Failure["ResourceTime", <|"MessageTemplate" -> "the step ran out of time"|>]
	]];
	record[label <> " seconds", seconds[wall]];
	record[label <> " memory", memoryNow[]];
	{seconds[wall], result}
];

sha256[file_String] := FileHash[file, "SHA256", All, "HexString"];


(* ::Section:: *)
(*Source hash*)


(* the paths from the repository root of formal/'s sources, whatever the knob names the directory, with their files *)
formalSources[formal_String] := Map[
	Function[{file}, {StringRiffle[Prepend[FileNameSplit[FileNameDrop[file, FileNameDepth[formal]]], "formal"], "/"], file}],
	Join[
		FileNameJoin[{formal, #}] & /@ {"WolframPhysicsProofs.lean", "lakefile.toml", "lean-toolchain", "lake-manifest.json"},
		FileNames["*.lean", FileNameJoin[{formal, "WolframPhysicsProofs"}], Infinity]
	]
];

(* byte order: a path's key is its character codes written with three digits each, whose order as strings is the
   paths' byte order *)
byteOrderKey[path_String] := StringJoin[IntegerString[ToCharacterCode[path], 10, 3]];

formalSourcesHash[formal_String] := Hash[
	StringToByteArray[
		StringJoin[Map[
			Function[{entry}, sha256[Last[entry]] <> "  " <> First[entry] <> "\n"],
			SortBy[formalSources[formal], Function[{entry}, byteOrderKey[First[entry]]]]
		]],
		"UTF-8"
	],
	"SHA256",
	"HexString"
];


(* ::Section:: *)
(*1. Pins*)


record["Host", <|
	"Version" -> $Version,
	"ProcessorCount" -> $ProcessorCount,
	"ELAN_HOME" -> Environment["ELAN_HOME"],
	"CgroupMax" -> Quiet[Check[StringTrim[ReadString["/sys/fs/cgroup/memory.max"]], Missing["NotAvailable"]]],
	"Formal" -> $formal,
	"Output" -> $output,
	"Work" -> $work
|>];

If[ ! DirectoryQ[$work], CreateDirectory[$work, CreateIntermediateDirectories -> True]];

If[ ! FileExistsQ[FileNameJoin[{$formal, "lean-toolchain"}]], fatal["no Lean project at ", $formal]];

If[ StringTrim[ReadString[FileNameJoin[{$formal, "lean-toolchain"}]]] =!= $leanToolchainPin,
	fatal["formal/lean-toolchain is not ", $leanToolchainPin, ": update the pins of this script with the toolchain"]
];

$mathlib = SelectFirst[
	Lookup[Import[FileNameJoin[{$formal, "lake-manifest.json"}], "RawJSON"], "packages", {}],
	Function[{package}, Lookup[package, "name"] === "mathlib"],
	None
];

If[ ! AssociationQ[$mathlib] || $mathlib["rev"] =!= $mathlibRevisionPin,
	fatal["Mathlib in formal/lake-manifest.json is not at ", $mathlibRevisionPin, ": update the pins of this script with Mathlib"]
];

If[ ! FileExistsQ[$typeTheoryArchive],
	say["downloading ", $typeTheoryPin["ArchiveURL"]];
	Quiet[URLDownload[$typeTheoryPin["ArchiveURL"], $typeTheoryArchive]]
];

Scan[
	Apply[Function[{pin, archive},
		If[ ! FileExistsQ[archive], fatal["no archive of ", pin["Name"], " ", pin["Version"], " at ", archive]];
		If[ sha256[archive] =!= pin["ArchiveSHA256"],
			fatal["the archive ", archive, " has the SHA-256 ", sha256[archive], ", not the pinned ", pin["ArchiveSHA256"]]
		]
	]],
	{{$leanLinkPin, $leanLinkArchive}, {$typeTheoryPin, $typeTheoryArchive}}
];

(* extracted afresh each run into a directory of this script's own, and loaded from there alone *)
$paclets = FileNameJoin[{$work, "paclets"}];

If[DirectoryQ[$paclets], DeleteDirectory[$paclets, DeleteContents -> True]];

CreateDirectory[$paclets];

$leanLinkDirectory = Replace[ExtractPacletArchive[$leanLinkArchive, $paclets], {directory_String} :> directory];

$typeTheoryDirectory = Replace[ExtractPacletArchive[$typeTheoryArchive, $paclets], {directory_String} :> directory];

If[ ! StringQ[$leanLinkDirectory] || ! StringQ[$typeTheoryDirectory],
	fatal["the archives did not extract: ", {$leanLinkDirectory, $typeTheoryDirectory}]
];

PacletDirectoryLoad[$leanLinkDirectory];

PacletDirectoryLoad[$typeTheoryDirectory];

Needs["Wolfram`LeanLink`"];

record["LeanLink", <|
	"Location" -> Wolfram`LeanLink`Private`$PacletRoot,
	"Version" -> PacletObject[File[$leanLinkDirectory]]["Version"],
	"LeanToolchain" -> Wolfram`LeanLink`Private`$LeanToolchain
|>];

If[ ! StringQ[Wolfram`LeanLink`Private`$PacletRoot] || ! StringStartsQ[Wolfram`LeanLink`Private`$PacletRoot, $leanLinkDirectory],
	fatal["LeanLink did not load from ", $leanLinkDirectory, " but from ", Wolfram`LeanLink`Private`$PacletRoot]
];

If[ PacletObject[File[$leanLinkDirectory]]["Version"] =!= $leanLinkPin["Version"],
	fatal["the LeanLink archive holds version ", PacletObject[File[$leanLinkDirectory]]["Version"], ", not ", $leanLinkPin["Version"]]
];

If[ StringTrim[ToString[Wolfram`LeanLink`Private`$LeanToolchain]] =!= $leanToolchainPin,
	fatal["LeanLink is built for ", Wolfram`LeanLink`Private`$LeanToolchain, ", not ", $leanToolchainPin]
];

(* TypeTheory is loaded here, at top level, before any expression that names its symbols is read: an expression is read
   whole before it evaluates, and a name read before TypeTheory loads lands in Global` *)
{$bridgeSeconds, $bridge} = step["Load the TypeTheory bridge", Wolfram`LeanLink`Private`loadTypeTheoryBridge[]];

If[$bridge =!= True, fatal["the TypeTheory bridge did not load: ", describe[$bridge]]];

Needs["WolframInstitute`TypeTheory`"];

(* the bridge may load TypeTheory inside a Block on $ContextPath; its names below are read as TypeTheory's, and its context
   goes last, so that System's names keep their meaning *)
If[ ! MemberQ[$ContextPath, "WolframInstitute`TypeTheory`"], $ContextPath = Append[$ContextPath, "WolframInstitute`TypeTheory`"]];

$typeTheoryLoadedFrom = FindFile["WolframInstitute`TypeTheory`"];

$typeTheoryEpoch = WolframInstitute`TypeTheory`PackageScope`$soundnessEpoch;

record["TypeTheory", <|
	"Location" -> $typeTheoryLoadedFrom,
	"Version" -> PacletObject["WolframInstitute/TypeTheory"]["Version"],
	"SoundnessEpoch" -> $typeTheoryEpoch,
	"CompiledKernel" -> WolframInstitute`TypeTheory`PackageScope`compiledKernelAvailableQ[],
	"BatchOptions" -> Wolfram`LeanLink`Private`batchOptions[]
|>];

If[ ! StringQ[$typeTheoryLoadedFrom] || ! StringStartsQ[$typeTheoryLoadedFrom, $typeTheoryDirectory],
	fatal["TypeTheory did not load from ", $typeTheoryDirectory, " but from ", $typeTheoryLoadedFrom]
];

If[ PacletObject["WolframInstitute/TypeTheory"]["Version"] =!= $typeTheoryPin["Version"] || $typeTheoryEpoch =!= $typeTheoryPin["SoundnessEpoch"],
	fatal["TypeTheory is ", PacletObject["WolframInstitute/TypeTheory"]["Version"], " of epoch ", $typeTheoryEpoch, ", not the pinned ",
		$typeTheoryPin["Version"], " of epoch ", $typeTheoryPin["SoundnessEpoch"]]
];

If[ WolframInstitute`TypeTheory`PackageScope`compiledKernelAvailableQ[] =!= True,
	fatal["TypeTheory's compiled kernel is not available on this platform, and the check is the compiled one"]
];


(* ::Section:: *)
(*2. The build*)


$leanVersion = Replace[Quiet[RunProcess[{"lean", "--version"}]], {
	KeyValuePattern[{"ExitCode" -> 0, "StandardOutput" -> output_String}] :> StringTrim[output],
	_ :> fatal["lean is not on PATH: put the bin directory of the toolchain ", $leanToolchainPin, " first on PATH"]
}];

record["Lean", $leanVersion];

(* each source of the library, the umbrella and every .lean under formal/WolframPhysicsProofs, with the .olean lake
   builds from it *)
$builtModules = Map[
	Function[{source},
		{
			source,
			FileNameJoin[Join[
				{$formal, ".lake", "build", "lib", "lean"},
				FileNameSplit[FileNameDrop[DirectoryName[source], FileNameDepth[$formal]]],
				{FileBaseName[source] <> ".olean"}
			]]
		}
	],
	Prepend[FileNames["*.lean", FileNameJoin[{$formal, $umbrella}], Infinity], FileNameJoin[{$formal, $umbrella <> ".lean"}]]
];

$unbuilt = Select[
	$builtModules,
	Apply[Function[{source, olean}, ! FileExistsQ[olean] || AbsoluteTime[FileDate[olean]] < AbsoluteTime[FileDate[source]]]]
];

If[ $unbuilt =!= {},
	fatal["formal/ is not built, or its build is older than these sources: ", Map[First, $unbuilt],
		". Run lake build in formal/ on the build host."]
];

record["Build", <|"Modules" -> Length[$builtModules], "Current" -> True|>];


(* ::Section:: *)
(*3. The library's declarations*)


(* the module name of each .lean file under formal/WolframPhysicsProofs: its path from there, without the extension, its
   parts joined by dots *)
$modules = Sort[Map[
	Function[{file},
		StringRiffle[
			Join[{$umbrella}, Most[FileNameSplit[FileNameDrop[file, FileNameDepth[FileNameJoin[{$formal, $umbrella}]]]]], {FileBaseName[file]}],
			"."
		]
	],
	FileNames["*.lean", FileNameJoin[{$formal, $umbrella}], Infinity]
]];

record["Modules", $modules];

{$importSeconds, $lean} = step[
	"LeanImport",
	LeanImport["Imports" -> {$umbrella}, "ProjectDir" -> $formal, "Filter" -> "WolframPhysics.", "LoadExtensions" -> False]
];

If[ ! MatchQ[$lean, _LeanEnvironment], fatal["LeanImport failed: ", describe[$lean]]];

$moduleOf = AssociationMap[Function[{name}, ToString[$lean[name]["Module"]]], Keys[$lean]];

$names = Keys[Select[$moduleOf, Function[{module}, module === $umbrella || StringStartsQ[module, $umbrella <> "."]]]];

$declarationsByModule = Counts[Lookup[$moduleOf, $names]];

record["Declarations by module", $declarationsByModule];

If[ Complement[$modules, Keys[$declarationsByModule]] =!= {},
	fatal["no declarations of the modules ", Complement[$modules, Keys[$declarationsByModule]], ": the umbrella ", $umbrella,
		".lean must import every module of formal/", $umbrella]
];

$kinds = AssociationMap[Function[{name}, $lean[name]["Kind"]], $names];

$theorems = Keys[Select[$kinds, Function[{kind}, kind === "theorem"]]];

record["Declarations", <|"Count" -> Length[$names], "Kinds" -> Counts[Values[$kinds]]|>];


(* ::Section:: *)
(*4. Translation*)


{$translationSeconds, $environment} = step["LeanToTypeTheory", LeanToTypeTheory[$lean, $names]];

If[FailureQ[$environment], fatal["LeanToTypeTheory failed: ", describe[$environment]]];

record["Constants", Length[$environment]];

record["Translation timings", Wolfram`LeanLink`Private`$lastImportTimings];

record["Kinds", Quiet[Check[Information[$environment, "Kinds"], Missing["NotAvailable"]]]];

(* the Lean environment is no longer needed: its memory goes before the check *)
LeanFreeEnvironment[$lean];


(* ::Section:: *)
(*5. The check*)


{$checkSeconds, $check} = step["TypeTheoryCheck compiled", TypeTheoryCheck[$environment, Method -> "Compiled"]];

record["Check", describe[$check]];

If[ ! MatchQ[$check, _Success], fatal["the compiled TypeTheoryCheck did not pass: ", describe[$check]]];


(* ::Section:: *)
(*6. The axiom gate*)


$holes = Information[$environment, "Holes"];

If[ ! MatchQ[$holes, <||> | {}], fatal["the environment has holes: ", $holes]];

$notTheorems = Select[$theorems, Function[{name}, ! MatchQ[$environment[name], _TypeTheoryTheorem]]];

If[$notTheorems =!= {}, fatal["Lean theorems that are no theorems in the environment: ", $notTheorems]];

If[ ! SubsetQ[$theorems, $headlines], fatal["headline theorems missing from the library: ", Complement[$headlines, $theorems]]];

(* TypeTheoryTerm holds its arguments, so the name and the environment go in with With *)
closureOf[environment_, name_String] := With[{constant = name, saved = environment}, TypeTheoryAxiomClosure[TypeTheoryTerm[constant, saved]]];

{$gateSeconds, $closures} = step["Axiom closures", AssociationMap[Function[{name}, closureOf[$environment, name]], $theorems]];

If[ ! AllTrue[$closures, AssociationQ],
	fatal["no axiom closure for ", Keys[Select[$closures, Function[{closure}, ! AssociationQ[closure]]]], ": ",
		describe[First[Select[$closures, Function[{closure}, ! AssociationQ[closure]]]]]]
];

$refused = Select[
	Map[Function[{closure}, KeySelect[closure, Function[{axiom}, ! allowedAxiomQ[axiom, closure[axiom]]]]], $closures],
	Function[{refused}, refused =!= <||>]
];

If[ $refused =!= <||>,
	fatal["the axiom gate refuses ", Length[$refused], " theorems:\n", StringRiffle[
		KeyValueMap[Function[{theorem, refused}, "  " <> theorem <> " rests on " <> ToString[Normal[refused], InputForm]], $refused],
		"\n"
	]]
];

$axioms = KeySort[Merge[Values[$closures], First]];

record["Gate", <|
	"Theorems" -> Length[$theorems],
	"Axioms" -> $axioms,
	"AxiomFree" -> Count[$closures, <||>],
	"Headlines" -> KeyTake[$closures, $headlines]
|>];


(* ::Section:: *)
(*7. The environment file*)


If[DirectoryQ[$staging], DeleteDirectory[$staging, DeleteContents -> True]];

CreateDirectory[$staging];

{$exportSeconds, $exported} = step["Export .wxf", Export[FileNameJoin[{$staging, $environmentFile}], $environment]];

If[ ! MatchQ[$exported, File[_String]], fatal["the .wxf export failed: ", describe[$exported]]];

$environmentBytes = FileByteCount[FileNameJoin[{$staging, $environmentFile}]];

$environmentHash = sha256[FileNameJoin[{$staging, $environmentFile}]];

record["Environment file", <|"ByteCount" -> $environmentBytes, "SHA256" -> $environmentHash, "ExportSeconds" -> $exportSeconds|>];

{$readSeconds, $read} = step["Read the .wxf back", TypeTheoryEnvironment[File[FileNameJoin[{$staging, $environmentFile}]]]];

If[FailureQ[$read], fatal["the .wxf does not read back: ", describe[$read]]];

If[Keys[$read] =!= Keys[$environment], fatal["the .wxf reads back other constants than the environment's"]];

$readClosures = AssociationMap[Function[{name}, closureOf[$read, name]], $headlines];

If[ $readClosures =!= KeyTake[$closures, $headlines],
	fatal["the headline theorems rest on other axioms in the .wxf read back: ", $readClosures]
];

record["Read back", <|"Seconds" -> $readSeconds, "SameConstants" -> True, "SameHeadlineAxioms" -> True|>];


(* ::Section:: *)
(*8. The .tte*)


{$tteSeconds, $tteExported} = step["Export .tte", Export[FileNameJoin[{$staging, $tteFile}], $environment]];

If[ ! MatchQ[$tteExported, _String | File[_String]] || ! FileExistsQ[FileNameJoin[{$staging, $tteFile}]],
	fatal["the .tte export failed: ", describe[$tteExported]]
];

$tteBytes = FileByteCount[FileNameJoin[{$staging, $tteFile}]];

$tteHash = sha256[FileNameJoin[{$staging, $tteFile}]];

record["TTE file", <|"ByteCount" -> $tteBytes, "SHA256" -> $tteHash, "ExportSeconds" -> $tteSeconds|>];


(* ::Section:: *)
(*9. The manifest*)


$sources = SortBy[formalSources[$formal], Function[{entry}, byteOrderKey[First[entry]]]];

$manifest = <|
	"Name" -> "WolframPhysicsProofs",
	"Environment" -> <|
		"File" -> $environmentFile,
		"SHA256" -> $environmentHash,
		"ByteCount" -> $environmentBytes,
		"ExportSeconds" -> $exportSeconds,
		"ReadSeconds" -> $readSeconds
	|>,
	"TTE" -> <|"File" -> $tteFile, "SHA256" -> $tteHash, "ByteCount" -> $tteBytes, "ExportSeconds" -> $tteSeconds|>,
	"Constants" -> Length[$environment],
	"Declarations" -> Length[$names],
	"Theorems" -> Length[$theorems],
	"DeclarationsByModule" -> KeySort[$declarationsByModule],
	"CheckSeconds" -> $checkSeconds,
	"TranslationSeconds" -> $translationSeconds,
	"Axioms" -> $axioms,
	"TypeTheory" -> KeyTake[$typeTheoryPin, {"Version", "SoundnessEpoch", "ArchiveSHA256", "ArchiveURL"}],
	"LeanLink" -> KeyTake[$leanLinkPin, {"Version", "Commit", "ArchiveSHA256"}],
	"Lean" -> <|"Toolchain" -> $leanToolchainPin, "Version" -> $leanVersion|>,
	"Mathlib" -> <|"Revision" -> $mathlib["rev"], "InputRevision" -> Lookup[$mathlib, "inputRev", Missing["NotAvailable"]]|>,
	"Sources" -> <|"SHA256" -> formalSourcesHash[$formal], "Files" -> Map[First, $sources]|>,
	"WolframVersion" -> $Version,
	"Date" -> DateString["ISODateTime"]
|>;

manifestText[manifest_Association] := StringJoin[
	"(* The formal proofs WolframPhysics ships, written by scripts/import_formal.wls and never by hand: the environment file\n",
	"   and its .tte, the pins they were made with, and the hash of formal/'s sources they were made from. *)\n\n<|\n",
	StringRiffle[
		KeyValueMap[Function[{key, value}, "\t" <> ToString[key, InputForm] <> " -> " <> ToString[value, InputForm]], manifest],
		",\n"
	],
	"\n|>\n"
];

With[{stream = OpenWrite[FileNameJoin[{$staging, $manifestFile}]]}, WriteString[stream, manifestText[$manifest]]; Close[stream]];

If[ Get[FileNameJoin[{$staging, $manifestFile}]] =!= $manifest, fatal["the manifest does not read back as written"]];

record["Manifest", $manifest];


(* ::Section:: *)
(*The output*)


If[ ! DirectoryQ[$output], CreateDirectory[$output, CreateIntermediateDirectories -> True]];

Scan[
	Function[{file},
		CopyFile[FileNameJoin[{$staging, file}], FileNameJoin[{$output, file}], OverwriteTarget -> True];
		If[ sha256[FileNameJoin[{$output, file}]] =!= sha256[FileNameJoin[{$staging, file}]], fatal["the copy of ", file, " differs"]]
	],
	{$environmentFile, $tteFile, $manifestFile}
];

record["Written", FileNameJoin[{$output, #}] & /@ {$environmentFile, $tteFile, $manifestFile}];

record["Final memory", memoryNow[]];

Exit[0]
