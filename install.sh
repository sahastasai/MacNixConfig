#!/bin/sh
set -eu

case "${1:-first}" in
    first|second) slot=${1:-first} ;;
    *) printf '%s\n' 'Usage: sh install.sh [first|second]' >&2; exit 2 ;;
esac
if [ "$#" -gt 1 ]; then
    printf '%s\n' 'Usage: sh install.sh [first|second]' >&2
    exit 2
fi

if [ "$(id -u)" -eq 0 ]; then
    printf '%s\n' 'Run sh install.sh as the desktop user. The script calls sudo when needed.' >&2
    exit 1
fi

if ! command -v nixos-rebuild >/dev/null 2>&1; then
    printf '%s\n' 'Install NixOS before running this script.' >&2
    exit 1
fi

desktop_user=$(id -un)
case "$desktop_user" in
    ''|*[!a-zA-Z0-9_.-]*)
        printf '%s\n' 'This account name needs a manually configured machine profile.' >&2
        exit 1
        ;;
esac

repo_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
machine_dir="$repo_dir/machines/$slot"

for name in configuration.nix hardware-configuration.nix; do
    if [ ! -f "$machine_dir/$name" ] && [ ! -r "/etc/nixos/$name" ]; then
        printf 'Could not find %s. Run this on a NixOS installation with its generated configuration.\n' "/etc/nixos/$name" >&2
        exit 1
    fi
done

mkdir -p "$machine_dir"
for name in configuration.nix hardware-configuration.nix; do
    if [ ! -f "$machine_dir/$name" ]; then
        cp --no-clobber -- "/etc/nixos/$name" "$machine_dir/$name"
    fi
done
if [ ! -e "$machine_dir/profile.nix" ]; then
    (set -C; printf '{ macNix.user = "%s"; }\n' "$desktop_user" > "$machine_dir/profile.nix")
fi

printf 'Building MacNixConfig for the next boot using %s.\n' "$machine_dir"
sudo nixos-rebuild boot --flake "path:$repo_dir#$slot"
printf '%s\n' 'MacNixConfig is ready. Reboot when ready. Select Hyprland at the login screen, or Plasma if you configured it.'
