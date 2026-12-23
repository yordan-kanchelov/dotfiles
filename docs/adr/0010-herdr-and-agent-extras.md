# 0010. Herdr, Herdr App mods and other agent extras

Status: Accepted, 2026-11-20

## Context

Herdr replaces tmux for agent work, on Unix and on native Windows. `agent-setup/` also holds a few files that are this repository's own rather than pinned upstream payloads: the Herdr App prefix mod, the open-in-editor Claude mod and the CLIProxyAPI edge config.

## Decision

### Herdr TUI (retired)

- The standalone Herdr TUI is no longer installed or configured. Setup installs Herdr App and `herdr-core` (`hc`) through `scripts/install-herdr-app.sh`, and `scripts/install-herdr.sh` installs the `herdr-core` router skill and `herdr-agents`. `.config/herdr/config.toml` and the `herdr` Homebrew formula are gone. On Windows, `windows/profile.ps1` backs the familiar tmux shortcuts with `hc`.

### Rules for running other agents

- The rules for running other agents from Herdr live in the `herdr-agents` skill, not in the global templates. They loaded into every session, though they matter only in Herdr. T3 Code has its own orchestration tools, so the templates keep one rule that picks the orchestrator.
- `herdr-core` is a pinned upstream copy that must stay unchanged, so the rules have a skill of their own.

### Herdr App prefix mod (`agent-setup/herdr-app/local-mods/prefix/`)

- Prefix mode behaves like a tmux prefix: it shows a hint and takes the next key. There is no timeout, and no key reaches the terminal. Esc or any unmapped key cancels.
- `keys.js` maps the key after the prefix to `[command, args]` and is the only copy of that map. `keys.json` binds the prefix itself to `ctrl-space`.
- Shifted punctuation arrives as, for example, keystroke `shift-5` with `key_char` `%`. Only unmodified or Shift-only keys fall back to `key_char`, so `ctrl-x` cancels instead of matching `x`.

### open-in-editor Claude mod (`agent-setup/claude/mods/open-in-editor/`)

- Only lone-backtick code spans (`` `path` `` or `` `path:12` ``) become links. Spans with two or more backticks, fenced code and existing links (inline, reference, autolink) are left alone. They are blanked rather than removed before matching, so offsets still line up with the original text.
- Paths that were found are cached, because replies redraw on every scroll. Misses are not cached, since the file may appear later.

### CLIProxyAPI edge (`agent-setup/cliproxyapi/`)

- Caddy flushes each chunk as it arrives (`flush_interval -1`), because the API streams its replies.
- `docker-compose.port80.yml` publishes the gateway and its dashboard on `127.0.0.1:80`, routed by hostname. It needs the cliproxyapi-dashboard stack running first. The README documents the routes and the `docker compose` commands.

### Bundle plumbing (`agent-setup/.gitattributes`, `agent-setup/.gitignore`)

- `.gitattributes` keeps pinned payload bytes the same whatever the host's line-ending settings.
- `.gitignore` re-includes the required Claude payloads, which user-level agent-config ignores would otherwise hide.

## Consequences

Change prefix bindings in `keys.js` only. There is no TUI config left to keep in sync.
