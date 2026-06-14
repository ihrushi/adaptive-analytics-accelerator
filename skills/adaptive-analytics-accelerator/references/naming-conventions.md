# Naming Conventions

Project: `adaptive-analytics-accelerator`

Use this reference before finalizing or reviewing SQL DDL, PL/SQL, files, docs,
and semantic-model artifacts.

## Core Rule

Choose one naming convention for the run and apply it consistently. Do not mix
sample prefixes, domain abbreviations, timestamp suffixes, key names, or table
role names from unrelated examples.

## Default SQL Naming Standard

Use this default unless the user provides an enterprise standard:

```text
case style       snake_case in source files; unquoted Oracle names
prefix           concise project/customer prefix, for example aa
dimension table  <prefix>_dim_<entity>
fact table       <prefix>_fact_<subject>
staging table    <prefix>_stg_<subject>
view             <prefix>_v_<subject>
package          <prefix>_<subject>_refresh_pkg
primary key      <entity>_key
natural key      <entity>_id or confirmed source business identifier
foreign key      same column name as referenced dimension key, or role_<entity>_key for role-playing dimensions
technical audit  created_at, updated_at
source audit     source_created_at, source_last_update_at
amount column    <business_term>_amt
quantity column  <business_term>_qty
flag column      <business_term>_flag
code column      <business_term>_code
date column      <business_term>_date
timestamp column <business_term>_at
```

For role-playing dates, use role-specific foreign keys such as
`accounting_date_key`, `order_date_key`, or `invoice_date_key`, all referencing
the shared date dimension key.

## Constraint and Index Names

Keep Oracle object names within 30 characters unless the target standard allows
longer names.

Default pattern:

```text
primary key      <table>_pk
unique key       <table>_uk<n>
foreign key      <table>_fk<n> or <table>_fk_<short_role>
check constraint <table>_ck<n>
nonunique index  <table>_n<n>
unique index     <table>_u<n>
```

If descriptive names would exceed the Oracle object-name limit, use numeric
suffixes and document the mapping through nearby DDL structure or comments.

## Consistency Checks

Before finalizing generated output, check:

- Every dimension surrogate key follows `<entity>_key`.
- Fact foreign-key column names match the referenced dimension key, except
  role-playing dimensions where the role is intentionally included.
- Natural source identifiers consistently use `_id`, `_code`, `_number`, or the
  user's confirmed enterprise standard.
- Timestamps consistently use `_at`; dates without time use `_date`.
- Amounts use `_amt`; quantities use `_qty`.
- Table names consistently use `dim`, `fact`, `stg`, and `v` role markers.
- Constraint and index names use one suffix style.
- PL/SQL package names match the subject and table prefix.
- Documentation, manifests, and semantic contracts use the same physical names
  as the SQL files.
- No old sample prefixes such as `xxrg` appear unless the live user selected
  that prefix.

## Review Output

When reviewing naming, classify findings as:

- Pass: the model follows one convention.
- Improve: names are valid but can be clearer or more consistent.
- Fix: mixed prefixes, mismatched key names, misleading role names, stale sample
  names, or names that exceed platform limits.
