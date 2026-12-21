#import "@local/mindtape:0.6.0": *
#import "../lib.typ": *

#show: task.with(
  title: "Pin MindTape in the dev shell and migrate the backlog",
  x-kind: "dev",
  priority: ice(
    impact: 5,
    confidence: 0.8,
    ease: 5,
  ),
  difficulty: 3,
  tags: ("tooling",),
  estimate: (src-files: 2),
  x-goals: (
    product: (
      cheap-map: neutral,
      signatures-kept: neutral,
      line-anchored: neutral,
      any-language: neutral,
      scoped-by-you: neutral,
      agent-ready: neutral,
    ),
    process: (
      sound-codebase: neutral,
      docs-match-code: neutral,
    ),
  ),
  status: done(2026, 12, 22),
  assignee: "agent",
)

== AS-IS

The dev shell had no `mt`, so the project fell back to the global binary and its config rejected the newer schema.

+ Run `mt ls` in a fresh `nix develop`.
+ 🔴 It resolves the global `mt`, whose config parser rejects this repo's `.mindtape/config.toml`.

== TO-BE

- 🟢 `nix develop` provides the pinned `mt`, and `mt ls` and `mt check` read the migrated backlog.

== Changes

- `nix/dev/flake.nix`, `nix/dev/shell.nix`, `nix/dev/flake.lock`: add the `mindtape` input and put its `mt` in the shell.
- `.mindtape/config.toml`, `.mindtape/templates/*.typ`, `truth/tasks/*.typ`: migrate fields, body headings, word caps and prelude imports to MindTape 0.6.0.

== Rollback

- Revert the commit; `mt` falls back to the shell PATH again.

== Out of scope

- Rewriting closed task bodies beyond the field and prelude migration.

== Dogfood

This repo's own dev shell now runs the same `mt` that checks its backlog and commit messages.
