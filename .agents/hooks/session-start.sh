#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Install dependencies only when a file that decides them has changed since the last successful install
hashes=node_modules/.session-start.sha256
if ! sha256sum --check --status "$hashes" 2>/dev/null; then
  # Delete the old hashes first, so a failed install runs again next time
  rm -f "$hashes"

  # Lifecycle scripts are skipped: the eve workspace package needs Node 24 to build, and the launcher links the native binary on first run
  pnpm install --frozen-lockfile --ignore-scripts

  # List this script and every file that decides what gets installed
  sha256sum .claude/hooks/session-start.sh package.json pnpm-lock.yaml pnpm-workspace.yaml > "$hashes"
fi
