# Set up Claude Code

Read the [shared setup](../universal/README.md) first. This folder adds Claude manifests and command wrappers for the shared plugins, plus the pinned Chrome DevTools plugin and the [Image View](mods/image-view/) mod. [inventory.md](inventory.md) records the current Mac; [sources.json](sources.json) records the Chrome DevTools and Image View payloads.

## Stage and install plugins

Run from the repository root. Choose a new, stable staging directory because native marketplace registrations refer to it:

```sh
claude_catalogs="$HOME/.local/share/agent-setup/claude"
python3 scripts/agent-setup-bundle.py --stage claude --output "$claude_catalogs"
```

The command refuses an existing output directory. It assembles three plugin marketplaces and standalone skill packages with ordinary copies of the payloads and Claude manifests. It does not run hooks or install packages.

On a new profile, register and install them:

```sh
claude plugin marketplace add "$claude_catalogs/addy-agent-skills" --scope user
claude plugin marketplace add "$claude_catalogs/reviewed-agent-pins" --scope user
claude plugin marketplace add "$claude_catalogs/ponytail" --scope user
claude plugin install agent-skills@addy-agent-skills --scope user
claude plugin install mattpocock-skills@reviewed-agent-pins --scope user
claude plugin install chrome-devtools-mcp@reviewed-agent-pins --scope user
claude plugin install image-view@reviewed-agent-pins --scope user
claude plugin install ponytail@ponytail --scope user
```

On an existing profile, keep matching installs and inspect differences before replacing a marketplace. Remove the old Pstack plugin and its Pstack-only marketplace when replacing it. Keep unrelated marketplace entries. The Chrome DevTools manifest declares `npx chrome-devtools-mcp@1.12.0`; it needs Node, npm, Chrome, and package access. Image View is a mod that shows pasted images as thumbnails above the prompt; run `/reload-plugins` after installing it. It makes no network requests and converts non-PNG pastes with macOS `sips`.

## Open in Editor mod

[mods/open-in-editor/](mods/open-in-editor/) is written in this repo. It has no upstream pin, so `sources.json` and staging leave it out. The `dotfiles-mods` marketplace in [mods/](mods/.claude-plugin/marketplace.json) serves it from the checkout. Run from the repository root:

```sh
claude plugin marketplace add "$PWD/agent-setup/claude/mods" --scope user
claude plugin install open-in-editor@dotfiles-mods --scope user
```

The mod links inline code paths that name an existing file. A click runs `code <git root> -g <file[:line]>`, so VS Code's `code` command must be on `PATH`. Run `/reload-plugins` after installing, and keep the checkout in place. On macOS, `setup.yml` also makes VS Code the default app for the same file types.

## Profile instructions

Resolve the profile with `claude_config_home="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"`. Merge all rules from the [CLAUDE.md](CLAUDE.md) template into `$claude_config_home/CLAUDE.md`. Remove earlier skill routing from that file and delete `$claude_config_home/engineering-defaults.md` if present.

Keep the destination's model and permission settings. Agent Skills adds native commands and skills, with no wired startup hook. Review Ponytail's existing hooks and task-board module through native trust prompts. Keep the meta-skill body out of always-on context.

## Install standalone unslop

Copy `universal/skills/unslop/` (also staged at `skills/unslop/`) into `$claude_config_home/skills/unslop/` using ordinary files. Keep its license and provenance beside SKILL.md. It is a loose skill, so no plugin registration or startup hook is needed.

## Install Sloptrim

The staged Sloptrim package includes its upstream marketplace and Claude hooks. Register the stable staged path, then install:

```sh
claude plugin marketplace add "$claude_catalogs/skills/sloptrim" --scope user
claude plugin install sloptrim@sloptrim --scope user
```

If `sloptrim` is already registered from upstream, keep that registration when its installed revision matches the pin in the [shared guide](../universal/README.md#sloptrim). For an upstream install on a machine without the bundle, use `claude plugin marketplace add seyedehsanhadi/sloptrim` and the same install command; that follows upstream updates.

If `/sloptrim` is absent from the command menu, copy the upstream wrapper from `skills/sloptrim/install/sloptrim-command.md` to `$claude_config_home/commands/sloptrim.md`, creating the parent directory. Preserve any existing custom command. Restart Claude, run `/sloptrim doctor`, then save a prose file and check `/sloptrim show`. The doctor checks local dependencies; the saved-file check confirms hook delivery. Use the detector directly for docs and skills as described in the shared guide.

## Add Herdr App/core

With Herdr App and `herdr-core` (`hc`) installed, install the `herdr-core` and `herdr-agents` skills from the repository root:

```sh
bash scripts/install-herdr.sh claude
```

Or copy staged `skills/herdr-core/` to `$claude_config_home/skills/herdr-core/` using ordinary files, backing up any existing directory first. Do the same for `skills/herdr-agents/`, which holds the rules for running other agents from Herdr. Herdr App/core reads agent state natively through OSC 7501 and does not require standalone TUI hooks. See the [shared Herdr guide](../universal/README.md#herdr) and [App setup](../herdr-app/README.md).

## Verify

Run `claude plugin list --json` and compare versions, namespaces, and user-enabled state with the staged selection. Start a fresh Claude session and confirm that shared defaults and plugin skills are available. Runtime hook execution, Chrome connectivity, and external providers need separate checks in their intended environment.
