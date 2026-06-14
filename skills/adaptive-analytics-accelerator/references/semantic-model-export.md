# Semantic Model / SMML Export

Project: `adaptive-analytics-accelerator`

Use this reference for Part 2 of the primary delivery: converting the Part 1
dimensional model into Oracle Analytics Cloud SMML, a semantic contract, an
SMML base spec, or another BI semantic-layer model for GitHub.

## Target Selection

SMML can mean different things across teams and tools. Ask the user to confirm
the target:

1. Oracle Analytics Semantic Model Markup Language (SMML)
2. Snowflake Semantic Views YAML
3. Another vendor semantic model format
4. Custom organization-defined SMML/YAML schema
5. Not sure yet

Do not generate final semantic-model files until the target is known. If the
target is custom, ask for an example file, schema, or required top-level keys.

## Oracle Analytics SMML

Oracle Analytics Semantic Modeler uses Semantic Model Markup Language (SMML),
a JSON-based design-time representation of semantic model objects. Oracle's
current documentation says semantic models are made up of SMML files, can be
managed in Git-compatible repositories such as GitHub, and can be exported as
semantic model archives or generated from `.rpd` files by `rpdtojson`.

Use Oracle Analytics SMML as the primary target when the user mentions:

- Oracle Analytics Cloud
- Semantic Modeler
- SMML
- RPD migration
- GitHub semantic model source control
- OAC governed semantic models

## OAC BI Delivery Question Flow

For the standard two-part workflow, ask the Oracle Analytics Cloud questions in
`questionnaire.md` after the Part 1 dimensional schema grain and source objects
are clear. Capture these fields before writing an SMML base spec:

- BI component output type: base spec, semantic contract, patch plan, or
  importable baseline update.
- Semantic model starting point: new model, exported `.zip`, Git-cloned SMML
  project, `rpdtojson` output, or existing deployed model.
- Semantic model name, business model name, and subject area name.
- Physical-layer strategy: reporting views, dimensional tables, source tables,
  or existing physical objects.
- Logical model strategy: one fact, multiple facts, conformed dimensions,
  snowflake dimensions, bridges, or existing baseline joins.
- Measure strategy: stored measures, calculated KPIs, signed balances,
  debit/credit presentation measures, semi-additive balances, and metric catalog.
- Time model: accounting period, fiscal calendar, calendar date, or mixed time.
- Hierarchies and content levels.
- Presentation-layer folder layout and display names.
- Synonyms, business aliases, and natural-language terms.
- Row-level security and object-level access assumptions.
- GitHub repository URL or `owner/repo`, branch, and folder path for the SMML
  artifacts.
- Validation target: Check Consistency, Advanced Check, `jsontorpd`, and GitHub workflow.

If any of these fields materially affect the semantic model and remain unknown,
ask the next numbered question instead of creating final SMML or the base spec.
Skip Part 2 only when the user explicitly asks for Part 1 only or another
narrower deliverable.

## GitHub Repository Requirement

For OAC SMML, capture the GitHub repository before finalizing Part 2 because
Oracle Analytics Cloud Semantic Modeler can use Git-compatible repositories for
SMML collaboration and source control.

Ask for:

- GitHub repository URL, SSH remote, or `owner/repo`.
- Branch to use for the semantic model.
- Folder path for the SMML project or base spec.
- Whether the repository is personal, team, or organization-owned.
- Whether OAC will connect by HTTPS token or SSH key, if deployment guidance is
  requested.

If the user does not yet have a repository, generate the Part 2 base spec with a
clear placeholder and include a setup task. Do not label the OAC SMML delivery
as operationally ready until the GitHub repository is known.

## Oracle Baseline Requirement

For importable Oracle Analytics SMML, ask which baseline is available:

1. Exported Semantic Modeler `.zip`
2. Git-cloned Oracle Analytics SMML project folder
3. `rpdtojson` output generated from an existing `.rpd`
4. No baseline yet; create a semantic contract first
5. User will provide the baseline later
6. Not sure yet

If a baseline exists, patch that project structure. Preserve its file layout,
required keys, object naming conventions, connection objects, and any Oracle
metadata that is not directly owned by the generated reporting model.

If no baseline exists, generate a semantic contract JSON plus a README. The
contract is GitHub-ready and can later be applied to a real Oracle-exported SMML
project. Do not claim the contract is directly importable SMML.

## Oracle Conversion Workflow

1. Confirm the live dimensional model, fact grain, metrics, dimensions, joins,
   subject area, and GitHub target path.
2. Confirm the OAC BI delivery question flow answers.
3. Confirm the GitHub repository, branch, and folder path for the OAC SMML project.
4. If creating importable Oracle SMML, inspect the supplied Oracle SMML baseline
   before editing it.
