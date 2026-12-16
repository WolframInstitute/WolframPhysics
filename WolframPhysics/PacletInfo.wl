(* ::Package:: *)

(* "Categories" here is the paclet's own tag list. The Paclet Repository categories are a fixed
   list the resource system serves ("Graphs & Networks", "Scientific and Medical Data &
   Computation", ...) and are declared in docs/ResourceDefinition.md, which the publish script
   checks against that list.

   "Dependencies" is read by PacletPage's dependency manager (PacletDependencyInformation,
   InstallPacletDependencies, PacletDependencyDialog), never by PacletInstall, which installs no
   dependency. TypeTheory is optional: only WolframPhysicsEnvironment needs it, to read the formal
   proofs. A reader installs a release of the declared version or later; its "Check" runs every
   test WolframPhysicsEnvironment makes before it reads the proofs (TypeTheory loads, is no older
   than the release that saved them and is of their soundness epoch, and the saved file is the
   one the manifest pins) and gives True or the Failure WolframPhysicsEnvironment would give.
   Its "Pin" is the release FormalProofs/Manifest.wl records, which the documentation build
   (scripts/pacletpage.wl) and the scripts that run the examples and the tests
   (scripts/typetheory.wl) install into build/dependencies; Tests/Formalization/Environment.wlt
   checks that the pin and the manifest agree. *)
PacletObject[<|
  "Name" -> "WolframInstitute/WolframPhysics",
  "PublisherID" -> "WolframInstitute",
  "Version" -> "0.3.0",
  "WolframVersion" -> "15.0+",
  "Description" -> "An aggregation of Wolfram Physics Project functionality",

  "Creator" -> "Wolfram Institute",
  "License" -> "MIT",
  "Keywords" -> {
    "hypergraph", "multiway", "causal graph", "branchial graph", "rulial",
    "Wolfram physics", "multicomputation"
  },
  "Categories" -> {"Physics", "Graphs & Networks"},
  "PrimaryContext" -> "WolframInstitute`WolframPhysics`",
  "Dependencies" -> {
    <|
      "Name" -> "WolframInstitute/TypeTheory",
      "Optional" -> True,
      "Version" -> "0.94.1+",
      "Resource" -> "https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/TypeTheory",
      "Description" -> "Type checking for the Calculus of Inductive Constructions: WolframPhysicsEnvironment reads the checked formal proofs with it",
      "Check" -> "WolframInstitute`WolframPhysics`PackageScope`formalProofsReadyQ",
      "Pin" -> <|
        "Version" -> "0.94.1",
        "Archive" -> "https://www.wolframcloud.com/obj/wolframinstitute/Paclets/WolframInstitute__TypeTheory-0.94.1.paclet",
        "SHA256" -> "c3cda70274dde89492397b61fd7df4b2c6de716ea4817ee7e23089510a02a84c"
      |>
    |>
  },
  "Extensions" -> {
    {
      "Kernel",
      "Root" -> "Kernel",
      "Context" -> {"WolframInstitute`WolframPhysics`"}
    },
    {
      "Documentation",
      "Root" -> "Documentation",
      "Language" -> "English"
    },
    {
      "Test",
      "Root" -> "Tests",
      "Method" -> "Experimental-v1"
    },
    {
      "Asset",
      "Root" -> "FormalProofs",
      "Assets" -> {
        {"WolframPhysicsProofs", "WolframPhysicsProofs.wxf"},
        {"WolframPhysicsProofsManifest", "Manifest.wl"}
      }
    },
    {
      "Asset",
      "Root" -> "Data",
      "Assets" -> {
        {"WolframPhysicsClaims", "WolframPhysicsClaims.wl"}
      }
    }
  }
|>]
