# adaptive-analytics-accelerator

Project: `adaptive-analytics-accelerator`

Reusable reporting accelerator skill for building dimensional reporting models,
SQL DDL, PL/SQL extraction/transformation packages, and Oracle Analytics Cloud
Semantic Model Markup Language (SMML) base specs from live user requirements.

## Credits

Created by Hrushikesh Khopkar.

## Skill Scope

`adaptive-analytics-accelerator` is generic. It is not limited to EBS R12 GL
trial balance. The skill asks the user to choose the functional domain, source
backend, source objects, grain, dimensions, measures, refresh rules, and OAC
semantic model requirements, then generates artifacts for those choices.

## Bundled Sample Assets

- Sample dimensional model DDL:
  `sql/ddl/001_gl_trial_balance_dim_model.sql`
- Sample PL/SQL package specification:
  `sql/packages/xxrg_gl_tb_refresh_pkg.pks`
- Sample PL/SQL package body:
  `sql/packages/xxrg_gl_tb_refresh_pkg.pkb`
- Sample design and runbook:
  `docs/gl_trial_balance_dimensional_model.md`
- Sample semantic model contract for Oracle Analytics SMML:
  `semantic/gl_trial_balance.semantic-contract.json`
- `adaptive-analytics-accelerator` skill package:
  `skills/adaptive-analytics-accelerator`

The GL trial balance files are example assets from an early trial run. They are
not the default skill behavior and should be copied only when the live user
selects that same source and reporting subject.

## Reusable Skill

The `adaptive-analytics-accelerator` skill is the branded reusable package for
the accelerator workflow, including sequential requirement interviews,
dimensional modeling, SQL DDL generation, and PL/SQL extraction/transformation
package generation.

The primary skill output has two parts:

Part 1: SQL and PL/SQL dimensional implementation.

- A confirmed reporting requirement state captured through live questions.
- SQL DDL for the dimensional reporting schema.
- PL/SQL package specification and body for extracting, transforming, auditing,
  and loading source backend data into the dimensional schema.
- Mermaid ER/star-schema diagram for a birds-eye visual of facts, dimensions,
  keys, and relationships.
- Question-and-answer log plus iteration history for requirement traceability.
- Naming-convention and dimensional-integrity checks before the DDL is treated
  as final.

Part 2: SMML / Semantic Model BI component delivery.

- A second sequential question set for Oracle Analytics Cloud semantic delivery.
- GitHub repository, branch, and folder path for the OAC SMML artifacts.
- Oracle Analytics Semantic Model Markup Language (SMML) base spec, semantic
  contract, or baseline patch plan.
- Semantic model name, subject area, physical source strategy, logical facts and
  dimensions, joins, measures, hierarchies, presentation folders, synonyms,
  security assumptions, and validation/deployment guidance.

PDF/zip transport packaging is an optional delivery layer on top of Part 1 and
Part 2.

## Iterative Fine Tuning

Generated outputs are expected to evolve after user review. The skill now keeps
the interview and revision trail as first-class artifacts:

- `docs/question_answer_log.md` records each question, selected option, free-form
  answer, correction, and normalized requirement-state value.
- `docs/iteration_history.md` records artifact revisions such as `r001`, `r002`,
  changed questions, impact analysis, stale artifacts, regenerated files, and
  validation performed.

When a user changes an earlier answer, the skill should create a new artifact
revision instead of overwriting the previous package unless overwrite is
explicitly requested.

The current GL trial balance model includes a GitHub-ready semantic contract in:

```text
semantic/gl_trial_balance.semantic-contract.json
```

For an importable Oracle Analytics SMML model, capture the target GitHub
repository first, then start from an exported or Git-cloned Semantic Modeler
project and use the semantic contract to patch the Oracle JSON/SMML files.
Oracle SMML file structure should come from Semantic Modeler, `rpdtojson`, or an
exported semantic model archive, not from a guessed file layout.

Version information is maintained in:

```text
skills/adaptive-analytics-accelerator/VERSION.md
```

## Sample Execution Order

```sql
@sql/ddl/001_gl_trial_balance_dim_model.sql
@sql/packages/xxrg_gl_tb_refresh_pkg.pks
@sql/packages/xxrg_gl_tb_refresh_pkg.pkb
```

The sample package refreshes account-type-level GL trial balance balances for
one ledger and one accounting period from EBS R12 source tables. Other domains
must generate their own DDL and PL/SQL from the live discovery answers.
