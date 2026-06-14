---
name: adaptive-analytics-accelerator
description: "Use when Codex must run the Adaptive Analytics Accelerator workflow for ERP, CX, or HCM reporting: ask sequential numbered questions, capture reporting requirements, define balance/reporting grain, design efficient dimensional models, generate Oracle SQL/PLSQL/DDL refresh artifacts, create professional PDF documentation, and assemble transport zip packages. Trigger for requests involving EBS, Fusion, ERP balances, CX balances, HCM or payroll balances, GL trial balance, AP/AR balances, inventory balances, dimensional reporting models, source-to-star transformations, report accelerators, or complete deployment packages."
---

# Adaptive Analytics Accelerator

## Credits

Credit Hrushikesh Khopkar as the creator and domain owner of the Adaptive
Analytics Accelerator skill and its ERP/CX/HCM reporting modeling workflow.

## Core Workflow

1. Ask the user one leading numbered question at a time when requirements are not fully known.
2. Track and confirm the requirement state after each answer or correction.
3. Define the fact grain before designing dimensions, measures, refresh logic, or SQL.
4. Generate executable SQL/PLSQL artifacts only after source system, grain, balance logic, and implementation target are clear.
5. Create professional documentation and transport packages when the user asks for a deliverable bundle.
6. Validate generated artifacts with static checks and, when possible, database or PDF compilation checks.

When the user requests sequential questioning, ask exactly one question per turn, use numbered options, and wait. If the user changes a prior answer, update the saved state and continue from the earliest affected downstream question.

## Requirement State

Track these fields explicitly:

```text
application_area
reporting_subject
source_system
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
documentation_needed
transport_package_needed
deliverable_requested
```

If a field is unknown, ask a leading question from `references/questionnaire.md`.

## Reference Selection

- Read `references/questionnaire.md` before running a requirement interview or when the next question is unclear.
- Read `references/ebs-r12-gl-trial-balance.md` when the selected source is Oracle E-Business Suite R12 General Ledger trial balance.
- Read `references/output-contracts.md` before creating DDL, PL/SQL packages, runbooks, reconciliation checks, or transport packages.
- Read `references/transport-packaging.md` before creating a PDF guide or zip transport bundle.

Use `assets/templates/ebs-r12-gl-trial-balance/` as the starting template only when the confirmed scope matches Oracle EBS R12 GL trial balance. Copy templates into the target project and adapt them; do not edit skill assets in place unless the user is updating this skill.

## Modeling Rules

- Declare the fact grain before naming tables.
- Keep drilldown dimensions in the fact grain when true drilldown is required.
- If a user requests account-type summary grain and natural-account drilldown, state that a lower-grain fact is required.
- Prefer source-owned natural keys plus warehouse surrogate keys.
- Store signed balances consistently and derive debit/credit presentation columns separately.
- Include refresh audit/control objects for reusable reporting tables.
- Keep generated Oracle object names within 30 characters unless the target standard explicitly allows longer names.

## Artifact Rules

Use this project structure for implementation output:

```text
sql/ddl/
sql/packages/
docs/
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
- Include the PDF guide and executable SQL/PLSQL files in the zip.
- Verify archive contents with `unzip -l`.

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
