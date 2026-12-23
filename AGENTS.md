# Agent guidance

## Documentation

This repository follows the Delta Documentation Standard (version 0.7).

- **Read first:** `docs/product/overview.md` and `docs/architecture/overview.md`. Capability specs are in `docs/product/capabilities/`. These describe the system as it is now.
- **Decisions** are in `docs/decisions/`. `accepted` records are binding. `proposed` records are context, not rules. `superseded` records are history: follow the record that replaced them.
- **Changes** in progress are in `docs/changes/<id>/`. The archive (`docs/archive/`) is history and never describes the current system.
- **A PR updates the docs it makes untrue,** in the same PR: the capability specs, the architecture overview, and the change's `spec-changes.md` if the build departed from it. A PR with no behavior change says "No behavior change" in its description.
- **A small behavior change** may be a direct change, one PR with no change folder, when it passes the checklist in the standard's "Direct changes".

## Parallel work with git worktrees

The main checkout lives in a `root` directory, such as `~/work/eslint-config-node/root`. Each worktree sits beside it as `wt-<branch-slug>`.

- `scripts/worktree-create.sh <branch> [--new] [--base main]`: adds the worktree, installs dependencies and builds, so `pnpm test` and `pnpm lint` work straight away
- `scripts/worktree-remove.sh <branch> [--force]`: removes one worktree. The branch is kept. It refuses when there are uncommitted changes, unless `--force` is given to discard them
- `scripts/worktree-cleanup.sh`: removes every worktree these scripts created, after one confirmation, then prunes stale entries. Branches are kept, and so are worktrees with uncommitted changes

Inside herdr, creating a worktree opens it as a workspace, and removing it closes the workspace. If `herdr-ws` and `jq` are installed, the new workspace also gets the tabs from your personal `eslint-config-node` manifest. The commands it can start are in `.herdr/workspace.toml`.

### Stacked pull requests

A branch that depends on another unmerged one stacks on it, each in its own worktree. The stack lives on GitHub; locally, each branch's parent is `branch.<name>.stack-parent` in git config, which every worktree shares. These scripts need `gh` with the `github/gh-stack` extension, and `jq`.

- `scripts/worktree-create.sh <branch> --new --base <parent-branch>`: stacks the new branch on the parent's local commits, pushed or not, and records the parent
- `scripts/worktree-restack.sh`, inside a worktree: follows a pull request GitHub retargeted, catches up with a rewrite GitHub made when a lower branch merged, and rebases onto the parent's latest commits. It never pushes; push with `git push --force-with-lease`
- `scripts/stack-link.sh <top-branch>`: links the pull requests from `main` up to `<top-branch>` into one stack. Open each branch's pull request against its parent first
- `scripts/stack-merge.sh <pull-request>`: merges that pull request and every open one below it. `gh pr merge` refuses stacked pull requests

Never use `gh stack init`, `add`, `rebase`, `sync` or `submit`. They keep the stack in the current worktree's own git directory, where no other worktree sees it.
