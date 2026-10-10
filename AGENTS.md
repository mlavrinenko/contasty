# contasty

## Agent Rules

- See and use [Justfile](Justfile). Add any repeatable and regular operations there.
- At the end ensure that `just fix-check` is green.
- Be careful with the context. Omit non-necessary command outputs using `chronic` or `grep`.
- [outdatty.yaml](outdatty.yaml) couples sources to dependents. When `just check`
  reports drift, update the listed dependents, then run `just outdatty-update`
  to re-confirm. Add a group whenever you introduce files that must stay in sync.
- Tasks live in `truth/tasks/` under MindTape: load the `mindtape` skill, use
  `mt` for every task change, and flip a task with the commit that carries its
  work (`Refs: <stem>` footer). See Tasks in CONTRIBUTING.md.

See [CONTRIBUTING.md](CONTRIBUTING.md) for project conventions and code standards.