5. Map physical reporting tables or reporting views into physical layer objects.
6. Map fact and dimension tables into logical layer objects.
7. Create presentation objects with business-facing names.
8. Add measures, formulas, aggregations, units, descriptions, synonyms, and
   source lineage from the live requirement state.
9. Keep audit, staging, and refresh-control tables hidden unless the user wants
   operational monitoring in the semantic model.
10. Write files into the confirmed GitHub path, usually `semantic/`,
   `smml/`, or `models/semantic/`.
11. Ask the user to validate in Oracle Semantic Modeler with Check Consistency
   and Advanced Check before deployment.

## Oracle Utility Commands

Use these only when the user's Oracle environment has the required client tools:

```bash
rpdtojson -P <repository_password> -R <source.rpd> -D <target_json_path> -8
jsontorpd -P <repository_password> -R <target.rpd> -D <source_json_path>
```

Do not ask the user for repository passwords in chat. Use placeholders in docs
and tell the user to run the command locally or through their approved secret
handling process.

## Dimensional Mapping

Use this mapping from the generated dimensional model:

```text
source database/view     -> physical layer table or alias
fact table/view          -> logical fact table and presentation fact folder
dimension table/view     -> logical dimension table and presentation folder
foreign key              -> physical/logical join
surrogate key            -> join key, normally hidden from users
descriptive column       -> dimension attribute
period/date column       -> time dimension attribute
numeric stored value     -> measure source
business formula         -> calculated measure
row-level filter         -> security or logical filter, only when confirmed
```

Prefer exposing reporting views to the semantic model when they provide stable,
business-ready names and hide technical surrogate keys.

## Required Inputs

Before generating the semantic output, confirm:

- semantic model name and subject area name
- target dialect, GitHub repository, Git branch, and repository path
- Oracle SMML baseline path, if importable Oracle SMML is required
- physical database, schema, connection, table, and view names
- fact grain
- logical table names
- joins, cardinality, and driving tables
- metric formulas, aggregation rules, units, and signs
- dimension display names, descriptions, and hierarchies
- synonyms or business aliases, if natural-language querying is in scope
- security filters and data-access assumptions
- verified business questions and expected SQL, if required

## OAC SMML Base Spec Output

When no importable Oracle baseline is available, create a base spec that another
modeler can implement in Semantic Modeler. Include:

- Confirmed scope and source dimensional schema.
- OAC semantic model name, business model name, and subject area name.
- Physical layer mapping with connection placeholders and physical object list.
- Logical table design for facts and dimensions.
- Join map with cardinality and grain notes.
- Measure catalog with aggregation rule, formula, sign convention, and unit.
- Dimension attribute catalog with display names, descriptions, data types, and
  source columns.
- Time dimension and hierarchy requirements.
- Presentation-layer folders and visible/hidden columns.
- Synonyms and natural-language aliases when requested.
- Security assumptions and required follow-up decisions.
- Validation checklist for Check Consistency, Advanced Check, and Git workflow.
- GitHub repository, branch, path, and any remaining repository setup tasks.

Label the result clearly as an OAC SMML base spec when it is not direct
Oracle-importable SMML.

## Output Folder

Default to:

```text
semantic/
```

Recommended files when no importable Oracle SMML baseline is available:

```text
semantic/<model>.semantic-contract.json
semantic/README.md
semantic/oracle-analytics-smml/README.md
```

Recommended files when an Oracle baseline is available:

```text
semantic/oracle-analytics-smml/<oracle-exported-smml-files>
semantic/oracle-analytics-smml/README.md
semantic/<model>.semantic-contract.json
```

Use the user's requested GitHub path when provided.

## Generation Rules

- Base the semantic model only on the live confirmed dimensional model.
- Keep the semantic model aligned to the fact grain.
- Do not expose staging or audit tables as user-facing logical tables unless
  requested.
- Include refresh-run fields only as technical metadata unless the user wants
  operational reporting.
- Prefer business-facing names over raw physical column names.
- Preserve source lineage by including physical table and column references.
- Include descriptions that explain formulas, signs, grain, and expected usage.
- Do not invent business synonyms, KPI definitions, filters, security rules, or
  verified queries.

## Validation

At minimum:

```bash
git diff --check
```

For semantic contracts, validate JSON syntax. For YAML targets, validate YAML
syntax. For Oracle SMML, run Oracle Semantic Modeler Check Consistency and
Advanced Check before deployment. If `jsontorpd` is available, a successful
conversion to `.rpd` is a stronger local validation signal.

## Official References

- Oracle Cloud: Building Semantic Models in Oracle Analytics Cloud:
  `https://docs.oracle.com/en/cloud/paas/analytics-cloud/acmdg/index.html`
- Oracle Semantic Modeler management topics include JSON/SMML generation from
  `.rpd`, exporting semantic models, and generating `.rpd` from JSON/SMML.
- Snowflake Semantic Views documentation, only when Snowflake is selected:
  `https://docs.snowflake.com/en/user-guide/views-semantic/overview`
