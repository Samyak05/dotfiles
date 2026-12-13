# Claude Code settings

`dot_claude/modify_settings.json` keeps my Claude Code preferences the same on every machine. It is part of the `development` component.

## What it sets

| Key in `~/.claude/settings.json` | Effect |
| --- | --- |
| `attribution` | No Claude co-author line in commits, no "Generated with Claude Code" line in pull requests |
| `env.PONYTAIL_DEFAULT_MODE` | Ponytail starts every session at `ultra` |
| `extraKnownMarketplaces.ponytail` | Where Ponytail comes from (`DietrichGebert/ponytail` on GitHub) |
| `enabledPlugins` | Turns on Ponytail and Vibe Wise |
| `statusLine` | Only with `utilities`: feeds the herdr usage side pane |

With [`debian-vm`](debian-vm.md) ticked it also sets `remoteControlAtStartup`, `agentPushNotifEnabled` and `cleanupPeriodDays` (730).

It is a chezmoi *modify template*: it changes only these keys and keeps everything else in the file, because other tools write to it too: Claude Code (model, theme) and herdr (its hook). Without `debian-vm` it does not set `cleanupPeriodDays`, so conversations are deleted after Claude Code's default of 30 days.

## Set up a new machine

1. Install Claude Code ([setup guide](https://code.claude.com/docs/en/setup)), then run `claude` and log in.
2. Install what the plugins run on: Node.js for Ponytail and Python 3 for Vibe Wise (for example `sudo apt install nodejs python3`; package names vary by distro).
3. Apply the dotfiles with `development` ticked (see the README). Afterwards `chezmoi diff` prints nothing when the settings are in place.
4. Download the plugins. The settings turn them on but don't install them:

   ```bash
   claude plugin marketplace add DietrichGebert/ponytail   # fine if it says it is already there
   claude plugin install ponytail@ponytail
   claude plugin install vibe-wise@anthropic-plugin-directory
   claude plugin list                                       # both should show "enabled"
   ```

5. If you use herdr, tick `utilities` too: chezmoi installs the usage side pane in `~/.claude/herdr-sidepane` and sets the status line that feeds it (the pane needs `jq`). Then add herdr's session hook with `herdr integration install claude` (the `debian-vm` script already does). Inside herdr, `Ctrl+B` `U` shows or hides the pane: context, session cost, cache hit rate, and 5-hour and 7-day limits.
6. Restart Claude Code. Run `/vibe-wise:learn` once in each project where you want Vibe Wise's guided mode.

To keep conversations longer on one machine, add `"cleanupPeriodDays": 730` (two years) to that machine's `~/.claude/settings.json`. chezmoi leaves this key alone.

## Change a setting

Change it in the template, not in `~/.claude/settings.json`, or the next `chezmoi apply` puts the template's value back:

```bash
chezmoi edit ~/.claude/settings.json   # opens the template
chezmoi apply -v
chezmoi cd                             # then git add, commit and push
```

## Good to know

- `~/.claude/settings.json` must stay valid JSON. If it isn't, Claude Code ignores the whole file and `chezmoi apply` stops with an error.
- chezmoi writes the keys in alphabetical order, so `chezmoi diff` can show keys moving after Claude Code or another tool saves the file. That is harmless.
- This repo is public: never add `~/.claude/.credentials.json` (login), `~/.claude/projects/` (conversations and memory) or `~/.claude.json`.
