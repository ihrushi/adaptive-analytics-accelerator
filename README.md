# Adaptive Analytics Accelerator

Oracle E-Business Suite R12 General Ledger reporting artifacts for a trial
balance dimensional model.

## Credits

Created by Hrushikesh Khopkar.

## Current Deliverables

- Dimensional model DDL:
  `sql/ddl/001_gl_trial_balance_dim_model.sql`
- PL/SQL package specification:
  `sql/packages/xxrg_gl_tb_refresh_pkg.pks`
- PL/SQL package body:
  `sql/packages/xxrg_gl_tb_refresh_pkg.pkb`
- Design and runbook:
  `docs/gl_trial_balance_dimensional_model.md`
- Adaptive Analytics Accelerator skill package:
  `skills/adaptive-analytics-accelerator`

## Reusable Skill

The `adaptive-analytics-accelerator` skill is the branded reusable package for
the accelerator workflow, including sequential requirement interviews,
dimensional modeling, SQL/PLSQL generation, and PDF/zip transport packaging.

Version information is maintained in:

```text
skills/adaptive-analytics-accelerator/VERSION.md
```

## Execution Order

```sql
@sql/ddl/001_gl_trial_balance_dim_model.sql
@sql/packages/xxrg_gl_tb_refresh_pkg.pks
@sql/packages/xxrg_gl_tb_refresh_pkg.pkb
```

The package refreshes account-type-level GL trial balance balances for one
ledger and one accounting period from EBS R12 source tables.
