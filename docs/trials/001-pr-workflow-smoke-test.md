# PR Workflow Smoke Test

## Goal

Verify that this repository can use the AI PR collaboration flow end to end:

- Start from `main`.
- Create a task branch.
- Generate and maintain a handoff file.
- Make a small reviewable change.
- Commit only explicitly selected files.
- Push the branch for a GitHub PR.

## Result

The first trial found a real Windows PowerShell encoding issue: `start-task.ps1`
read the UTF-8 Chinese handoff template without specifying `-Encoding UTF8`,
which produced mojibake in the generated handoff file.

This trial fixes that issue and records the expected review path.

## Review Checklist

- Confirm that only workflow trial files changed.
- Confirm that the handoff is readable Chinese.
- Confirm that `start-task.ps1` now reads the template with UTF-8.
- Confirm that no local knowledge-base folders or unrelated files were staged.

