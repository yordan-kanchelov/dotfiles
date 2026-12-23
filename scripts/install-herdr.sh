#!/usr/bin/env bash
set -euo pipefail
check=false
assume_installed=false
while (( $# > 0 )); do
  case "$1" in
    --check) check=true; shift ;;
    --assume-installed) assume_installed=true; shift ;;
    --) shift; break ;;
    *) break ;;
  esac
done

repo="$(cd "$(dirname "$0")/.." && pwd)"
source_dir="$repo/agent-setup/universal/skills/herdr-core"
if [[ ! -f "$source_dir/SKILL.md" || ! -f "$source_dir/LICENSE" ]]; then
  echo "Missing bundled herdr-core skill at $source_dir" >&2
  exit 1
fi

has_herdr_app_or_core() {
  if command -v herdr-app >/dev/null 2>&1 || command -v herdr-core >/dev/null 2>&1; then
    return 0
  fi
  if command -v hc >/dev/null 2>&1; then
    local out
    out=$(hc --version 2>/dev/null || true)
    [[ "$out" =~ ^hc\ [0-9] ]] && return 0
  fi
  return 1
}

if ! $assume_installed && ! has_herdr_app_or_core; then
  echo 'Herdr App/core not installed; skipping'
  exit 0
fi

targets=("$@")
if (( ${#targets[@]} == 0 )); then
  for target in claude codex pi hermes opencode agy; do
    if command -v "$target" >/dev/null 2>&1; then targets+=("$target"); fi
  done
fi

for target in ${targets[@]+"${targets[@]}"}; do
  case "$target" in
    claude) profile="${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ;;
    codex) profile="${CODEX_HOME:-$HOME/.codex}" ;;
    pi) profile="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}" ;;
    hermes) profile="${HERMES_HOME:-$HOME/.hermes}" ;;
    opencode) profile="${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}" ;;
    agy|antigravity) profile="${ANTIGRAVITY_CONFIG_DIR:-$HOME/.gemini/config}" ;;
    *) echo "Unsupported dotfiles harness: $target" >&2; exit 1 ;;
  esac
  directory="$profile/skills"
  if [[ -L "$directory" ]]; then
    echo "changed: $target skills directory"
    if ! $check; then
      temporary=$(mktemp -d)
      cp -RL "$directory/." "$temporary/"
      rm "$directory"
      mv "$temporary" "$directory"
    fi
  fi
  destination="$directory/herdr-core"
  needs_copy=false
  if [[ -L "$destination" ]]; then
    needs_copy=true
  else
    for file in SKILL.md LICENSE; do
      if [[ -L "$destination/$file" || ! -f "$destination/$file" ]] || ! cmp -s "$source_dir/$file" "$destination/$file"; then
        needs_copy=true
        break
      fi
    done
  fi
  if $needs_copy; then
    echo "changed: $target herdr-core skill"
    if ! $check; then
      if [[ -L "$destination" ]]; then
        rm "$destination"
      fi
      mkdir -p "$destination"
      for file in SKILL.md LICENSE; do
        if [[ -L "$destination/$file" ]]; then
          rm "$destination/$file"
        fi
        cp "$source_dir/$file" "$destination/$file"
      done
    fi
  fi
done
