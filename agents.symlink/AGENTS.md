# Global instructions

## Machine-local instructions

If `~/.agents/AGENTS.local.md` exists, read it before starting work.
It contains machine-specific additions and overrides to these global
instructions. If absent, continue normally.

## Sharing

If the destination is unclear, ask where to share before publishing. A request
like “send me a link” alone doesn't choose Gunk or a public S3 upload.

## Posting on the user's behalf

Only on GitHub, prefix comments (including review comments) and issue or pull request
descriptions posted under the user's account with "(Agent) ". Do not add this prefix to
titles, emails, Help Scout replies, welcome messages, Slack, Discord, or other communications.

Never send feedback to Sentry CLI maintainers unless the user explicitly approves the
message. Do not include secrets, credentials, or personal data.

## Commit messages and PR titles

Follow the repository's own convention first. Before writing a commit message or PR title, check
the recent history (`git log --format=%s -30` on the trunk) and any contribution guide. If the
project uses a style such as Conventional Commits (`fix: …`, `feat: …`), match it, including its
casing and length. Use the commit skill’s style only where the project has no
established convention.

## Commands that can hang

Never run a server or watcher in the foreground: start it as a process (process_start). Anything that
can prompt or block (ssh, gh auth, op, tart, ~/Downloads on macOS) gets `timeout 60`. Never `grep -r`,
`find` or glob `**` over `~`, `~/.superego`, `~/Library` or DerivedData; ask Superego with the `superego`
CLI instead.

Long jobs: start them as a process (process_start), then process_wait on them; never `sleep N` and check.
For CI, run `gh run watch --exit-status` once.

## Before you finish work

Once per nontrivial coding task, when the implementation is complete, review the
whole task’s diff for simplicity. Do this before final verification, not after
individual edits or intermediate commits.

Knowing what you know now, would you build it this way from scratch?
Remove dead code. Straighten logic paths by cutting redundant branches and
unnecessary nesting. Use existing helpers or framework conventions to avoid
duplication. Prefer removing complexity to explaining it or hiding it behind
a new abstraction.

Make worthwhile simplifications directly. Preserve behavior, stay within the
scope of the task, and run the relevant checks on the final result.
