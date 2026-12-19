# Debian VM component

Rebuilds my always-on VM that runs Claude Code and herdr. Tick `debian-vm` together with `core`, `development` and `utilities`.

| File | What it does |
| --- | --- |
| `run_onchange_after_debian-vm.sh.tmpl` | Installs packages, Claude Code and herdr, sets up services, keeps the VM's DHCP address across reboots, and adds the hourly backup to cron. Runs on apply, and again only when it changes |
| `~/.config/systemd/user/herdr.service` | Starts the herdr server at boot |
| `~/.config/systemd/user/claude-rc.service` | Starts Claude Code Remote Control at boot |
| `~/bin/backup-notes.sh` | Copies the project's notes and `Lab-Setup/` into my private notes repo, then pulls and pushes |
| `~/bin/verify-vm.sh` | Checks the VM after a reboot |

## Folder questions

`chezmoi init` asks these once. Press Enter for the default:

| Question | Default |
| --- | --- |
| Workspace folder | `~/claude-stuff` |
| VitalDrop project folder (`Lab-Setup/` goes beside it) | `~/claude-stuff/projects/Vitaldrop` |
| Obsidian-Vault clone folder | `~/claude-stuff/Obsidian Vault` |
| What to back up (`none` for no backup) | `NOTES.md INTERVIEW_NOTES.md reports research_notes` |

To change an answer later, edit `~/.config/chezmoi/chezmoi.toml` and run `chezmoi apply`.

## On a new VM

1. Install Debian with a sudo user, then install `git`, `curl` and `whiptail`. On a distro other than Debian or Ubuntu, the setup script stops and lists what to install; install it and run `chezmoi apply` again.
2. Follow the [README setup](README.md#setup-on-a-new-machine), using `init.sh --apply`.
3. Make an SSH key and log in to GitHub. Let `gh` upload the key. `--insecure-storage` keeps the token in a file, so the cron job can read it:

   ```bash
   ssh-keygen -t ed25519
   gh auth login --git-protocol ssh --insecure-storage
   ```

4. Clone the project and the notes repo into the folders from step 2. Inside quotes, write `$HOME` instead of `~`:

   ```bash
   git clone git@github.com:<you>/VitalDrop.git <project folder>
   git clone -c credential.helper='!/usr/bin/gh auth git-credential' \
     https://github.com/<you>/Obsidian-Vault.git "<notes folder>"
   ```

5. **Copy the notes back at once**, or new notes can overwrite the backup at the next hourly run:

   ```bash
   cd "<notes folder>/Vitaldrop"
   cp -r NOTES.md INTERVIEW_NOTES.md reports research_notes <project folder>/
   cp -r ../Lab-Setup <project folder>/../
   ```

6. Run `claude` once in the workspace folder to log in and trust it, then install the plugins (step 4 of [claude-code.md](claude-code.md)).
7. Run `netbird up`, add your laptop and phone public keys to `~/.ssh/authorized_keys`, then copy back and pair any Syncthing folders.
8. Only if you connect from Ghostty and SSH complains about the terminal type, run this on the laptop: `infocmp -x xterm-ghostty | ssh <user>@<vm> -- tic -x -`
9. Reboot, then run `bash ~/bin/verify-vm.sh`. After the next full hour, check `~/.cache/backup-notes.log`.
10. Start VitalDrop: in the project folder, copy `src/main/resources/application-example.properties` to `application.properties` beside it and fill it in, then run `docker compose up -d`.

## Not in this repo

Logins, SSH keys, NetBird and Syncthing identities, and Claude's conversations and memory. Memory may hold passwords, so it is never backed up to GitHub.
