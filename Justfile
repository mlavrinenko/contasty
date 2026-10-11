set quiet := true

# List available recipes
default:
    @just --list

# Run fixes, then other checks
fix-check: fmt clippy-fix check

# Run all checks in parallel (fmt + clippy + tests + unused deps + file size + drift)
check:
    parallel -j 0 -- \
        "chronic just fmt-check" \
        "chronic cargo clippy --workspace --all-targets -q -- -D warnings" \
        "chronic cargo test --workspace -q" \
        "chronic just machete" \
        "chronic just check-file-size" \
        "chronic just check-tasks" \
        "chronic just outdatty-check"

# Fail if a source changed without its dependents being re-confirmed
outdatty-check:
    outdatty check --format quiet

# Re-confirm dependency groups: record current hashes into outdatty.lock
outdatty-update:
    outdatty update

# Regenerate the rule-file JSON Schema (drift-guarded by the schema_in_sync test in `check`)
gen-schema:
    cargo run -q --example gen-schema

# Dump a file's named-node tree (kinds + fields) at contasty's pinned grammar version
dump-ast LANG FILE:
    cargo run -q --example dump-ast -- {{ LANG }} {{ FILE }}

# Strip a file and print the raw result (optional max-string byte threshold)
strip FILE *ARGS:
    cargo run -q --example strip -- {{ FILE }} {{ ARGS }}

# Run tests only
test *ARGS:
    cargo test --workspace {{ ARGS }}

# Run clippy only
clippy:
    cargo clippy --workspace --all-targets -q -- -D warnings

# Auto-fix clippy warnings (allow-dirty/-staged: fix-check runs pre-commit, tree is dirty)
clippy-fix:
    cargo clippy --fix --workspace --all-targets --allow-dirty --allow-staged -- -D warnings

# Build the project
build *args:
    cargo build --workspace -q {{ args }}

# Run coverage with tarpaulin
cover:
    cargo tarpaulin --workspace --skip-clean

# Format code
fmt:
    cargo fmt --all

# Format check (CI-friendly)
fmt-check:
    cargo fmt --all -- --check

# Check for unused dependencies
machete:
    cargo machete

# Count tests across workspace
count-tests:
    #!/usr/bin/env bash
    cargo test --workspace 2>&1 | grep "test result:" | awk '{sum += $4} END {print sum " tests"}'

# Show top 20 files by line count
file-sizes:
    #!/usr/bin/env bash
    find . -type f \( -name '*.rs' -o -name '*.md' \) ! -path './target/*' -exec wc -l {} + | sort -rn | head -20

# Validate the task backlog (truth/tasks) against .mindtape/config.toml. Fix a
# finding by repairing the task, never by loosening the config.
check-tasks:
    mt check -q

# Point git at .githooks (commit-msg runs the MindTape commit rules); the dev shell does it on entry
install-hooks:
    git config core.hooksPath .githooks
    chmod +x .githooks/commit-msg
    echo "installed .githooks"

# Fork a sibling worktree on a new branch (`just fork <slug>`); extra flags go to
# `wt switch`, e.g. `--base=@` to branch from HEAD, not main. The `pre-start`
# hook in .config/wt.toml allows the new worktree's `.envrc`.
[positional-arguments]
fork SLUG *ARGS:
    wt switch --create --yes "$@"

# Gate, fast-forward the branch onto main and remove its worktree; run it in the
# worktree. `--no-squash --no-commit` keeps each commit's `Refs:` footer and
# refuses a dirty tree instead of committing it; the `pre-merge` hooks in
# .config/wt.toml run the gate and the wip check before the fast-forward.
[positional-arguments]
land *ARGS:
    wt merge --no-squash --no-commit --yes "$@"

# Check for oversized files (fails if any exceed limits)
check-file-size:
    linecop

# Tag a release and push (usage: just release 0.1.0)
release VERSION:
    #!/usr/bin/env bash
    set -euo pipefail
    just check
    git tag -a "v{{ VERSION }}" -m "v{{ VERSION }}"
    git push origin "v{{ VERSION }}"
