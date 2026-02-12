# Upriver Context — Reference

## Convention A: Global Context Files (`*_CONTEXT.md`)

Files follow the `*_CONTEXT.md` naming pattern.

### Global Context File(s)

Located at the root level (e.g., `global_CONTEXT.md`), these provide:
- **System Overview**: High-level architecture and technology stack
- **End-to-End Data Flow**: How data moves through the entire system
- **Key Concepts**: Fundamental concepts and terminology
- **Inter-Component Dependencies**: How different pieces connect together

**When to Read Global Context:**
- Starting work on a new project or system
- Need to understand the big picture before diving into specifics
- Looking for how different components relate to each other

### Component-Specific Context Files

For each main directory (repository, data warehouse, orchestration system), there's a dedicated context file:
- **Repository contexts** (e.g., `repo1_CONTEXT.md`): Code structure, key files, workflows
- **Data warehouse contexts** (e.g., `warehouseName_CONTEXT.md`): Table organization, data layers, schema patterns
- **Orchestration contexts**: DAG structures, task dependencies, scheduling patterns

**When to Read Component Context:**
- Working within a specific codebase or system
- Need detailed information about a particular component
- Looking for specific files, tables, or configurations

### How to Use Convention A

1. **Start Global**: Read the global context to understand the system architecture
2. **Then Drill Down**: Read the specific component context for detailed information
3. **Reference as Needed**: Use these files as reference documentation throughout your work
4. **Cross-Reference**: Component contexts often reference each other and point to related areas

---

## Convention B: Static Context Files

Plain markdown files at the root level of `upriver_context/insights` that provide curated information about the client's specific environment.

**What Static Context Files Contain:**
- **System Architecture**: High-level architecture diagrams, technology stack, integration points
- **Data Understanding**: Key data models, important tables, data flow patterns, client-specific terminology
- **Debugging Guides**: Common issues and solutions, troubleshooting steps, log locations

**When to Use Static Context Files:**
- At the start of a session - check if they exist to build foundational knowledge
- When investigating issues - reference debugging guides for known problems
- When explaining the system - use architecture docs for accurate descriptions

### How to Use Convention B

- List the root level of `upriver_context/insights` to see available documentation files
- Look for files with descriptive names (e.g., `architecture.md`, `debugging.md`, `data-models.md`)
- Read relevant files based on your current task
- These are separate from the structured data assets in subdirectories

---

## Context Data and Assets Structure (Detail)

### 1. Database Type Data

#### 1.1 Assets Directory

Located at: `upriver_context/<db_type>/assets/`

**Organization Structure:**
- **Databricks**: `catalog/schema/table/`
- **BigQuery**: `project/dataset/table/`
- **Other databases**: Similar hierarchical structure based on their native organization

**What's in Assets:**
Each table or view has its own JSON file containing:
- **Metadata**: Table/view properties and configuration
- **Attributes**: Column definitions, data types, constraints
- **Lineage data**: Upstream tables (dependencies), Downstream tables (dependents)

**How to Use Assets:**
- Navigate the directory tree to find specific tables
- Read individual table JSON files to understand structure and lineage
- Use lineage information from table files to understand data flow

#### 1.2 Lineage File

**Location**: `upriver_context/<db_type>/lineage` (or similar naming)

**How to Access Lineage Data:**
1. **First**: Always check the individual table JSON file in the assets directory - it contains lineage information
2. **If you need additional lineage data**: Use `grep` or search tools to find specific information
3. **NEVER**: Attempt to read the entire lineage file

**Example grep usage:**
```bash
grep "table_name" upriver_context/snowflake/lineage
```

### 2. Orchestration Tool Data

**Location**: `upriver_context/mwaa/` (or other orchestration tool name)

**What's Available:**
- **DAG definitions**: How DAGs are built and configured
- **General DAG data**: Metadata about each DAG
- **Run history**: Which tasks completed/failed, execution timestamps and durations, error messages and logs

**How to Use Orchestration Data:**
- Look up specific DAGs by name
- Check run status and history
- Investigate task failures and errors
- Understand DAG structure and dependencies

---

## When to Use the Context

1. **Documentation Files**: Start with global context for system overview; use component-specific context for detailed architecture and key files; reference when understanding how components interact.
2. **Data Assets**: When you need information about specific tables, databases, or orchestration; when understanding data warehouse/database structure; when table/database/orchestration context will improve your answer.
3. **Code Analysis**: When analyzing how code interacts with data structures (to inform your understanding, not to reference in generated code).

---

## When Investigating Data Issues

1. Identify the relevant database and table
2. Review table metadata and attributes
3. Check upstream dependencies in lineage
4. Look at orchestration data to see recent run status

## When Understanding Data Flow

1. Start with the target table
2. Follow upstream lineage to understand sources
3. Follow downstream lineage to understand impacts
4. Check DAG runs to see if pipelines are executing correctly

---

## Table Comparison & Data Validation (Full Rules)

**When to Apply:** User asks to compare two tables, validate data changes after a code/logic modification, check if a table change is correct, or about differences between table versions.

**Required Actions:**
1. Use the profile diff MCP to compare tables
2. Look for `table-comparison.md` in the Upriver context directory; if found, check it out
3. **DO NOT skip the planning step** - ask the user about branches and metrics before proceeding
4. **DO NOT skip the logic-aware analysis** - understand what changed BEFORE comparing data
5. Use MCP to validate all data and schema comparisons
6. Classify every difference as Expected or Unexpected

**If `table-comparison.md` is not found:** Still follow the core principles: analyze logic first, then compare, then classify differences; always use MCP for data validation; always assess downstream impact.

---

## Incident Analysis & Root Cause Analysis

When a user asks about incidents, data quality issues, or root cause analysis, look for `incident-investigation.md` under the upriver context directory. The file might not exist and that's ok.
