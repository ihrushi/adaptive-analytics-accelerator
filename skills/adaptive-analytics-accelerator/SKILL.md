---
name: adaptive-analytics-accelerator
description: "Use when Codex must run the adaptive-analytics-accelerator workflow for any ERP, CX, HCM, custom, or BI semantic delivery. Ask sequential numbered questions to identify the functional domain, reporting need, source backend, grain, dimensions, facts, measures, and Oracle Analytics Cloud semantic model requirements. Produce a two-part delivery: Part 1 SQL DDL plus PL/SQL extraction/transformation packages derived from the user's live choices, and Part 2 Oracle Analytics Cloud Semantic Model Markup Language (SMML) base spec, semantic contract, or baseline patch plan, with a dimensional ER/star-schema diagram, dimensional integrity checks, consistent table/column naming conventions, a question-and-answer log, and iterative revision history. Trigger for any source-to-star dimensional model, SQL DDL, PL/SQL ETL, OAC semantic model, SMML, BI component delivery, report accelerator, revision loop, changed answer, ER diagram, star schema diagram, model integrity review, naming convention review, or deployment package."
---

# adaptive-analytics-accelerator

Canonical skill name: `adaptive-analytics-accelerator`

## Credits

Credit Hrushikesh Khopkar as the creator and domain owner of the
`adaptive-analytics-accelerator` skill and its ERP/CX/HCM reporting modeling
workflow.

## Two-Part Primary Delivery Contract

The primary delivery has two parts:

Part 1: SQL and PL/SQL dimensional implementation.

- Ask leading numbered questions to identify the reporting need.
- Convert the confirmed answers into an efficient dimensional reporting model.
- Generate SQL DDL to create the dimensional schema.
- Generate PL/SQL packages to extract, stage, transform, and load source backend data into that dimensional schema.
- Generate a simple ER/star-schema diagram that gives a birds-eye view of the fact table, dimensions, keys, and relationships.
- Derive object names, source SQL, dimensions, measures, keys, indexes, and package logic from the user's live source and functional-domain choices.

Part 2: SMML / Semantic Model BI component delivery.

- Ask leading numbered questions to identify the Oracle Analytics Cloud semantic model need.
- Map the Part 1 dimensional schema into OAC physical, logical, and presentation model requirements.
- Capture the GitHub repository, branch, and path that will host the OAC SMML artifacts because OAC Semantic Modeler works with Git-compatible repositories.
- Generate an OAC Semantic Model Markup Language base spec, semantic contract, or baseline patch plan.
- Include subject area, presentation folders, measures, hierarchies, synonyms, security assumptions, and validation/deployment guidance.

Treat documentation, PDF transport packaging, and GitHub publishing as optional
delivery layers on top of Part 1 and Part 2. Do not describe Part 2 as optional
unless the user explicitly asks for Part 1 only or another narrower deliverable.

## Core Workflow

1. Ask the user one leading numbered question at a time when requirements are not fully known.
2. Track and confirm the requirement state after each answer or correction.
3. Maintain a question-and-answer log that records each question, numbered options when offered, the user's answer, any corrected answer, and the normalized requirement-state value.
4. Maintain an iteration history with answer-set version, artifact revision, changed questions, impact analysis, and regenerated files.
5. Define the fact grain before designing dimensions, measures, refresh logic, or SQL.
6. Design the dimensional schema, including dimension tables, fact tables, staging objects, keys, constraints, indexes, and reporting views.
7. Apply the dimensional integrity checklist before finalizing DDL: primary keys, natural/alternate keys, foreign keys, fact-grain uniqueness, required `NOT NULL` columns, check constraints, and supporting indexes.
8. Apply the naming-convention checklist before finalizing DDL: consistent table prefixes, role names, surrogate-key names, natural-key names, audit columns, constraint names, index names, and view names.
9. Generate a simple dimensional ER/star-schema diagram before final packaging so users can inspect the model visually.
10. Generate Part 1 executable SQL DDL and PL/SQL extraction/transformation/load packages only after source system, source backend objects, grain, balance logic, and implementation target are clear.
11. Ask the Part 2 OAC SMML / Semantic Model questions after the Part 1 dimensional schema scope is clear.
12. Generate Part 2 semantic model output, including Oracle Analytics Cloud Semantic Model Markup Language (SMML) base spec, semantic contract, or baseline patch plan after the OAC target and source project shape are confirmed.
13. Include the question-and-answer log and iteration history in generated documentation and transport packages so the requirement trail is auditable.
14. Create professional documentation and transport packages when the user asks for a deliverable bundle.
15. Validate generated artifacts with static checks and, when possible, database, SMML, or PDF checks.

