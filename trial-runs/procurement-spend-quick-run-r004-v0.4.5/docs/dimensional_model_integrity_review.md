# Adaptive Analytics Accelerator - Dimensional Model Integrity Review

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

Artifact revision: `r004`

## Scope Reviewed

This review covers the quick-trial procurement spend dimensional model:

```text
sql/ddl/001_procurement_spend_dim_model.sql
```

It also considers the bundled EBS R12 GL trial balance DDL as a labelled sample
asset, not as the generic default model.

## Procurement Trial Result

Overall status: **Conforms after r002 integrity hardening, r003 naming cleanup,
and r004 ER diagram documentation, subject to Oracle compile validation in the
target schema.**

| Area | Status | Notes |
| --- | --- | --- |
| Dimension primary keys | Pass | Every dimension has a surrogate primary key. |
| Dimension natural keys | Pass | Supplier, buyer, item, org, status, currency, and date dimensions have unique business keys. |
| Fact primary key | Pass | `AA_FACT_PO_SPEND` has a surrogate primary key. |
| Fact grain uniqueness | Pass | The fact table has a unique source purchase-order-line grain key. |
| Fact foreign keys | Pass | The fact table has foreign keys to date, supplier, buyer, item, org, status, currency, and refresh-run dimensions. |
| Required columns | Pass | Keys, source identifiers, dates, and loaded measures are `NOT NULL`. |
| Control/status checks | Pass | Refresh status, refresh type, date window, row count, and refresh timestamp rules are constrained. |
| Calendar checks | Pass | Calendar quarter and month have range checks. |
| Measure checks | Pass | Ordered, received, and invoiced measures are constrained as non-negative for this trial assumption; open amount is constrained to ordered amount minus invoiced amount. |
| Staging integrity | Pass | Staging has a unique index for the target source grain and an index for dimension lookup columns. |
| Supporting indexes | Pass | Fact table has query/load indexes for date/supplier/org, item/status/currency, run key, and common procurement dimensional filters. |

## Strengthening Applied in r002

- Added refresh type, date range, row count, and timestamp check constraints.
- Added currency uppercase and calendar range checks.
- Made staging measures non-null with defaults.
- Added fact measure and formula check constraints.
- Added staging unique and lookup indexes.
- Added additional fact indexes for refresh-run and procurement dimensional filters.

## Remaining Validation Gap

The DDL has been statically reviewed, but it has not been compiled in a live
Oracle schema from this workspace. Final validation should run:

```sql
@sql/ddl/001_procurement_spend_dim_model.sql

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, type, sequence;
```

## GL Sample Observation

The bundled EBS R12 GL sample already has the core dimensional integrity pattern:
surrogate dimension keys, natural unique keys, fact primary key, fact-grain
unique constraint, foreign keys, and supporting indexes.

Suggested future improvements for the GL sample, if it is promoted beyond sample
status:

- Add check constraints for period flag values and period date ranges.
- Add check constraints for refresh row counts and refresh end timestamp.
- Document why signed financial measures are allowed to be negative instead of
adding non-negative checks.
- Add or document staging deduplication rules for the source balance grain.
