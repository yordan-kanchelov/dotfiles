---
name: herdr-agents
description: Rules for running other agents and reviews (Codex, Pi or another agent CLI) from Herdr. Use together with the herdr-core skill, when this agent runs inside Herdr or the user asks for Herdr. Not for T3 Code, which has its own orchestration tools.
---

# Run other agents from Herdr

These rules apply only in Herdr. In T3 Code, use T3's own tools unless the user asks for Herdr.

**Use Herdr App and herdr-core.** Use the `herdr-core` skill for Herdr work. `herdr-core` (`hc`, manual `hc --skill`) runs persistent terminals and agents and identifies callers with `HC_TERMINAL_ID`. Herdr App (`herdr-app`, manual `herdr-app --skill`) manages spaces, tabs, splits, layouts, and mods. Do not use standalone `herdr` TUI commands; they talk to a separate server. Verify caller identity and machine before changing panes or terminals, and keep IDs scoped to their core and machine. Core terminal IDs (`t7`, `machine/t7`) are not App pane IDs (`p12`).

**Orchestrate external agents.** Requests such as "ask Codex" or "discuss this with Pi" authorize launching that agent. Use the requested model and harness. Inside Herdr App/core, follow `hc --skill`: launch interactive agents with `--bg` and run Codex with `--no-daemon`. Outside Herdr core, or when an isolated headless result to parse is requested, prefer the harness's native headless CLI. For headless runs, send the prompt on stdin and save the final response and exit status in fresh files. Check for exit code 0 and substantive text ending with the requested marker, such as `REVIEW_COMPLETE`, before accepting a headless result. Read the result and report the findings here. If the requested agent is unavailable, explain the blocker.

**Isolate Codex reviews.** On both `codex exec` and `codex exec resume`, pass `--ignore-user-config --ignore-rules -c 'approval_policy="never"' -c 'model_reasoning_effort="high"'`. Honor any requested reasoning effort instead. Use `--sandbox read-only -C <repo> -o <result> --color never - < <prompt>` for the first turn. Keep the session ID and omit `--ephemeral` for follow-ups. Resume that exact ID from the same directory with `-c 'sandbox_mode="read-only"' -o <new-result> <session-id> - < <next-prompt>`. Resume has no `--sandbox` or `-C` flag. Pass the requested model explicitly with `-m`.

**Start reviews fresh.** Run each external review in a new session and a new core terminal. Never reuse a terminal or session that holds context from earlier work. Reuse one only to continue the same topic, such as discussing its findings.

**Keep Herdr context.** Identify targets by returned IDs or known agent identities. Labels and focus can change. Pass new agents their core machine, returned IDs, and working directory. Reuse context within the same core and machine. Follow `hc --skill` and `herdr-app --skill` for commands, caller resolution, and lifecycle handling. If caller identity remains unclear, ask before changing terminals or panes.
