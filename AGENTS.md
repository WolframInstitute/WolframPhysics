# AGENTS.md

Guidance for any AI agent or automated contributor working in this repository.
This file is tool-neutral: it is plain Markdown that any agent (or human) can
read. It is not specific to one vendor's CLI.

## What this repo is

`WolframInstitute/WolframPhysics` is a Wolfram Language paclet, context
`` WolframInstitute`WolframPhysics` ``, that aggregates the functionality of the
Wolfram Physics Project (hypergraph rewriting, Wolfram models, multiway systems,
causal and branchial graphs, rulial space, multicomputation) into one library.
The paclet is `WolframPhysics/` at the repository root: `PacletInfo.wl`, the
kernel under `WolframPhysics/Kernel/` (one StructuredPackageFormat umbrella,
`WolframPhysics.wl`, whose `PackageInitialize` reads every `.wl` file beside and
below it), the claims catalog's data under `WolframPhysics/Data/`, the checked
formal environment under `WolframPhysics/FormalProofs/`, tests under
`WolframPhysics/Tests/`, and, once a build has written them, the
documentation notebooks under `WolframPhysics/Documentation/English/` and the
resource definition `WolframPhysics/ResourceDefinition.nb` (build artifacts, not
in git: see "The documentation layout").

One topic is implemented so far, formal foundations
(`docs/notes/Formalization.md`). The paclet exports sixteen functions, each with
a page under `docs/en/ReferencePages/Symbols/`. `Kernel/Rewriting/` holds
fifteen of them: `TerminatingQ`, `LocallyConfluentQ` and `ConfluentQ`
(`AbstractRewriting.wl`), the string rewriting functions and the two readings of
causal invariance (`StringRewriting.wl`); `Kernel/Formalization/` registers the
claims catalog as four entity types (`EntityStores.wl`: `"WolframPhysicsClaim"`,
`"WolframPhysicsConcept"`, `"WolframPhysicsSource"`, `"WolframPhysicsSystem"`)
and exports `WolframPhysicsEnvironment` (`Environment.wl`), which reads with
TypeTheory, an optional dependency, the environment that `formal/`'s Lean
library was imported into; `$WolframInstituteWolframPhysicsVersion` is the
seventeenth export. The tutorials under `docs/en/Tutorials/` work through them.
The rest of the documentation is a tree of guide pages rooted at
`docs/en/Guides/WolframPhysics.md`, which together survey and link the paclet's
own functions and every relevant function that already exists across the
ecosystem: the built-in language, the Wolfram Function Repository, published
paclets (SetReplace, WolframInstitute/Hypergraph, Wolfram/Multicomputation,
WolframInstitute/HypergraphRewriteEngine), the wolframphysics.org site, Wolfram
Community and the Wolfram Institute. The research behind those guides lives in
`docs/research/<source>.md`, one report per source surveyed, named in lowercase
with hyphens (`built-in-wolfram-language.md`,
`paclet-repository-and-paclets.md`). Further implementations come a topic at a
time, and each one is a kernel file under `WolframPhysics/Kernel/` with a
matching test and a reference page.

Start with [README.md](README.md) for an overview, [CONTRIBUTING.md](CONTRIBUTING.md)
for the layout, the tests, the documentation build and the publishing workflow,
and [GUIDE.md](GUIDE.md) for the Wolfram Language style guide and the
documentation rules.

## The documentation layout

Documentation is authored as literate markdown and built into notebooks. The
markdown is the source of truth; the notebooks are build artifacts, ignored by
git, written by `./build_docs.sh` and rebuilt by every release (see
[CONTRIBUTING.md](CONTRIBUTING.md), "Building the documentation"). Every agent
uses exactly these names:

