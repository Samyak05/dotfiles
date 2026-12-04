#!/usr/bin/env bash
set -euo pipefail

sel=$(whiptail --title "chezmoi components" \
  --checklist "Space = toggle, Enter = confirm" 18 64 8 \
  terminal    "starship, ghostty, fastfetch" ON \
  ssh         "~/.ssh/config"                ON \
  editors     "vim, nvim, VS Code"           ON \
  development "maven, gh"                    ON \
  database    "psql"                         OFF \
  containers  "podman/docker config"         OFF \
  desktop     "dconf"                        OFF \
  utilities   "misc tools"                   ON \
  3>&1 1>&2 2>&3) || exit 1

sel=$(echo "$sel" | tr -d '"' | tr ' ' ',')
exec chezmoi init --apply --prompt --promptString "components_input=${sel:-none}" "$@"
