# Adaptive Analytics Accelerator - Question and Answer Log

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

Run type: quick trial with assistant-selected answers

Artifact revision: `r004`

Date: 2026-06-14

## Purpose

This file records the questions that would normally be asked live, the selected
answers used for this quick run, and the normalized requirement-state values
used to generate the SQL, PL/SQL, and semantic-model artifacts.

## Interview Log

| No. | Question | Options Presented | Answer Used | Normalized Requirement State |
| --- | --- | --- | --- | --- |
| 1 | Which functional domain should be modeled? | 1. ERP Finance; 2. ERP Procurement; 3. HCM Workforce; 4. CX Sales; 5. Custom application | 2. ERP Procurement | `application_area = ERP Procurement` |
| 2 | What reporting subject should be generated? | 1. Spend analytics; 2. Supplier performance; 3. Purchase order backlog; 4. Invoice cycle time; 5. Other | 1. Spend analytics | `reporting_subject = Procurement spend analytics` |
| 3 | Which source backend should be used? | 1. Oracle ERP Cloud tables/views; 2. Oracle EBS tables/views; 3. Custom Oracle schema; 4. Files/staging feeds; 5. APIs | 3. Custom Oracle schema | `source_system = Custom Oracle ERP procurement schema` |
| 4 | Which source objects are available? | 1. Purchase order headers and lines; 2. Requisitions; 3. Receipts; 4. Invoices; 5. User-provided objects | 1. Purchase order headers and lines, plus master data | `source_backend_objects = SRC_PO_HEADERS, SRC_PO_LINES, SRC_SUPPLIERS, SRC_BUYERS, SRC_ITEMS, SRC_ORGS` |
| 5 | What fact pattern should be used? | 1. Transaction fact; 2. Periodic snapshot; 3. Accumulating snapshot; 4. Aggregate fact; 5. Factless fact | 1. Transaction fact | `fact_pattern = transaction fact` |
| 6 | What should the fact grain be? | 1. Purchase order header; 2. Purchase order line; 3. Supplier and month; 4. Item and month; 5. Organization and month | 2. Purchase order line | `reporting_grain = one row per purchase order line per accounting date` |
| 7 | Which dimensions should be included? | 1. Supplier, buyer, item, org, date; 2. Supplier and date only; 3. Item and date only; 4. Org and date only; 5. Custom set | 1. Supplier, buyer, item, org, date, plus status and currency | `dimensions = supplier, buyer, item, org, accounting date, PO status, currency, refresh run` |
| 8 | Which measures should be included? | 1. Ordered amount only; 2. Ordered, received, invoiced, and open amount; 3. Quantity only; 4. Custom KPIs; 5. Not sure | 2. Ordered, received, invoiced, and open amount, plus ordered quantity | `measures = ordered_qty, ordered_amt, received_amt, invoiced_amt, open_amt` |
| 9 | Which refresh mode should be generated? | 1. Full refresh only; 2. Incremental only; 3. Full and incremental; 4. CDC; 5. Partition refresh | 3. Full and incremental | `refresh_mode = full and incremental by source last_update_date` |
| 10 | Which semantic model target should be generated? | 1. OAC SMML base spec; 2. Importable OAC SMML patch; 3. Snowflake semantic view; 4. Custom semantic YAML; 5. Skip semantic model | 1. OAC SMML base spec | `semantic_model_target = Oracle Analytics Cloud SMML base spec and semantic contract` |
| 11 | Which GitHub repository should host semantic artifacts? | 1. Existing GitHub URL; 2. Existing owner/repo; 3. New repository later; 4. Organization repo; 5. Placeholder | 2. Existing owner/repo | `oac_github_repository = ihrushi/adaptive-analytics-accelerator` |
| 12 | Which branch and path should be used? | 1. main / semantic; 2. main / semantic/<subject>; 3. develop / semantic; 4. User-defined path; 5. Decide later | 2. main / semantic/procurement-spend | `oac_github_branch = main`, `oac_github_path = semantic/procurement-spend` |

## Corrections

No corrections were made during this quick trial because the answers were
assistant-selected for demonstration.

## Output Impact

The DDL, PL/SQL package, and semantic contract were generated from the normalized
requirement-state values above. In a live user run, this file should preserve the
actual user answers and any corrections made during the interview.

Future corrections should be appended here and summarized in
`docs/iteration_history.md` with the next artifact revision.
