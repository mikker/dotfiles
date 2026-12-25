#!/usr/bin/env bash
set -euo pipefail

source "${DOTFILES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/script/lib.sh"

# The old leaf (and even xcode-skills/) may be gone. Compare the surviving
# skills directory by identity so relative paths and ~/.agents work too.
for guide in "$DOTFILES_ROOT"/agents.symlink/guides/{cloudflare,xcode}/*/SKILL.md; do
  [[ -f "$guide" ]] || continue
  dir="${guide%/*}"
  name="${dir##*/}"
  dest="$HOME/.claude/skills/$name"
  [[ -L "$dest" && ! -e "$dest" ]] || continue

  old="$name"
  [[ "$dir" == */guides/xcode/* ]] && old="xcode-skills/$name"
  target="$(readlink "$dest")"
  [[ "$target" == /* ]] || target="${dest%/*}/$target"
  target="${target%/}"
  if [[ "$target" == */"$old" && "${target%/"$old"}" -ef "$DOTFILES_ROOT/agents.symlink/skills" ]]; then
    unlink "$dest"
  fi
done

for skill_file in "$DOTFILES_ROOT"/agents.symlink/skills/*/SKILL.md \
                  "$DOTFILES_ROOT"/agents.symlink/skills/*/*/SKILL.md; do
  [[ -f "$skill_file" ]] || continue

  source_path="$(dirname "$skill_file")"
  dest="$HOME/.claude/skills/${source_path##*/}"

  # Keep existing links (including relative ones) that already point to this skill.
  if [[ -L "$dest" && "$dest" -ef "$source_path" ]]; then
    continue
  fi

  if path_exists "$dest"; then
    backup="$dest.backup"
    if path_exists "$backup"; then
      backup="$dest.backup.$(date +%Y%m%d%H%M%S)"
    fi
    mv "$dest" "$backup"
    printf 'Backed up %s -> %s\n' "$dest" "$backup"
  fi

  link_path "$source_path" "$dest"
done
