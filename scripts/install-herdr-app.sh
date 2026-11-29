#!/usr/bin/env bash
# Install Herdr App and herdr-core (hc) when missing.
set -euo pipefail
check=false
if [[ "${1:-}" == --check ]]; then check=true; shift; fi

export PATH="$HOME/.local/bin:$PATH"

has_herdr_core() {
  if command -v herdr-core >/dev/null 2>&1; then
    return 0
  fi
  if command -v hc >/dev/null 2>&1; then
    local out
    out=$(hc --version 2>/dev/null || true)
    [[ "$out" =~ ^hc\ [0-9] ]] && return 0
  fi
  return 1
}

warn_hc_collision() {
  if command -v hc >/dev/null 2>&1; then
    local out
    out=$(hc --version 2>/dev/null || true)
    if [[ ! "$out" =~ ^hc\ [0-9] ]]; then
      echo "warning: 'hc' on PATH ($(command -v hc)) is not herdr-core; use 'herdr-core' or put \$HOME/.local/bin earlier on PATH" >&2
    fi
  fi
}

os=$(uname -s)
arch=$(uname -m)
app_supported=false
if [[ "$os" == Linux ]]; then
  app_supported=true
elif [[ "$os" == Darwin ]]; then
  if [[ "$arch" == arm64 || "$arch" == aarch64 ]] ||
     [[ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" == 1 ]]; then
    app_supported=true
  fi
fi

need_app=false
if $app_supported && ! command -v herdr-app >/dev/null 2>&1; then
  need_app=true
fi

need_core=false
if ! has_herdr_core; then
  need_core=true
fi

if $need_app; then
  echo "changed: herdr-app"
  if ! $check; then
    curl -fsSL "${HERDR_APP_INSTALL_URL:-https://releases.herdr.dev/app/install.sh}" | sh
  fi
fi

if $need_core; then
  if $check; then
    echo "changed: herdr-core"
  elif ! has_herdr_core; then
    echo "changed: herdr-core"
    curl -fsSL "${HERDR_CORE_INSTALL_URL:-https://releases.herdr.dev/core/install.sh}" | sh
  fi
fi

if has_herdr_core; then
  warn_hc_collision
fi
