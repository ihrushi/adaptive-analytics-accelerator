# Output Contracts

Use these contracts when generating deliverables.

## Dimensional Model Design

Include:

- Confirmed scope and assumptions.
- Fact grain stated before table names.
- Fact table and dimension list.
- Key measures and formulas.
- Drilldown limitations.
- Refresh and audit strategy.
- Performance notes: partitioning, indexes, uniqueness.

## SQL and PL/SQL Artifacts

Place files under:

```text
sql/ddl/
sql/packages/
docs/
```

DDL should include:

- Sequences or identity strategy.
- Dimension tables.
- Fact tables.
- Staging table when a refresh package is used.
- Primary keys, unique constraints, foreign keys, checks, and indexes.
- Reporting view when useful.

PL/SQL package should include:

- Package specification and body in separate files.
- A reusable public refresh entry point.
- Full and incremental refresh procedures when requested.
- Input validation.
- Static/reference dimension seeding.
- Runtime dimension upserts.
- Fact staging and merge/delete logic.
- Refresh audit status, counts, and errors.

Runbook should include:

- Execution order.
- Example refresh calls.
- Source table assumptions.
- Balance formulas.
- Known limitations.

## Validation Checklist

Run static checks:

```bash
git diff --check
rg -n "\b[a-zA-Z][a-zA-Z0-9_]{30,}\b" sql docs
```

Manually inspect Oracle object names because quoted text and prose may appear in the regex result. Keep generated database object names within 30 characters unless the target database version and standards explicitly allow longer names.

If Oracle client access exists:

```sql
@sql/ddl/<file>.sql
@sql/packages/<package>.pks
@sql/packages/<package>.pkb

SELECT name, type, line, position, text
FROM user_errors
WHERE name LIKE 'XXRG%'
ORDER BY name, type, sequence;
```
