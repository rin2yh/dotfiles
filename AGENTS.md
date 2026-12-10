# Agent Instructions

## GitHub Actions dependencies

- Keep remote GitHub Actions references on version tags and record their verified commits in `.github/workflows/actions.lock`.
- After adding, removing, or changing a remote `uses:` reference, install the GitHub CLI extension once with `gh extension install github/gh-actions-lock`, then run `gh actions-lock` and `gh actions-lock --verify` from the repository root.
- Do not edit `actions.lock` by hand; regenerate it with `gh actions-lock`.
- Renovate's `github-actions` manager is disabled because it updates workflow references without regenerating `actions.lock`. Update Action versions and the lockfile together by hand.
- Workflow files can differ between `main` and `for-business`. Verify and update the lockfile on the branch being changed.

## Claude Code settings

- Do not commit `pluginConfigs` in `home/claude/settings.json`. It holds per-machine plugin options, and `~/.claude/settings.json` is a symlink to this file, so the options stay as an uncommitted local change.
- When committing other changes to that file, stage them with `git add -p` and leave the `pluginConfigs` hunk unstaged.
