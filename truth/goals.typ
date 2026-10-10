// What contasty is for. Every open task gives each goal a verdict in its
// `x-goals: (product: ...)` field, checked by `check-goals(...)` from
// truth/lib.typ. How this repo builds it is a separate set, in
// process-goals.typ.
//
// DRAFT: written by an agent from the README and docs. The maintainer should
// review these goals (titles, acid tests, the token ratio) before relying on them.

#let goals = (
  cheap-map: (
    title: "A map costs a fraction of the files",
    acid-test: [`contasty --stats` on this repo's `src/` reports `~tokens` of the output
      under a quarter of the original.],
  ),
  signatures-kept: (
    title: "Every declaration survives",
    acid-test: [Signatures, types and public constants of a supported language
      come out verbatim. Only bodies, long literals, comments and imports go.],
  ),
  line-anchored: (
    title: "Line numbers point back to the file",
    acid-test: [Every kept line is `N: <line>` with its original number, and
      `Read path offset=N` lands on the body the gap hides.],
  ),
  any-language: (
    title: "Any language, no rebuild",
    acid-test: [A dynamic grammar plus a YAML rule file in
      `.contasty/config.toml` strips a language ast-grep does not bundle,
      without recompiling contasty.],
  ),
  scoped-by-you: (
    title: "You pick the files and the cuts",
    acid-test: [Paths, globs, `.gitignore` modes, `--strip` categories and
      `@name` queries select exactly the files and cuts asked for, per path.],
  ),
  agent-ready: (
    title: "An agent reaches for it unprompted",
    acid-test: [With `skills/contasty/` installed, an agent asked for a repo
      overview runs `contasty` before opening a pile of files.],
  ),
)
