#!/bin/bash
# Build the paclet documentation notebooks from the markdown sources under docs/en/ (Guides,
# Tutorials, ReferencePages/Symbols) into WolframPhysics/Documentation/English/, and
# docs/ResourceDefinition.md into WolframPhysics/ResourceDefinition.nb, with PacletPage's
# BuildPacletDocumentation (scripts/build_docs.wls; scripts/pacletpage.wl fetches the PacletPage
# release it uses, whose pinned converter converts the pages). Every argument is passed through:
#
#   ./build_docs.sh                  build what changed, examples evaluated
#   ./build_docs.sh --no-cache       convert and evaluate every page again
#   ./build_docs.sh --prune          also delete notebooks whose markdown is gone
#   ./build_docs.sh only=<regex>     build only the pages whose file name, .md included, <regex> matches whole
#
# Knobs: PACLETPAGE_REF (the PacletPage tag), PACLETPAGE_DIR (a PacletPage checkout instead),
# WP_PARALLEL (parallel kernels; the default converts in one kernel).
#
# Prerequisites: wolframscript on PATH (Wolfram Engine or Mathematica, 15.0+) and the network for
# the first fetch of PacletPage (into build/tools) and the first install of the TypeTheory release
# the paclet's dependency pins (into build/dependencies). Exit status: 0 when every page converted, 1 otherwise.
#
# The built notebooks are build artifacts, ignored by git: the markdown under docs/en is the
# source of truth, and every release builds them again.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

if ! command -v wolframscript >/dev/null 2>&1; then
    echo "error: wolframscript not found on PATH (install Wolfram Engine or Mathematica, or add its bin directory to PATH)" >&2
    exit 1
fi

# wolframscript can exit non-zero on the benign exit-time license-release message even after a
# clean build, so the result is judged on the script's last line, which it prints only after
# every page converted.
echo "==> building documentation notebooks"
set +e
out="$(wolframscript -file scripts/build_docs.wls "$@" 2>&1 | tee /dev/stderr)"
set -e
if [[ "$(printf '%s\n' "$out" | tail -n 1)" != "done" ]]; then
    echo "error: the documentation build did not complete." >&2
    exit 1
fi
echo "==> done: notebooks in WolframPhysics/Documentation/English/"