```
docs/en/Guides/WolframPhysics.md             Template: Guide      the root guide
docs/en/Guides/<Area>/<Area>.md              Template: Guide      an area hub (basename equals its folder)
docs/en/Guides/<Area>/<Leaf>.md              Template: Guide      a leaf, the full page for one topic
docs/en/Guides/<Name>.md                     Template: Guide      a leaf the root carries itself
docs/en/Tutorials/<Name>.md                  Template: TechNote
docs/en/ReferencePages/Symbols/<Name>.md     Template: Symbol     one per exported symbol
docs/en/ReferencePages/Entities/<Type>.md    Template: Entity     one per entity type the paclet registers
docs/ResourceDefinition.md                   Template: Paclet     (the resource definition)
docs/research/<source>.md                    research reports, one per source surveyed, lowercase with hyphens
docs/notes/                                  authoring notes: doc-arg-naming.md, doc-example-state.md,
                                             doc-math-rendering.md, plus one design note per topic,
                                             docs/notes/<Topic>.md, once a topic is implemented
WolframPhysics/Documentation/English/Guides/<Name>.nb
WolframPhysics/Documentation/English/Tutorials/<Name>.nb               BUILT notebooks, flat by basename,
WolframPhysics/Documentation/English/ReferencePages/Symbols/<Name>.nb  not in git; never hand-edited
WolframPhysics/ResourceDefinition.nb                                   built from docs/ResourceDefinition.md
```

