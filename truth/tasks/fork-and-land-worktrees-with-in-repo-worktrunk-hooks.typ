#import "@local/mindtape:0.2.0": *
#import "../lib.typ": *

#show: task.with(
  title: "Fork and land worktrees with in-repo worktrunk hooks",
  kind: "dev",
  priority: ice(
    impact: 5,
    confidence: 0.8,
    ease: 7,
  ),
  difficulty: 2,
  tags: ("tooling",),
  estimate: (src-files: 0),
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
      sound-codebase: helps[a fork gets its dev shell and a landing runs the gate and the task check, with no hook only one machine has],
      docs-match-code: neutral,
    ),
  ),
  assignee: "agent",
  status: proposed(2026, 10, 11),
)

== Problem

+ Run `wt switch --create scratch` in this checkout, then `cd ../contasty.scratch && just check`.
+ 🔴 direnv refuses the new worktree's `.envrc` ("direnv: error ... is blocked"), so `just`, `mt` and `linecop` do not resolve until someone runs `direnv allow` by hand.
+ Commit there and run `wt merge`.
+ 🔴 It squashes the commits, dropping each `Refs:` footer, and fast-forwards main with no gate: `just check` and `mt check --commits` never run.
+ `~/.nix` no longer ships worktrunk user hooks, so nothing else supplies either step, and `worktrunk` is not in the dev shell of `flake.nix`.


== TO-BE

- 🟢 `just fork <slug>` makes a sibling worktree on a new branch with its `.envrc` allowed; `mt --version` resolves there at once.
- 🟢 `just land`, run in the worktree, runs `just check` and `mt check --commits main..HEAD` before the fast-forward, and a red gate stops the merge.
- 🟢 `--no-squash --no-commit` keep every `Refs:` footer and refuse a dirty tree.
- 🟢 A fresh clone with nix and direnv needs no worktrunk config of its own.


== Changes

- `flake.nix`: add `worktrunk` to the dev shell packages.
- `.config/wt.toml` (new): `pre-start` runs `direnv allow`; `pre-merge` runs `direnv exec . just check`, then `direnv exec . mt check --commits {{ target }}..HEAD`.
- `Justfile`: recipes `fork SLUG *ARGS` and `land *ARGS`, each with `[doc()]` and `[group("daily")]`.
- `AGENTS.md`, `CONTRIBUTING.md`: delegate with `just fork <slug>`, land with `just land`, never a bare `wt merge`; `outdatty.yaml` stays as is unless the `dev-docs` group needs a re-confirm, then `outdatty.lock`.


== Rollback

- Delete `.config/wt.toml`, the two recipes and the `worktrunk` line in `flake.nix`, and revert the doc lines. Nothing else depends on them.


== Out of scope

- A `pre-remove` hook: contasty has no `.mmz/` gate records, and `just cover` (tarpaulin) rebuilds its report instead of reading a persisted lcov, so there is nothing to carry into the primary checkout.
- Converting `check` to mmz or cargo-nextest, a separate decision.


== Dogfood

This task lands through its own tools: `just fork scratch` from this worktree, a trivial commit, `wt hook pre-merge` there to see the gate run, then `wt remove scratch -D`.

