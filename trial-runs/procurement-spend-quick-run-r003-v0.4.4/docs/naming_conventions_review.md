# Adaptive Analytics Accelerator - Naming Conventions Review

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

Artifact revision: `r003`

## Scope Reviewed

This review covers naming consistency across the procurement spend quick-trial
DDL, PL/SQL package, manifest, and semantic-model documentation.

## Naming Standard Applied

| Object Type | Standard | Example |
| --- | --- | --- |
| Table prefix | `aa` | `aa_fact_po_spend` |
| Dimension table | `aa_dim_<entity>` | `aa_dim_supplier` |
| Fact table | `aa_fact_<subject>` | `aa_fact_po_spend` |
| Staging table | `aa_stg_<subject>` | `aa_stg_po_spend` |
| Reporting view | `aa_v_<subject>` | `aa_v_po_spend` |
| PL/SQL package | `aa_<subject>_refresh_pkg` | `aa_po_spend_refresh_pkg` |
| Surrogate key | `<entity>_key` | `supplier_key`, `po_status_key` |
| Role-playing date key | `<role>_date_key` | `accounting_date_key` |
| Source identifier | `<entity>_id` or business name | `supplier_id`, `po_line_id` |
| Source document number | `<entity>_number` | `po_number`, `item_number` |
| Amount measure | `<business_term>_amt` | `ordered_amt` |
| Quantity measure | `<business_term>_qty` | `ordered_qty` |
| Technical timestamps | `<event>_at` | `created_at`, `updated_at` |
| Source update timestamp | `source_last_update_at` | `source_last_update_at` |

## r003 Naming Corrections

- Renamed refresh-run surrogate key from `run_key` to `refresh_run_key`.
- Renamed purchase-order status surrogate key from `status_key` to
  `po_status_key`.
- Renamed source update timestamp from `source_last_update` to
  `source_last_update_at`.
- Updated DDL, PL/SQL package body, view projection, joins, indexes, and
  refresh-run audit references to use the corrected names.

## Result

Overall status: **Pass with static validation.**

The generated model now uses one consistent naming convention across table
roles, key columns, source identifiers, measures, timestamps, package names, and
documentation. Final confirmation still requires compiling the SQL in the target
Oracle schema.
