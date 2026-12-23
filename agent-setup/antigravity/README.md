# Set up Antigravity CLI (`agy`)

Read the [shared setup](../universal/README.md) first. Antigravity natively discovers global customizations under `~/.gemini/config` (`agy` ignores `ANTIGRAVITY_CONFIG_DIR`; that variable is only a script-level override for `scripts/install-herdr.sh`):

- Plugins: `~/.gemini/config/plugins/<name>/` (managed with `agy plugin install` / `agy plugin list`)
- Standalone skills: `~/.gemini/config/skills/<name>/SKILL.md`
- Global rules: `~/.gemini/config/AGENTS.md`

This folder supplies native `plugin.json` manifests for the shared `agent-skills` (25 skills, 4 subagents), `mattpocock-skills` (27 skills), and `ponytail` (6 skills) payloads. Native Antigravity plugins only run `hooks.json` placed at the plugin root, so Ponytail's Claude/Codex hooks under `hooks/` (automatic startup and prompt tracking) are not active in Antigravity — only its 6 skills are loaded. Keep Antigravity's native `chrome-devtools-plugin` from the Antigravity Marketplace instead of duplicating Claude's `chrome-devtools-mcp`.

## Stage and install plugins

Run from the repository root into a new staging directory:

```sh
agy_stage="$HOME/.local/share/agent-setup/antigravity"
python3 scripts/agent-setup-bundle.py --stage antigravity --output "$agy_stage"
```

The command refuses an existing output directory. It writes `plugins/agent-skills/`, `plugins/mattpocock-skills/`, `plugins/ponytail/`, and standalone `skills/unslop/`, `skills/sloptrim/`, `skills/herdr-core/`, and `skills/herdr-agents/`.

Validate and install each plugin with `agy`:

```sh
for plugin in agent-skills mattpocock-skills ponytail; do
  agy plugin validate "$agy_stage/plugins/$plugin"
  agy plugin install "$agy_stage/plugins/$plugin"
done
```

Preserve existing plugins (such as `chrome-devtools-plugin`), `mcp_config.json`, `config.json`, and `~/.gemini/antigravity-cli/settings.json`.

## Global rules

Back up `~/.gemini/config/AGENTS.md` if present, then merge all rules from [Codex's AGENTS.md](../codex/AGENTS.md) into `~/.gemini/config/AGENTS.md`. Preserve unrelated local guidance.

## Standalone skills and Herdr App/core

Copy `skills/unslop/`, `skills/sloptrim/`, `skills/herdr-core/`, and `skills/herdr-agents/` from `$agy_stage/skills/` into `~/.gemini/config/skills/` as ordinary directories. Keep each skill's license, scripts, and references intact. Sloptrim runs as a loose skill with direct detector calls (`python3 "$HOME/.gemini/config/skills/sloptrim/scripts/detect.py" README.md`); Claude hooks are not registered.

You can also refresh both Herdr skills from the repository root with:

```sh
bash scripts/install-herdr.sh agy
```

## Verify

Run `agy plugin list` and confirm `agent-skills` (25 skills, 4 agents), `mattpocock-skills` (27 skills), `ponytail` (6 skills), and any existing plugins (such as `chrome-devtools-plugin`) are enabled. Confirm `~/.gemini/config/skills/{unslop,sloptrim,herdr-core,herdr-agents}/SKILL.md` and `~/.gemini/config/AGENTS.md` exist. Start a fresh `agy` session to verify discovery.
