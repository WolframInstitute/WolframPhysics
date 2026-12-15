---
name: deploy-wolfram-physics
description: "Run or monitor a WolframPhysics release from an agent coding harness: the documentation build, the paclet archive, the publish of the WolframInstitute/WolframPhysics paclet resource to the Wolfram Institute's cloud account and the documentation site around it, all through PacletPage's PublishPacletPage in scripts/release.wls, with the dry run that goes before it. Use this whenever the user asks to deploy, publish, release, push live, redeploy, or update the live WolframPhysics resource page, its documentation or the docs site, or to diagnose a stuck or failed release. Trigger it even when the request names only one artifact (the home page, a doc page, the shingle, the Links section, the site)."
---

# Deploying WolframPhysics from an agent harness

Releases are cloud actions: run one only when the user explicitly asks for it.
`scripts/release.wls` writes to the Wolfram Institute's shared cloud account and
replaces what is live there; never run it to verify a change. Verify by reading the
source, building locally (`./build_docs.sh`, `scripts/release.wls --dry-run`) or
fetching already-live URLs, and when a question genuinely requires a cloud run, ask the
user to run it or to confirm the run.

## Read first

[CONTRIBUTING.md](../../CONTRIBUTING.md) "Publishing" and "Deploying from CI" are the
source of truth for the pipeline, the environment and the verification. The header of
each script states what it does, its usage lines, the knobs it reads and its exit
status: read `scripts/pacletpage.wl` and `scripts/release.wls` before you run them. The
build and the release are [PacletPage](https://github.com/WolframInstitute/PacletPage)'s
functions; their reference pages, on PacletPage's own site at
`https://www.wolframcloud.com/obj/wolframinstitute/PacletPage`, explain the options and
the results. This skill adds only what is specific to running the release from inside
a coding-agent harness, and restates the fixed rules so they are not lost.

## The pipeline

From the repository root:

```
./build_docs.sh                                  # docs/en -> WolframPhysics/Documentation/English (build artifacts, not in git)
                                                 #   and docs/ResourceDefinition.md -> WolframPhysics/ResourceDefinition.nb
wolframscript -file scripts/release.wls --dry-run
                                                 # rehearsal: the build, the archive in WolframPhysics/build/ checked to hold
                                                 #   every page and to load alone, the definition scraped; nothing deployed
wolframscript -f ~/.claude/skills/wolfram-cloud-account/run-as.wls wolframinstitute scripts/release.wls
                                                 # the release: build, archive, the resource at
                                                 #   wolframinstitute/DeployedResources/Paclet/WolframInstitute/WolframPhysics,
                                                 #   the site at wolframinstitute/WolframPhysics with its feedback form,
                                                 #   and the anonymous check of both
```

The release builds the documentation itself, so `./build_docs.sh` beforehand is only
for reading the pages; the notebooks a release ships are always built from the
markdown in the tree at that moment, and PacletPage refuses an archive that lacks a
page. The notebooks are build artifacts, ignored by git, so nothing a release writes is
ever left behind as an uncommitted file.

`scripts/pacletpage.wl` fetches PacletPage at the tag `PACLETPAGE_REF` names into
`build/tools`; `PACLETPAGE_DIR` points at a checkout instead, to try a PacletPage fix
before it is released. Neither PacletPage nor its pinned converter is patched here.

## The account, and the dry run

- The release belongs to the Wolfram Institute's account,
  `wolframinstitute@wolframinstitute.org` (`$siteAccount` in `scripts/pacletpage.wl`;
  `WP_ACCOUNT` names another for a trial). PacletPage refuses to publish from a kernel
  connected as any other account and never connects by itself, and `release.wls`
  stops before building anything when the kernel is connected as someone else.
- Connect the kernel explicitly. Kernels on this machine start as whichever login was
  saved last, which another session may have changed. The `wolfram-cloud-account`
  skill's `run-as.wls wolframinstitute` connects the release's own kernel, for that
  session only, and leaves the saved login alone. In CI, `WOLFRAM_CLOUD_USER` and
  `WOLFRAM_CLOUD_PASSWORD` connect it.
- The script prints `publishing as <id>` before it builds. Read it.
- Always the dry run first. It runs under any login, or none, and deploys nothing; it
  prints the page count, the archive with its size and whether it loads alone. Read
  what it prints.
- A version already published from another commit is refused; bump `"Version"` in
  `WolframPhysics/PacletInfo.wl` for a new release, or pass `--republish` to replace
  the same version (a documentation-only fix of a release just made).
- A release from a tree that is not `main` at the commit CI would release, or from a
  tree with uncommitted documentation markdown, needs the user's explicit say-so,
  because the next CI release on `main` replaces it. Locally built notebooks are not
  uncommitted work; they are what the release builds every time.

## Launching

- Run the release as a harness-tracked background job. `nohup ... &` from a tool shell
  dies with the tool timeout (the whole process group is signalled).
- Export the environment in the same tool call that launches the job; environment does
  not persist between tool calls.
- The machine is shared: the build converts in one kernel unless `WP_PARALLEL` says
  otherwise. Check memory pressure before a run and cap it by memory, as the user's
  machine rules require.

## Monitoring

- The release narrates itself (`"Monitor" -> True`): a line per converted page, then
  `deploy:` lines for the archive, the load check, the scrape and the upload, then the
  site and the check. A step that prints nothing for many minutes is worth a look;
  check that the kernel is running and the pages are appearing at their URLs before
  killing anything.
- Kill Wolfram processes by exact name (`pkill -x WolframKernel`); a `-f` pattern that
  appears in your own command line kills your own shell.
- Benign noise: the PacletPage line listing other installed PacletPage copies set aside
  for the one the build uses, autorelease-pool lines, `FrontEndObject::notavail`.

## Verify

The release ends with PacletPage's anonymous check of the site, its pages and the
feedback form, and prints each failure. Then fetch the live URLs yourself and confirm
the specific change that motivated the release (open the guide that changed through
the site, or count the External Links on the resource home page). Exit status alone is
not success: judge a release by the live artifacts.

## CI

Merges to `main` release automatically: `.github/workflows/build_paclet.yml` runs the
check job (the python gates under `tools/dev/`, then lint, the tests, the doc-example
runner and `scripts/release.wls --dry-run` in the Wolfram container, with the archive
uploaded as the run's artifact) on every push to `main` and every pull request against
it, and on `main` the publish job runs `scripts/release.wls` in the same container on a
hosted runner. Its secrets (`WP_MATHPASS_B64` or else `WOLFRAMSCRIPT_ENTITLEMENTID`,
and `WOLFRAM_CLOUD_USER` / `WOLFRAM_CLOUD_PASSWORD`, which must be the Wolfram
Institute's account) are validated against the live services and pushed from the
gitignored `.env` and `.mathpass` by `scripts/sync_ci_secrets.sh`; `--check` validates
without pushing. Run it whenever a CI run fails on credentials. A CI release is
verified the same way as a local one, by the live artifacts.