When the user requests sequential questioning, ask exactly one question per turn, use numbered options, and wait. If the user changes a prior answer, update the saved state and continue from the earliest affected downstream question.

Do not assume or reuse answers from previous demonstrations, examples, tests, or earlier conversations. The EBS R12 GL trial balance assets bundled with this skill are examples and reusable starting templates only. Every live run must collect the current user's answers and build the dimensional model, SQL, documentation, and transport package from that live requirement state.

Do not default to GL trial balance, EBS, or any bundled template. Treat every
source system, module, entity, fact grain, dimension, measure, and refresh rule
as live user-selected scope. Use bundled templates only as examples or as a
copy/adapt starting point when the confirmed live scope matches that template.

Before creating a model or implementation artifact, summarize the live answers as "Confirmed Scope" and call out any assumptions. If critical fields are still unknown, continue the question flow instead of generating final artifacts.

When a user reviews output and changes an earlier answer, do not overwrite the
prior generated package unless explicitly asked. Create a new artifact revision,
mark the affected downstream artifacts as stale, ask only the newly required
follow-up questions, and regenerate from the revised answer set.

## Requirement State

Track these fields explicitly:

```text
application_area
reporting_subject
source_system
source_backend_objects
business_purpose
reporting_grain
time_basis
ledger_or_business_scope
currency_basis
balance_type
status_or_posting_rule
zero_balance_rule
summary_or_drilldown_level
implementation_target
refresh_mode
extraction_transform_rules
semantic_model_needed
semantic_model_target
semantic_model_output_path
question_answer_log_path
iteration_history_path
er_diagram_path
answer_set_version
artifact_revision
parent_artifact_revision
changed_questions
stale_artifacts
oac_smml_delivery_needed
oac_smml_baseline
oac_semantic_model_name
oac_subject_area
oac_physical_source_strategy
oac_business_model_strategy
oac_presentation_strategy
oac_measure_strategy
oac_hierarchy_strategy
oac_security_strategy
oac_synonym_strategy
oac_github_repository
oac_github_branch
oac_github_path
oac_validation_target
documentation_needed
transport_package_needed
deliverable_requested
```

If a field is unknown, ask a leading question from `references/questionnaire.md`. If the user provides a free-form answer instead of an option number, map it to the closest requirement state field and ask a clarifying question only when the mapping is ambiguous.

## Reference Selection

- Read `references/questionnaire.md` before running a requirement interview or when the next question is unclear.
- Read `references/iteration-versioning.md` when a user changes a prior answer, asks to fine tune generated output, requests another version, or wants to compare revisions.
- Read `references/generic-dimensional-delivery.md` before creating SQL DDL or PL/SQL packages for any source/domain.
- Read `references/data-model-integrity.md` before finalizing or reviewing dimensional DDL constraints, keys, indexes, or referential integrity.
- Read `references/naming-conventions.md` before finalizing or reviewing SQL table, column, constraint, index, view, package, file, or semantic object names.
- Read `references/dimensional-er-diagram.md` before generating or reviewing the dimensional ER/star-schema diagram.
- Read `references/ebs-r12-gl-trial-balance.md` when the selected source is Oracle E-Business Suite R12 General Ledger trial balance.
- Read `references/output-contracts.md` before creating DDL, PL/SQL packages, runbooks, reconciliation checks, or transport packages.
- Read `references/semantic-model-export.md` before asking OAC SMML BI delivery questions or creating an SMML, semantic-model YAML, semantic view, or BI semantic-layer artifact.
- Read `references/transport-packaging.md` before creating a PDF guide or zip transport bundle.

