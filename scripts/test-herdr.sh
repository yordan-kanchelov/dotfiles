#!/usr/bin/env bash
set -euo pipefail
scripts_dir="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$scripts_dir/.." && pwd)"
installer="$scripts_dir/install-herdr.sh"
app_installer="$scripts_dir/install-herdr-app.sh"
source_dir="$repo/agent-setup/universal/skills/herdr-core"
agents_source="$repo/agent-setup/universal/skills/herdr-agents"

fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
fixture=$(cd "$fixture" && pwd)
export HOME="$fixture/profile"
unset CLAUDE_CONFIG_DIR CODEX_HOME PI_CODING_AGENT_DIR HERMES_HOME OPENCODE_CONFIG_DIR XDG_CONFIG_HOME ANTIGRAVITY_CONFIG_DIR
mkdir -p "$fixture/bin" "$HOME/.claude" "$fixture/repo/skills/tmux"
export PATH="$fixture/bin:$PATH"

mkdir -p "$fixture/empty-bin"
HOME="$fixture/skip-profile" PATH="$fixture/empty-bin:/usr/bin:/bin" \
  "$BASH" "$installer" claude > "$fixture/skip-out"
grep -q 'skipping' "$fixture/skip-out"
[[ ! -e "$fixture/skip-profile" ]]

assume_preview=$(HOME="$fixture/assume-profile" PATH="$fixture/empty-bin:/usr/bin:/bin" \
  "$BASH" "$installer" --check --assume-installed claude)
grep -q 'changed: claude herdr-core skill' <<< "$assume_preview"
[[ ! -e "$fixture/assume-profile" ]]

mkdir -p "$fixture/foreign-hc-bin"
printf '#!/bin/sh\necho "herbstclient 0.9.5"\n' > "$fixture/foreign-hc-bin/hc"
chmod +x "$fixture/foreign-hc-bin/hc"
foreign_app_preview=$(HOME="$fixture/foreign-home" PATH="$fixture/foreign-hc-bin:/usr/bin:/bin" \
  "$BASH" "$app_installer" --check)
grep -q 'changed: herdr-core' <<< "$foreign_app_preview"
foreign_skill_out=$(HOME="$fixture/foreign-home" PATH="$fixture/foreign-hc-bin:/usr/bin:/bin" \
  "$BASH" "$installer" claude)
grep -q 'skipping' <<< "$foreign_skill_out"

printf '#!/bin/sh\necho "hc 0.1.22"\n' > "$fixture/foreign-hc-bin/herdr-core"
printf '#!/bin/sh\necho "herdr-app 0.1.16"\n' > "$fixture/foreign-hc-bin/herdr-app"
chmod +x "$fixture/foreign-hc-bin/herdr-core" "$fixture/foreign-hc-bin/herdr-app"
foreign_warn_out=$(HOME="$fixture/foreign-home" PATH="$fixture/foreign-hc-bin:/usr/bin:/bin" \
  "$BASH" "$app_installer" --check 2> "$fixture/foreign-warn.err")
[[ -z "$foreign_warn_out" ]]
grep -q "is not herdr-core" "$fixture/foreign-warn.err"

printf '#!/bin/sh\necho "hc 0.1.22"\n' > "$fixture/bin/hc"
printf '#!/bin/sh\necho "hc 0.1.22"\n' > "$fixture/bin/herdr-core"
printf '#!/bin/sh\necho "herdr-app 0.1.16"\n' > "$fixture/bin/herdr-app"
chmod +x "$fixture/bin/hc" "$fixture/bin/herdr-core" "$fixture/bin/herdr-app"

[[ -z "$("$BASH" "$app_installer" --check)" ]]
[[ -z "$("$BASH" "$app_installer")" ]]

app_preview=$(HOME="$fixture/app-preview-home" PATH="$fixture/empty-bin:/usr/bin:/bin" \
  "$BASH" "$app_installer" --check)
