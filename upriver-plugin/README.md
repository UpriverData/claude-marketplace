# Upriver Claude Code Plugin

Claude Code plugin for Upriver: syncs S3 context on session start, configures the Upriver MCP server, and applies Upriver skills (context usage, MCP patterns, brand, directory rules, file tracking, response quality).

## Features

- **S3 context sync**: On each session start, the plugin downloads the latest Upriver context archive from S3 via the **MCP server** (presigned URL at `GET /context/download-url`) and extracts it to `upriver_context/`.
- **6-hour refresh**: For a true refresh every 6 hours, use cron or the optional loop script (see below).
- **MCP server**: Adds the Upriver MCP server so Claude Code can use Upriver tools (incidents, warehouse queries, profile diff, etc.).
- **Skills**: All Upriver Cline skills are included (upriver-context, mcp-usage, brand-identity, directory-restrictions, files-reference-tracking, attempt-completion).

## Setup

### Environment variables

Set these where Claude Code can see them (e.g. in your shell profile, `.env` in the project, or via Claude Code settings):

| Variable | Required | Description |
|----------|----------|-------------|
| `UPRIVER_MCP_URL` | Yes (for context + MCP) | Base URL of the Upriver MCP server (e.g. `https://mcp.your-tenant.upriver.io`). Used for both the context download endpoint and MCP tools. |
| `UPRIVER_AUTH` | No (optional) | If your MCP deployment or gateway requires auth, set a **Cookie** string or **Authorization** header value (e.g. `Authorization: Bearer <token>`). For tenant-isolated MCP, auth is often not required. |
| `UPRIVER_CONTEXT_DIR` | No | Where to extract the context archive. Default: `$CLAUDE_PROJECT_DIR/upriver_context` when in Claude Code, else `./upriver_context`. |

Context download uses the same base URL as MCP: `GET {UPRIVER_MCP_URL}/context/download-url` returns the presigned S3 URL.

### MCP server

The plugin ships with `.mcp.json` pointing the `upriver` server at a placeholder URL. After installing, edit the plugin’s `.mcp.json` (or your project’s MCP config) and set the `url` to your tenant MCP URL (e.g. `https://mcp.your-tenant.upriver.io/mcp` for the SSE endpoint). Use the same base as `UPRIVER_MCP_URL`; the path may include `/mcp` for the MCP transport. If the MCP endpoint requires auth, configure it in Claude Code’s MCP settings as required by your deployment.

### Region (slash command)

You can switch the Upriver MCP server region with the **region** slash command. It updates the plugin’s `.mcp.json` with the correct MCP URL and persists your choice.

- **Command**: `/upriver-dev:region <region>` (e.g. `/upriver-dev:region us-east-1` or `/upriver-dev:region eu-west-1`).
- **Regions**:
  - **us-east-1**: `https://agentic-eks-api-server.upriverdata.com/api/internal/v1/mcp/`
  - **eu-west-1**: `https://agentic-eks-api-server.eu.upriverdata.com/api/internal/v1/mcp/`

The chosen region is stored in the plugin directory (`.upriver-region`). On each new session, a SessionStart hook reapplies the saved region so the MCP URL stays correct without re-running the command.

## Context refresh

- **Session start**: The plugin runs the download script on **SessionStart** (matcher: `startup`) with `async: true` and a 120s timeout. Each new session gets a fresh context download when `UPRIVER_MCP_URL` is set.
- **Every 6 hours** (optional):
  - **Cron**: e.g. `0 */6 * * * /path/to/upriver-claude-plugin/scripts/download-upriver-context.sh` (set `UPRIVER_MCP_URL` in the cron environment).
  - **Loop script**: Run `scripts/refresh-context-every-6h.sh` in the background; it downloads once, sleeps 6 hours, then repeats.

## Install

```bash
claude plugin install ./upriver-claude-plugin --scope project
```

Use `--scope user` or `--scope local` as needed. Then set `UPRIVER_MCP_URL` and, if required, update `.mcp.json` with your MCP URL.

## Scripts

- **`scripts/set-region.sh [region]`**: Sets the Upriver MCP region (us-east-1 or eu-west-1), updates `.mcp.json`, and writes the choice to `.upriver-region`. Used by the `/upriver-dev:region` slash command. Run with no arguments to show current region and usage. Requires `jq`.
- **`scripts/build.sh [env]`**: Builds the plugin for the given environment by updating `.mcp.json` with the correct MCP URL. `env` may be `local`, `dev`, or `prod` (local: `http://localhost:8080/api/internal/v1/mcp`, dev: `https://agentic-eks-api.upriverdata.com/api/internal/v1/mcp`, prod: `https://agentic-eks-api-server.upriverdata.com/api/internal/v1/mcp`). Override with `UPRIVER_MCP_URL=https://... ./scripts/build.sh`.
- **`scripts/download-upriver-context.sh`**: Calls `GET {UPRIVER_MCP_URL}/context/download-url`, then downloads the presigned S3 URL and extracts to `UPRIVER_CONTEXT_DIR`. Used by the SessionStart hook and by cron / the 6h script.
- **`scripts/refresh-context-every-6h.sh`**: Optional. Runs the download script, then sleeps 6 hours, then repeats.
