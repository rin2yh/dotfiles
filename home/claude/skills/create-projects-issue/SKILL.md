---
name: create-projects-issue
description: Create GitHub issues for project-tracked follow-up work, especially from PR reviews. Inspect issue hierarchy and Project membership, let the user choose the repository template, and confirm the final issue before writing.
---

# Create project-tracked GitHub issues

Use this workflow when turning PR review feedback or other follow-up work into an issue in a GitHub Project.

## Identify context and relationships

- Inspect the source PR and review comment. Follow issue references in the PR description and inspect their parent/sub-issue hierarchy.
- If the source issue is one task under an umbrella and the follow-up belongs to that same initiative, make the new issue a sibling under the umbrella. Link the source task and PR as related context. Do not choose a leaf issue as the parent by default.
- Find the GitHub Project containing the source issue or its siblings. Metadata from other trackers is context, not proof of GitHub Project membership. Check the actual Project and its available fields/statuses.

## Let the user choose a template

- List the repository's `.github/ISSUE_TEMPLATE` choices by name and short purpose. Ask the user which template to use with AskUserQuestion; do not silently choose one. Include a generic/no-template option when useful.
- Wait for the selection before drafting the issue body. Then read the selected template and preserve its headings and conventions.
- Check that template labels exist in the repository. Apply available defaults; omit unavailable labels and report the omission. Do not create labels unless separately requested.

## Draft and get approval

Show the proposed title and full body, selected template, labels, parent relationship, Project, and status. Ask for explicit confirmation before creating the issue or changing Project fields. Approval covers only the shown setup; if a material detail changes, confirm again.

For actionable implementation work, use the Project's ready-for-development status and omit triage-only labels, unless the user requests otherwise. If requirements are still unresolved, identify them instead of marking the issue ready. Do not state that checks passed unless they were run.

Use GitHub's native parent/sub-issue relationship when the hierarchy calls for it; a body link does not establish that relationship. Put source PRs and related leaf issues in the selected template's relevant links section.

## Create and verify

After approval, create the issue with the approved title, body, valid labels, and parent relationship; add it to the approved Project and set the approved status. Use the GitHub CLI (`gh issue create`, `gh project item-add`, `gh api graphql` for sub-issues).

If a write is interrupted or its result is unclear, search for the exact title and inspect the issue before retrying. Avoid duplicates. Verify the issue URL, body, labels, parent/sub-issue relationship, Project membership, and status, then report the final link and any unavailable settings.
