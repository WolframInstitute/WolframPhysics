#!/usr/bin/env wolframscript
(* Publish WolframPhysics with PacletPage's PublishPacletPage, in one kernel and so one cloud
   account: build the documentation (as scripts/build_docs.wls does), build the paclet archive
   and check that it holds every page and loads alone in a fresh kernel, deploy the paclet
   resource to <account>/DeployedResources/Paclet/WolframInstitute/WolframPhysics, publish the
   documentation site around it with its feedback form, and check the site as an anonymous
   reader sees it:

       https://www.wolframcloud.com/obj/wolframinstitute/WolframPhysics

   The documentation build fetches what scripts/build_docs.wls fetches (scripts/pacletpage.wl):
   PacletPage at its pinned tag, and the pinned TypeTheory release of the paclet's optional
   dependency, which only the build loads; the archive does not carry TypeTheory, and a reader
   installs it as PacletInfo.wl declares.

   The kernel must be connected as $siteAccount (scripts/pacletpage.wl; WP_ACCOUNT overrides it),
   and PacletPage refuses any other. From a machine with several accounts:

       wolframscript -f ~/.claude/skills/wolfram-cloud-account/run-as.wls wolframinstitute scripts/release.wls

   In CI, WOLFRAM_CLOUD_USER and WOLFRAM_CLOUD_PASSWORD connect it.

       scripts/release.wls               build, deploy, publish, check
       scripts/release.wls --dry-run     build the documentation and the archive and check them;
                                         deploy nothing (no login needed)
       scripts/release.wls --republish   replace the deployed release of this same version, which
                                         PacletPage refuses otherwise once it was published from
                                         another commit

   Exit status: 0 when everything published and the check found every page reachable; 1
   otherwise. *)

$ProgressReporting = False

Get[FileNameJoin[{DirectoryName[$InputFileName], "pacletpage.wl"}]]

args = Rest[$ScriptCommandLine]
dryRun = MemberQ[args, "--dry-run"]

With[{id = Environment["WOLFRAM_CLOUD_USER"], password = Environment["WOLFRAM_CLOUD_PASSWORD"]},
    If[ ! dryRun && StringQ[id] && StringQ[password] && $WolframID =!= id,
        CloudConnect[id, password]]
]

If[ ! dryRun && $WolframID =!= $siteAccount,
    Print["FATAL: publishing needs a kernel connected as ", $siteAccount, "; this one is connected as ",
        $WolframID, ". Nothing was built or published."];
    Exit[1]
]
Print[If[dryRun, "dry run", "publishing as " <> $WolframID]]

result = Block[{$AllowInternet = True},
    WolframInstitute`PacletPage`PublishPacletPage[$pacletDirectory, $siteName,
        (* a dry run deploys nothing, so it runs under any login, or none *)
        "Account" -> If[dryRun, Automatic, $siteAccount],
        "DryRun" -> dryRun,
        "Monitor" -> True,
        "BuildOptions" -> $buildOptions,
        "ResourceOptions" -> If[MemberQ[args, "--republish"], {"Republish" -> True}, {}],
        "SiteOptions" -> $siteOptions
    ]
]

If[ ! AssociationQ[result],
    Print["FATAL: PublishPacletPage failed", If[FailureQ[result], ": " <> ToString[result["Message"]], ""]];
    Exit[1]
]

checkBuild[result["Build"]]
With[{resource = result["Resource"]},
    Print["archive: ", resource["Archive"], " (", resource["ArchiveSize"], "), loads alone: ", TrueQ[resource["Load", "OK"]]];
    Print["resource: ", resource["Resource"], If[TrueQ[resource["Deployed"]], "", " (dry run: not deployed)"]];
    If[ ! TrueQ[resource["Load", "OK"]], Exit[1]]
]
If[ AssociationQ[result["Site"]], Print["site: ", result["Site"]["Site"]]]
If[ AssociationQ[result["Check"]],
    Scan[Print["check failed: ", #["Check"], ": ", #["Detail"]] &,
        Select[Normal[result["Check"]["Checks"]], ! TrueQ[#["OK"]] &]];
    Print["check: ", If[TrueQ[result["Check"]["OK"]], "everything is reachable", "problems found"]];
    If[ ! TrueQ[result["Check"]["OK"]], Exit[1]]
]

Print["done"]
Exit[0]
