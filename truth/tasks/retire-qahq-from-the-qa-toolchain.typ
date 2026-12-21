#import "@local/mindtape:0.6.0": *
#import "../lib.typ": *

#show: task.with(
  title: "Retire qahq from the QA toolchain",
  x-kind: "dev",
  priority: ice(
    impact: 5,
    confidence: 0.9,
    ease: 8,
  ),
  difficulty: 2,
  tags: ("tooling",),
  estimate: (src-files: 4),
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
      sound-codebase: helps[a flake that takes contasty as an input no longer locks qahq and its QA tool tree],
      docs-match-code: neutral,
    ),
  ),
  assignee: "agent",
  status: done(2026, 12, 22),
)

== AS-IS

The root flake pulls every QA tool through qahq, so each consumer locks the whole tool tree.

+ Read `flake.nix` at the current main branch. The root flake takes `qahq` to get `ejectest`, `linecop` and `outdatty`, so every flake that takes contasty as an input locks `qahq` and its whole tool tree, and the dev tool pins cannot move on their own.
+ 🔴 The lock carries the `qahq` subtree with dozens of nested nodes for its packages and their dependencies, instead of only the build inputs.

== TO-BE

- 🟢 The root flake takes only `flake-parts`, `naersk` and `nixpkgs`; a consumer locks those and no QA tools.
- 🟢 `nix/dev/flake.nix` takes `ejectest`, `linecop` and `outdatty` directly from `github:mlavrinenko/<tool>`, with its own `nix/dev/flake.lock` pinned to the revisions `qahq` had locked.
- 🟢 `nix develop` loads the dev partition through `flake-parts` and keeps every tool and the commit-msg hook.
- 🟢 The binary cache is `mlavrinenko`; no file reads `qahq.cachix.org`.

== Changes

- `flake.nix`: move to `flake-parts`, keep only build inputs, and load `./nix/dev/shell.nix` through `partitions.dev`.
- `nix/dev/flake.nix`, `nix/dev/shell.nix`, `nix/dev/flake.lock`: direct tool inputs and the dev shell.
- `flake.lock`: relock with only `flake-parts`, `naersk` and `nixpkgs`, keeping the pinned nixpkgs and naersk revisions.
- `.github/workflows/nix-cache.yml`: add the shared cache caller used by linecop.

== Rollback

- Restore the previous `flake.nix` and `flake.lock`, remove `nix/dev`, and drop `.github/workflows/nix-cache.yml`. The `qahq` input and its pinned lock return with them.

== Out of scope

- Bumping any tool past the revision `qahq` already locked. Each input tracks `main` and bumps on its own.

== Dogfood

`nix develop` in this repo installs the direct `ejectest`, `linecop` and `outdatty`, and a flake that takes contasty as an input locks none of them.
