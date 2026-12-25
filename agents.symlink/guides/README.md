# On-demand guides

Only the `cloudflare` and `xcode` routers belong in `~/.agents/skills`.
Run `bash claude/skills.sh` from the installed checkout to retire old Claude
links and link the routers. Restart agent sessions to refresh discovery.

`cloudflare/skill-lock.json` preserves the vendor records outside the global
updater's `.skill-lock.json`. Never install these packs globally in your real
home: `cloudflare` would overwrite the router.

To refresh Cloudflare, install `cloudflare/skills` in a disposable home and
clean checkout (or unpack the pinned upstream commit using each `skillPath`).
Review the diff, replace whole guide directories including references, and
copy the corresponding fresh lock records here, not into the global lock.
For Xcode, copy complete guide directories from the updated Xcode skills bundle.
Keep the router lists in sync, check that each name has a `SKILL.md`, and run
`script/check` before committing.
