# Superego sources

Installed sources run without further approval. Review both sources and run
`./superego/all.sh` yourself from the permanent dotfiles checkout, not a
worktree. It registers `~/dev/superego-extensions` if present (otherwise
`git:github.com/mikker/superego-extensions`), then this folder in place.
Both use `superego profile install`.

## Migrating from superego-profiles

Run these commands yourself in a terminal, not an agent shell. First update
`~/.dotfiles` on all three machines and review the replacement sources.
Keep `~` quoted so each daemon expands its own home directory.

Run this check before installation, again before removal and once afterwards:

```sh
superego profile sources && superego profile && superego extensions
for m in mbp workbox; do
  superego profile sources -m "$m" && superego profile -m "$m" && superego extensions -m "$m" || break
done
```

Stop on errors or unexpected sources. Don't replace a pinned Git ref (that
can delete its clone). Leave unrelated sources such as Reforge alone.

```sh
superego profile install '~/dev/superego-extensions' &&
superego profile install '~/.dotfiles/superego'
```

```sh
for m in mbp workbox; do
  superego profile install git:github.com/mikker/superego-extensions -m "$m" &&
  superego profile install '~/.dotfiles/superego' -m "$m" || break
done
```

Confirm both replacements are present and cover the profiles and extensions
needed on each machine. Earlier sources can still shadow them. Back up the
old checkout and managed clones, including untracked files.

**Manual removal:** run only the matching command for each verified old entry.
The local checkout stays; each Git removal **deletes that machine's clone**.

- Local: `superego profile remove '~/dev/superego-profiles'`
- mbp: `superego profile remove git:github.com/mikker/superego-profiles -m mbp`
- workbox: `superego profile remove git:github.com/mikker/superego-profiles -m workbox`

Recheck for missing or shadowed names, including legacy links in
`~/.superego/profiles`. Refresh editor links with `superego profile types --user`
in a shell on each machine (no `-m`).
