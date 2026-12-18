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
- Mark the intent of each comment. Follow the repository's label or badge convention, or the user's choice. If none exists, say it in plain words:
  - a question.
  - an optional suggestion.
  - a change the reviewer wants before approval.
- A request phrased as a question can still be a change request.
- Keep the review summary to a short thank-you and the main theme. Leave the details in the inline comments.
- Recommend a status:
  - **Request changes**: changes are still required before approval.
  - **Comment**: only questions or optional feedback remain.
  - **Approve**: the approval conditions are met.
- Every draft states the recommended status with a one-line reason, next to the review text. If another status also fits, name it and the comment intent it needs. For example, **Comment** pairs with optional suggestions.
- Judge regression coverage and CI apart from taste in test layout or implementation.

## Keep drafts and submissions distinct

- A request for a draft in chat calls for text. A request to add it to a pending review calls for a GitHub draft. If the reviewer already has a pending review on that PR, reuse it and keep its other comments.
- Use the GitHub CLI. To create a pending review, call the pull request reviews endpoint with `gh api`. Send the inline comments and no submission event. To add a thread to a pending review, use GraphQL `addPullRequestReviewThread`. Pass it the `pullRequestReviewId`. To edit a pending comment, use `updatePullRequestReviewComment` with its GraphQL comment ID. The REST endpoint for editing a review comment may return 404 while the comment is pending.
- Submit only when the user authorizes sending the review. Before sending, check the PR and the review ID. Also check the pending comments, the summary and the event. GitHub submits the whole pending review together. If the user approved only one comment, check the draft for other comments before submitting.
- After writing to GitHub, report the link and the state returned by GitHub. A pending review has state `PENDING`. A submitted review can have state `APPROVED`, `CHANGES_REQUESTED`, or `COMMENTED`. Keep GitHub state distinct from your recommendation.
