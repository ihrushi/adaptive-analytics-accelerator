# Adaptive Analytics Accelerator - Quick Trial Scope

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

## Trial Purpose

This quick run demonstrates that the skill can generate a dimensional reporting
package from live requirement choices outside the bundled EBS R12 GL trial
balance sample.

## Self-Selected Answers for Trial

- Functional domain: ERP Procurement
- Reporting subject: Procurement spend analytics
- Source system: Custom Oracle ERP procurement schema
- Source backend technology: Oracle Database
- Source backend objects:
  - `SRC_PO_HEADERS`
  - `SRC_PO_LINES`
  - `SRC_SUPPLIERS`
  - `SRC_BUYERS`
  - `SRC_ITEMS`
  - `SRC_ORGS`
- Target database: Oracle Database 19c or later
- Fact pattern: Transaction fact
- Fact grain: One row per purchase order line per accounting date
- Dimensions: Supplier, buyer, item, organization, accounting date, purchase
  order status, currency, refresh run
- Measures:
  - Ordered quantity
  - Ordered amount
  - Received amount
  - Invoiced amount
  - Open amount
- Refresh mode: Full refresh and incremental refresh by source `last_update_date`
- Part 2 semantic target: Oracle Analytics Cloud semantic model base spec and
  semantic contract
- GitHub target for semantic files:
  - Repository: `ihrushi/adaptive-analytics-accelerator`
  - Branch: `main`
  - Path: `semantic/procurement-spend`

## Generated Output

The trial generated:

- SQL DDL for procurement spend dimensional tables and reporting view
- PL/SQL package specification and body for staging, dimension upsert, fact
  load, and refresh audit
- Dimensional ER/star-schema diagram for a birds-eye visual of the model
- OAC semantic contract JSON for later Semantic Modeler implementation
- OAC SMML implementation README because no Oracle-exported SMML baseline was
  supplied
- Question-and-answer log for requirement traceability
- Iteration history showing the baseline artifact revision `r001` and the
  integrity hardening artifact revision `r002`
- Dimensional model integrity review
- Naming conventions review showing artifact revision `r003`
- Dimensional ER diagram showing artifact revision `r004`

## Important Note

This trial is intentionally not based on GL, EBS, trial balance, ledger, account
type, or the `XXRG` sample package. It uses procurement-specific source objects,
dimension names, measures, and package names.
