# adaptive-analytics-accelerator GL Trial Balance Transport Package

Project: `adaptive-analytics-accelerator`

Sample asset: this manifest reflects an EBS R12 GL trial balance trial run. Use
it only as a formatting example unless the live scope matches this source and
reporting subject.

Package: `adaptive-analytics-accelerator_gl_tb_transport_v0.1.2`

Version: `0.1.2`

Date: `2026-06-14`

Created by: Hrushikesh Khopkar

## Purpose

This transport package contains the descriptive PDF guide and executable Oracle
SQL/PLSQL artifacts for an Oracle E-Business Suite R12 General Ledger trial
balance dimensional reporting model.

## Contents

```text
docs/adaptive-analytics-accelerator_gl_tb_transport_guide.pdf
sql/ddl/001_gl_trial_balance_dim_model.sql
sql/packages/xxrg_gl_tb_refresh_pkg.pks
sql/packages/xxrg_gl_tb_refresh_pkg.pkb
MANIFEST.md
```

## Execution Order

Run these scripts in SQL*Plus or SQLcl:

```sql
@sql/ddl/001_gl_trial_balance_dim_model.sql
@sql/packages/xxrg_gl_tb_refresh_pkg.pks
@sql/packages/xxrg_gl_tb_refresh_pkg.pkb
```

## Scope

- Source system: Oracle E-Business Suite R12
- Module: General Ledger
- Reporting model: GL trial balance
- Grain: ledger, accounting period, account type, balance type, currency
- Balance type: actual balances only
- Currency basis: ledger functional currency
- Refresh package: full and incremental refresh by ledger and period

## Notes

- The PL/SQL package does not issue `COMMIT`; the caller controls transaction boundaries.
- Compile the package in an EBS R12 database schema with access to `GL_LEDGERS`,
  `GL_PERIODS`, `GL_BALANCES`, and `GL_CODE_COMBINATIONS`.
- Review the PDF guide before deployment for assumptions, balance formulas,
  reconciliation checks, and drilldown limitations.
