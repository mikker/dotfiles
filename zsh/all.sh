#!/usr/bin/env bash
set -euo pipefail

source "${DOTFILES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/script/lib.sh"

link_path "zsh/zfunc.symlink" "$HOME/.zfunc"

current_shell="${SHELL:-}"

if command_exists dscl; then
  current_shell="$(dscl . -read "/Users/$USER" UserShell 2>/dev/null | awk '{print $2}')"
elif command_exists getent; then
  current_shell="$(getent passwd "$USER" | cut -d: -f7)"
fi

zsh_bin="$(command -v zsh || true)"
if [[ -z "$zsh_bin" ]]; then
  echo "Skipping default shell change: zsh is not installed"
  exit 0
fi

if [[ "$current_shell" == */zsh ]]; then
  echo "Default shell already set to zsh"
  exit 0
fi

if [[ -r /etc/shells ]] && ! grep -Fxq "$zsh_bin" /etc/shells; then
  echo "Skipping default shell change: $zsh_bin is not in /etc/shells"
  if [[ -r /etc/os-release ]] && grep -Eq '^ID=nixos$' /etc/os-release; then
    echo "On NixOS, set programs.zsh.enable = true and users.users.$USER.shell = pkgs.zsh in your system config"
  fi
  exit 0
fi

echo "Changing default shell to zsh"
if [[ "$(uname -s)" == Linux ]] && command_exists sudo; then
  sudo chsh -s "$zsh_bin" "$USER"
else
  chsh -s "$zsh_bin"
fi