Use `assets/templates/ebs-r12-gl-trial-balance/` as a sample template only when
the live confirmed scope matches Oracle EBS R12 GL trial balance. Copy templates
into the target project and adapt them to the live answers; do not preserve
sample grain, filters, package names, object names, measures, or report text
when the user's answers require a different design. Do not edit skill assets in
place unless the user is updating this skill.

## Modeling Rules

- Declare the fact grain before naming tables.
- Keep drilldown dimensions in the fact grain when true drilldown is required.
- If a user requests account-type summary grain and natural-account drilldown, state that a lower-grain fact is required.
- Prefer source-owned natural keys plus warehouse surrogate keys.
- Store signed balances consistently and derive debit/credit presentation columns separately.
- Include refresh audit/control objects for reusable reporting tables.
- Keep generated Oracle object names within 30 characters unless the target standard explicitly allows longer names.
- Use one naming convention consistently across tables, columns, constraints,
  indexes, views, PL/SQL packages, documentation, and semantic-model artifacts.

## Artifact Rules

Use this project structure for implementation output:

```text
sql/ddl/
sql/packages/
docs/
docs/dimensional_model_er_diagram.md
docs/question_answer_log.md
docs/iteration_history.md
dist/
build/pdf/
```

For Oracle PL/SQL:

- Put default parameter values in the package specification, not repeated in the body.
- Avoid commits inside reusable refresh packages unless explicitly requested.
- Use `MERGE` for dimensional upserts.
- Use delete/insert for full fact refresh and `MERGE` plus stale-row cleanup for incremental refresh when practical.
- Include `SHOW ERRORS` after package specification and body scripts for SQL*Plus/SQLcl execution.

For PDF/zip transport packages:

- Use the report heading `Adaptive Analytics Accelerator`.
- Include explicit credit to Hrushikesh Khopkar.
- Include a manifest with version, scope, contents, execution order, assumptions, and deployment notes.
- Include the dimensional ER/star-schema diagram as a documentation artifact.
- Include the question-and-answer log and iteration history as documentation artifacts.
- Include the PDF guide and executable SQL/PLSQL files in the zip.
- Verify archive contents with `unzip -l`.

For SMML or semantic-model exports:

- Confirm the target dialect before generating files. If the user only says "SMML", ask whether they mean Oracle Analytics Semantic Model Markup Language (SMML), Snowflake Semantic Views YAML, another vendor format, or a custom organization schema.
- For importable Oracle Analytics SMML, ask for an exported Semantic Modeler `.zip`, a Git-cloned SMML project, or an `rpdtojson` output folder as the baseline. Patch that structure instead of inventing a proprietary object grammar.
- For OAC SMML, ask for the GitHub repository URL or `owner/repo`, branch, and semantic-model folder path before finalizing the base spec, semantic contract, or baseline patch plan.
- If no Oracle SMML baseline is available, generate a semantic contract and implementation instructions that can be applied to a Semantic Modeler export later.
- Base semantic tables, facts, dimensions, metrics, joins, synonyms, descriptions, and verified queries on the live dimensional model and the current user's business definitions.
- Store generated semantic-model files under a clear folder such as `semantic/`, `smml/`, or the path requested by the user.
- Include semantic-model files in Git commits and transport packages when requested.

## Versioning

When updating this skill package itself, update `VERSION.md` in the same change. Use semantic versioning:

- Patch: wording, question-bank, validation, or template refinements.
- Minor: new module, source-system pattern, or reusable artifact template.
- Major: incompatible workflow, package layout, or artifact contract change.

## Validation

At minimum, run:

```bash
git diff --check
python3 /Users/hrushikeshkhopkar/.codex/skills/.system/skill-creator/scripts/quick_validate.py <skill-path>
```

For generated SQL artifacts, also run a static object-name sweep and, when an Oracle connection exists, compile the DDL and packages and inspect `USER_ERRORS`.
