# dotfiles

Personal configs managed with [chezmoi](https://www.chezmoi.io/). Built to make setting up a new machine quick, on any Linux distro (used on openSUSE and Debian so far).

On every `chezmoi init` you pick which **components** to install on that machine, so a headless VM doesn't get desktop settings and so on.

**Rebuilding the VM? Follow [debian-vm.md](debian-vm.md) from top to bottom.**

New PC as well? Start with `Lab-Setup/REBUILD.md` in my private Project-Notes repo: it sets up the PC and creates the VM, then sends you here.

## Components

| Component     | What it controls                                  |
| ------------- | ------------------------------------------------- |
| `core`        | `.bashrc`, `.profile`, `.inputrc`                 |
| `terminal`    | starship, ghostty, fastfetch                      |
| `ssh`         | `~/.ssh/config` (never keys)                      |
| `editors`     | `.vimrc`, nvim, VS Code `settings.json`           |
| `development` | `.gitconfig`, maven `settings.xml`, gh config, Claude Code settings ([claude-code.md](claude-code.md)) |
| `database`    | `.psqlrc`                                         |
| `containers`  | podman/docker config                              |
| `desktop`     | dconf / GNOME settings                            |
| `utilities`   | herdr and its Claude usage side pane (with `development`), misc tools |
| `debian-vm`   | Packages, services and notes backup for my headless VM ([debian-vm.md](debian-vm.md)) |

## Repo layout

| File                  | Purpose                                                              |
| --------------------- | -------------------------------------------------------------------- |
| `.chezmoi.toml.tmpl`  | Generates chezmoi's config at init time and stores the selected components |
| `.chezmoiignore.tmpl` | Skips the files of every component that was not selected             |
| `init.sh`             | Whiptail checklist (space to toggle) that feeds the selection to chezmoi |
| `dot_*`, `private_*`  | The managed files themselves (chezmoi naming: `dot_` = `.`, `private_` = restricted permissions) |
| `claude-code.md`      | What the Claude Code settings do and how to set up Claude Code on a new machine |
| `run_onchange_*`      | Install script chezmoi runs on apply (only with `debian-vm`) |
| `debian-vm.md`        | What the `debian-vm` component does and how to rebuild the VM        |

`init.sh`, `claude-code.md`, `debian-vm.md` and this README are ignored by `.chezmoiignore.tmpl`, so they are not copied into `~`.

## Setup on a new machine

### Install these first

chezmoi copies configs but doesn't install programs (only the `debian-vm` component does). Without these the configs still load, but you get the plain prompt and broken icons:

| Program | Why | openSUSE | Fedora | Debian / Ubuntu | Arch |
| --- | --- | --- | --- | --- | --- |
| git, curl | clone the repo, install chezmoi | `git curl` | `git curl` | `git curl` | `git curl` |
| whiptail | `init.sh` menu (optional) | `newt` | `newt` | `whiptail` | `libnewt` |
| starship | the prompt | `starship` | [installer](https://starship.rs/#quick-install) | [installer](https://starship.rs/#quick-install) | `starship` |
| ghostty | terminal (Starship only runs in it) | `ghostty` | [install guide](https://ghostty.org/docs/install/binary) | [install guide](https://ghostty.org/docs/install/binary) | `ghostty` |
| fastfetch | system info | `fastfetch` | `fastfetch` | `fastfetch` | `fastfetch` |
| Iosevka Nerd Font | font Ghostty and Starship use | font, below | font, below | font, below | `ttf-iosevka-nerd` |

The starship installer works on any distro: `curl -sS https://starship.rs/install.sh | sh`. Install the font by hand where no package exists:

```bash
mkdir -p ~/.local/share/fonts/Iosevka
curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Iosevka.tar.xz | tar -xJ -C ~/.local/share/fonts/Iosevka
fc-cache -f
```

### Install the configs

Install chezmoi, clone the repo into its source directory, then run the init script:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

git clone <repo-url> ~/.local/share/chezmoi
bash ~/.local/share/chezmoi/init.sh
```

Tick the components you want and confirm. This only writes the chezmoi config; nothing is changed in `~` yet. Review first, then apply:

```bash
chezmoi managed      # files that will be managed
chezmoi ignored      # files skipped because their component is off
chezmoi diff         # preview the changes
chezmoi apply -v
```

To pick and apply in one go: `bash init.sh --apply`. Extra arguments are passed straight to `chezmoi init`.

`init.sh` needs `whiptail` (package `whiptail` on Debian/Ubuntu, `newt` on Fedora/openSUSE, `libnewt` on Arch). `jq` is optional and is used to pre-tick your previous selection.

Using Claude Code on this machine? Tick `development`, then follow [claude-code.md](claude-code.md) to install its plugins.

### Without whiptail

Plain `chezmoi init` falls back to a text menu: type numbers to toggle (e.g. `2,5`), `all`, `none`, or press Enter to confirm. The list is reprinted after each change, so a mistake is easy to undo.

## Changing the selection later

```bash
bash init.sh        # or: chezmoi init
chezmoi apply -v
```

Components that were deselected are ignored from then on. Files already written to `~` are not deleted automatically; remove them by hand or with `chezmoi forget` and `rm` as needed.

## Day-to-day

```bash
chezmoi add ~/.some/file     # start tracking a file
chezmoi edit ~/.some/file    # edit the source version
chezmoi diff                 # what would change
chezmoi apply                # write changes to ~
chezmoi cd                   # jump into the source directory (then git add/commit/push)
```

New files belong to a component: after adding one, add its path to the matching block in `.chezmoiignore.tmpl`, otherwise it is installed everywhere.

## Notes

- Never commit SSH keys, tokens or anything under `~/.config/gh/hosts.yml`.
- Never commit Claude Code's login (`~/.claude/.credentials.json`), conversations (`~/.claude/projects/`) or `~/.claude.json`. This repo is public.
- dconf stores its settings in a binary database; track a text dump (`dconf dump /`) instead of `~/.config/dconf`.
- Prefer checks that work on any distro: `.bashrc` looks for commands at run time (`zypper`, `apt-get`, `dnf`, `pacman`, `virsh`), and the scripts pick whichever service name exists (`ssh` or `sshd`, `cron` or `crond`). Use `{{ .chezmoi.osRelease.id }}` in a template only for a true one-distro quirk, like openSUSE's `/etc/profile` line in `.profile`.