grep -q 'changed: herdr-core' <<< "$app_preview"
[[ ! -e "$fixture/app-preview-home" ]]

mkdir -p "$fixture/no-agent-bin"
cp "$fixture/bin/herdr-core" "$fixture/no-agent-bin/herdr-core"
for mode in install check; do
  args=()
  if [[ "$mode" == check ]]; then args=(--check); fi
  HOME="$fixture/no-agent-profile" PATH="$fixture/no-agent-bin:/usr/bin:/bin" \
    "$BASH" "$installer" ${args[@]+"${args[@]}"} > "$fixture/no-agent-$mode"
  [[ ! -s "$fixture/no-agent-$mode" && ! -e "$fixture/no-agent-profile" ]]
done

echo tmux > "$fixture/repo/skills/tmux/SKILL.md"
ln -s "$fixture/repo/skills" "$HOME/.claude/skills"
"$BASH" "$installer" --check claude codex > "$fixture/preview"
[[ -L "$HOME/.claude/skills" && ! -e "$HOME/.codex" ]]
grep -q 'changed: claude skills directory' "$fixture/preview"
grep -q 'changed: claude herdr-core skill' "$fixture/preview"
grep -q 'changed: codex herdr-core skill' "$fixture/preview"
grep -q 'changed: codex herdr-agents skill' "$fixture/preview"

"$BASH" "$installer" claude codex > "$fixture/first"
[[ ! -L "$HOME/.claude/skills" ]]
[[ ! -e "$fixture/repo/skills/herdr-core" ]]
[[ -f "$HOME/.claude/skills/tmux/SKILL.md" ]]
cmp -s "$source_dir/SKILL.md" "$HOME/.claude/skills/herdr-core/SKILL.md"
cmp -s "$source_dir/LICENSE" "$HOME/.claude/skills/herdr-core/LICENSE"
cmp -s "$source_dir/SKILL.md" "$HOME/.codex/skills/herdr-core/SKILL.md"
cmp -s "$source_dir/LICENSE" "$HOME/.codex/skills/herdr-core/LICENSE"
cmp -s "$agents_source/SKILL.md" "$HOME/.claude/skills/herdr-agents/SKILL.md"
cmp -s "$agents_source/SKILL.md" "$HOME/.codex/skills/herdr-agents/SKILL.md"
[[ -z "$("$BASH" "$installer" claude codex)" ]]

echo stale > "$HOME/.codex/skills/herdr-agents/SKILL.md"
[[ "$("$BASH" "$installer" codex)" == 'changed: codex herdr-agents skill' ]]
cmp -s "$agents_source/SKILL.md" "$HOME/.codex/skills/herdr-agents/SKILL.md"

mkdir -p "$fixture/external-skill"
echo 'external-dir-sentinel' > "$fixture/external-skill/SKILL.md"
rm -rf "$HOME/.codex/skills/herdr-core"
ln -s "$fixture/external-skill" "$HOME/.codex/skills/herdr-core"
"$BASH" "$installer" codex > "$fixture/dir-link-repair"
grep -q 'changed: codex herdr-core skill' "$fixture/dir-link-repair"
[[ ! -L "$HOME/.codex/skills/herdr-core" ]]
[[ "$(cat "$fixture/external-skill/SKILL.md")" == 'external-dir-sentinel' ]]
cmp -s "$source_dir/SKILL.md" "$HOME/.codex/skills/herdr-core/SKILL.md"

echo 'external-file-sentinel' > "$fixture/external-skill/external-SKILL.md"
rm "$HOME/.codex/skills/herdr-core/SKILL.md"
ln -s "$fixture/external-skill/external-SKILL.md" "$HOME/.codex/skills/herdr-core/SKILL.md"
"$BASH" "$installer" codex > "$fixture/file-link-repair"
grep -q 'changed: codex herdr-core skill' "$fixture/file-link-repair"
[[ ! -L "$HOME/.codex/skills/herdr-core/SKILL.md" ]]
[[ "$(cat "$fixture/external-skill/external-SKILL.md")" == 'external-file-sentinel' ]]
cmp -s "$source_dir/SKILL.md" "$HOME/.codex/skills/herdr-core/SKILL.md"

