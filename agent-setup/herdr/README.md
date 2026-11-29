# Herdr TUI (Legacy / Retired)

> **Retired:** Dotfiles setup now installs **Herdr App** and **`herdr-core` (`hc`)**, not standalone `herdr` TUI. See [../herdr-app/README.md](../herdr-app/README.md) and [../universal/README.md#herdr](../universal/README.md#herdr).

This file remains only as reference for the older `.config/herdr/config.toml` keybindings mirrored by `agent-setup/herdr-app/local-mods/prefix/`.

## Keys

The prefix is `ctrl+space`, the same as tmux in [`tmux/.tmux.conf`](../../tmux/.tmux.conf). The bindings follow tmux habits, with a tab standing in for a tmux window and a workspace for a session.

| After prefix | Action |
| --- | --- |
| `p` | Toggle sidebar |
| `b` | Previous tab |
| `,` | Rename tab |
| `&` | Close tab |
| `v` or `%` | Split vertically |
| `-` or `"` | Split horizontally |
| `$` | Rename workspace |
| `d` | Detach |
| `;` | Last pane |
| `(` / `)` | Previous / next workspace |
| `s` | Go to |
| `shift+s` | Settings |

Every other key keeps the Herdr default. Edit the TOML, not this table, when a binding changes.
