# Bundled skills

Maintained by hand from the payloads and source manifests. Update it when a skill is added, removed, or re-pinned. Manual-only labels describe metadata; shared guidance can impose further limits.

The Herdr App/core router skill (`herdr-core`) is bundled below; it loads `hc --skill` and `herdr-app --skill` from the installed binaries. Blender, Unreal, account-managed plugins, and system skills are not bundled.

## agent-skills (25)

Version 0.6.13. Used by claude, codex, antigravity, hermes.

- `api-and-interface-design`
- `browser-testing-with-devtools`
- `ci-cd-and-automation`
- `code-review-and-quality`
- `code-simplification`
- `constraint-driven-development`
- `context-engineering`
- `debugging-and-error-recovery`
- `deprecation-and-migration`
- `documentation-and-adrs`
- `doubt-driven-development`
- `frontend-ui-engineering`
- `git-workflow-and-versioning`
- `idea-refine`
- `incremental-implementation`
- `interview-me`
- `observability-and-instrumentation`
- `performance-optimization`
- `planning-and-task-breakdown`
- `security-and-hardening`
- `shipping-and-launch`
- `source-driven-development`
- `spec-driven-development`
- `test-driven-development`
- `using-agent-skills`

## mattpocock-skills (27)

Version 1.3.1. Used by claude, codex, antigravity.

- `ask-matt` (manual-only)
- `code-review`
- `codebase-design`
- `diagnosing-bugs`
- `domain-modeling`
- `grill-me` (manual-only)
- `grill-with-docs` (manual-only)
- `grilling`
- `handoff` (manual-only)
- `implement` (manual-only)
- `implement-spec` (manual-only)
- `improve-codebase-architecture` (manual-only)
- `pr`
- `prototype`
- `research`
- `retro` (manual-only)
- `setup-matt-pocock-skills` (manual-only)
- `tdd`
- `teach` (manual-only)
- `to-questionnaire` (manual-only)
- `to-spec` (manual-only)
- `to-tickets` (manual-only)
- `triage` (manual-only)
- `wait-what` (manual-only)
- `wayfinder` (manual-only)
- `wizard`
- `writing-for-agents`

## ponytail (6)

Version 5.3.2. Used by claude, codex, antigravity.

- `ponytail`
- `ponytail-audit`
- `ponytail-debt`
- `ponytail-gain`
- `ponytail-help`
- `ponytail-review`

## unslop (1)

Version 1.16.0. Used by claude, codex, antigravity, hermes, pi.

- `unslop`

## herdr-agents (1)

Version 1.0.0, written in this repository. Used by claude, codex, antigravity, hermes, and pi (and installed for opencode via `scripts/install-herdr.sh`). Rules for running other agents and reviews from Herdr. T3 Code uses its own tools.

- `herdr-agents`

## herdr-core (1)

Revision `2e8ebb3cdc236a679d4e9ccdaa3a28c5098b8fe9`. Used by claude, codex, antigravity, hermes, and pi (and installed for opencode via `scripts/install-herdr.sh`). The router loads `hc --skill` and `herdr-app --skill` from the installed Herdr App/core binaries.

- `herdr-core`

## sloptrim (1)

Version 0.9.6. Used by claude, codex, antigravity, hermes, pi.

- `sloptrim`

## chrome-devtools-mcp (7)

Version 1.12.0. Used by claude.

- `a11y-debugging`
- `chrome-devtools`
- `chrome-devtools-cli`
- `cookie-debugging`
- `debug-optimize-lcp`
- `memory-leak-debugging`
- `troubleshooting`

## mattpocock-extras (9)

Version 1.3.1-codex.1. Used by codex.

- `chief-of-staff` (manual-only)
- `loop-me` (manual-only)
- `migrate-to-shoehorn` (manual-only)
- `scaffold-exercises` (manual-only)
- `setup-pre-commit` (manual-only)
- `setup-ts-deep-modules` (manual-only)
- `writing-beats` (manual-only)
- `writing-fragments` (manual-only)
- `writing-shape` (manual-only)
