(* ::Package:: *)

(* The paclet WolframInstitute/TypeTheory, which WolframPhysicsEnvironment needs to read the formal
   proofs, for the scripts that evaluate the documentation's examples: scripts/pacletpage.wl (and
   through it scripts/build_docs.wls and scripts/release.wls) and scripts/run_doc_examples.wls,
   kept in this one place so that the build and the example gate load the same copy.

   TypeTheory is optional for the paclet and is not on the Paclet Repository, and nothing here
   installs it. The release WolframPhysics/FormalProofs/Manifest.wl pins, its "TypeTheory" entry's
   "Version", is downloaded from that entry's "ArchiveURL" into build/tools, checked against its
   "ArchiveSHA256" and extracted there; $typeTheoryDirectory is the extracted paclet directory, which
   a script loads with PacletDirectoryLoad in its kernel and in the kernels it starts. A later run
   reuses the extracted directory while the archive kept beside it still has the pinned SHA-256,
   and fetches again otherwise; a new version is fetched beside the old one. A manifest with no
   such pin, a failed download, an archive whose SHA-256 is not the pinned one and an archive that
   holds no TypeTheory of the pinned version are fatal. The network is enabled for the download
   alone: $AllowInternet is a machine-wide setting, never assigned here. *)

(* the manifest's pins of TypeTheory: <|"Version" -> ..., "ArchiveURL" -> ..., "ArchiveSHA256" -> ..., ...|> *)
typeTheoryPins[repository_String] := Replace[
    Quiet[Get[FileNameJoin[{repository, "WolframPhysics", "FormalProofs", "Manifest.wl"}]]],
    {
        KeyValuePattern["TypeTheory" -> pins : KeyValuePattern[{"Version" -> _String, "ArchiveURL" -> _String, "ArchiveSHA256" -> _String}]] :>
            Association[pins],
        _ :> (Print["FATAL: WolframPhysics/FormalProofs/Manifest.wl pins no TypeTheory archive."]; Exit[1])
    }
];

pinnedArchiveQ[archive_String, pins_Association] :=
    FileExistsQ[archive] && FileHash[archive, "SHA256", All, "HexString"] === pins["ArchiveSHA256"];

(* the one paclet directory under an extraction, when it is the pinned TypeTheory, else None *)
typeTheoryPaclet[folder_String, pins_Association] := With[
    {tops = If[DirectoryQ[folder], Select[FileNames["*", folder], DirectoryQ], {}]},
    If[ Length[tops] === 1 && FileExistsQ[FileNameJoin[{First[tops], "PacletInfo.wl"}]] &&
            MatchQ[PacletObject[File[First[tops]]], paclet_PacletObject /;
                paclet["Name"] === "WolframInstitute/TypeTheory" && paclet["Version"] === pins["Version"]],
        First[tops],
        None
    ]
];

(* The extracted paclet directory of the pinned TypeTheory under tools: the copy there, or one
   fetched afresh, extracted into a directory of its own and moved into place only once it holds the
   pinned paclet, so that an interrupted run leaves no copy that looks whole. *)
fetchTypeTheory[pins_Association, tools_String] := Module[
    {start = AbsoluteTime[], name, archive, folder, staging, response, paclet, fetched = False},
    name = "TypeTheory-" <> pins["Version"];
    archive = FileNameJoin[{tools, name <> ".paclet"}];
    folder = FileNameJoin[{tools, name}];
    paclet = If[pinnedArchiveQ[archive, pins], typeTheoryPaclet[folder, pins], None];
    If[ paclet === None,
        fetched = True;
        If[ ! DirectoryQ[tools], CreateDirectory[tools, CreateIntermediateDirectories -> True]];
        If[FileExistsQ[archive], DeleteFile[archive]];
        response = Block[{$AllowInternet = True}, URLRead[pins["ArchiveURL"]]];
        If[ ! MatchQ[response, _HTTPResponse] || response["StatusCode"] =!= 200,
            Print["FATAL: could not fetch TypeTheory ", pins["Version"], " from ", pins["ArchiveURL"]]; Exit[1]];
        BinaryWrite[archive, response["BodyByteArray"]]; Close[archive];
        If[ ! pinnedArchiveQ[archive, pins],
            DeleteFile[archive];
            Print["FATAL: the archive at ", pins["ArchiveURL"], " is not the one the manifest pins: its SHA-256 is not ",
                pins["ArchiveSHA256"], "."];
            Exit[1]
        ];
        staging = folder <> ".partial";
        Scan[If[DirectoryQ[#], DeleteDirectory[#, DeleteContents -> True]] &, {staging, folder}];
        ExtractArchive[archive, staging];
        If[ typeTheoryPaclet[staging, pins] === None,
            Print["FATAL: the TypeTheory archive holds no paclet WolframInstitute/TypeTheory ", pins["Version"], "."]; Exit[1]];
        RenameDirectory[staging, folder];
        paclet = typeTheoryPaclet[folder, pins]
    ];
    Print["TypeTheory ", pins["Version"], If[fetched, ", fetched and extracted in ", ", the copy in build/tools, checked in "],
        ToString[NumberForm[AbsoluteTime[] - start, {Infinity, 1}]], " s"];
    paclet
];

$typeTheoryDirectory = With[{repository = ParentDirectory[DirectoryName[$InputFileName]]},
    fetchTypeTheory[typeTheoryPins[repository], FileNameJoin[{repository, "build", "tools"}]]
];
