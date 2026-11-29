# Set up coding agents

For adding skills or maintaining this bundle, follow [AGENTS.md](AGENTS.md).

For an agent preparing a machine, start with [universal/](universal/README.md), then follow [claude/](claude/README.md), [codex/](codex/README.md), [antigravity/](antigravity/README.md), [hermes/](hermes/README.md), or [pi/](pi/README.md). This folder contains the selected skills, their support files, native plugin manifests, and setup instructions.

1. Read the shared guide and the guide for your harness. Inspect the destination's installed plugins, instructions, settings, and CLI help before changing them.
2. Run `python3 scripts/agent-setup-bundle.py` from the repository root to verify the bundled sources.
3. Stage the plugins and standalone skills using the command in your harness guide. Staging combines shared payloads with native manifests in a new directory; it does not install anything.
4. Register the staged marketplaces, install missing plugins, and merge the harness settings into the destination profile. Preserve unrelated settings and existing permissions.
5. Install Sloptrim, standalone `unslop`, and `herdr-core` as described in the harness guide (or run `bash scripts/install-herdr.sh` for the `herdr-core` skill across installed harnesses). Verify native plugin listings and start a fresh agent session.

Use ordinary files and native plugin management. Keep credentials, account connections, transcripts, project trust, and hook-trust records on the destination. Model choices and external provider setup remain user decisions.

[cliproxyapi/](cliproxyapi/README.md) covers the CLIProxyAPI gateway and dashboard setup. It is installed independently of the staged skill bundles.

## Folder layout

```text
agent-setup/
  universal/                 Shared plugin payloads and source pins
    plugins/                 Agent Skills, Matt Pocock, and Ponytail
    skills/                  Standalone unslop, Sloptrim and Herdr core router
    sources.json             Revisions and payload integrity hashes
    skills.md                Hand-maintained index of bundled skills
  claude/                    Claude setup, manifests, hooks, and Chrome DevTools
    mods/image-view/         Pinned Image View mod payload
    mods/open-in-editor/     Local Open in Editor mod, served by the dotfiles-mods marketplace
    README.md                Setup steps
    CLAUDE.md                Global instructions template
    inventory.json           Sanitized machine inventory
    inventory.md             Machine reference
  codex/                     Codex setup, manifests, and Matt extras
    README.md                Setup steps
    AGENTS.md                Global instructions template
    config.toml              Settings to merge
    inventory.json           Sanitized machine inventory
    inventory.md             Machine reference
  antigravity/               Antigravity CLI (agy) setup and native plugin manifests
  hermes/                    Hermes plugin setup and manifest adaptation
  pi/                        Pi extension inventory and prose-skill setup
  herdr/                     Legacy Herdr TUI config pointer (retired)
  herdr-app/                 Herdr App setup and pinned mods (float-space, t3-inbox, open-vscode, git-graph)
  cliproxyapi/               CLIProxyAPI gateway and dashboard setup
scripts/
  agent-setup-bundle.py       Verify sources or stage marketplaces
  test-agent-setup-bundle.py  Bundle and staging checks
```

Blender and Unreal are excluded from this setup. The shared `herdr-core` router skill loads the current `hc --skill` and `herdr-app --skill` manuals from the installed Herdr App/core binaries. Account-managed plugins, synced skills, and Codex system skills remain managed by their hosts.

## Maintain this bundle

Source revisions, download hashes, and selected payload hashes are in each folder's `sources.json`. Third-party skill bodies are kept unchanged. After updating a source or a machine inventory, update its manifest and the affected setup prose, then run:

```sh
python3 scripts/agent-setup-bundle.py
python3 scripts/test-agent-setup-bundle.py
```

The default command checks source hashes without writes. Update `universal/skills.md`, the inventories, and the overview table below by hand. `--stage` assembles ordinary plugin directories without running their code or changing a profile.

## Machine inventory

The inventories record this Mac on 2026-10-27, including installed components outside the selected bundle. They are reference data, not settings to import.

| Harness | CLI | Installed / enabled / disabled plugins | Skill files | Enabled plugin candidates |
| --- | --- | --- | --- | --- |
| Claude Code | 2.1.311 | 5 / 4 / 1 | 114 | 65 |
| Codex | 0.164.0 | 4 / 4 / 0 | 126 | 67 |