Frontmatter conventions: `Name` equals the file basename equals the URI tail
(CamelCase, no spaces); guides and tutorials also carry a `Title` (words with
spaces; the root guide is `Name: WolframPhysics`, `Title: Wolfram Physics`);
`` Context: WolframInstitute`WolframPhysics` ``;
`Paclet: WolframInstitute/WolframPhysics`;
`URI: WolframInstitute/WolframPhysics/{guide|ref|tutorial}/<Name>`, and for an
entity type `URI: WolframInstitute/WolframPhysics/ref/entity/<Type>`. The build
writes `<Name>.nb`, named by the URI's tail, and the guide-graph gate
(`tools/dev/doc_guide_graph_check.py`) fails when `Name` and the basename
disagree. The page conventions of the converter itself are in `docs/doc-pages.md`
and `docs/examples.md` of
[MarkdownToNotebook](https://github.com/WolframInstitute/MarkdownToNotebook).

The guides are a hierarchy, and the hierarchy lives in the pages, not in the
directories: a
`### [<Title>](paclet:WolframInstitute/WolframPhysics/guide/<Name>)` heading in
a page's body is the parent-to-child edge, and it is what the documentation
build and the site PacletPage publishes read to nest the sidebar. The root and an
area hub carry those linked headings, each followed by three to six
representative bullets; a leaf carries none, because on a leaf the same heading
is not a cross-reference but a new edge that silently reparents an area (a
sibling is named in `RelatedGuides` instead). Tell the three roles apart by the
path before touching a heading: the root is `Guides/WolframPhysics.md`, a hub is
the eponymous page of its folder, anything else is a leaf. The built notebooks
are flat by basename, so every guide `Name` is unique across the whole tree, and
`RelatedGuides` names the parent and the children or siblings, reciprocally on
both sides.

The hierarchy is thematic: pages are organized by subject and never by source,
so the same function and the same paclet may appear on several pages when each
page needs them, with a description written for that page's angle.
Cross-listing is allowed, not a duplication to fix.

The scripts that drive this (all under `scripts/`, each with a header comment
that states its usage, its knobs and its exit status). The build and the
release are [PacletPage](https://github.com/WolframInstitute/PacletPage)'s
`BuildPacletDocumentation` and `PublishPacletPage`; the scripts here only say
how this paclet uses them:

| Script | Does |
| --- | --- |
| `pacletpage.wl` | what the two below share: PacletPage fetched at the tag `PACLETPAGE_REF` names (or the checkout `PACLETPAGE_DIR` names) into `build/tools`, the source `docs/en`, the definition `docs/ResourceDefinition.md`, the page cache `build/cache`, the dependencies `WolframPhysics/PacletInfo.wl` declares installed by the build at their pins into `build/dependencies`, the publishing account (`wolframinstitute@wolframinstitute.org`, `WP_ACCOUNT` overrides it) and the site's options |
| `typetheory.wl` | the paclet WolframInstitute/TypeTheory that `WolframPhysicsEnvironment`'s examples and tests need, the optional dependency `WolframPhysics/PacletInfo.wl` declares: PacletPage's `InstallPacletDependencies` installs the release its `"Pin"` names (the one `WolframPhysics/FormalProofs/Manifest.wl` records) into `build/dependencies`, never under the user's paclet base, and later runs reuse it; `run_doc_examples.wls` and `run_tests.wls --typetheory` load it |
| `build_docs.wls` | `docs/en/**/*.md` and `docs/ResourceDefinition.md` to the built notebooks, evaluating examples against the paclet in `WolframPhysics/`; tutorials thread state; unchanged pages come from the cache; `--no-cache`, `--prune`, `only=<regex>`; `WP_PARALLEL` gives parallel kernels. `./build_docs.sh` at the root wraps it. |
| `release.wls` | the whole release in one kernel connected as the Wolfram Institute's account: the documentation built again, the paclet archive built into `WolframPhysics/build/` and checked to hold every page and to load alone, the paclet resource deployed, the documentation site published around it with its feedback form, and the site checked as an anonymous reader; `--dry-run` builds and checks without deploying, under any login; `--republish` replaces a release of the same version |
| `lint_docs.wls` | the documentation lint over `docs/en`, `docs/notes`, `docs/research`, `.agent-skills`, `docs/ResourceDefinition.md` and the top-level `*.md` files |
| `run_doc_examples.wls` | evaluates every page's examples under the built page's state-reset semantics (tutorials thread state), loading this paclet and the TypeTheory `typetheory.wl` installs |
| `run_tests.wls` | the `.wlt` test runner; `--typetheory` loads the pinned TypeTheory first, so the formal proofs' tests read the shipped environment |
| `import_formal.wls` | the Lean library in `formal/` imported into TypeTheory, checked once, its axioms gated, and written to `WolframPhysics/FormalProofs/` as the `WolframPhysicsProofs.wxf` the paclet ships, its `.tte` and `Manifest.wl` (the pins and the hash of `formal/`'s sources); runs only on the Lean build host, wl-build12, in the Wolfram 15 container, after `lake build` |
| `sync_ci_secrets.sh` | validates the CI credentials (the mathpass, the entitlement, the cloud login) and pushes them to the repository's Actions secrets |

## Guide entries for functions that live elsewhere

A guide follows the ordinary guide conventions (`## Abstract`, `## Functions`
with `### ` topic sections, fundamentals first, `- ` bullets, a trailing bare
list of lesser functions ending in ` …`) with one deliberate extension: most
bullets list functions that live elsewhere, and the converter cannot make a
chip for those. A bare backtick chip links to this paclet's own `ref/` page,
which exists only for the symbols the paclet exports, so:

- A function of this paclet is a bare chip with no tag:
  `` - `TerminatingQ` description ``. It links to its own `ref/` page, and
  `tools/dev/doc_symbols_check.py` refuses the dead `ref/` link a chip for a
  symbol the paclet does not export would make.

- A built-in is a real chip with the `(WL)` tag:
  `` - `Graph` (WL) description ``. It links to the System page.
- A Function Repository function is a markdown link, its text a code span,
  with the `(WFR)` tag:
  `` - [`WolframModel`](https://resources.wolframcloud.com/FunctionRepository/resources/WolframModel/) (WFR) description ``.
  The item renders as guide text, the name a code-styled hyperlink, never a
  chip; a plain-text link (`[WolframModel](...)`) converts too, but renders
  the name in text style, so the code-span form is the one to copy.
- A paclet function is a markdown link to its page, the same code-span form,
  with the paclet as the tag:
  `` - [`Hypergraph`](https://resources.wolframcloud.com/PacletRepository/resources/WolframInstitute/Hypergraph/ref/Hypergraph.html) (WolframInstitute/Hypergraph) description ``.
- A paclet published only as a cloud resource, not on the Paclet Repository
  (WolframInstitute/HypergraphRewriteEngine), links its ref page under the
  deployed resource, which is the page that serves anonymously:
  `https://www.wolframcloud.com/obj/<account>/DeployedResources/Paclet/<Publisher>/<Paclet>/Documentation/ref/<Name>.html`;
  the Paclet Repository form of that URL redirects to a login and is dead.
- A GitHub, Community or site resource is a markdown link to the page, with
  the origin in parentheses.
- The provenance tag in parentheses right after the link or chip is mandatory
  on every entry of a thematic section.

Where a topic draws a whole run of entries from one source, the source moves
from the tags onto a heading. A page's `### ` sections run thematic first,
holding the curated core of the topic from every source; then, for each source
that gives this topic roughly eight entries or more, one `### <Source>` section
titled as the inventory names the source (`WolframInstitute/Infrageometry`,
`Wolfram/DiagrammaticComputation`, `SetReplace`, `Wolfram Function Repository`,
`Wolfram Community`). Inside such a section no entry carries a tag: the heading
says where everything in it lives, and repeating that on every bullet is the
noise the arrangement exists to remove. Its first bullet may link the paclet's
own page to say what the paclet is. A source contributing only a handful of
entries to the topic stays in the thematic sections, with its tag. A built-in
keeps its `(WL)` marker wherever it appears.

The `wolfram-guide-page` skill carries the full format; the
`functions-library-ingest` skill is how an external source is surveyed into
vetted entries.

## Skills (task playbooks)

Reusable, step-by-step workflows for the recurring authoring tasks live in
[`.agent-skills/`](.agent-skills/). Each is a `SKILL.md` with YAML frontmatter
(`name`, `description`) followed by instructions, readable by any agent. They
are the source of truth for how each task is done in this repo; read the
relevant one before starting that kind of work.

| Skill | Folder | Use it to |
| --- | --- | --- |
| `wolfram-guide-page` | [`.agent-skills/wolfram-guide-page/`](.agent-skills/wolfram-guide-page/SKILL.md) | Author or fix a guide under `docs/en/Guides/`, at any level of the tree: the root, an area hub, or a leaf page indexing one topic's functions wherever they live, with the hierarchy and the provenance conventions above. |
| `functions-library-ingest` | [`.agent-skills/functions-library-ingest/`](.agent-skills/functions-library-ingest/SKILL.md) | Survey an external source of Wolfram Physics functions (a paclet, the Function Repository, a site, a Community post) into vetted guide entries with source traceability. |
| `implement-wolfram-functions` | [`.agent-skills/implement-wolfram-functions/`](.agent-skills/implement-wolfram-functions/SKILL.md) | Turn a guide's listed symbols into kernel code under `WolframPhysics/Kernel/` plus matching tests, once a topic is implemented here rather than linked. |
| `wolfram-symbol-page` | [`.agent-skills/wolfram-symbol-page/`](.agent-skills/wolfram-symbol-page/SKILL.md) | Author a symbol reference page (`ref/`) under `docs/en/ReferencePages/Symbols/` for a symbol this paclet exports: Usage, Details and Options, Examples, Scope, Possible Issues. |
| `wolfram-tech-note` | [`.agent-skills/wolfram-tech-note/`](.agent-skills/wolfram-tech-note/SKILL.md) | Author a tutorial / tech note under `docs/en/Tutorials/`: free-flowing prose interleaved with runnable, state-threading examples, with this repo's authoring and verification rules. |
| `deploy-wolfram-physics` | [`.agent-skills/deploy-wolfram-physics/`](.agent-skills/deploy-wolfram-physics/SKILL.md) | Run or monitor a deploy of the paclet resource and the documentation site from an agent harness (defers to [CONTRIBUTING.md](CONTRIBUTING.md) "Publishing"). |

## Toolchain the skills assume

The skills are not self-contained text; they drive a Wolfram toolchain. An agent
running them needs:

- `wolframscript` 15 with the repo checked out. Everything evaluates from a
  file (see the recipe below); the lint, the example runner, the notebook build
  and the tests are all `wolframscript -file scripts/<name>.wls`.
- [PacletPage](https://github.com/WolframInstitute/PacletPage), which
  `scripts/pacletpage.wl` fetches from GitHub at a pinned tag (`PACLETPAGE_REF`)
  into `build/tools`, so a build uses that release whatever is installed on the
  machine. It builds the notebooks, packs and checks the archive, deploys the
  resource and publishes the site, with no front end. Each release of
  PacletPage carries the MarkdownToNotebook converter it was tested with (its
  `Assets/Converter.wxf`), and that pinned converter is the one the build uses,
  so a build needs no cloud access. Neither PacletPage nor the converter is
  patched here; a bug is fixed upstream and the tag bumped.
- A way to evaluate and search Wolfram Language while authoring. The guide,
  ingest and implement skills discover and verify functions as they work, and
  the Wolfram MCP server provides this: `WolframLanguageEvaluator` (evaluate
  WL, `ResourceSearch`, `ResourceObject`, `PacletFind`) and
  `WolframLanguageContext` (search over the Wolfram documentation and the
  Function Repository). A cloud evaluator is a partial fallback, but it has no
  access to the repo on disk, so it cannot run the local tests or the local
  builds. Confirm every claim about a built-in by evaluation.
- A Wolfram Cloud connection only for publishing (`scripts/release.wls`),
  as the Wolfram Institute's account: PacletPage refuses to publish from a
  kernel connected as any other, and the script prints the account before it
  builds anything. Nothing else needs a cloud login: the notebook build reaches
  the network only to fetch PacletPage, to install the dependencies
  `WolframPhysics/PacletInfo.wl` declares at their pins (the TypeTheory archive
  serves without a login) and PacletPage's own (`Wolfram/Parser`), a dry
  run of the release deploys nothing, and `scripts/sync_ci_secrets.sh` logs in
  only to validate the CI credentials.

### How to evaluate Wolfram Language here

Always from a scratch `.wls` file, never with `wolframscript -code`: a `-code`
string is parsed before `Needs` runs, so every paclet symbol in it lands in
`` Global` `` and nothing works. Write the file under the session's scratch
directory (or anywhere outside the tree) and run it from the repo root:

```wolfram
PacletDirectoryLoad[FileNameJoin[{Directory[], "WolframPhysics"}]];
Needs["WolframInstitute`WolframPhysics`"];
$WolframInstituteWolframPhysicsVersion
```

```
wolframscript -file /path/to/scratch.wls
```

`PacletDirectoryLoad` of `WolframPhysics/` makes the examples run against this
checkout rather than an installed release. Functions the guides link from
elsewhere are evaluated the way a reader would evaluate them:
`ResourceFunction["WolframModel"]` for the Function Repository,
`PacletInstall` then `Needs` for a paclet, and a scratch run records what came
back. Keep local evaluation light: the multiway systems these functions build
grow exponentially, so a probe uses one or two rules, a few initial edges and a
handful of steps.

## Writing WL context names in Markdown: non-negotiable

A Wolfram context name ends in a backtick (`` System` ``, `` Global` ``,
`` WolframInstitute`WolframPhysics` ``). Put one inside a single-backtick code
span and the inner backtick closes the span early; whatever follows is then
parsed as prose, and an angle-bracket placeholder is swallowed as an HTML tag.
This silently corrupts the text:

| Written | What the reader/agent actually receives |
| --- | --- |
| `` `Names["System`<Name>"]` `` | `Names["SystemSpan"]`: context and placeholder both gone |
| `` `WolframInstitute`WolframPhysics` `` | `WolframInstitute` followed by stray prose |

**The rule: any code span whose content contains a backtick MUST use
double-backtick delimiters, with a space inside each end**,
as in ``` `` Names["WolframInstitute`WolframPhysics`<Name>"] `` ```. Prefer a
fenced block for anything longer.

This applies to every Markdown an agent produces, not just the doc sources: that
includes subagent prompts, task descriptions, audit ledgers, commit messages, PR
bodies and issue comments. `scripts/lint_docs.wls` enforces it, but only over
`docs/en`, `docs/notes`, `docs/research`, `.agent-skills`,
`docs/ResourceDefinition.md` and the top-level `*.md` files; everywhere else the
discipline is yours. A corrupted context name in a prompt is the worst case,
because the agent silently receives a different instruction than the one
intended and no linter will ever see it.

The other house rules that apply to everything written here (source, docs,
comments, commit messages) are in [GUIDE.md](GUIDE.md) "Rules the user has
explicitly called out": no em dashes and no `--` as a dash, no box-drawing
characters or decorative arrows in source, no bold for emphasis in doc prose, no
"call"/"invoke"/"routine" vocabulary in user-facing doc prose, and no kernel
source file paths on a user-facing page.

## From research to guide to implementation (the pipeline)

Adding a topic runs as a pipeline; the stages map to the skills above, and
[CONTRIBUTING.md](CONTRIBUTING.md) "Adding a topic" and "Documentation" have
the commands:

0. Research the topic across `docs/research/<source>.md`, one report per
   source surveyed, lowercase with hyphens, extended into with a dated section
   rather than written to a per-topic file: which functions exist for the
   topic and where (built-in, Function Repository, paclet, site, Community),
   what each one takes and gives, what overlaps, what is missing. Probe the
   actual functions with scratch scripts and record what they return; verify by
   evaluation, never from memory. The `functions-library-ingest` skill is the
   survey of one source into its report.
1. Guide page, skill `wolfram-guide-page`: land the topic on the guide whose
   subject it belongs to, as a `### ` section of entries in the format above,
   and where it spans several pages, on each of them with a description written
   for that page's angle. A topic large enough to be its own page becomes a
   leaf under its area hub, linked from the hub by a `### [<Title>](paclet:…)`
   heading and named in the `RelatedGuides` of both. The guide is the contract
   the next stage implements: what this paclet will provide itself, and what it
   links.
2. Implement, skill `implement-wolfram-functions`: turn the guide's own symbols
   into `WolframPhysics/Kernel/<Category>/<Topic>.wl` with `PackageExported`
   declarations and usage messages, plus the matching
   `WolframPhysics/Tests/<Category>/<Topic>.wlt`. A file is loaded because it is
   under `Kernel/`; nothing else registers it.
3. Document symbols, skill `wolfram-symbol-page`: a `ref/` page under
   `docs/en/ReferencePages/Symbols/` for each exported symbol, after it is well
   debugged. Every documented example is one the research showed.
4. Bump the version: increment `"Version"` in `WolframPhysics/PacletInfo.wl`
   with every addition (a patch bump for symbols or fixes, a minor bump for a
   new topic). The PacletManager keys on version, so a bump lets a fresh load
   prefer this checkout over an installed or cached copy left at the old
   version.

Before committing a documentation change, verify locally:
`wolframscript -file scripts/lint_docs.wls`, then
`wolframscript -file scripts/run_doc_examples.wls [page.md]`, then
`./build_docs.sh` (or `./build_docs.sh only=<regex>` for the pages you changed)
to see the page the paclet will ship. Commit the markdown and the research
note, and nothing else (`git add docs/en docs/research`): the notebooks the
build just wrote are artifacts, ignored by git, and rebuilt by the next
release.
`tools/dev/doc_symbols_check.py` refuses a page for a symbol the paclet does not
export and a dead `ref/` link; `tools/dev/doc_links_check.py` refuses a web link
that does not serve a page (a Wolfram resource address that redirects to a
sign-in page is one that does not exist).

## Using the skills with your tool

The skills are plain Markdown: point your agent at the relevant `SKILL.md` and
follow it. Tool-specific discovery is optional and never the source of truth:

- Claude Code auto-loads [CLAUDE.md](CLAUDE.md), which imports this file, and
  auto-discovers skills under `.claude/skills/`. To get that convenience without
  committing a vendor-specific path, symlink it locally (`.claude/` is
  gitignored): `ln -s ../.agent-skills .claude/skills`. On Windows this needs
  Developer Mode or an elevated shell (`mklink /D`), so it is optional; reading
  the `SKILL.md` directly always works.
- Other agents/tools: read the `SKILL.md` files in `.agent-skills/` directly,
  or wire them into your tool's own convention.
