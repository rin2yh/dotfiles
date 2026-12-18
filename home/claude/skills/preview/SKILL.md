---
name: preview
description: Create and share a visual preview of a project artifact or change, with a URL the user can open. Use when someone asks to preview or see how work looks.
---

# Preview

Show the requested work in a visual form close to its intended output, and give the user a URL they can open.

Unless the user asks for a specific excerpt, preview the full document or artifact. Keep long content scrollable rather than omitting sections to fit one screen.

1. Inspect the artifact, project preview/build commands, and relevant styles or assets. Prefer the native renderer or app preview for a faithful result.
2. Before building, check cleanup behavior and existing generated files. Avoid deleting or replacing unrelated output.
3. If the native preview cannot run, make a focused temporary preview from the real content and assets. Label approximations clearly; do not present them as native output.
4. Provide a URL the user can open. Serve the result over HTTP or use an available preview service, verify that the URL loads, and keep it available. Put the actual clickable URL in the response; a `file://` path or filesystem path is not a substitute.
5. If screenshot tooling is available, show the relevant screenshot inline along with the URL.

Keep preview-only files outside tracked source or in ignored build output. Do not publish externally unless the user asks. If the environment cannot provide a URL the user can open, state that limitation instead of inventing one.