echo stale > "$HOME/.codex/skills/herdr-core/SKILL.md"
"$BASH" "$installer" codex > "$fixture/repair"
grep -q 'changed: codex herdr-core skill' "$fixture/repair"
cmp -s "$source_dir/SKILL.md" "$HOME/.codex/skills/herdr-core/SKILL.md"

export PI_CODING_AGENT_DIR="$fixture/pi profile"
export HERMES_HOME="$fixture/hermes profile"
export CLAUDE_CONFIG_DIR="$fixture/claude profile"
export CODEX_HOME="$fixture/codex profile"
export OPENCODE_CONFIG_DIR="$fixture/opencode profile"
export ANTIGRAVITY_CONFIG_DIR="$fixture/antigravity profile"
for target in claude codex pi hermes opencode agy; do
  printf '#!/bin/sh\nexit 0\n' > "$fixture/bin/$target"
  chmod +x "$fixture/bin/$target"
done

"$BASH" "$installer" --check > "$fixture/six-agent-preview"
[[ ! -e "$PI_CODING_AGENT_DIR" && ! -e "$HERMES_HOME" ]]
[[ ! -e "$CLAUDE_CONFIG_DIR" && ! -e "$CODEX_HOME" && ! -e "$OPENCODE_CONFIG_DIR" && ! -e "$ANTIGRAVITY_CONFIG_DIR" ]]
grep -q 'changed: pi herdr-core skill' "$fixture/six-agent-preview"
grep -q 'changed: hermes herdr-core skill' "$fixture/six-agent-preview"
grep -q 'changed: opencode herdr-core skill' "$fixture/six-agent-preview"
grep -q 'changed: agy herdr-core skill' "$fixture/six-agent-preview"

"$BASH" "$installer" > "$fixture/six-agent-install"
for dir in "$CLAUDE_CONFIG_DIR" "$CODEX_HOME" "$PI_CODING_AGENT_DIR" "$HERMES_HOME" "$OPENCODE_CONFIG_DIR" "$ANTIGRAVITY_CONFIG_DIR"; do
  cmp -s "$source_dir/SKILL.md" "$dir/skills/herdr-core/SKILL.md"
  cmp -s "$source_dir/LICENSE" "$dir/skills/herdr-core/LICENSE"
  cmp -s "$agents_source/SKILL.md" "$dir/skills/herdr-agents/SKILL.md"
done
[[ ! -e "$HOME/.pi" && ! -e "$HOME/.hermes" && ! -e "$HOME/.config/opencode" && ! -e "$HOME/.gemini" ]]
[[ -z "$("$BASH" "$installer")" ]]

HOME="$fixture/default-profile" CLAUDE_CONFIG_DIR='' CODEX_HOME='' PI_CODING_AGENT_DIR='' HERMES_HOME='' OPENCODE_CONFIG_DIR='' XDG_CONFIG_HOME='' ANTIGRAVITY_CONFIG_DIR='' \
  "$BASH" "$installer" pi hermes opencode agy > "$fixture/default-install"
cmp -s "$source_dir/SKILL.md" "$fixture/default-profile/.pi/agent/skills/herdr-core/SKILL.md"
cmp -s "$source_dir/SKILL.md" "$fixture/default-profile/.hermes/skills/herdr-core/SKILL.md"
cmp -s "$source_dir/SKILL.md" "$fixture/default-profile/.config/opencode/skills/herdr-core/SKILL.md"
cmp -s "$source_dir/SKILL.md" "$fixture/default-profile/.gemini/config/skills/herdr-core/SKILL.md"

echo "PASS: Herdr App/core installer, foreign hc detection, symlink safety, assume-installed preview, six-agent autodetection, repeatability and drift repair"
