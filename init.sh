#!/usr/bin/env bash
set -euo pipefail

command -v whiptail >/dev/null || {
  echo "whiptail not found: install it with your package manager (package 'whiptail' on Debian/Ubuntu, 'newt' on Fedora/openSUSE, 'libnewt' on Arch)"
  exit 1
}

# Pre-tick the previous selection if we can read it (needs jq), else just "core"
prev=""
if command -v jq >/dev/null && command -v chezmoi >/dev/null; then
  prev=$(chezmoi data --format json 2>/dev/null | jq -r '.components // [] | join(",")' 2>/dev/null || true)
fi
on() {
  if [ -z "$prev" ]; then
    [ "$1" = core ] && echo ON || echo OFF
  else
    case ",$prev," in *",$1,"*) echo ON ;; *) echo OFF ;; esac
  fi
}

sel=$(whiptail --title "chezmoi components" --separate-output \
  --checklist "Space = toggle, Enter = confirm, Esc = cancel" 21 70 10 \
  core        ".bashrc, .inputrc, .profile"            "$(on core)" \
  terminal    "starship, ghostty, fastfetch"           "$(on terminal)" \
  ssh         "~/.ssh/config"                          "$(on ssh)" \
  editors     "vim, nvim, VS Code"                     "$(on editors)" \
  development "git, maven, gh, Claude Code"            "$(on development)" \
  database    "psql"                                   "$(on database)" \
  containers  "podman/docker config"                   "$(on containers)" \
  desktop     "dconf, GNOME settings"                  "$(on desktop)" \
  utilities   "herdr, misc tools and scripts"                 "$(on utilities)" \
  debian-vm   "packages, services, notes backup (headless VM)" "$(on debian-vm)" \
  3>&1 1>&2 2>&3) || { echo "Cancelled."; exit 1; }

components=$(printf '%s\n' "$sel" | paste -sd, -)
export CHEZMOI_COMPONENTS="${components:-none}"

exec chezmoi init "$@"
