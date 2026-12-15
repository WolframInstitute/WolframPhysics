# Example state on a built page (what a `---` and a heading throw away)

The rule is the one of `MarkdownToNotebook` 486a861 (2026-09-02, "clear the
document's symbols at every delimiter"), documented under `"EvaluateSeparator"`
in `MarkdownToNotebook.md` in the
[converter repository](https://github.com/WolframInstitute/MarkdownToNotebook).
The rule this note stated before, dated 2026-08-20, under which a snapshot
armed at the first canonical example heading and kept every Basic Examples
binding for the whole page, is gone: the converter no longer has it, and a page
written to it fails the build.

## The rule

A page's `wl` cells evaluate in one kernel session, in document order, inside a
private per-page context. With `"EvaluateSeparator" -> Automatic`, the default:

- A reset boundary is a thematic break (a line of three or more identical `-`,
  `_` or `*`) or any ATX heading, at any level. Inside a fenced block both are
  code, not boundaries.
- Every boundary `ClearAll`s every symbol the page has bound in its context and
  the sub-contexts below it, except the bindings of a setup section: `## Definition`
  (FunctionResource), `## Content` (Example) or `## Initialization` (Demonstration,
  Chapter). Those are snapshotted when the setup section ends, at the first later
  heading of its own level or higher, and survive the rest of the page.
- A page with no setup section protects nothing: its first boundary already clears
  everything it has bound. Definitions outside the page context (a paclet symbol's
  `UpValues`, `$Assumptions`, `Off[...]`, `SetOptions`) are never cleared.
- A page whose `Template` is `TechNote`, `Overview` or `ComputationalEssay` is one
  narrative, evaluated in one context: `Automatic` acts as `None`, and the page
  threads state from its first cell to its last.

For a symbol page, which has no setup section, this means two cells share state
only when no heading and no `---` lies between them. Nothing carries across a
boundary, Basic Examples included: a binding a later section needs is made again
in that section, or the value is written into the cell. A guide renders no code
cells. A tutorial threads state end to end.

The converter reports a section that reads a name only an earlier section bound
as `MarkdownToNotebook::section` ("... have no value here, since only an earlier
section defines them and the evaluation starts afresh at each heading"), and
PacletPage's build fails the page with an `UNEVALUATED` line naming the section
and the symbols.

## What the gate does with it

`scripts/run_doc_examples.wls` mirrors the rule: it parses each page into the
same ordered stream of cells, separators and headings, evaluates the cells in a
per-page context on the converter's context path, and `ClearAll`s at the same
boundaries with the same setup-section baseline; it treats as one context every
page whose `Template` is `TechNote`, `Overview` or `ComputationalEssay`, and every
page under `docs/en/Tutorials`. A cell fails when it issues a message the hint
does not name, times out, disagrees with its hint, or reads a page symbol whose
definition a boundary threw away, either echoing the symbol back in its output or
quietly computing something else from it. Only symbols that carried a definition
are tracked, so the plain `x` of an `Integrate` is never mistaken for a lost
binding, and a cell that binds the name itself (a pattern variable, an iterator,
a `Module`/`Block`/`With`/`Function` local) passes.

The silent half of that check matters as much as the echo: a cleared `j` in
`Length[NullSpace[j - 3 IdentityMatrix[3]]]` raises no message, since `Plus`
threads over the matrix, and the page prints 0 where its author documented 1.

The authoring rules that follow from this belong in GUIDE.md, under its
documentation section.
