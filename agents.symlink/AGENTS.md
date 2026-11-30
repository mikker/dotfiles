# Global instructions

## Machine-local instructions

If `~/.agents/AGENTS.local.md` exists, read it before starting work.
It contains machine-specific additions and overrides to these global
instructions. If absent, continue normally.

## Posting on the user's behalf

When posting anything public under the user's account (GitHub reviews, PR/issue comments,
Discord/Slack messages, emails), start the text with "(Agent) " so readers know an agent wrote it.

## Commit messages and PR titles

Follow the repository's own convention first. Before writing a commit message or PR title, check
the recent history (`git log --format=%s -30` on the trunk) and any contribution guide. If the
project uses a style such as Conventional Commits (`fix: …`, `feat: …`), match it, including its
casing and length. Use the commit and pr skills' style only where the project has no
established convention.
