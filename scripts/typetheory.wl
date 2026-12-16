(* ::Package:: *)

(* The paclet WolframInstitute/TypeTheory, which WolframPhysicsEnvironment needs to read the formal
   proofs, for the scripts that run the documentation's examples and the tests with it:
   scripts/run_doc_examples.wls and scripts/run_tests.wls --typetheory.

   TypeTheory is the optional dependency WolframPhysics/PacletInfo.wl declares, and PacletPage's
   dependency manager installs it here as the documentation build does (scripts/pacletpage.wl,
   "InstallDependencies"): the release the declaration's "Pin" names, downloaded from the pinned
   archive, checked against the pinned SHA-256 and unpacked into build/dependencies, which is
   loaded with PacletDirectoryLoad, so the build, the example runner and the tests read one copy.
   A copy already there of the pinned release is reused without the network. Nothing is written
   under the user's paclet base, and its readiness check is not run. A failed install is fatal.

   PacletPage comes from scripts/pacletpage.wl, read here unless a script has read it already; it
   is read with $ContextPath kept, so that the kernel that runs the tests does not see PacletPage's
   names. $typeTheoryDirectory is the directory of the installed copy, which a script loads in
   the kernels it starts. The network is enabled for the install alone: $AllowInternet is a
   machine-wide setting, never assigned here. *)

If[ ! StringQ[$dependencyDirectory],
    Block[{$ContextPath = $ContextPath}, Get[FileNameJoin[{DirectoryName[$InputFileName], "pacletpage.wl"}]]]
];

$typeTheoryDirectory = Module[{start = AbsoluteTime[], installed, paclet},
    installed = Block[{$AllowInternet = True},
        WolframInstitute`PacletPage`InstallPacletDependencies[File[$pacletDirectory], "WolframInstitute/TypeTheory",
            "TargetDirectory" -> $dependencyDirectory, "Pinned" -> True, "CheckReadiness" -> False]
    ];
    paclet = If[AssociationQ[installed], Lookup[installed, "WolframInstitute/TypeTheory"], installed];
    If[ ! MatchQ[paclet, _PacletObject],
        Print["FATAL: PacletPage did not install TypeTheory: ", Short[paclet, 3]];
        Exit[1]
    ];
    Print["TypeTheory ", paclet["Version"], " in build/dependencies, in ",
        ToString[NumberForm[AbsoluteTime[] - start, {Infinity, 1}]], " s"];
    paclet["Location"]
];
