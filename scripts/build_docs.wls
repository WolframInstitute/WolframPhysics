#!/usr/bin/env wolframscript
(* Build the documentation with PacletPage's BuildPacletDocumentation: each docs/en/**/*.md page
   whose frontmatter names a page template becomes a notebook under
   WolframPhysics/Documentation/English/, flat by its URI's name, and docs/ResourceDefinition.md
   becomes WolframPhysics/ResourceDefinition.nb. No cloud login is needed. scripts/pacletpage.wl
   fetches into build/tools PacletPage at its pinned tag, and the build installs into
   build/dependencies the dependencies WolframPhysics/PacletInfo.wl declares at their pins, the
   TypeTheory release the examples of WolframPhysicsEnvironment read the formal proofs with; both
   are reused by later builds.

       wolframscript -file scripts/build_docs.wls                build what changed
       wolframscript -file scripts/build_docs.wls --no-cache     convert and evaluate every page again
       wolframscript -file scripts/build_docs.wls --prune        also delete notebooks whose markdown is gone
       wolframscript -file scripts/build_docs.wls only=<regex>   build only the pages whose file name, .md included, the regex matches whole:
                                                                 only='(ConfluentQ|TerminatingQ)\.md'

   Knobs (scripts/pacletpage.wl): PACLETPAGE_REF, PACLETPAGE_DIR, WP_PARALLEL.
   Exit status: 0 when every page converted, 1 otherwise. ./build_docs.sh wraps it. *)

$ProgressReporting = False

Get[FileNameJoin[{DirectoryName[$InputFileName], "pacletpage.wl"}]]

args = Rest[$ScriptCommandLine]
only = FirstCase[args, s_String /; StringStartsQ[s, "only="] :> StringDrop[s, 5], None]

result = checkBuild[WolframInstitute`PacletPage`BuildPacletDocumentation[$pacletDirectory,
    Sequence @@ $buildOptions,
    "Monitor" -> True,
    If[MemberQ[args, "--no-cache"], "UseCache" -> False, Sequence @@ {}],
    If[MemberQ[args, "--prune"] && only === None, "Prune" -> True, Sequence @@ {}],
    If[StringQ[only], "Files" -> RegularExpression[only], Sequence @@ {}]
]]

Print["done"]
Exit[0]
