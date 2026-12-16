# Contributing to WolframPhysics

WolframPhysics is a Wolfram Language paclet (`WolframInstitute/WolframPhysics`)
that aggregates the functionality of the Wolfram Physics Project. This document
covers how the repository is structured, how a topic is added, how the tests
run, and how the documentation is built, checked, read and published. Coding
conventions and the documentation rules live in [GUIDE.md](GUIDE.md); read it
before writing code or a page. [AGENTS.md](AGENTS.md) is the entry point for
AI agents and automated contributors. The scripts and the conventions here are
ported from the WolframInstitute/PureMath and HypergraphRewritingEngine
repositories, whose scripts carry the same headers.

## Repository layout

```
  README.md
  GUIDE.md                   Wolfram Language style guide and documentation rules
  CONTRIBUTING.md            this file
  AGENTS.md  CLAUDE.md       agent guidance (CLAUDE.md imports AGENTS.md)
  LICENSE.md                 MIT
  build_docs.sh              markdown -> notebooks wrapper (finds wolframscript, runs scripts/build_docs.wls)
  scripts/
    pacletpage.wl            what the two below share: PacletPage at a pinned tag, the declared dependencies, the directories, the account, the site options
    typetheory.wl            the pinned TypeTheory, installed by PacletPage into build/dependencies for the example runner and the tests
    build_docs.wls           docs/en and docs/ResourceDefinition.md -> the documentation notebooks (BuildPacletDocumentation)
    release.wls              build, archive, deploy the resource, publish the site, check it (PublishPacletPage)
    lint_docs.wls            the documentation lint
    run_doc_examples.wls     every page's examples, evaluated as the built page evaluates them
    run_tests.wls            test runner (stdout report, CI exit code)
    sync_ci_secrets.sh       validate the CI credentials and push them to the repo secrets
  .github/workflows/
    build_paclet.yml         gates + lint + tests + doc examples + a release dry run on every push; the release on main
  tools/
    dev/
      doc_symbols_check.py   no page for a symbol the paclet does not export; no dead ref link
      claims_data.py         the entity stores' data, generated from the claims catalog and formal/ (--check: is it current)
      precommit_gates.sh     the gates above plus the lint, as a pre-commit hook
      commit_msg_gate.sh     the commit-message hook: a subject line, no em dash, no box drawing, no double hyphen as a dash
  docs/
    en/                      documentation markdown sources (built to .nb)
      Guides/WolframPhysics.md          the root guide, the documentation home
      Guides/<Area>/<Area>.md           an area hub: the guides of one area of the field
      Guides/<Area>/<Leaf>.md           a leaf: the full page for one topic of that area
      Guides/<Name>.md                  a leaf the root carries itself
      Tutorials/<Name>.md
      ReferencePages/Symbols/<Name>.md  empty until the paclet exports a symbol
    ResourceDefinition.md    the paclet resource's definition (Template Paclet)
    research/<source>.md     research reports, one per source surveyed, lowercase with hyphens
    notes/                   authoring notes: doc-arg-naming.md, doc-example-state.md, doc-math-rendering.md,
                             plus one design note per topic, docs/notes/<Topic>.md, once a topic is implemented
  .agent-skills/             task playbooks: wolfram-guide-page, wolfram-symbol-page, wolfram-tech-note,
                             implement-wolfram-functions, functions-library-ingest, deploy-wolfram-physics
  WolframPhysics/            the paclet
    PacletInfo.wl            metadata and context
    Kernel/
      WolframPhysics.wl      umbrella: the paclet's single PackageInitialize
      InitialEvaluations.wl  loaded first (LoadFirstFiles)
      FinalEvaluations.wl    loaded last (LoadLastFiles)
      GeneralParameters.wl   paclet-wide symbols ($WolframInstituteWolframPhysicsVersion)
    Tests/
      GeneralParameters.wlt  the paclet loads, the context exists, the version matches PacletInfo.wl
    Documentation/English/   BUILT notebooks (Guides/, Tutorials/, ReferencePages/Symbols/), not in git
    ResourceDefinition.nb    BUILT from docs/ResourceDefinition.md, not in git
    build/                   the archive and the deploy's records PacletPage writes, not in git
```

