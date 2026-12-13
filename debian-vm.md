# Debian VM component

Rebuilds my headless, always-on VM (Debian today) that runs Claude Code and herdr. Tick `debian-vm` together with `core`, `development` and `utilities`.

## What it does

| File | What it does |
| --- | --- |
| `run_onchange_after_debian-vm.sh.tmpl` | Installs packages (on Debian and Ubuntu, with the GitHub CLI and NetBird apt repos; elsewhere it lists what to install), Claude Code, herdr and herdr's Claude hook; adds the `docker` group; enables linger, services and the serial console login (for `virsh console` on the host); masks sleep; adds the hourly backup cron line |
| `~/.config/systemd/user/herdr.service` | herdr server, started at boot |
| `~/.config/systemd/user/claude-rc.service` | Claude Code Remote Control in your workspace folder |
| `~/bin/backup-notes.sh` | Copies the project's notes and reports into my private notes repo and pushes |
| `~/bin/verify-vm.sh` | Checks the VM after a reboot |

It also adds to Claude Code's settings (needs `development`): remote control at startup, phone push notifications, and 730 days of conversation history.

The Claude usage side pane (`Ctrl+B` `U` in herdr) comes with `development` and `utilities`, see [claude-code.md](claude-code.md).

chezmoi runs the script on apply, and again only when the script changes. It asks for your sudo password.

## Your folders

When `debian-vm` is ticked, `chezmoi init` asks for three folders and what to back up. Press Enter to keep a default:

| Question | Default | Used by |
| --- | --- | --- |
| Workspace folder | `~/claude-stuff` | `claude-rc` starts its sessions here |
| VitalDrop project folder | `~/claude-stuff/projects` | `backup-notes.sh` copies the notes and reports from here |
| Project-Notes clone folder | `~/claude-stuff/project-notes` | `backup-notes.sh` copies into this repo and pushes it |
| What to back up | `NOTES.md INTERVIEW_NOTES.md reports research_notes` | `backup-notes.sh` |

For the last one, list only what you want, separated by spaces (no spaces inside a name). Names are relative to the project folder; full paths work for anything else. Everything lands in `Vitaldrop/` in the notes repo, so don't list two things with the same name. Answer `none` for no backup: then skip cloning the notes repo in step 4, and skip step 5.

It asks only once. To see your answers: `chezmoi data | grep -E '"(workspace|project|notes_repo|backup_items)"'`. To change one, edit it in `~/.config/chezmoi/chezmoi.toml`, then run `chezmoi apply`.

`~/bin`, `~/.config` and `~/.claude` don't move. Everything else can live wherever you like.

## On a new VM

1. Install Linux with a user that can use sudo, then install `git`, `curl` and `whiptail` (package `newt` on Fedora/openSUSE, `libnewt` on Arch). On Debian or Ubuntu the script installs everything else; on another distro it stops with a list of what to install, and you run `chezmoi apply` again.
2. Set up chezmoi and this repo ([README](README.md#setup-on-a-new-machine)), then run `bash ~/.local/share/chezmoi/init.sh --apply` and answer the folder questions. If this repo is private by then, first run `ssh-keygen -t ed25519`, add the `.pub` file on github.com, and clone with the `git@github.com:` address.
3. Log in to GitHub (run `ssh-keygen -t ed25519` first if step 2 didn't). Let `gh` upload the key when it asks. `--insecure-storage` keeps the token in `~/.config/gh/hosts.yml` instead of a keyring, so the hourly cron job can read it:

   ```bash
   gh auth login --git-protocol ssh --insecure-storage
   ```

4. Clone the project and the notes repo into the folders you gave in step 2. The notes repo keeps its own `gh` credential helper, so `~/.gitconfig` (managed by chezmoi) is not touched.

   ```bash
   git clone git@github.com:<you>/VitalDrop.git <project folder>
   git clone -c credential.helper='!/usr/bin/gh auth git-credential' \
     https://github.com/<you>/Project-Notes.git <notes folder>
   ```

   Clone your other repos anywhere: nothing depends on where they are.

5. **Copy the notes and reports back at once.** Otherwise new notes can overwrite the backup at the next hourly run.

   ```bash
   cd <notes folder>/Vitaldrop
   cp -r NOTES.md INTERVIEW_NOTES.md reports research_notes <project folder>/
   ```

6. Run `claude` once in the workspace folder to log in and trust it, then install the plugins (step 4 of [claude-code.md](claude-code.md)).
7. Run `netbird up` and add your laptop and phone public keys to `~/.ssh/authorized_keys`. Copy any Syncthing folders back from the other machine, then pair Syncthing.
8. If SSH from Ghostty complains about the terminal type, copy Ghostty's terminal description from the laptop: `infocmp -x xterm-ghostty | ssh <user>@<vm> -- tic -x -`. The VM doesn't need the Ghostty app itself.
9. Reboot (the `docker` group needs it), then run `bash ~/bin/verify-vm.sh`. After the next full hour, check `~/.cache/backup-notes.log`.
10. Start VitalDrop: in the project folder, copy `src/main/resources/application-example.properties` to `application.properties` beside it (git-ignored; the database user is in `compose.yml`), then `docker compose up -d`.

## Not in this repo, on purpose

Logins, SSH keys, NetBird and Syncthing identities, and Claude's conversations and memory. Memory is never backed up to GitHub, because it may hold passwords. Project notes are in the private notes repo, and machine addresses and the Syncthing layout are in `Lab-Setup/SETUP.md` there.
