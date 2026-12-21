#import "@local/mindtape:0.6.0": *
#import "../lib.typ": *

#show: task.with(
  title: slot(
    "title",
    prompt: "Task title, imperative verb first",
    example: "Keep a multi-line body's opening line verbatim",
  ),
  x-kind: "fix",
  priority: ice(
    impact: slot("impact", kind: "int", default: 5),
    confidence: slot("confidence", kind: "float", default: 0.8),
    ease: slot("ease", kind: "int", default: 5),
  ),
  difficulty: slot("difficulty", kind: "int", default: 3),
  tags: slot("tags", kind: "list", default: ()),
  estimate: slot("estimate", kind: "text", default: "(src-files: 2)"),
  x-goals: (
    product: (
      cheap-map: slot("cheap-map", kind: "raw", default: "neutral"),
      signatures-kept: slot(
        "signatures-kept",
        kind: "raw",
        default: "neutral",
        example: "helps[a multi-line signature keeps every line]",
      ),
      line-anchored: slot("line-anchored", kind: "raw", default: "neutral"),
      any-language: slot("any-language", kind: "raw", default: "neutral"),
      scoped-by-you: slot("scoped-by-you", kind: "raw", default: "neutral"),
      agent-ready: slot("agent-ready", kind: "raw", default: "neutral"),
    ),
    process: (
      sound-codebase: slot("sound-codebase", kind: "raw", default: "neutral"),
      docs-match-code: slot("docs-match-code", kind: "raw", default: "neutral"),
    ),
  ),
)

== AS-IS

#slot(
  "problem",
  kind: "raw",
  prompt: "Open with one plain line that carries the essence, then numbered steps anyone can follow; open the failing step with 🔴 and quote what it printed",
  example: ```typ
  A Rust function signature spanning two lines loses its second line.

  + Run `contasty src/` on a Rust file whose function signature spans two lines.
  + 🔴 The second line of the signature is missing from the output.
  ```,
)

== Environment

#slot(
  "environment",
  kind: "raw",
  prompt: "Bullets: the `contasty --version` or commit, and the platform, where the Problem steps reproduce",
  example: ```typ
  - `contasty` built from `main` at the commit that filed this, on Linux.
  ```,
)

== TO-BE

#slot(
  "to-be",
  kind: "raw",
  prompt: "Bullets opening with 🟢: how it should work, behave and feel once this lands",
  example: ```typ
  - 🟢 Every line of a multi-line signature survives with its original line number.
  ```,
)

== Changes

#slot(
  "changes",
  kind: "raw",
  prompt: "One bullet per file: `path`, then what changes there; the red test first",
  example: ```typ
  - `src/lang/lines_tests.rs`: the red test first, a two-line signature kept whole.
  - `src/lang/lines.rs`: shift the elide start to the first interior newline.
  ```,
)

== Out of scope

#slot(
  "out-of-scope",
  kind: "raw",
  prompt: "Bullets: what not to touch, and why",
  example: ```typ
  - The markdown renderer. It gets its own task once someone hits the same defect there.
  ```,
)

== Dogfood

#slot(
  "dogfood",
  kind: "raw",
  prompt: "How this repo will use the change, or Not applicable and why",
  example: ```typ
  Mapping this repo with `contasty src/` shows the change in its own output.
  ```,
)
