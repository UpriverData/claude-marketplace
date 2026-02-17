# Upriver Context — Reference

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

1. **Insight Files**: Consult the insights catalog to find relevant documentation for your task — architecture, debugging guides, table docs, etc.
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
