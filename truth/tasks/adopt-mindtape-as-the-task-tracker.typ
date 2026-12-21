#import "@local/mindtape:0.6.0": *
#import "../lib.typ": *

#show: task.with(
  title: "Adopt MindTape as the task tracker",
  x-kind: "dev",
  priority: ice(
    impact: 5,
    confidence: 0.8,
    ease: 5,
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
      sound-codebase: helps[a malformed task fails `just check` like any other gate],
      docs-match-code: helps[the backlog says what each change is for, next to the code],
    ),
  ),
  status: done(2026, 10, 11),
)

== Problem

+ Run `ls tasks` in a fresh clone.
+ 🔴 It lists `14-end-user-skill.md`, `15-lines-format.md`, `16-contasty-dir.md` and a hand-kept `index.md` checklist: nothing validates them, and a `Refs: tasks/NN-slug.md` footer is a path that drifts once the file is cleaned up.


== TO-BE

- 🟢 `mt ls` lists the backlog, and `just check` validates it with every other gate.
- 🟢 A commit names its task in a `Refs: <stem>` footer, and the `commit-msg` hook refuses one that does not.
- 🟢 The three hand-rolled tasks live on as done MindTape tasks, with their content.


== Changes

- `.mindtape/config.toml`: statuses, ICE priority, difficulty, src-files estimate, kind, assignee, WIP caps, goal check, views, commit rules.
- `.mindtape/templates/*.typ`: task, feat, fix, dev, docs, finding, tweak, with this repo's goals.
- `truth/lib.typ`, `truth/goals.typ`, `truth/process-goals.typ`: the goal registries the check reads. The goals are a draft for the maintainer to review.
- `truth/tasks/`: tasks 14, 15 and 16 converted, all done; `tasks/` and its `index.md` removed.
- `Justfile`, `flake.nix`, `.githooks/commit-msg`: `just check-tasks` in `just check`, and `just install-hooks` wiring the hook from the dev shell.
- `AGENTS.md`, `CONTRIBUTING.md`: the Tasks section replaces Task References.


== Rollback

- Revert the commit. No crate code depends on it.


== Out of scope

- A close gate asserting `just check` passed. contasty has no mmz to memoize one; add it when the gate does.


== Dogfood

This repo's own backlog is filed and closed through it from the next task on.

