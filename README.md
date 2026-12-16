# WolframPhysics

A Wolfram Language paclet that aggregates the functionality of the Wolfram
Physics Project into a single library: hypergraph rewriting, Wolfram models,
multiway systems, causal and branchial graphs, rulial space and
multicomputation. Each area is to ship with a reference implementation and
documentation that links back to the source material.

> Status: the first topic, formal foundations, is implemented. The paclet
> exports sixteen functions that decide termination, local confluence,
> confluence and the two readings of causal invariance of rewriting systems,
> with the events, runs, causal graphs and state graphs of string rewriting
> they are decided from; it registers the project's claims catalog as four
> entity types; and `WolframPhysicsEnvironment` gives the definitions and
> theorems of the project's formalization as a TypeTheory environment, which
> the paclet carries checked (TypeTheory is an optional dependency). Its
> documentation is a tree of guide pages, a root over one guide per area of
> the field and one guide per topic under each area, which together survey
> and link the paclet's own functions and every relevant function that
> already exists across the ecosystem: the built-in Wolfram Language, the
> Wolfram Function Repository, published paclets (SetReplace,
> WolframInstitute/Hypergraph, Wolfram/Multicomputation,
> WolframInstitute/HypergraphRewriteEngine), the wolframphysics.org site,
> Wolfram Community and the Wolfram Institute. Further implementations are
> added a topic at a time from the research behind those guides.

## Install

A development build is published as a public resource in the Wolfram Institute's
Wolfram Cloud account:
[WolframInstitute/WolframPhysics](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/WolframPhysics).

```wolfram
PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/WolframPhysics"], ForceVersionInstall -> True]
Needs["WolframInstitute`WolframPhysics`"]
```

The documentation is read through the site at
[https://www.wolframcloud.com/obj/wolframinstitute/WolframPhysics](https://www.wolframcloud.com/obj/wolframinstitute/WolframPhysics),
a single-page browser over the deployed resource's pages with a feedback form on
every page, published with [PacletPage](https://github.com/WolframInstitute/PacletPage);
the pages also open in the Documentation Center after `Needs`.

## Goals

- Aggregate the functionality of the Wolfram Physics Project "from the wild"
  (the built-in language, the Function Repository, published paclets, the
  wolframphysics.org technical introduction and bulletins, Community posts,
  Institute research) into one place, under one context.
- Implement each concept in idiomatic Wolfram Language, mirroring the
  definition the Physics Project gives it.
- Document every public symbol thoroughly, with examples and references back
  to the source material.

## What's here

- `WolframPhysics/`: the paclet (context `` WolframInstitute`WolframPhysics` ``),
  with the umbrella loader in `WolframPhysics/Kernel/WolframPhysics.wl`, the
  paclet-wide parameters in `Kernel/GeneralParameters.wl`, one kernel file
  per topic under `Kernel/<Category>/` (`Rewriting/`, `Formalization/`), the
  claims catalog's data in `WolframPhysics/Data/`, the checked formal
  environment in `WolframPhysics/FormalProofs/`, tests under
  `WolframPhysics/Tests/`, and, once they are built, the documentation
  notebooks under `WolframPhysics/Documentation/English/`. Those notebooks are
  build artifacts and are not in git: `./build_docs.sh` writes them from the
  markdown, and every release rebuilds them, so a fresh clone has none until
  you run the build (see [CONTRIBUTING.md](CONTRIBUTING.md), "Building the
  documentation").
- `docs/en/`: the documentation sources, the source of truth (Markdown built
  to notebooks):
  `Guides/WolframPhysics.md`, the root guide and the documentation home, over
  `Guides/<Area>/<Area>.md`, the hub of one area, over
  `Guides/<Area>/<Leaf>.md`, the full page for one topic of that area; the
  hierarchy is thematic, so a function or a paclet appears wherever the
  subject calls for it, on as many pages as need it. `Tutorials/`;
  `ReferencePages/Symbols/`, one page per exported symbol;
  `ReferencePages/Entities/`, one page per entity type (`Template: Entity`).
  `docs/ResourceDefinition.md` is the paclet resource's definition.
- `docs/research/`: the research reports the guides are written from, one
  `<source>.md` per source surveyed (the Function Repository, the Paclet
  Repository, GitHub, the Wolfram Institute, the built-in language).
- `formal/`: the Lean library of the formalization, imported into
  TypeTheory by `scripts/import_formal.wls` into the environment the paclet
  ships.
- `docs/notes/`: the authoring notes that came out of probing the converter
  (argument naming, example state, math rendering), plus one design note per
  topic, `docs/notes/<Topic>.md`, once a topic is implemented.
- [GUIDE.md](GUIDE.md): the Wolfram Language style guide for the project and
  the documentation rules.
- `scripts/`: the build and the release, `build_docs.wls` and `release.wls`,
  both PacletPage's functions with this paclet's settings (`pacletpage.wl`),
  and the lint, the example runner and the test runner.
- [CONTRIBUTING.md](CONTRIBUTING.md): architecture, how to add a topic, how
  to run the tests, and how to build, check and publish the documentation.
- [AGENTS.md](AGENTS.md): guidance for AI agents and automated contributors,
  and the task-playbook skills in [`.agent-skills/`](.agent-skills/).

## License

MIT, see [LICENSE.md](LICENSE.md). The paclet declares the same in its
`PacletInfo.wl`.
