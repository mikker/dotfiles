#!/usr/bin/env bash
set -euo pipefail

source "${DOTFILES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}/script/lib.sh"

link_path "macos/sketchybar" "$HOME/.config/sketchybar"
mkdir -p "$HOME/Library/Fonts"
# Copy rather than symlink: macOS CoreText ignores symlinks into hidden folders like ~/.dotfiles.
cp -f "$DOTFILES_ROOT/macos/sketchybar/sketchybar-app-font.ttf" "$HOME/Library/Fonts/sketchybar-app-font.ttf"
