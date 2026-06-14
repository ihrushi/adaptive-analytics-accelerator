# Data Model Integrity

Project: `adaptive-analytics-accelerator`

Use this reference before finalizing or reviewing dimensional SQL DDL.

Also apply `naming-conventions.md` before finalizing SQL names. Integrity checks
and naming checks are separate gates, but both are required for a professional
dimensional model.

## Required Integrity Checklist

Every generated dimensional model should include:

- Surrogate primary key on every dimension, unless the user explicitly selects a
  natural-key-only design.
- Natural or alternate unique key on every dimension based on the confirmed
  source business identifier.
- Primary key on every fact table.
- Unique constraint or unique index that exactly matches the declared fact
  grain, unless the fact table is explicitly append-only/audit-history.
- Foreign keys from fact tables to all referenced dimensions.
- `NOT NULL` on required keys, fact foreign keys, required dates, source
  business identifiers, and non-nullable measures.
- Check constraints for controlled code values, status values, flags, date
  ranges, row counts, and sign rules when the user confirms the business rule.
- Supporting indexes for common query paths, load matching keys, and foreign
  keys that are not covered by left-leading unique or composite indexes.
- Staging uniqueness or deduplication logic when source records can duplicate
  the target fact grain.
- Comments or documentation explaining intentionally omitted constraints.

## Dimensional Modeling Defaults

Use surrogate keys for joins from facts to dimensions. Keep source natural keys
in dimensions and enforce them with unique constraints. Facts may carry source
transaction identifiers for lineage, but joins to dimensions should use
surrogate keys unless the selected platform standard says otherwise.

The fact-grain unique constraint must match the stated grain. If the grain is
"one row per order line per accounting date", include order line and accounting
date in the grain constraint. If the grain is "latest snapshot per entity and
period", include entity and period. If the fact is append-only, include the event
identifier and event timestamp or document why uniqueness is not enforced.

## Check Constraint Guidance

Add check constraints when the rule is durable:

```text
status/control values      -> IN (...) checks
Y/N flags                  -> CHECK flag IN ('Y', 'N')
counts and row totals      -> CHECK value >= 0
date windows               -> CHECK end_date IS NULL OR end_date >= start_date
calendar attributes        -> CHECK month between 1 and 12, quarter between 1 and 4
stored derived measures    -> CHECK stored_value = formula when precision is exact
```

Do not add sign checks for measures until the user confirms whether credits,
returns, reversals, or adjustments may be negative.

## Index Guidance

Oracle automatically supports primary and unique constraints with indexes, but
foreign keys are not automatically indexed. Add explicit indexes for:

- fact foreign keys that are common filters and are not left-leading columns in
  an existing index
- refresh or run-control keys used during audit and troubleshooting
- fact natural grain columns used by `MERGE` or delete/reload logic
- staging natural keys used to detect duplicate source records

Avoid creating one index per column blindly when load performance matters. Use
the user's expected filters and refresh pattern to choose useful composite
indexes.

## Review Output

When reviewing a model, classify findings as:

- Pass: conforms to the checklist.
- Improve: valid but weaker than best practice.
- Fix: likely to cause wrong grain, orphan facts, duplicate rows, invalid code
  values, failed incremental loads, or poor query/load behavior.

Include concrete SQL changes or regenerate the affected DDL when the user asks
for the model to be corrected.
