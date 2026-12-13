# Debian VM component

Rebuilds my headless, always-on Debian VM that runs Claude Code and herdr. Tick `debian-vm` together with `core`, `development` and `utilities`.

## What it does

| File | What it does |
| --- | --- |
| `run_onchange_after_debian-vm.sh.tmpl` | Installs packages (with the GitHub CLI and NetBird apt repos), Claude Code, herdr and herdr's Claude hook; adds the `docker` group; enables linger and services; masks sleep; adds the hourly backup cron line |
| `~/.config/systemd/user/herdr.service` | herdr server, started at boot |
| `~/.config/systemd/user/claude-rc.service` | Claude Code Remote Control in `~/claude-stuff` |
| `~/bin/backup-notes.sh` | Copies project notes, reports and Claude's memory into my private notes repo and pushes |
| `~/claude-stuff/random/verify.sh` | Checks the VM after a reboot |

It also adds to Claude Code's settings (needs `development`): remote control at startup, phone push notifications, and 730 days of conversation history.

The Claude usage side pane (`Ctrl+B` `U` in herdr) comes with `development` and `utilities`, see [claude-code.md](claude-code.md).

chezmoi runs the script on apply, and again only when the script changes. It asks for your sudo password.

## On a new VM

1. Install Debian 13 with your user allowed to use sudo, then `sudo apt install git curl whiptail`.
2. Set up chezmoi and this repo ([README](README.md#setup-on-a-new-machine)), then run `bash ~/.local/share/chezmoi/init.sh --apply`.
3. Create an SSH key and log in to GitHub. Let `gh` upload the key when it asks. `--insecure-storage` keeps the token in `~/.config/gh/hosts.yml` instead of a keyring, so the hourly cron job can read it:

   ```bash
   ssh-keygen -t ed25519
   gh auth login --git-protocol ssh --insecure-storage
   ```

4. Clone the project and the notes repo into these exact folders, because the backup script uses them. The notes repo keeps its own `gh` credential helper, so `~/.gitconfig` (managed by chezmoi) is not touched.

   ```bash
   git clone git@github.com:<you>/VitalDrop.git ~/claude-stuff/projects
   git clone -c credential.helper='!/usr/bin/gh auth git-credential' \
     https://github.com/<you>/Project-Notes.git ~/claude-stuff/project-notes
   ```

5. **Copy the notes, reports and Claude's memory back before you start Claude.** Otherwise new files can overwrite the backup at the next hourly run. Memory is filed by folder path, so keep the same user name and folders.

   ```bash
   cd ~/claude-stuff/project-notes/Vitaldrop
   cp -r NOTES.md INTERVIEW_NOTES.md reports research_notes ~/claude-stuff/projects/
   mkdir -p ~/.claude/projects && cp -r ../Claude-Memory/. ~/.claude/projects/
   ```

6. Run `claude` once in `~/claude-stuff` to log in and trust the folder, then install the plugins (step 4 of [claude-code.md](claude-code.md)).
7. Run `netbird up`, pair Syncthing, and add your laptop and phone public keys to `~/.ssh/authorized_keys`.
8. Optional: install Ghostty (a downloaded `.deb`) if SSH from Ghostty complains about the terminal type.
9. Reboot (the `docker` group needs it), then run `bash ~/claude-stuff/random/verify.sh`. After the next full hour, check `~/.cache/backup-notes.log`.

## Not in this repo, on purpose

Logins, SSH keys, NetBird and Syncthing identities and Claude conversations. Project notes and Claude's memory are kept in the private notes repo. Machine addresses are in my private setup guide.
