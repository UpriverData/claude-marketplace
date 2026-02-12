#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REGIONS_FILE="$PLUGIN_ROOT/regions.json"
STATE_FILE="$PLUGIN_ROOT/.upriver-region"
MCP_FILE="$PLUGIN_ROOT/.mcp.json"

usage() {
  local exit_code="${1:-1}"
  echo "Usage: set-region.sh [region]"
  echo "  region: us-east-1 | eu-west-1"
  echo ""
  if [[ -f "$STATE_FILE" ]]; then
    echo "Current region: $(cat "$STATE_FILE")"
  else
    echo "Current region: (not set)"
  fi
  exit "$exit_code"
}

if [[ ! -f "$REGIONS_FILE" ]]; then
  echo "Error: regions.json not found at $REGIONS_FILE" >&2
  exit 2
fi

REGION="${1:-}"
if [[ -z "$REGION" ]]; then
  usage 0
fi

# Get URL for region using jq
URL=$(jq -r --arg r "$REGION" '.[$r] // empty' "$REGIONS_FILE")
if [[ -z "$URL" ]]; then
  echo "Error: unknown region '$REGION'. Valid regions: us-east-1, eu-west-1" >&2
  usage 1
fi

echo "$REGION" > "$STATE_FILE"

# Update .mcp.json
if [[ ! -f "$MCP_FILE" ]]; then
  echo "Error: .mcp.json not found at $MCP_FILE" >&2
  exit 2
fi
jq --arg url "$URL" '.mcpServers.upriver.url = $url' "$MCP_FILE" > "$MCP_FILE.tmp" && mv "$MCP_FILE.tmp" "$MCP_FILE"

echo "Region set to $REGION (MCP URL: $URL)"
