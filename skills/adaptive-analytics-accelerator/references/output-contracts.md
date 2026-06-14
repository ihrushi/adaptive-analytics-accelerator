# Output Contracts

Project: `adaptive-analytics-accelerator`

Use these contracts when generating deliverables.

Base every deliverable on the live requirement state captured in the current user session. Bundled examples and previous trial answers are not authoritative. If a deliverable would depend on an unanswered requirement, ask the next question instead of filling the gap from an example. Keep a question-and-answer log and iteration history so the generated files can be traced back to the user's choices, corrections, and regenerated revisions.

## Two-Part Primary Deliverable

Unless the user explicitly asks for a narrower artifact, produce both parts:

Part 1: SQL and PL/SQL dimensional implementation.

- SQL DDL that creates the dimensional reporting schema.
- PL/SQL package specification and body that extract, stage, transform, audit,
  and load data from the source backend into the dimensional schema.
- Mermaid ER/star-schema diagram showing facts, dimensions, keys, relationships,
  and fact grain.

Part 2: SMML / Semantic Model BI component delivery.

- Oracle Analytics Cloud Semantic Model Markup Language base spec, semantic
  contract, or baseline patch plan.
- Physical, logical, and presentation model mapping from the Part 1 dimensional
  schema.
- GitHub repository, branch, and folder path for the OAC SMML artifacts.
- Subject area, measures, dimensions, hierarchies, presentation folders,
  synonyms, security assumptions, and validation guidance.

Interview record:

- A documentation file that logs each question asked, numbered options when
  offered, the user answer, any later correction, and the normalized
  requirement-state value used by the model generator.
- A revision history file that records answer-set versions, artifact revisions,
  changed questions, impact analysis, stale artifacts, regenerated artifacts,
  and validation performed.

Do not treat Part 2 as an optional downstream export in the standard workflow.
Only skip Part 2 when the user explicitly asks for Part 1 only or another
narrower deliverable.

All Part 1 and Part 2 artifacts must be derived from the current user's selected
source system, functional domain, reporting subject, grain, dimensions, and
measures. Do not reuse the bundled EBS GL trial balance source tables, filters,
object names, or package names unless the live confirmed scope is EBS R12 GL
trial balance.

## Dimensional Model Design

Include:

- Confirmed scope and assumptions.
- Explicit note that the design is based on the current user's live answers.
- Link or reference to the question-and-answer log used to derive the design.
- Link or reference to the iteration history when the output is a regenerated
  revision.
- Link or reference to the dimensional ER/star-schema diagram.
- Fact grain stated before table names.
- Fact table and dimension list.
- Key measures and formulas.
- Drilldown limitations.
- Refresh and audit strategy.
- Performance notes: partitioning, indexes, uniqueness.

## Part 1: SQL and PL/SQL Artifacts

Place files under:

```text
sql/ddl/
sql/packages/
docs/
docs/dimensional_model_er_diagram.md
docs/question_answer_log.md
docs/iteration_history.md
```

DDL should include:

- Object names derived from the selected domain and reporting subject.
- Names that follow one consistent convention across tables, columns,
  constraints, indexes, views, package names, docs, and semantic artifacts.
- Sequences or identity strategy.
- Dimension tables.
- Fact tables.
- Staging table when a refresh package is used.
- Audit/control table or run dimension for refresh observability.
- Primary keys, unique constraints, foreign keys, checks, and indexes.
- Natural/alternate keys on dimensions.
- A fact-grain unique constraint or a documented append-only exception.
- Check constraints for confirmed code values, flags, statuses, date ranges,
  counts, and measure sign/formula rules.
- Supporting indexes for foreign keys, merge keys, and source deduplication.
- Reporting view when useful.

PL/SQL package should include:

- Package specification and body in separate files, named from the selected reporting subject.
- A reusable public refresh entry point.
- Full and incremental refresh procedures when requested.
- Input validation.
- Source extraction SQL from the confirmed backend objects.
- Transformation logic that maps source fields into dimensional keys and measures.
- Static/reference dimension seeding.
- Runtime dimension upserts.
- Fact staging and merge/delete logic.
- Refresh audit status, counts, and errors.

