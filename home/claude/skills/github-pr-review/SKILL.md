---
name: github-pr-review
description: Draft, stage, submit, or re-check a GitHub pull request review as the reviewer. Use for inline review comments, review badges, short review summaries, pending reviews, and approval or change-request decisions after updates.
---

# GitHub PR review

## Confirm what you are reviewing

- Identify the PR and its current head. A review finding may refer to a different PR than the checked-out branch. Match the file and diff before using the branch's default PR.
- Anchor inline comments to the relevant changed line on that head. Re-check the anchor if the author pushes updates before submission.
- When asked to re-check a review, read the latest diff and relevant tests. Check code fixes, thread replies and resolution, and CI separately. An unresolved thread can refer to a fixed issue. Say whether verification used a stub, an actual dependency, or only code inspection.
- For a request to review the whole change, inspect the full PR diff and call sites. For a request about a single prior finding, verify that finding and keep the scope there.

## Write the review

- For each actionable issue, state the concrete behavior and when it occurs. Include why it matters and a small fix when one is clear. Before citing test setup, CI or repository conventions as a reason, verify them.
- Write the review in the language the repository or the user uses. Provide a translation in chat when requested. Put the translation on GitHub only if requested.
- Start each inline comment with a badge on its own line, then a blank line and the text. The badge shows the intent, so do not repeat it in words such as "Optional suggestion". Use these badges unless the repository documents another convention or the user picks one:

  | Badge | Intent | Markdown |
  | --- | --- | --- |
  | must | A change required before approval. | `![badge](https://img.shields.io/badge/review-must-red.svg)` |
  | want | A change the reviewer would like made, but that does not block approval. For example, an error that is silently ignored. | `![badge](https://img.shields.io/badge/review-want-orange.svg)` |
  | imo | An opinion or idea. The author decides. | `![badge](https://img.shields.io/badge/review-imo-ff69b4.svg)` |
  | ask | A question whose answer decides whether a change is needed. | `![badge](https://img.shields.io/badge/review-ask-blue.svg)` |

- Choose the badge by what the reviewer expects from the author, not by the wording. A request phrased as a question can still be a must or a want.
- In a chat draft, show the badge name of every comment so the user can change it before anything is sent.
- Keep the review summary to a short thank-you and the main theme. Leave the details in the inline comments.
- Recommend a status:
  - **Request changes**: changes are still required before approval.
  - **Comment**: only want, imo or ask comments remain.
  - **Approve**: the approval conditions are met.
- Every draft states the recommended status with a one-line reason, next to the review text. If another status also fits, name it and the comment intent it needs. For example, **Comment** fits if every must becomes a want.
- Judge regression coverage and CI apart from taste in test layout or implementation.

## Keep drafts and submissions distinct

- A request for a draft in chat calls for text. A request to add it to a pending review calls for a GitHub draft. If the reviewer already has a pending review on that PR, reuse it and keep its other comments.
- Use the GitHub CLI. To create a pending review, call the pull request reviews endpoint with `gh api`. Send the inline comments and no submission event. To add a thread to a pending review, use GraphQL `addPullRequestReviewThread`. Pass it the `pullRequestReviewId`. To edit a pending comment, use `updatePullRequestReviewComment` with its GraphQL comment ID. The REST endpoint for editing a review comment may return 404 while the comment is pending. After submission, edit a comment with `PATCH repos/{owner}/{repo}/pulls/comments/{comment_id}`. Change only what the user asked for.
- Submit only when the user authorizes sending the review. Before sending, check the PR and the review ID. Also check the pending comments, the summary and the event. GitHub submits the whole pending review together. If the user approved only one comment, check the draft for other comments before submitting.
- After writing to GitHub, report the link and the state returned by GitHub. A pending review has state `PENDING`. A submitted review can have state `APPROVED`, `CHANGES_REQUESTED`, or `COMMENTED`. Keep GitHub state distinct from your recommendation.
