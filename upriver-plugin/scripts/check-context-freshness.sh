#!/usr/bin/env bash
# Checks whether the Upriver context needs to be refreshed.
# Writes a signal file (.context-needs-refresh) if:
#   - The context has never been downloaded (no upriver_context/ directory), OR
#   - The directory is older than 1 week (10080 minutes).
# Removes the signal file if the context is fresh.

set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:?CLAUDE_PLUGIN_ROOT is not set}"
CONTEXT_DIR="${PLUGIN_ROOT}/upriver_context"
SIGNAL_FILE="${PLUGIN_ROOT}/.context-needs-refresh"

if [ ! -d "$CONTEXT_DIR" ]; then
  touch "$SIGNAL_FILE"
  exit 0
fi

# Check if context directory is older than 1 week (10080 minutes)
if [ -n "$(find "$CONTEXT_DIR" -maxdepth 0 -mmin +10080 2>/dev/null)" ]; then
  touch "$SIGNAL_FILE"
else
  rm -f "$SIGNAL_FILE"
fi
