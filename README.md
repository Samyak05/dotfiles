# dotfiles

My configs, managed with [chezmoi](https://www.chezmoi.io/). They work on any Linux distro (used on openSUSE and Debian). Setup asks which **components** you want, so a headless VM doesn't get desktop settings.

- **Rebuilding the VM?** Follow [debian-vm.md](debian-vm.md).
- **New PC too?** Start with `Lab-Setup/REBUILD.md` in my private Obsidian-Vault repo.

## Components

| Component | What it covers |
| --- | --- |
| `core` | `.bashrc`, `.profile`, `.inputrc` |
| `terminal` | starship, ghostty, fastfetch |
| `ssh` | `~/.ssh/config` (never keys) |
| `editors` | vim, nvim, VS Code settings |
| `development` | git, maven, gh, Claude Code ([claude-code.md](claude-code.md)) |
| `database` | `.psqlrc` |
| `containers` | podman/docker config |
| `desktop` | dconf / GNOME settings |
| `utilities` | herdr and its Claude usage pane |
| `debian-vm` | packages, services and notes backup for my VM ([debian-vm.md](debian-vm.md)) |

## Setup on a new machine

1. Install `git`, `curl` and, for the menu, whiptail (package `whiptail` on Debian/Ubuntu, `newt` on openSUSE/Fedora, `libnewt` on Arch).
2. Install chezmoi, clone this repo and pick your components. Nothing in `~` changes yet:

   ```bash
   sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
   export PATH="$HOME/.local/bin:$PATH"
   git clone <repo-url> ~/.local/share/chezmoi
   bash ~/.local/share/chezmoi/init.sh
   ```

3. Check, then apply:

   ```bash
   chezmoi diff
   chezmoi apply -v
   ```

`init.sh --apply` does both steps at once. Without whiptail, run `chezmoi init` and toggle components by number.

chezmoi copies configs; only `debian-vm` also installs programs. For `terminal`, install fastfetch, [starship](https://starship.rs/#quick-install), [ghostty](https://ghostty.org/docs/install/binary) and the font yourself:

```bash
mkdir -p ~/.local/share/fonts/Iosevka
curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Iosevka.tar.xz | tar -xJ -C ~/.local/share/fonts/Iosevka
fc-cache -f
```

## Day to day

```bash
chezmoi edit ~/.some/file    # change a tracked file
chezmoi add ~/.some/file     # track a new file
chezmoi diff                 # preview
chezmoi apply                # write to ~
chezmoi cd                   # open the repo, then git add, commit, push
```

- **After adding a file**, put its path in the matching block of `.chezmoiignore.tmpl`, or it is installed on every machine.
- **To change components**, run `init.sh` again, then `chezmoi apply`. Files from a component you turned off stay in `~` until you delete them.

## Rules

This repo is public. Never commit:

- SSH keys, tokens or `~/.config/gh/hosts.yml`
- Claude Code's login (`~/.claude/.credentials.json`), conversations (`~/.claude/projects/`) or `~/.claude.json`
