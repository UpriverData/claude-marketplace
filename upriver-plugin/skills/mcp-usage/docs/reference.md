# MCP Usage — Reference

## Incident MCP: Querying Warehouse Data

When investigating an incident, apply the correct filters so warehouse queries reflect what the incident is about.

### 1. Pivot Filters (REQUIRED)

Each event includes a `pivot_filters` list. If non-empty, the datasource monitors a specific portion of a larger table. **You MUST include these filters in every warehouse query.**

Each pivot filter has:
- `field_name`: The column name to filter on
- `value`: The value to filter by
- `field_type`: The data type (e.g., "string", "integer", "number") - use this to construct correct SQL syntax

```sql
-- If pivot_filters: [{field_name: "source_type", value: "Salesforce", field_type: "string"}]
-- String types need quotes:
SELECT * FROM table WHERE source_type = 'Salesforce' AND ...

-- If pivot_filters: [{field_name: "region_id", value: "123", field_type: "integer"}]
-- Numeric types don't need quotes:
SELECT * FROM table WHERE region_id = 123 AND ...

-- Multiple filters example:
-- pivot_filters: [
--   {field_name: "region", value: "US", field_type: "string"},
--   {field_name: "product_line", value: "Enterprise", field_type: "string"}
-- ]
SELECT * FROM table WHERE region = 'US' AND product_line = 'Enterprise' AND ...
```

### 2. Event Timestamp (Guidance)

- **timestamp_column**: If provided, use this column for time-based filtering. If not provided, use table schema from upriver-context to find an appropriate date/time column.
- **timestamp**: When the monitoring scan ran; problematic data may be from slightly before. Query data around this time and expand range if needed.

```sql
-- If timestamp_column: "created_at" and timestamp: "Jan 15 2024"
SELECT * FROM table
WHERE created_at >= '2024-01-14' AND created_at <= '2024-01-15'
AND ... -- pivot filters

-- If timestamp_column is null, find a time column from the schema and use similar logic
```

---

## Warehouse Query MCP: Examples and Error Handling

### Query Examples

```sql
-- Good: Has LIMIT
SELECT * FROM catalog.schema.table WHERE date > '2024-01-01' LIMIT 10

-- Bad: No LIMIT - never do this
SELECT * FROM catalog.schema.table
```

### Error Handling — Known Root Causes

- Tried to use the MCP with the wrong warehouse_type — understand which warehouse you use
- Table does not exist — typo or wrong table name; understand the correct table
- The account's warehouse credentials are not available
- The query timed out — tell the user and ask for instructions (or try a lighter query)

In these cases, inform the user that warehouse queries are not available for their account.

---

## Profile Diff MCP: Partition Strategy and Workflow

### Partition Strategy

```sql
-- Good: Compare same time period from both tables
first_where_clause='event_date = "2024-01-15"'
second_where_clause='event_date = "2024-01-15"'

-- Good: Compare recent data using partition column
first_where_clause='partition_date >= "2024-01-01"'
second_where_clause='partition_date >= "2024-01-01"'
```

### Example Workflow

When a user asks to compare two tables:

1. **Check upriver-context for table metadata** to find partition/cluster columns (search well — may be in many places):
   - **Databricks/Athena**: Look for `partition_index` field in column metadata (e.g. `"partition_index": 0` indicates a partition column)
   - **Snowflake**: Check `clustering_key` field at table level (e.g. `"clustering_key": "LINEAR(date_col, region)"`)
   - **Redshift**: Look for `sortkey` and `distkey` fields in column metadata
2. Identify appropriate time ranges or filters to use
3. Execute profile diff with WHERE clauses targeting the same data subset
4. Analyze the differences and look for related code that might explain them
5. Present findings with context about what the differences mean

### Best Practices

- **Investigate related code**: Look for transformation logic, SQL, or ETL jobs; check filters, aggregations, business logic; review code to understand if differences are expected or indicate issues.
- **Use WHERE clauses for large tables**: Find partition or cluster columns first; time-based partitions are best. Example: `first_where_clause='date >= "2024-01-01" AND date < "2024-02-01"'`.
- **Ask user for help**: If uncertain whether to filter, limit results, or query the full table, ask. If you believe a partition is needed but cannot find it, ask for help.
