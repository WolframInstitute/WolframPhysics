(* ::Package:: *)

(* What scripts/build_docs.wls and scripts/release.wls share: PacletPage
   (WolframInstitute/PacletPage), TypeTheory, the directories, and the options WolframPhysics is
   built and published with, kept in one place so the two scripts cannot drift apart.

   PacletPage comes from its GitHub repository at the tag PACLETPAGE_REF names, by default the one
   below, fetched into build/tools and read from the Kernel file of that copy, so a build uses
   that release and the converter it pins (its Assets/Converter.wxf), whatever is installed on
   the machine. PACLETPAGE_DIR names a PacletPage checkout to use instead. A failed fetch is
   fatal.

   A release tag already fetched is reused: its copy in build/tools is read when it holds
   PacletPage of the tag's version, and fetched again otherwise; a branch is fetched every time.

   TypeTheory (WolframInstitute/TypeTheory), which the examples of WolframPhysicsEnvironment need,
   is the optional dependency WolframPhysics/PacletInfo.wl declares. The build installs it
   itself ("InstallDependencies" in $buildOptions below), at the release the declaration's "Pin"
   names, its archive checked against the pinned SHA-256, into build/dependencies, together with
   PacletPage's own dependencies; scripts/typetheory.wl installs the same copy there for
   scripts/run_doc_examples.wls and scripts/run_tests.wls. *)

$repositoryDirectory = ParentDirectory[DirectoryName[$InputFileName]];
$pacletDirectory = FileNameJoin[{$repositoryDirectory, "WolframPhysics"}];
$docsDirectory = FileNameJoin[{$repositoryDirectory, "docs", "en"}];
$definitionFile = FileNameJoin[{$repositoryDirectory, "docs", "ResourceDefinition.md"}];
$toolsDirectory = FileNameJoin[{$repositoryDirectory, "build", "tools"}];
$dependencyDirectory = FileNameJoin[{$repositoryDirectory, "build", "dependencies"}];

