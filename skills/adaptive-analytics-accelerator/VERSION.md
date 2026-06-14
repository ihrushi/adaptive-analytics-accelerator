# Version

Skill: `adaptive-analytics-accelerator`

Current version: 0.4.5

Versioning scheme: semantic versioning.

Update protocol:

- Patch: wording, question-bank, validation, transport, or template refinements.
- Minor: new ERP/CX/HCM module, source-system pattern, or artifact template.
- Major: incompatible workflow, package layout, or artifact contract change.

## 0.4.5 - 2026-06-14

- Added a required dimensional ER/star-schema diagram artifact for generated
  model packages.
- Added Mermaid diagram guidance so users get a birds-eye visual of fact tables,
  dimensions, keys, relationships, and fact grain.

## 0.4.4 - 2026-06-14

- Added a naming-convention checklist for table, column, key, constraint, index,
  view, PL/SQL package, file, and semantic-object names.
- Strengthened generated-output rules to keep naming consistent across SQL,
  documentation, manifests, and semantic contracts.

## 0.4.3 - 2026-06-14

- Added a dimensional data-model integrity checklist covering primary keys,
  natural/alternate keys, fact-grain uniqueness, foreign keys, check
  constraints, and supporting indexes.
- Strengthened DDL output expectations for generated dimensional models.

## 0.4.2 - 2026-06-14

- Added an iterative revision workflow for changed answers and fine tuning after
  users review generated output.
- Added artifact revisions, answer-set versioning, stale-artifact impact
  analysis, and `docs/iteration_history.md` as a required generated record.

## 0.4.1 - 2026-06-14

- Added a required generated question-and-answer log so every output package
  records questions asked, user answers, corrections, and normalized
  requirement-state values.

## 0.4.0 - 2026-06-14

- Generalized the Part 1 SQL DDL and PL/SQL workflow for any source backend, functional domain, grain, dimensions, and measures.
- Added universal source and reporting discovery questions.
- Added generic dimensional delivery guidance and marked EBS R12 GL trial balance assets as sample-only.

## 0.3.3 - 2026-06-14

- Added GitHub repository, branch, and folder-path discovery as a required Part 2 OAC SMML readiness step.

## 0.3.2 - 2026-06-14

- Tagged Markdown documentation with the canonical `adaptive-analytics-accelerator` skill/package name.

## 0.3.1 - 2026-06-14

- Reframed the standard delivery as Part 1 SQL/PLSQL implementation plus Part 2 SMML/Semantic Model delivery.
- Removed wording that treated SMML as an optional downstream export in the standard workflow.

## 0.3.0 - 2026-06-14

- Added BI component delivery question flow for Oracle Analytics Cloud Semantic Model Markup Language base specs.
- Added OAC SMML base spec output contract covering physical, logical, presentation, measures, hierarchies, security, synonyms, and validation.

## 0.2.2 - 2026-06-14

- Clarified the primary skill contract as live reporting discovery followed by SQL DDL and PL/SQL extraction/transformation package generation.
- Added source backend objects and extraction/transformation rules to the tracked requirement state.

## 0.2.1 - 2026-06-14

- Standardized SMML expansion as Semantic Model Markup Language.

## 0.2.0 - 2026-06-14

- Added Oracle Analytics Semantic Model Markup Language (SMML) export workflow.
- Added target-dialect discovery questions, Oracle SMML baseline handling, and fallback semantic contract output.
- Added output contract for publishing semantic-model artifacts to GitHub.

## 0.1.3 - 2026-06-14

- Clarified that prior answers and bundled EBS GL artifacts are trial/sample context only.
- Added guardrails requiring live user answers to drive each dimensional model and implementation.

## 0.1.2 - 2026-06-14

- Standardized project/package references on `adaptive-analytics-accelerator`.
- Renamed transport package templates away from the original project name.

## 0.1.1 - 2026-06-14

- Removed legacy skill package and old-name references.
- Standardized reusable workflow references on `adaptive-analytics-accelerator`.

## 0.1.0 - 2026-06-14

- Initial `adaptive-analytics-accelerator` skill package.
- Added sequential numbered-question workflow for ERP/CX/HCM reporting discovery.
- Added EBS R12 GL trial balance dimensional model and SQL/PLSQL templates.
- Added professional PDF and zip transport-package pattern.
- Added explicit creator/domain-owner credit to Hrushikesh Khopkar.
