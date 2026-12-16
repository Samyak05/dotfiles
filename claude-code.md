# Claude Code settings

Part of the `development` component. `dot_claude/modify_settings.json` sets only the keys below in `~/.claude/settings.json` and leaves the rest alone, because Claude Code and herdr write to that file too.

| Key | Effect |
| --- | --- |
| `attribution` | No Claude lines in commits or pull requests |
| `env.PONYTAIL_DEFAULT_MODE` | Ponytail starts at `ultra` |
| `extraKnownMarketplaces`, `enabledPlugins` | Turns on the Ponytail and Vibe Wise plugins |
| `statusLine` | Feeds the herdr usage pane (only with `utilities`) |
| `remoteControlAtStartup`, `agentPushNotifEnabled`, `cleanupPeriodDays` | Remote control, phone notifications, 730 days of history (only with `debian-vm`; the default is 30 days) |

## Set up a new machine

1. [Install Claude Code](https://code.claude.com/docs/en/setup), run `claude` and log in.
2. Install Node.js (for Ponytail) and Python 3 (for Vibe Wise).
3. Apply the dotfiles with `development` ticked.
4. Install the plugins. The settings turn them on but don't download them:

   ```bash
   claude plugin marketplace add DietrichGebert/ponytail
   claude plugin install ponytail@ponytail
   claude plugin install vibe-wise@anthropic-plugin-directory
   claude plugin list    # both should show "enabled"
   ```

5. For the herdr usage pane, tick `utilities` too, install `jq`, and run `herdr integration install claude` (the `debian-vm` script already does this). `Ctrl+B` `U` shows or hides the pane.
6. Restart Claude Code.

## Change a setting

Edit the template, not `~/.claude/settings.json`, or the next apply undoes your change:

```bash
chezmoi edit ~/.claude/settings.json
chezmoi apply -v
```

`~/.claude/settings.json` must stay valid JSON, or Claude Code ignores all of it and `chezmoi apply` fails. If `chezmoi diff` only shows keys changing order, that is harmless.
