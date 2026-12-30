#!/usr/bin/env bash
set -euo pipefail

source "${DOTFILES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/script/lib.sh"

command_exists nix || fail "nix is required to install NixOS dependencies"

if [[ ! -e /run/current-system/sw/share/nix-ld && -z "${NIX_LD:-}" ]]; then
  cat >&2 <<'EOF'
Warning: programs.nix-ld.enable does not appear to be enabled on this NixOS host.
Dynamically linked binaries installed by mise (node, bun, ruby, neovim, uv, etc.)
require nix-ld to run on NixOS. Add to your NixOS configuration and rebuild:

  programs.nix-ld.enable = true;
  programs.zsh.enable = true;
EOF
fi

read_manifest() {
  local file="$1"
  local package
  while IFS= read -r package; do
    [[ -n "$package" && "$package" != \#* ]] && packages+=("$package")
  done < "$file"
}

packages=()
read_manifest "$DOTFILES_ROOT/linux/nix-packages"
if [[ "${DOTFILES_PROFILE:-}" == desktop && -f "$DOTFILES_ROOT/linux/nix-packages.desktop" ]]; then
  read_manifest "$DOTFILES_ROOT/linux/nix-packages.desktop"
fi

nix_flags=(--extra-experimental-features "nix-command flakes")
installed="$(nix "${nix_flags[@]}" profile list 2>/dev/null || true)"

missing_installables=()
for package in "${packages[@]}"; do
  escaped="${package//./\\.}"
  if ! grep -Eq "^Flake attribute:[[:space:]]+legacyPackages\.[^.]+\.${escaped}\$" <<< "$installed"; then
    missing_installables+=("nixpkgs#$package")
  fi
done

if (( ${#missing_installables[@]} > 0 )); then
  echo "Install NixOS dependencies (${#missing_installables[@]} package(s))"
  nix "${nix_flags[@]}" profile add "${missing_installables[@]}"
  if [[ "${DOTFILES_PROFILE:-}" == desktop ]] && command_exists fc-cache; then
    fc-cache -f >/dev/null 2>&1 || true
  fi
else
  echo "NixOS dependencies already installed"
fi
