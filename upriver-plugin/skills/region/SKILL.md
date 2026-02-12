---
name: region
description: Set Upriver MCP region (us-east-1 or eu-west-1). Use when the user wants to switch the Upriver plugin's MCP server region.
argument-hint: "[us-east-1|eu-west-1]"
disable-model-invocation: true
---

# Region command

When this skill is invoked, the user has provided a region in $ARGUMENTS (or nothing to show current region and usage).

1. Run the plugin's set-region script with the region as the first argument. Use the script at `${CLAUDE_PLUGIN_ROOT}/scripts/set-region.sh` and pass `$ARGUMENTS` as the argument (e.g. `us-east-1` or `eu-west-1`). If the user did not provide a region, run the script with no arguments to show usage and current region.
2. Report the script output and confirm the result to the user (e.g. "Region set to eu-west-1" or show usage/error if the script failed or no region was given).
