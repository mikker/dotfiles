# Superego sources

Installed sources run without further approval. Review both sources and run
`./superego/all.sh` yourself from the permanent dotfiles checkout, not a
worktree. It registers `~/dev/superego-extensions` if present (otherwise
`git:github.com/mikker/superego-extensions`), then this folder in place.
Both use `superego profile install`.

## Migrating from superego-profiles

1. Check `superego profile sources` and `superego extensions` before and
   after running the installer. Confirm both replacements are present and
   contain what you need **before** retiring the combined source. Earlier
   sources win, so temporary shadowing is expected.
2. Back up local changes. If ready, run `superego profile remove <source>`
   only for the old `superego-profiles` entry shown above. **Removing a Git
   source deletes its managed clone.** Leave unrelated sources like Reforge
   alone. Check `~/.superego/profiles` for legacy links that take precedence.
3. Recheck both listings and `superego profile` for missing or shadowed names.
   Rerun `superego profile types --user` to refresh editor links.
