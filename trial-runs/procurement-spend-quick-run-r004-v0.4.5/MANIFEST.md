# Adaptive Analytics Accelerator - Quick Trial Manifest

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

Version: `0.4.5-quick-trial`

Artifact revision: `r004`

Date: 2026-06-14

## Purpose

This folder is a quick generated trial package for ERP Procurement spend
analytics. It shows the type of files the skill produces after the user answers
the live discovery questions.

## Contents

```text
docs/CONFIRMED_SCOPE.md
docs/dimensional_model_er_diagram.md
docs/question_answer_log.md
docs/iteration_history.md
docs/dimensional_model_integrity_review.md
docs/naming_conventions_review.md
sql/ddl/001_procurement_spend_dim_model.sql
sql/packages/aa_po_spend_refresh_pkg.pks
sql/packages/aa_po_spend_refresh_pkg.pkb
semantic/procurement_spend.semantic-contract.json
semantic/oracle-analytics-smml/README.md
```

## SQL Execution Order

```sql
@sql/ddl/001_procurement_spend_dim_model.sql
@sql/packages/aa_po_spend_refresh_pkg.pks
@sql/packages/aa_po_spend_refresh_pkg.pkb
```

## Dimensional ER Diagram

The file `docs/dimensional_model_er_diagram.md` contains a Mermaid ER diagram
showing the procurement spend star schema, including the central fact table,
dimensions, primary keys, foreign keys, and fact grain.

## Example Refresh Calls

```sql
EXEC aa_po_spend_refresh_pkg.refresh_full(
  p_from_date => DATE '2026-01-01',
  p_to_date   => DATE '2026-06-30'
);

EXEC aa_po_spend_refresh_pkg.refresh_incremental(
  p_since_date => SYSDATE - 1
);
```

## Source Assumptions

The generated PL/SQL expects the source schema to expose these trial objects:

- `SRC_PO_HEADERS`
- `SRC_PO_LINES`
- `SRC_SUPPLIERS`
- `SRC_BUYERS`
- `SRC_ITEMS`
- `SRC_ORGS`

In a real run, these source objects would be replaced by the user's confirmed
source backend tables, views, APIs, files, or staging feeds.

## Question and Answer Log

The file `docs/question_answer_log.md` records the questions, selected answers,
corrections, and normalized requirement-state values used to generate this
package.

## Iteration History

The file `docs/iteration_history.md` records artifact revision `r001`, the
baseline answer set, later artifact revisions, validation performed, and how
future changed-answer fine-tuning should produce later revisions without
deleting earlier outputs.

## Dimensional Model Integrity Review

The file `docs/dimensional_model_integrity_review.md` records the key,
constraint, staging, index, and validation review for the generated dimensional
model.

## Naming Conventions Review

The file `docs/naming_conventions_review.md` records the naming standard used
for table, column, key, timestamp, package, and semantic-model references. It
also records the `r003` naming corrections.

## Semantic Model Output

The semantic contract is GitHub-ready but is not a directly importable Oracle
SMML project because no Oracle Semantic Modeler baseline export was supplied.
The target placement is:

```text
Repository: ihrushi/adaptive-analytics-accelerator
Branch: main
Path: semantic/procurement-spend
```
