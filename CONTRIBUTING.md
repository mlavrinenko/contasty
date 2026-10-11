# Contributing to contasty

## Worktrees

Work in parallel in a sibling worktree. `just fork` makes one and `just land`
merges it back; both wrap [worktrunk](https://worktrunk.dev) (`wt`, from the
dev shell) with the flags this repo needs, because a bare `wt merge` squashes
away each commit's `Refs:` footer and commits a dirty tree.

```bash
just fork <slug>           # a sibling worktree on a new branch, .envrc allowed
just fork <slug> --base=@  # the same, from the current commit, not main
just land                  # in the worktree: gate, wip check, fast-forward, remove
```

A worktree only gets commits, never your working tree, so commit first. Do not
`git stash` in one: all worktrees share a single stash list.

[.config/wt.toml](.config/wt.toml) holds the hooks, so a clone with nix and
direnv needs no worktrunk config of its own. A new worktree runs `direnv allow`;
before the fast-forward `just check` and `mt check --commits main..HEAD` run,
and the second refuses a branch that names a task still `wip`.

## Code Style

All clippy lints are set to `deny` level — the project will not compile with violations.

Key restrictions:
- No `unwrap()` — use `?` operator or `anyhow`/`thiserror` error handling
- No `todo!()`, `unimplemented!()`, `unreachable!()` — handle all cases
- No `unsafe` code
- No wildcard imports (`use foo::*`)
- No single-character variable names (minimum 2 characters)
- Functions: max 70 lines, max 5 arguments, max cognitive complexity 20

## Error Handling

- Use `anyhow::Result` for application-level code (binaries, CLI)
- Use `thiserror::Error` for library error types that callers will match on
- Propagate errors with `?` — never `unwrap()` or `expect()`

## Project Structure

Keep `main.rs` as a thin entry point — argument parsing, logger init, and a call into
library code. All logic belongs in `lib.rs` (and its modules). `main.rs` is excluded from
coverage, so anything there is untested by default.

## Code Coverage

Minimum 70% coverage enforced via `cargo-tarpaulin`. Run `just cover` to check.
`main.rs` is excluded — keep it thin and move testable logic to `lib.rs`.

## Testing

Any config-layered or CLI-driven behavior needs at least one end-to-end
assertion in `tests/it/cli.rs` (or another integration test) that exercises the
whole pipeline, not only a unit test of the resolver function in isolation.
A function can be written, unit-tested, and still never wired into `collect` /
`main`; only an end-to-end test catches that gap.

Integration tests link into one binary: a new one is `tests/it/<name>.rs` plus
a `mod <name>;` line in `tests/it/main.rs`. A test that needs its own process
(`tests/dynamic*.rs`: ast-grep's `DynamicLang` registry is process-global and
set-once) stays a top-level `tests/<name>.rs`.

## File Size Limits

- Rust files: 500 lines max
- Markdown files: 200 lines max

When a file exceeds the limit, split it into modules or separate documents.

## Dependency Drift

[outdatty.yaml](outdatty.yaml) declares groups that couple `source` files to the
`dependents` that must stay in sync with them — for example, CLI code to the docs
that describe it. `just check` runs `outdatty check`, which fails when a source
changed but its dependents were not re-confirmed.

After editing a source, review the listed dependents, update them as needed, then
run `just outdatty-update` to record the new state into `outdatty.lock` and commit
it. Add or adjust groups whenever you introduce files that must move together.

## Submitting Changes

1. Run `just check` before submitting — it runs clippy, tests, and file size checks
2. Run `just fmt` to format code
3. Ensure `just cover` meets the 70% threshold

## Tasks

The backlog lives in `truth/tasks/`, one Typst file per task, tracked with
[MindTape](https://github.com/mlavrinenko/mindtape) (`mt`). `truth/goals.typ`
says what contasty is for; every open task gives each goal a verdict.

- File with `mt add -t feat` (or `fix`, `dev`, `docs`, `finding`, `tweak`).
  Start with `mt wip <stem>`, close with `mt done <stem>`, each flip staged
  with the work, and name the task in a `Refs: <stem>` footer.
- `just check` validates the backlog (`just check-tasks`); the `commit-msg`
  hook (`just install-hooks`, run by the dev shell) holds the footer, flip and
  CHANGELOG rules from `.mindtape/config.toml`.
- Commits from before the move carry `Refs: tasks/NN-slug.md` or
  `Refs: CHANGELOG.md`; tasks 14 to 16 live on as done tasks in `truth/tasks/`,
  the older files in git history (`git log -- tasks/`). A commit that advances
  no task (release prep, docs) files none and names none.
