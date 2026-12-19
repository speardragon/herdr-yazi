#!/usr/bin/env bash
set -euo pipefail

if [ -n "${1:-}" ]; then
  printf '%s\n' "$1"
  exit 0
fi
if [ -n "${HERDR_EXPLORER_DIR:-}" ]; then
  printf '%s\n' "$HERDR_EXPLORER_DIR"
  exit 0
fi
if [ -n "${HERDR_PLUGIN_CONTEXT_JSON:-}" ]; then
  # Parse with jq, or node if jq is missing. A failed parse falls through to pwd.
  DIR=""
  if command -v jq >/dev/null 2>&1; then
    DIR="$(printf '%s' "$HERDR_PLUGIN_CONTEXT_JSON" |
      jq -r '(.focused_pane_cwd // .workspace_cwd // empty) | strings' 2>/dev/null || true)"
  elif command -v node >/dev/null 2>&1; then
    DIR="$(node -e '
      try {
        const ctx = JSON.parse(process.env.HERDR_PLUGIN_CONTEXT_JSON);
        const dir = ctx.focused_pane_cwd || ctx.workspace_cwd;
        if (typeof dir === "string" && dir) process.stdout.write(dir);
      } catch {}
    ' || true)"
  fi
  if [ -n "$DIR" ]; then
    printf '%s\n' "$DIR"
    exit 0
  fi
fi
pwd
