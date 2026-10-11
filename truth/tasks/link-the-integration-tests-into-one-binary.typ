#import "@local/mindtape:0.2.0": *
#import "../lib.typ": *

#show: task.with(
  title: "Link the integration tests into one binary",
  kind: "dev",
  priority: ice(
    impact: 5,
    confidence: 0.8,
    ease: 7,
  ),
  difficulty: 2,
  tags: ("tests", "tooling"),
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
      sound-codebase: helps[the suite links every dependency once, not once per test file, and `target/` stops growing a 113 MB executable per language],
      docs-match-code: neutral,
    ),
  ),
  assignee: "agent",
  status: proposed(2026, 10, 11),
)

== Problem

+ Run `cargo test --workspace --no-run 2>&1 | grep -c "Executable tests/"`.
+ 🔴 It prints 32, one executable per file in `tests/`, each linking `contasty`, ast-grep and every tree-sitter grammar again (`bash-*` is 113 MB; the executables in `target/debug/deps` total 3.7 GB). `just cover` builds the set a second time.
+ Measured 2026-10-11 in mindtape: 74 test files gave 263 executables averaging 298 MB, 80 GB in all; `just cover` doubled that and the disk filled. Debug info size is host-wide in `~/.nix`; this task is the per-repo half.
+ Baseline: `just count-tests` prints `340 tests` (121 library, 5 `main.rs`, 214 in `tests/`).


== TO-BE

- 🟢 The 29 files other than the `dynamic*` ones link into one `tests/it` executable, about 3 GB less in `target/`.
- 🟢 `tests/dynamic.rs`, `dynamic_error.rs` and `dynamic_global.rs` stay their own executables: ast-grep's `DynamicLang` registry is process-global and set-once. Integration executables fall from 32 to 4.
- 🟢 `just count-tests` still prints `340 tests`, and `just check` is green.
- 🟢 The merged tests run as threads of one process. None sets env or cwd in-process, so they stay isolated; run `cargo test --workspace` several times, and fix a test that fails only alongside others instead of keeping the old layout.


== Changes

- Record the baseline from the Problem steps.
- `git mv` every `tests/*.rs` except the three `dynamic*.rs` into `tests/it/`: the 26 language files, `cli.rs`, `contasty_dir.rs` and `schema.rs`. Leave `tests/fixtures/` in place.
- `tests/it/main.rs` (new): one `mod <stem>;` per moved file. Cargo autodiscovers it; add no `[[test]]` entry. These files have no shared helper module, `#[path]` or inner attribute.
- The 26 language files `include_str!("fixtures/...")` relative to themselves; rewrite to `"../fixtures/..."`. The `CARGO_MANIFEST_DIR` paths are unaffected.
- `CONTRIBUTING.md:35`: `tests/cli.rs` becomes `tests/it/cli.rs`; add that a new test is `tests/it/<name>.rs` plus a `mod` line, and one needing its own process stays top-level. `tests/fixtures/README.md:4`: `tests/<lang>.rs` becomes `tests/it/<lang>.rs`. The Justfile, `tarpaulin.toml`, CI and `outdatty.yaml` name no test file.
- Check: the same `340 tests`; the step-1 count falls from 32 to 4 (`it` and the three `dynamic*`); `just fix-check` is green; one `just cover` still clears 70%.


== Rollback

- Move the files back to `tests/`, restore the `fixtures/` prefix in the 26 `include_str!` pairs and delete `tests/it/main.rs`. Nothing outside the test tree depends on the layout.


== Out of scope

- Folding the `dynamic*` files in. A runner that gives each test its own process (cargo-nextest) would allow it; that is a separate decision.
- Debug info settings, which are host-wide in `~/.nix`.
- Inline `#[cfg(test)]` units, which already share one binary per crate.
- Moving `tests/fixtures/`: the README, the golden recipe and the `dynamic*` files point at it.


== Dogfood

`just test` and `just cover` here link one binary instead of 29, and `target/` stays about 3 GB smaller.

