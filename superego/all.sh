#!/usr/bin/env bash
set -euo pipefail

source "${DOTFILES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/script/lib.sh"

command_exists superego || { echo "Superego is required to install profiles" >&2; exit 1; }

# Superego discovers extensions through profile sources too.
extensions="$HOME/dev/superego-extensions"
if [[ ! -d "$extensions" ]]; then
  extensions=git:github.com/mikker/superego-extensions
fi

superego profile install "$extensions"
superego profile install "$DOTFILES_ROOT/superego"
superego profile types --user || echo "superego profile types --user failed: run it again once Superego is set up" >&2
