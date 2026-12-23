# Shared skills

Shared plugin payloads live under `plugins/`; standalone `unslop`, Sloptrim, the `herdr-core` router and `herdr-agents` live under `skills/`. Each harness supplies its native manifests separately. Keep each package intact so relative references, agent prompts, and licenses remain available.

| Payload | Version | Skills | Used by |
| --- | --- | --- | --- |
| `plugins/agent-skills/` | 0.6.13 | 25 | Claude, Codex, Antigravity, and Hermes |
| `plugins/mattpocock-skills/` | 1.3.1 | 27 | Claude, Codex, and Antigravity |
| `plugins/ponytail/` | 5.3.2 | 6 | Claude, Codex, and Antigravity |
| `skills/unslop/` | pinned from 1.16.0 | 1 | Claude, Codex, Antigravity, Hermes, and Pi |
| `skills/sloptrim/` | 0.9.6 | 1 | Claude, Codex, Antigravity, Hermes, and Pi |
| `skills/herdr-core/` | git-2e8ebb3 | 1 | Claude, Codex, Antigravity, Hermes, and Pi |
| `skills/herdr-agents/` | 1.0.0 | 1 | Claude, Codex, Antigravity, Hermes, and Pi |

[Agent Skills](https://github.com/addyosmani/agent-skills) replaces Open Pstack. It is pinned to `aeac41d4d005999432bb7312f7ff06383a91d59d`. Its root `references/` directory is retained because per-skill copies alone lose shared checklists. Native manifests do not wire the standalone SessionStart helper. Keep the `using-agent-skills` body out of always-on instructions.

[skills.md](skills.md) lists bundled names, including harness additions. [sources.json](sources.json) records upstream commits, download hashes, retained payloads, and integrity hashes. Third-party skill bodies remain unchanged. Standalone `unslop` retains its MIT license and source provenance; no Pstack plugin or router is retained.

## Prepare the tools

Install the chosen agent CLI, Python 3.9 or later, Node.js, Git, and ripgrep. Python checks and stages this bundle. Node runs Ponytail's existing hooks. Check individual workflows for additional prerequisites.

Keep existing model choices, native permission boundaries, and hook trust. Workflow instructions do not authorize commits, external agent launches, or deployments on their own.

## Global instructions

Merge all global rules from the harness guide into the destination's instructions. Claude and Codex templates include prose and context rules, plus one rule that picks the orchestrator. The rules for running other agents from Herdr live in the [herdr-agents skill](skills/herdr-agents/SKILL.md). Preserve other user guidance. Skills use native discovery; keep obsolete Pstack routing out of the profile.

Ponytail defaults to full mode. Its task ledger and optional webhook remain destination settings; this bundle contains no user configuration or data.

## sync-worktrees MCP

`scripts/install-sync-worktrees.sh` installs [sync-worktrees](https://github.com/yordan-kanchelov/sync-worktrees) and registers its stdio MCP server, `sync-worktrees-mcp`, with Claude Code and Codex when their CLIs are installed. It uses `claude mcp add --scope user` and `codex mcp add`, and skips a harness that already has a server named `sync-worktrees`. `ansible-playbook setup.yml --tags sync-worktrees` runs it; `--check` previews the changes.

The CLI needs Node 24, so the script installs that version through fnm beside the default Node. Its launchers go in `~/.local/bin`, and the registrations point at the launcher's absolute path. Pi, Hermes, and OpenCode are not configured. Add the same command to their own MCP settings by hand.

## Sloptrim

[Sloptrim](https://github.com/seyedehsanhadi/sloptrim) is pinned at `9b3e2efe6ab64d9b60c214ad1213b2b30bbddb27` (0.9.6). The package keeps the upstream skill, Python detector, pattern reference, Claude hooks and marketplace, command wrapper, Cursor rule, and license files unchanged. Tests, recordings, images, and research tools are omitted. Source and payload hashes are in `sources.json`.

Every harness stages it at `skills/sloptrim/`. Claude registers that directory as a native marketplace. Codex, Hermes, and Pi copy it into their loose skill directories. Those loose installs use the skill and global prose rule to run the detector; they do not register Claude hooks. The detector accepts a file path:

```sh
python3 /absolute/path/to/sloptrim/scripts/detect.py README.md
```

Read `_metrics.ai_tell_score` and the flagged spans. Revise only prose that needs it, preserve facts and code, and score the saved file again. When writing docs, READMEs, or skills, pair the `unslop` skill with Sloptrim. Use `unslop` to revise prose, then score the saved files with Sloptrim before committing or sharing them. Instruction files and skills need this explicit check because the Claude save hook exempts them. Keep third-party skill bodies unchanged.

## External agents

In T3 Code, use T3's own orchestration tools. This section covers Herdr and plain terminals.

When the user requests another agent, use the requested harness and model. Inside Herdr App/core, read `hc --skill` and follow its interactive-agent workflow, including `--bg` and Codex `--no-daemon`. Outside Herdr core, or when an isolated headless result to parse is requested, prefer the harness's native headless CLI for reviews and second opinions. Keep review isolation on each headless invocation; the Codex profile's interactive approval and sandbox defaults stay unchanged.

The following headless flow was tested with Codex 0.166.0 on macOS in November 2026. Check the installed CLI help before using it on another version.

Write `prompt.md` with the question, repository, review base, scope, relevant files, and constraints. Ask for concise findings with file and line evidence and checks run. Require substantive text followed by a final line containing only `REVIEW_COMPLETE`, including when there are no findings. An empty prompt can exit 0, so exit status alone does not prove a review happened.

Run from Bash. Replace the repository and model values. Use the user's requested reasoning effort when specified. Each turn needs fresh result, log, and status files:

```sh
review_repo=/absolute/path/to/repo
review_model=MODEL
review_dir=$(mktemp -d)
review_status=0
codex exec --ignore-user-config --ignore-rules \
  -c 'approval_policy="never"' -c 'model_reasoning_effort="high"' \
  --sandbox read-only -C "$review_repo" -m "$review_model" \
  -o "$review_dir/result.md" --color never - < prompt.md \
  > "$review_dir/run.log" 2>&1 || review_status=$?
printf '%s\n' "$review_status" > "$review_dir/exit-code"
```

The isolation flags kept project config and execution rules from overriding review policy in the test. Login still worked. They do not disable instruction files. Put the review boundaries in the prompt. Ignoring config dropped reasoning effort to `none`, so set it explicitly. The read-only sandbox blocked writes by the agent; Codex still writes its own session and result files. The web tool remained available.

Read `run.log` and save its `session id:` value. Omit `--ephemeral` when follow-ups need the earlier context. Resume the exact ID from the same repository. `resume` has no `--sandbox` or `-C` option, so set the sandbox through `-c`:

```sh
review_session=SESSION_ID
review_next_prompt="$PWD/next.md"
review_status=0
(
  cd "$review_repo" || exit
  codex exec resume --ignore-user-config --ignore-rules \
    -c 'approval_policy="never"' -c 'model_reasoning_effort="high"' \
    -c 'sandbox_mode="read-only"' -m "$review_model" \
    -o "$review_dir/follow-up.md" "$review_session" - < "$review_next_prompt"
) > "$review_dir/follow-up.log" 2>&1 || review_status=$?
printf '%s\n' "$review_status" > "$review_dir/follow-up-exit-code"
```

Require exit code 0, a final `REVIEW_COMPLETE` line, and substantive text before it for every turn. Read the final response file and summarize the findings. Missing files, a missing marker, or a marker alone mean the review is incomplete. Use fresh paths again for later turns so stale results cannot pass this check.

## Herdr

This setup uses Herdr App and `herdr-core` (`hc`), not the standalone `herdr` TUI. Standalone `herdr` runs a separate server whose IDs and state do not connect to Herdr App/core.

| Target | CLI and installed guide | Caller context |
| --- | --- | --- |
| App terminals and agents | `hc`, `hc --skill` | `HC_TERMINAL_ID` and the selected core/machine |
| App window, spaces, layouts and mods | `herdr-app`, `herdr-app --skill` | App IDs from `herdr-app ls`; `HERDR_APP_HOME` selects the window |

Keep generated guides unchanged. The shared `herdr-core` skill is an unchanged upstream router, pinned in `universal/sources.json` and staged for Claude, Codex, Antigravity, Hermes, and Pi. It loads `hc --skill` and `herdr-app --skill` from the installed binaries rather than carrying copied API documentation. Verify caller identity and machine before changing panes or terminals, and keep core terminal IDs (`t7`, `machine/t7`) distinct from App pane IDs (`p12`). Pass new agents their core machine, returned IDs, and working directory.

The App's guide at `${HERDR_APP_HOME:-$HOME/.config/herdr-app}/AGENTS.md` is rewritten on startup. Read it before customizing the App. The [App bundle](../herdr-app/README.md) installs pinned mods, prefix keys, and the focus layout.

## Install the Herdr skills

From the repository root, install or refresh `skills/herdr-core/` and `skills/herdr-agents/` across every detected Claude, Codex, Pi, Hermes, OpenCode, and Antigravity (`agy`) profile:

```sh
bash scripts/install-herdr.sh
```

Or run `ansible-playbook setup.yml --tags herdr` (which also installs Herdr App and `herdr-core` when missing). The script copies both directories from `agent-setup/universal/skills/` and respects `CLAUDE_CONFIG_DIR`, `CODEX_HOME`, `PI_CODING_AGENT_DIR`, `HERMES_HOME`, `OPENCODE_CONFIG_DIR`, `XDG_CONFIG_HOME`, and the script-only `ANTIGRAVITY_CONFIG_DIR` override (`agy` itself reads `~/.gemini/config`). Herdr App/core reads agent state natively through OSC 7501 and does not require standalone TUI hook integrations. Windows uses `.\windows\install-herdr.ps1` for Claude and Codex.

Inspect planned changes without writing:

```sh
bash scripts/install-herdr.sh --check
```

The check reports drift with `changed:` lines; its exit code alone is not a drift check. After updating Herdr App or `herdr-core`, agents read the updated manuals automatically via `hc --skill` and `herdr-app --skill`.