$pacletPageRef = Replace[Environment["PACLETPAGE_REF"], Except[_String?(StringLength[#] > 0 &)] -> "v0.3.113"];

(* The site and the paclet resource it frames belong to this account: PacletPage refuses to
   publish from a kernel connected as any other, and never connects by itself. *)
$siteAccount = Replace[Environment["WP_ACCOUNT"], Except[_String?(StringLength[#] > 0 &)] -> "wolframinstitute@wolframinstitute.org"];
$siteName = "WolframPhysics";

(* a release tag, v0.3.113, names one version for good; a branch or a commit is fetched every time *)
versionTagQ[ref_String] := StringMatchQ[ref, "v" ~~ DigitCharacter .. ~~ ("." ~~ DigitCharacter ..) ...]

(* the one top directory of an extraction when it is PacletPage, of the tag's version for a
   release tag (v0.3.113 is 0.3.113), else None *)
pacletPageCopy[target_String, ref_String] := With[
    {tops = If[DirectoryQ[target], Select[FileNames["*", target], DirectoryQ], {}]},
    If[ Length[tops] === 1 && FileExistsQ[FileNameJoin[{First[tops], "Kernel", "PacletPage.wl"}]] &&
            (! versionTagQ[ref] || Quiet[PacletObject[File[First[tops]]]["Version"]] === StringDrop[ref, 1]),
        First[tops],
        None
    ]
];

(* PacletPage's archive of a tag, extracted, and its one top directory: the copy already in
   build/tools, or one fetched afresh. The network is enabled for this fetch alone:
   $AllowInternet is a machine-wide setting, never assigned here. *)
fetchPacletPage[ref_String] := Module[{name, zip, target, response, copy},
    name = "PacletPage-" <> StringReplace[ref, Except[WordCharacter | "." | "-"] -> "_"];
    zip = FileNameJoin[{$toolsDirectory, name <> ".zip"}];
    target = FileNameJoin[{$toolsDirectory, name}];
    copy = If[versionTagQ[ref], pacletPageCopy[target, ref], None];
    If[StringQ[copy], Return[copy, Module]];
    response = Block[{$AllowInternet = True},
        URLRead["https://github.com/WolframInstitute/PacletPage/archive/" <> ref <> ".zip"]];
    If[ ! MatchQ[response, _HTTPResponse] || response["StatusCode"] =!= 200,
        Print["FATAL: could not fetch PacletPage ", ref]; Exit[1]];
    If[ ! DirectoryQ[$toolsDirectory], CreateDirectory[$toolsDirectory, CreateIntermediateDirectories -> True]];
    If[FileExistsQ[zip], DeleteFile[zip]];
    BinaryWrite[zip, response["BodyByteArray"]]; Close[zip];
    If[DirectoryQ[target], DeleteDirectory[target, DeleteContents -> True]];
    ExtractArchive[zip, target];
    copy = pacletPageCopy[target, ref];
    If[ copy === None, Print["FATAL: the PacletPage archive of ", ref, " holds no PacletPage paclet of its version."]; Exit[1]];
    copy
];

$pacletPageDirectory = With[{dir = Environment["PACLETPAGE_DIR"]},
    If[ StringQ[dir] && StringLength[dir] > 0,
        If[ ! DirectoryQ[dir], Print["FATAL: PACLETPAGE_DIR is not a directory: ", dir]; Exit[1]]; dir,
        fetchPacletPage[$pacletPageRef]
    ]
];
Get[FileNameJoin[{$pacletPageDirectory, "Kernel", "PacletPage.wl"}]];
If[ ! MemberQ[$Packages, "WolframInstitute`PacletPage`"], Print["FATAL: PacletPage did not load."]; Exit[1]];
Print["PacletPage ", If[StringQ[Environment["PACLETPAGE_DIR"]], $pacletPageDirectory, $pacletPageRef]];

(* The pages are the markdown under docs/en whose frontmatter names a template (Guide, TechNote,
   Symbol); the definition is docs/ResourceDefinition.md. Pages convert in this kernel alone, the
   default for a machine other builds share; WP_PARALLEL gives a number of parallel kernels. The
   cache lives in the repository's build/, outside the paclet directory the archive packs, and so
   do the dependencies the build installs: every one PacletInfo.wl declares, TypeTheory alone, at
   its pinned release, into build/dependencies, which PacletPage loads in the building kernel and
   in every kernel it converts pages on, and whose code keys the pages' cache. The archive does
   not carry them. *)
$buildOptions = {
    "Source" -> $docsDirectory,
    "Definition" -> $definitionFile,
    "CacheDirectory" -> FileNameJoin[{$repositoryDirectory, "build", "cache"}],
    "InstallDependencies" -> All,
    "DependencyDirectory" -> $dependencyDirectory,
    "Parallel" -> Replace[Environment["WP_PARALLEL"], {
        n_String /; StringMatchQ[n, DigitCharacter ..] && FromDigits[n] > 0 :> FromDigits[n],
        _ -> False
    }]
};

(* Feedback sent through the site's form is readable by the publishing account and by signed-in
   accounts of these domains. *)
$siteOptions = {
    "FeedbackOptions" -> {"Domains" -> {"wolframinstitute.org", "wolfram.com"}},
    "VersionLabel" -> True,
    "Footer" -> True
};

(* A build is good when every page converted and no section reads a name that only an earlier
   section gave a value: PacletPage keeps such a page out of its cache, so every build reports it
   until it is fixed. *)
checkBuild[result_] := Module[{unevaluated},
    If[ ! AssociationQ[result], Print["FATAL: BuildPacletDocumentation gave ", Short[result, 2]]; Exit[1]];
    Print["pages: ", Length[result["Notebooks"]], " (", Length[result["Evaluated"]], " evaluated, ",
        Length[result["Cached"]], " cached)   definition: ", result["Definition"]];
    If[ result["Failed"] =!= {}, Print["FAILED: ", result["Failed"]]; Exit[1]];
    unevaluated = Lookup[result, "Unevaluated", <||>];
    If[ Length[unevaluated] > 0,
        KeyValueMap[Print["UNEVALUATED ", FileNameTake[#1], ": ", #2] &, unevaluated];
        Exit[1]
    ];
    result
];
