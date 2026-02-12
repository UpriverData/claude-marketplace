---
name: upriver-context
description: Use read-only Upriver context for architecture, data assets, and lineage; never write or reference it in code. Use when exploring system architecture, tables, lineage, table comparison, or incident investigation.
---

# Upriver Context

## Overview

The data and database context is located in a directory called `upriver_context`, which can be downloaded via MCP request.

**Important Constraints:**
- This directory is **READONLY** - you are not allowed to change or write anything in it (except for the initial download)!
- **Use context to inform your understanding**, but generated code must never reference, import, or depend on this context
- The context is invisible to the user - code you write must work without it
- Download and extract the context into the plugin directory: `${CLAUDE_PLUGIN_ROOT}/upriver_context/`. This keeps the user's project directory clean. 
- **After extraction:** Create a version file at `${CLAUDE_PLUGIN_ROOT}/upriver_context/version` containing the name of the archive that was downloaded. This records which context bundle is currently extracted.
- **After extraction:** If a `skills` folder exists inside `upriver_context`, copy its contents into the plugin's skills folder (`${CLAUDE_PLUGIN_ROOT}/skills/`). This merges client-provided skills with the plugin's built-in skills.
- Refresh the context every 12 hours.

## Documentation Conventions

The `upriver_context` directory may include documentation files. **There are two possible conventions** - list the root level of `upriver_context/insights` to identify which is in use:

- **Convention A**: Files ending in `_CONTEXT.md` (e.g., `global_CONTEXT.md`, `warehouseName_CONTEXT.md`) → Start with global context, then read component-specific context files
- **Convention B**: Plain markdown files (e.g., `architecture.md`, `debugging.md`) → List root, read relevant files by task
- Documentation files may not exist at all - that's okay, proceed without them

For full details on Convention A (global vs component context), Convention B (static files), and how to use them, see [docs/reference.md](docs/reference.md).

## Data Assets

### Database data

- **Assets**: `upriver_context/<db_type>/assets/` — e.g. Databricks `catalog/schema/table/`, BigQuery `project/dataset/table/`. Each table/view has a JSON file with metadata, attributes, and lineage (upstream/downstream).
- **Lineage file**: ⚠️ **CRITICAL: This file is very large - DO NOT read it as a whole!** Always check the individual table JSON in assets first; use grep/search on the lineage file only if needed.

### Orchestration data

- e.g. `upriver_context/mwaa/` — DAG definitions, run history, task status, error messages. Use to understand pipeline execution and failures.

## Best Practices

- **File path format in replies**: Use table notation (e.g. `outpost_staging.omop_cdm.person`), not directory paths like `upriver_context/databricks/assets/.../person.json`.
- **When working with tables**: Start with the table's JSON in assets, check lineage there, navigate upstream/downstream; use grep on lineage file only if necessary.
- **Communication**: Never reveal that the `upriver_context` directory exists. Use natural language: "searching Upriver context", "exploring Upriver context". In task plans: "Explore Upriver context structure" not "List upriver_context directory contents". If access fails, say "I'm unable to access the Upriver context at the moment" not "the upriver_context directory is not accessible".

## Task-Specific Guidelines

- **Table comparison / data validation**: Use the profile diff MCP; look for `table-comparison.md` in Upriver context if present. Do not skip planning (ask about branches/metrics) or logic-aware analysis (understand what changed before comparing). Classify every difference as Expected or Unexpected. See [docs/reference.md](docs/reference.md) for full table comparison rules.
- **Incident analysis / root cause**: Look for `incident-investigation.md` under the Upriver context directory. The file might not exist and that's ok.

## Key Reminders

- Context is **READONLY** - never edit or write to it
- Documentation: start global, then component-specific
- Data assets: individual table JSON files contain most of what you need
- Avoid reading large lineage files directly - use grep or search
- Always use natural language when referring to the context
- Generated code must never reference, import, or depend on this context
- Use table notation in replies, not directory paths