Runbook should include:

- Execution order.
- Example refresh calls.
- Dimensional ER/star-schema diagram reference.
- Source table assumptions.
- Balance formulas.
- Question-and-answer log reference.
- Iteration history reference.
- Known limitations.

## Part 2: SMML / Semantic Model BI Component

Create a semantic-model export only after the target dialect is confirmed.

Include:

- Target dialect and version or tool name.
- Source dimensional model and fact grain.
- BI delivery requirement state gathered through the OAC SMML question flow.
- GitHub repository URL or `owner/repo`, branch, and folder path.
- Logical tables mapped to physical fact and dimension tables.
- Relationships and join keys.
- Dimensions with descriptions, data types, synonyms, and source columns.
- Facts and metrics with formulas, aggregation behavior, units, and business definitions.
- Time dimensions and default date grain where applicable.
- Filters, access assumptions, and row-level security notes when provided by the user.
- Verified query examples only when they can be grounded in the live model.

If the target is Oracle Analytics Semantic Model Markup Language (SMML):

- Treat SMML as JSON-based design-time semantic model source.
- Ask the OAC SMML BI delivery questions before creating the base spec or files.
- Ask for the GitHub repository, branch, and folder path because OAC Semantic Modeler uses Git-compatible repositories for SMML collaboration and source control.
- Generate directly importable SMML only when an Oracle-exported `.zip`, Git-cloned SMML project, or `rpdtojson` folder is supplied as the baseline.
- Preserve the baseline folder structure, object names, and required keys from Oracle Semantic Modeler.
- Add or patch physical, logical, presentation, calculation, join, and source-mapping objects based on the live dimensional model.
- If no baseline is available, create an OAC SMML base spec and semantic contract JSON plus an implementation README instead of claiming to produce importable SMML.
- Instruct the user to run Oracle Semantic Modeler Check Consistency and Advanced Check before deployment.
- Include GitHub placement instructions for the SMML project or semantic contract.

The OAC SMML base spec should include:

- Semantic model name, business model name, and subject area name.
- Physical layer object strategy and source connection placeholders.
- Logical fact and dimension tables.
- Joins, cardinality, and content level notes.
- Measure catalog with formulas, aggregation, sign convention, and units.
- Dimension attributes, hierarchies, display folders, and hidden key guidance.
- Presentation-layer folders, display names, and descriptions.
- Synonyms and aliases when requested.
- Security assumptions and row/object-level access notes.
- GitHub repository, branch, and semantic-model folder path.
- Validation checklist for Check Consistency, Advanced Check, Git workflow, and
  optional `jsontorpd`.

Map the dimensional model to Oracle Analytics semantic layers as follows:

```text
source database/view     -> physical layer table or alias
fact table/view          -> logical fact table and presentation fact folder
dimension table/view     -> logical dimension table and presentation dimension folder
foreign keys             -> physical/logical joins
numeric additive fields  -> measures with aggregation rules
business KPIs           -> calculated measures
categorical attributes  -> dimension attributes
period/date attributes   -> time dimension attributes
```

If the target is Snowflake Semantic Views YAML, generate a YAML file that can be uploaded or adapted for Snowflake semantic views, and map:

```text
fact table / dimensions -> logical tables
foreign keys            -> relationships
numeric additive fields -> facts
business KPIs           -> metrics
categorical attributes  -> dimensions
date attributes         -> time dimensions where supported
```

Do not invent business synonyms, KPI definitions, filters, or verified queries. Ask follow-up questions when those definitions are missing.

## Validation Checklist

Run static checks:

```bash
git diff --check
rg -n "\b[a-zA-Z][a-zA-Z0-9_]{30,}\b" sql docs
```

Manually inspect Oracle object names because quoted text and prose may appear in the regex result. Keep generated database object names within 30 characters unless the target database version and standards explicitly allow longer names.

If Oracle client access exists:

```sql
@sql/ddl/<file>.sql
@sql/packages/<package>.pks
@sql/packages/<package>.pkb

SELECT name, type, line, position, text
FROM user_errors
WHERE name IN ('<GENERATED_PACKAGE_NAME>')
ORDER BY name, type, sequence;
```
