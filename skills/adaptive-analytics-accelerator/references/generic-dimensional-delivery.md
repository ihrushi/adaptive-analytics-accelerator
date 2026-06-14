# Generic Dimensional Delivery

Project: `adaptive-analytics-accelerator`

Use this reference before creating Part 1 SQL DDL or PL/SQL packages for any
functional domain, source system, or reporting subject.

## Generic Rule

Generate artifacts from the current user's live choices. Do not reuse the EBS GL
trial balance sample grain, source tables, filters, measures, object names, or
package names unless the user explicitly confirms that same source and reporting
need.

The bundled EBS R12 GL trial balance files are sample assets. They demonstrate
structure and quality expectations, not a default model.

## Required Discovery

Before generating SQL or PL/SQL, confirm:

- functional domain and reporting subject
- source system and source technology
- source backend objects: tables, views, extracts, APIs, files, or staging feeds
- source keys and business identifiers
- target database platform and schema naming convention
- fact grain and summarization/drilldown requirement
- dimensions and their natural keys
- measures, formulas, signs, units, and aggregation behavior
- filters, statuses, dates, currencies, effective dating, and security rules
- refresh mode: full, incremental, partition/period-based, or CDC
- historical behavior: snapshot, accumulating snapshot, transaction fact, or periodic fact
- data quality and reconciliation checks
- expected row volume and performance constraints
- Part 2 OAC SMML repository, branch, and path when semantic delivery is in scope

If any item materially affects table design or refresh logic and is unknown,
ask the next numbered question instead of generating final artifacts.

## Dimensional Design Pattern

Choose the fact type from the live answers:

```text
transaction fact        -> one row per business event or source transaction
periodic snapshot fact  -> one row per entity and reporting period
accumulating snapshot   -> one row per lifecycle instance with milestone dates
aggregate fact          -> one row per confirmed summary grain
factless fact           -> one row per occurrence, eligibility, or coverage event
```

Create dimensions from confirmed descriptive entities. Prefer conformed
dimensions when multiple facts share business entities. Use source natural keys
plus warehouse surrogate keys unless the target standard requires otherwise.

## SQL DDL Rules

Generate DDL that reflects the chosen source and domain:

- schema comments identifying `adaptive-analytics-accelerator`
- one consistent table, column, constraint, index, view, package, and file
  naming convention from `naming-conventions.md` or the user's enterprise
  standard
- sequences, identities, or generated keys appropriate to the target database
- dimension tables with surrogate keys, natural keys, descriptions, effective dates when required, and audit columns
- fact tables at the confirmed grain with foreign keys to dimensions
- staging tables for raw or transformed load sets
- refresh audit/control table or run dimension
- primary keys, unique constraints, foreign keys, checks, and indexes
- fact-grain unique constraint or documented append-only/audit exception
- check constraints for durable code values, statuses, flags, dates, counts,
  and confirmed sign rules
- supporting indexes for fact foreign keys, natural grain merge keys, and
  staging deduplication keys
- reporting views only when they simplify BI consumption
- optional materialized views or partitions when justified by volume and refresh pattern

Do not hard-code `XXRG`, `GL`, trial balance, ledger, account type, or any other
sample-specific name unless those names match the live user choices. Generate
object names from the selected domain and reporting subject, keeping Oracle
object names within 30 characters unless the user confirms a newer naming
standard.

## PL/SQL Package Rules

Generate package specification and body from the confirmed source and target:

- package name based on the selected reporting subject
- public refresh entry point with parameters aligned to the grain and filters
- source extraction query using confirmed source backend objects
- validation for required parameters and source availability assumptions
- reference/static dimension seeding where required
- runtime dimension upserts using source natural keys
- fact staging from source extraction
- transformation rules that map source columns to dimensional keys and measures
- full refresh, incremental refresh, or both based on the selected refresh mode
- stale-row cleanup when incremental logic can invalidate prior fact rows
- refresh audit status, counts, timing, and error capture
- no internal `COMMIT` unless the user explicitly requests package-managed transactions
- `SHOW ERRORS` after package spec and body for SQL*Plus/SQLcl handoff

## Naming Examples

Use these as patterns, not fixed names:

```text
<prefix>_dim_<entity>
<prefix>_fact_<subject>
<prefix>_stg_<subject>
<prefix>_v_<subject>
<prefix>_<subject>_refresh_pkg
```

If the user does not provide a prefix, choose a concise prefix from the project
or customer standard and confirm it in the "Confirmed Scope" summary.

## Validation

At minimum:

```bash
git diff --check
rg -n "\b[a-zA-Z][a-zA-Z0-9_]{30,}\b" sql docs
```

When an Oracle connection exists, compile the DDL and PL/SQL package and inspect
`USER_ERRORS`. If no database connection exists, state that validation is static
only.
