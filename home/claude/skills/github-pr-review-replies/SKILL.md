---
name: github-pr-review-replies
description: Reply to specific reviewer comments on GitHub pull requests. Use when the user asks to answer or follow up in PR review threads; not for writing a complete review.
---

# GitHub PR review replies

Use the GitHub CLI (`gh`) to inspect review threads and post replies. Keep each reply tied to the reviewer’s actual comment and the change made.

## Workflow

1. Resolve the repository and pull request, then fetch its review threads. Read the top-level comment, file and line context, resolution state, and any existing replies before drafting.
2. Draft one concise reply per thread. State what changed or why the suggestion was not taken. Keep the user’s requested language and tone.
3. Mention a commit only after confirming it is pushed. Link the commit when useful; do not claim a change or push that has not happened.
4. For an inline review thread, reply with `gh api repos/{owner}/{repo}/pulls/{pr}/comments/{comment_id}/replies -f body=...`, passing the ID of its top-level comment. Do not pass a reply ID. Use `gh pr comment` only for a top-level PR conversation comment, not an inline review thread.
5. After posting, fetch the thread again and confirm the reply is present. Report the posted reply link before moving to the next thread.

## Approval

- Follow the user’s authorization. If they ask for per-reply approval via AskUserQuestion, present one complete reply at a time, including its target thread and any commit link. Do not bundle several replies into one approval prompt.
- A prompt being created, closing, disappearing, or timing out is not approval. Wait for the user’s explicit answer. If the question dialog closes and the user answers in chat, apply that answer only to the one reply most recently shown; clarify if the reference is ambiguous.
- Post an approved reply, verify it, and only then ask about the next reply. If no approval arrives, leave the reply unposted. Never treat silence as consent.