The documentation notebooks are build output and are gitignored with the rest of
it: `WolframPhysics/Documentation/` (the whole built tree, with any index the
build writes there) and `WolframPhysics/ResourceDefinition.nb`,
`WolframPhysics/build/` (the paclet archive and the deploy's records),
`build/` (PacletPage's fetched release under `build/tools`, the pinned
TypeTheory under `build/dependencies` and the page cache under `build/cache`), `dist/`, `docs/en/.generated/` (notebooks of earlier
structure builds), `.env`, `.mathpass` and `.claude/`.
See "Building the documentation".

## Architecture: one umbrella context, one directory per category

WolframPhysics uses the StructuredPackageFormat (new in Wolfram Language 15.0,
which is why the paclet declares WolframVersion 15.0+), with a single umbrella context,
`` WolframInstitute`WolframPhysics` ``, for the whole paclet. Code is to be
organized as one directory per category under `Kernel/` (hypergraph rewriting,
multiway systems, causal and branchial structure, rulial space, and so on, once
each has an implementation), but that is purely for human organization: a
file's category folder has no effect on any symbol's context.

- [Kernel/WolframPhysics.wl](WolframPhysics/Kernel/WolframPhysics.wl) holds the
  paclet's only `PackageInitialize`, which defines the context and reads every
  `.wl` file under `Kernel/` (with `InitialEvaluations.wl` first and
  `FinalEvaluations.wl` last, and `` GeneralUtilities` `` as a hidden import).
  There are no per-category loader files: a file is picked up simply by living
  under `Kernel/`.
- Consequently `` Needs["WolframInstitute`WolframPhysics`"] `` loads the entire
  paclet; there is no supported way to load one category on its own.
- Each feature file declares its public symbols with `PackageExported` and its
  cross-file internals with `PackageScoped`. Scoped symbols are reachable by
  short name via `` Needs["WolframInstitute`WolframPhysics`PackageScope`"] ``,
  which `Kernel/WolframPhysics.wl` registers as an importable package after
  loading.
- [Kernel/GeneralParameters.wl](WolframPhysics/Kernel/GeneralParameters.wl)
  exports `$WolframInstituteWolframPhysicsVersion`, an association of the
  version, the Wolfram version and the creator read from the paclet object.
  When categories exist, the list of them is derived from the `Kernel/`
  subdirectories and pinned against the guides tree by a test, never
  hand-maintained.

The same names index the four trees as they fill in: `WolframPhysics/Kernel/`,
`WolframPhysics/Tests/`, `docs/en/Guides/` and `docs/en/ReferencePages/Symbols/`.
A kernel file belongs in the category of the guide that chips its exported
symbols.

## Usage

```wolfram
PacletDirectoryLoad["/path/to/WolframPhysics/WolframPhysics"];

Needs["WolframInstitute`WolframPhysics`"];           (* loads the whole paclet *)

$WolframInstituteWolframPhysicsVersion
(* <|"Version" -> "0.3.0", "WolframVersion" -> "15.0+", "Author" -> "Wolfram Institute"|> *)
```

The functions the guides survey are used where they live: a built-in directly,
a Function Repository function through `ResourceFunction["WolframModel"]`, a
paclet function after `PacletInstall` and `Needs` of that paclet. A guide's
provenance tags, and the per-source sections of a page, say which is which.

## Adding a topic

Adding a topic runs as a pipeline. Each stage has a skill (in `.agent-skills/`,
a tool-neutral location any agent or contributor can read) that encodes that
stage's conventions; see [GUIDE.md](GUIDE.md) "Documentation". Invoke the skill
by name, or follow the steps by hand.

> Using an AI coding tool? [AGENTS.md](AGENTS.md) is the tool-neutral entry
> point: it indexes the skills, the Wolfram toolchain they assume, and this
> pipeline. Point your tool at it once: most read `AGENTS.md` (or a project
> instructions file) automatically, and its "Using the skills with your tool"
> section gives the per-tool setup (Claude Code reads `CLAUDE.md`, which
> imports `AGENTS.md`, and auto-discovers skills through a
> `.claude/skills -> ../.agent-skills` symlink). Skills stay the source of
> truth in `.agent-skills/`.

0. Research the topic across `docs/research/<source>.md`, one report per
   source surveyed (the built-in language, the Function Repository, the Paclet
   Repository, GitHub, the Wolfram Institute), named in lowercase with hyphens
   and extended with a dated section rather than overwritten: which functions
   exist for the topic and where, what each takes and gives, what overlaps,
   what is missing. Stages 1 and 2 read the reports first. Probe the actual
   functions with scratch scripts and record what they return; verify by
   evaluation, never from memory. The `functions-library-ingest` skill is how
   a source is surveyed into a report and vetted entries.

1. Guide page, skill `wolfram-guide-page`. Land the topic on the guide whose
   subject it belongs to, as a `### ` section of entries in the
   provenance-tagged format [AGENTS.md](AGENTS.md) "Guide entries for
   functions that live elsewhere" describes: a built-in is a chip with `(WL)`,
   everything else is a markdown link with its origin in parentheses, except
   inside a per-source section, where the heading carries the origin for every
   entry under it. The guides are a thematic hierarchy (the root
   `docs/en/Guides/WolframPhysics.md`, an area hub
   `docs/en/Guides/<Area>/<Area>.md`, a leaf beside it), so a topic that spans
   areas is listed on each page that needs it, with a description written for
   that page's angle, and a topic large enough to be its own page becomes a
   leaf: a `### [<Title>](paclet:WolframInstitute/WolframPhysics/guide/<Name>)`
   heading on its hub, and the two named in each other's `RelatedGuides`. The
   `functions-library-ingest` skill is how an external source is surveyed into
   vetted entries. These pages are the contract the next stage implements,
   including which category the code lands in, since a kernel file follows the
   guide that chips its symbols.

2. Implement, skill `implement-wolfram-functions`. Turn the guide's own symbols
   into `WolframPhysics/Kernel/<Category>/<Topic>.wl`: `PackageExported` and
   `PackageScoped` declarations and a usage message per public and per scoped
   symbol, plus a matching `WolframPhysics/Tests/<Category>/<Topic>.wlt`.
   Nothing else needs updating: the new file is loaded because it is under
   `Kernel/`. A new category means creating the directory in the kernel, test
   and guide trees alike.

3. Document symbols, skill `wolfram-symbol-page`. Write a `ref/` reference page
   under `docs/en/ReferencePages/Symbols/` for each exported symbol, after it
   is well debugged.

4. Bump the version. Increment `"Version"` in
   [WolframPhysics/PacletInfo.wl](WolframPhysics/PacletInfo.wl) with every
   addition: a patch bump for symbols or fixes, a minor bump for a new topic.
   This is not just bookkeeping: the PacletManager keys on version, so a bump
   lets a fresh load prefer your updated paclet over an installed or cached
   copy left at the old version (reinstall or re-cache after bumping).

   > Caveat: a version bump does not by itself resolve every duplicate-copy
   > problem. If two directories holding a `WolframInstitute/WolframPhysics`
   > paclet are both on the paclet search path (a sibling checkout, a leftover
   > worktree from another session), `PacletDirectoryLoad` discovers them all
   > and `Needs` can still load the wrong, older one, even after a bump.
   > Symptom: `run_tests.wls` from the repo root fails a just-edited file with
   > its new symbols landing in the `` Global` `` context, while a load scoped
   > to `WolframPhysics/` passes. Keep the tree free of stale duplicate paclet
   > copies, or run tests scoped to the paclet directory.

## Running the tests

Run the whole suite from the shell with the `.wls` runner. It prints a per-file
and overall summary to stdout and exits non-zero if anything fails (so it drops
straight into CI):

```
wolframscript -file scripts/run_tests.wls
```

Pass paths to run a subset:

```
wolframscript -file scripts/run_tests.wls WolframPhysics/Tests/GeneralParameters.wlt
```

Add `--typetheory` to run them with the TypeTheory release the paclet's
dependency pins, which `scripts/typetheory.wl` has PacletPage install into
`build/dependencies` (it needs the network the first time). Without it, the tests of `WolframPhysicsEnvironment`
check the `Failure` a reader without TypeTheory gets; with it, they read the
shipped proofs. CI runs the suite both ways.

```
wolframscript -file scripts/run_tests.wls --typetheory
```

You can also run a single file directly; each test file starts by registering
the paclet directory (`Directory[]` when it holds `PacletInfo.wl`, else
`Directory[]/WolframPhysics`, through the `Scan[PacletDirectoryLoad, Select[...]]`
head in `Tests/GeneralParameters.wlt`) and then
`` Needs["WolframInstitute`WolframPhysics`"] ``, so it works standalone as long
as you run from the repo root or the paclet folder:

```wolfram
TestReport["/path/to/WolframPhysics/WolframPhysics/Tests/GeneralParameters.wlt"]
```

## The formal proofs

The Lean library in `formal/` holds the definitions and theorems the paclet's functions compute
(`docs/notes/Formalization.md`). The paclet ships it as a checked TypeTheory environment,
`WolframPhysics/FormalProofs/WolframPhysicsProofs.wxf`, beside `Manifest.wl`, which records the
file's SHA-256, the TypeTheory version and soundness epoch, the LeanLink, Lean and Mathlib pins, and
the hash of `formal/`'s sources. `WolframPhysicsEnvironment[]` reads it after checking the hash and
the epoch, and gives a `Failure` saying what to do when TypeTheory is not installed or anything
differs.

After any change under `formal/`, build and import again on the Lean build host, never on a shared
desktop: `lake build` in `formal/`, then `wolframscript -file scripts/import_formal.wls` in the
Wolfram 15 container, whose header gives the knobs. The script stops on any theorem resting on an
axiom other than `propext`, `Classical.choice` and `Quot.sound`, or the natural-number operations
TypeTheory registers as trusted builtins. Commit the new `.wxf` and `Manifest.wl` with the Lean
change: `WolframPhysics/Tests/Formalization/Environment.wlt` fails while the shipped environment is
older than `formal/`. The `.tte` the script also writes is not shipped yet and is ignored by git.

## Building the documentation

Documentation is authored as literate markdown under `docs/en/` (the guide,
tutorials and symbol reference pages) plus `docs/ResourceDefinition.md` for the
paclet definition, and built into notebooks by
[PacletPage](https://github.com/WolframInstitute/PacletPage)'s
`BuildPacletDocumentation`, with the MarkdownToNotebook converter that release
of PacletPage pins. `scripts/pacletpage.wl` fetches PacletPage from GitHub at
the tag `PACLETPAGE_REF` names (the default is written there) into
`build/tools`, so every build uses that release, whatever is installed on the
machine; `PACLETPAGE_DIR=<checkout>` uses a local checkout instead.
The examples of `WolframPhysicsEnvironment` need the paclet
WolframInstitute/TypeTheory, which is not on the Paclet Repository.
`WolframPhysics/PacletInfo.wl` declares it as an optional dependency for
PacletPage's dependency manager: a reader installs it with
`InstallPacletDependencies` or the dependency dialog, and the declaration's
`"Check"` tells them whether `WolframPhysicsEnvironment` can read the proofs.
Its `"Pin"` is the release `WolframPhysics/FormalProofs/Manifest.wl` records,
with the archive's SHA-256, and the build installs that release
(`"InstallDependencies" -> All` in `scripts/pacletpage.wl`) into
`build/dependencies`; `scripts/typetheory.wl` installs the same copy there for
`scripts/run_doc_examples.wls` and the tests, and later runs reuse it. Nothing
is installed under the user's paclet base. After an import with a new
TypeTheory, update the pin with the manifest:
`WolframPhysics/Tests/Formalization/Environment.wlt` fails while they differ.

The markdown is the source of truth, and a notebook is never edited by hand. The
built notebooks under `WolframPhysics/Documentation/English/` and
`WolframPhysics/ResourceDefinition.nb` are build artifacts: they are not in git,
they are gitignored, and a fresh clone has none of them. `./build_docs.sh`
writes them, and every release builds them again, so a contributor changes the
markdown and runs the build to see the result; nothing is committed but the
markdown. The resource and the archive therefore always carry pages built from
the markdown beside them, and PacletPage refuses to deploy an archive that lacks
a page. The page-writing rules (what a symbol page, the guide and a tutorial
contain; typography; how example cells keep state) are in [GUIDE.md](GUIDE.md)
"Documentation"; [AGENTS.md](AGENTS.md) indexes the authoring skills, the
toolchain and the pipeline. Read the three notes under `docs/notes/` for the
rules that came out of probing the converter.

```
./build_docs.sh                       # docs/en and docs/ResourceDefinition.md -> the notebooks, examples evaluated
./build_docs.sh only='WolframPhysics\.md'   # only the pages whose file name, .md included, the regex matches whole
./build_docs.sh --no-cache            # convert and evaluate every page again
./build_docs.sh --prune               # also delete notebooks whose markdown is gone
```

The wrapper finds `wolframscript` and runs `scripts/build_docs.wls`, which can
also be run directly with the same arguments. `WP_PARALLEL=<n>` converts on `n`
parallel kernels; the default converts in one kernel, which suits a machine
other builds share. No cloud access is involved beyond fetching PacletPage and
TypeTheory and installing `Wolfram/Parser` once. Neither PacletPage nor the converter is
patched here: a bug is fixed upstream and the tag bumped.

Output is flat by basename, regardless of how deeply the source is nested: the
documentation system resolves guide, tutorial and symbol URIs in a flat
namespace, and the sidebar hierarchy comes from the guide-to-guide link graph,
not the directory layout. A guide names its children in its own body, as
`### [<Title>](paclet:WolframInstitute/WolframPhysics/guide/<Name>)` headings
in the order it wants them read, and only the root and the area hubs carry such
headings. So any category directories under `docs/en/` organize the sources,
not the built tree, and every guide basename is unique across the whole tree:

```
docs/en/Guides/**/<Name>.md                  -> WolframPhysics/Documentation/English/Guides/<Name>.nb
docs/en/Tutorials/**/<Name>.md               -> WolframPhysics/Documentation/English/Tutorials/<Name>.nb
docs/en/ReferencePages/Symbols/**/<Name>.md  -> WolframPhysics/Documentation/English/ReferencePages/Symbols/<Name>.nb
docs/ResourceDefinition.md                   -> WolframPhysics/ResourceDefinition.nb
```

A page's frontmatter carries `Name` (equal to the file basename and to the URI
tail: CamelCase, no spaces), a `Title` on guides and tutorials (words with
spaces), `` Context: WolframInstitute`WolframPhysics` ``,
`Paclet: WolframInstitute/WolframPhysics` and
`URI: WolframInstitute/WolframPhysics/{ref|guide|tutorial}/<Name>`. The build
writes `<Name>.nb`, named by the URI's tail, and
`tools/dev/doc_guide_graph_check.py` fails when `Name`, the basename and the URI
tail disagree. Only
a symbol the paclet exports gets a reference page; a page for anything else
fails `tools/dev/doc_symbols_check.py`.

Evaluation runs the examples against the paclet in `WolframPhysics/`, so the
page's `Context` frontmatter loads it before the first cell evaluates, and no
cell of its own carries a `Needs`. The build is incremental: PacletPage keeps
each page's notebook and its example results in a cache under `build/cache`,
keyed on the page's markdown, the conversion settings, the converter and the
definitions of the paclet its examples reach, so an unchanged page is reused and
an example runs again only when something it depends on changed. Tutorials
convert in one evaluation context, so their cells thread state from first to
last; every other page resets state at headings and `---` (see
`docs/notes/doc-example-state.md`). A page whose section reads a name only an
earlier section gave a value fails the build.

Every documented example is verified by evaluation against this checkout's
paclet, or against the resource it links, never written from memory; the
research behind a page goes under `docs/research/`.

## The documentation site

The built pages are read through the site PacletPage publishes around the
deployed resource, at `https://www.wolframcloud.com/obj/wolframinstitute/WolframPhysics`:
the guides nested as they link one another, with the tutorials and the symbol
pages under them, as a tree on the left, one page in a frame beside it, a filter
over every title and keyword, and a feedback form on every page. A link inside a
page to another page of the tree stays in the site; any other link, Wolfram's
own documentation and the resources the guides survey above all, opens in a new
tab. `scripts/release.wls` publishes it (see "Publishing"); nothing in this
repository builds the site's markup, which is PacletPage's.

To read a page before publishing it, PacletPage's `BuildPacletPageSite` renders
the built documentation on this computer, with a front end, and writes the same
site around it under `WolframPhysics/build/site`, to be served by any local web
server; PacletPage's tutorial "Publishing a Documentation Site" walks through the
local preview.

## The gates

Run these before committing a documentation change; CI runs all of them. They
read the markdown and the Kernel sources, so none of them needs a documentation
build first.

```
wolframscript -file scripts/lint_docs.wls          # typography, backtick and math rules over docs/en, docs/notes,
                                                   #   docs/research, .agent-skills, docs/ResourceDefinition.md and the top-level *.md files
wolframscript -file scripts/run_doc_examples.wls [page.md]
                                                   # every page's examples, under the built page's state-reset semantics
python3 tools/dev/doc_symbols_check.py             # no page for a symbol the paclet does not export; no dead ref/ link
python3 tools/dev/doc_links_check.py [page.md]     # every web link in docs/en and docs/ResourceDefinition.md serves a page
/usr/bin/python3 -I tools/dev/claims_data.py --check
                                                   # the entity stores' data is current with the claims catalog and formal/
tools/dev/precommit_gates.sh                       # the Python gates plus the lint, as the pre-commit hook runs them
```

The entity stores' data, `WolframPhysics/Data/WolframPhysicsClaims.wl`, is
generated, never edited: after a change to `docs/research/wpp-formal-claims.md`
or to a `Settles:` line in `formal/`, run
`/usr/bin/python3 -I tools/dev/claims_data.py` and commit the file it writes.
It refuses an input it cannot parse, naming the line; its tests are
`tools/dev/claims_data_test.py`.

`doc_links_check.py` fetches every distinct http(s) link the sources carry, in
parallel with a browser User-Agent, and fails on anything but a 200; the Wolfram
resource sites answer a request for a resource that does not exist with a chain
of redirects to a sign-in page rather than a 404, so a chain ending on
`account.wolfram.com` is reported as a missing resource. It exists because the
guides are an index of links into pages this repository does not build.
`WP_LINKS_JOBS=<n>` and `WP_LINKS_TIMEOUT=<s>` size the requests;
`WP_SKIP_LINKS=1` skips it on a machine without network (CI still runs it).

`run_doc_examples.wls` loads this paclet and evaluates the pages in a parallel
kernel pool; `WP_DOC_EXAMPLES_KERNELS=<n>` caps it on a shared machine. It
reads every `Sym::tag` a hint names and requires exactly those messages of the
cell, compares each cell's output with the hint recorded under it, and fails a
cell that reads a binding the built page has already thrown away. It takes a
kernel and minutes, so the pre-commit hook leaves it and the test suite to CI,
which runs both in the Wolfram container.

No gate compares a notebook with its markdown, because no notebook is in git to
compare a commit against: a build leaves them in the working tree, but nothing
a hook can read says which commit they belong to. Staleness is the build's
problem: a release builds the notebooks again from the markdown before it packs
them, and PacletPage refuses an archive that lacks a page.

Install the hooks on a clone so a push never goes red on something a second
of checking would have caught:

```
ln -sf ../../tools/dev/precommit_gates.sh .git/hooks/pre-commit
ln -sf ../../tools/dev/commit_msg_gate.sh .git/hooks/commit-msg
```

`WP_SKIP_LINT=1` makes the pre-commit hook skip `scripts/lint_docs.wls` on a
machine without `wolframscript` (CI still runs it); without it a missing
`wolframscript` fails the hook. `WP_SKIP_LINKS=1` does the same for the link
check on a machine without network.

## Publishing

The paclet is published as a public Wolfram Cloud paclet resource that carries
its documentation, with a documentation site around it, both in the Wolfram
Institute's account:

```
https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/WolframPhysics   the resource
https://www.wolframcloud.com/obj/wolframinstitute/WolframPhysics                                            the site
```

One script does the whole release, PacletPage's `PublishPacletPage` with this
paclet's settings from `scripts/pacletpage.wl`, in one kernel and so one cloud
account. The dry run is the rehearsal that goes before it.

```
wolframscript -file scripts/release.wls --dry-run   # build the notebooks and the archive and check them; deploy nothing, under any login
wolframscript -f ~/.claude/skills/wolfram-cloud-account/run-as.wls wolframinstitute scripts/release.wls
                                                    # the release, from a kernel connected as the Wolfram Institute's account
wolframscript -file scripts/release.wls --republish # replace a release of this same version published from another commit
```

A release:

1. builds the documentation, as `./build_docs.sh` does;
2. builds the paclet archive into `WolframPhysics/build/` and checks it: it
   holds every documentation page, it loads alone in a fresh kernel, and no
   symbolic link in it leads outside the paclet;
3. deploys the paclet resource, recording the paclet's version and the commit
   it was built from;
4. publishes the site and its feedback form, readable by signed-in
   `wolframinstitute.org` and `wolfram.com` accounts;
5. checks, as an anonymous reader, that the site, its pages and the form are
   reachable.

It prints the archive, the resource, the site and the check's failures, and
exits 1 when any step fails. PacletPage refuses to publish from a kernel
connected as any account but the one `scripts/pacletpage.wl` names
(`wolframinstitute@wolframinstitute.org`; `WP_ACCOUNT` names another), and it
never connects by itself: on a machine with several accounts, the
`wolfram-cloud-account` skill's `run-as.wls` connects the kernel first, for its
own session only. A version already published from another commit is refused
unless `--republish` is given, so bump `"Version"` in
`WolframPhysics/PacletInfo.wl` for a new release.

The archive the dry run writes is the installable artifact:

```wolfram
PacletInstall["/path/to/WolframPhysics/WolframPhysics/build/WolframInstitute__WolframPhysics-<version>.paclet", ForceVersionInstall -> True]
```

## Deploying from CI

`.github/workflows/build_paclet.yml` runs a `check` job on every push to `main`
and every pull request against it:

1. the Python gates over the tree;
2. inside the `wolframinstitute/wolfram:15.0` container: the lint, the tests,
   the documentation examples, then `scripts/release.wls --dry-run`, which
   builds the notebooks and the archive and checks them;
3. the symbol gate again over the built notebooks;
4. the archive uploaded as the run's artifact.

A push to `main` and a manual run then run the `publish` job: the same
container on a hosted runner runs `scripts/release.wls`, connected through
`WOLFRAM_CLOUD_USER` and `WOLFRAM_CLOUD_PASSWORD`, and the resource, site and
check lines land in the step summary. The documentation is a few dozen pages
and PacletPage needs no front end, so a hosted runner is enough.

The secrets the workflow reads:

| Secret | What it is |
| --- | --- |
| `WP_MATHPASS_B64` | the CI mathpass, base64: licenses the containers offline, pinned to the hostname and machine-id the workflow sets |
| `WOLFRAMSCRIPT_ENTITLEMENTID` | the on-demand entitlement, the fallback when there is no mathpass |
| `WOLFRAM_CLOUD_USER` | the account the release deploys as, which must be the Wolfram Institute's (`wolframinstitute@wolframinstitute.org`); the release refuses any other before it builds anything |
| `WOLFRAM_CLOUD_PASSWORD` | its password |

Run `scripts/sync_ci_secrets.sh` to validate each of those against the live
service and push the valid ones (`--check` validates only). It reads `.env` and
`.mathpass`, which are gitignored, and never prints a secret.

## Caveats

When post-processing or debugging the built notebooks, do not round-trip
`ResourceDefinition.nb` through a bare kernel's `Get`/`Put`: `Get` returns the
expression with `$Failed` in embedded blobs, and `Put` writes that corruption
back. A cascade of `BaseDecode`/`BinaryDeserialize`/`TimeZoneConvert` messages
on `Get` is the signature of exactly this. Open the notebook through the Front
End instead (`NotebookOpen`/`NotebookGet`, edit, `NotebookPut`, under
`UsingFrontEnd`). Do not unit-test the resource scraper's internals in a bare
kernel either: CellID resolution needs a real notebook context, and the results
are garbage without one; the trustworthy check is a time-boxed run of the real
`` DefinitionNotebookClient`ScrapeResource `` on the Front-End-edited notebook,
which is what the dry run does. When a scrape misbehaves, read the scraper
source first (`ResourceSystemClient/Kernel/DefinitionNotebook/Scraping.m` and
`ResourceSystemClient/Kernel/Notebooks.m` in the Wolfram layout): one deduced
cell form plus one time-boxed verification beats trial and error.

Judge a deploy by the live artifacts, not the scripts' exit status: fetch the
docs site, the resource home page, and a documentation page, and confirm the
change that motivated the deploy. Agents deploying from a coding harness should
also read the
[`deploy-wolfram-physics`](.agent-skills/deploy-wolfram-physics/SKILL.md) skill.
