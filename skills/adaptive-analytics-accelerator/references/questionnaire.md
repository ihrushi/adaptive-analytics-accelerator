# Requirement Questionnaire

Project: `adaptive-analytics-accelerator`

Use this as a question bank. Ask one question at a time with numbered options, then wait.

The questions and options are discovery prompts, not fixed requirements. Do not reuse answers from demos, tests, prior chats, or bundled examples. Capture the current user's live answers and use only those answers to define the reporting grain, dimensions, source SQL, transformation logic, and deliverables.

If the user's answer changes an earlier selection, update the requirement state and revisit any downstream question affected by that change.

## Start

Which application area should we design the reporting model for?

1. ERP Financials
2. ERP Procurement / Payables
3. ERP Order Management / Receivables
4. ERP Projects
5. SCM Inventory / Costing
6. HCM Core HR
7. HCM Payroll
8. CX Sales
9. CX Service
10. Custom application / bespoke schema
11. Cross-domain enterprise reporting
12. Other / not sure

## Universal Source and Reporting Discovery

Use this section for every run before generating SQL DDL or PL/SQL. Ask these
questions for any selected application area, including custom or non-Oracle
sources.

Which source backend should be used?

1. Oracle Fusion Cloud application tables or extracts
2. Oracle E-Business Suite tables or views
3. Oracle custom schema or data mart
4. Non-Oracle relational database
5. Files or external extracts already staged in Oracle
6. API or application export to be staged first
7. Existing warehouse/star schema
8. Not sure yet

What source object details are available now?

1. Exact source table/view names and key columns
2. Source table/view names but keys need discovery
3. Source extract/file layout
4. API/export payload fields
5. Business descriptions only; technical objects unknown
6. Not sure yet

What type of reporting subject are we modeling?

1. Balance or snapshot reporting
2. Transaction or event reporting
3. Pipeline/status/lifecycle reporting
4. Master-data or hierarchy reporting
5. KPI summary or executive scorecard
6. Reconciliation or audit reporting
7. Other / not sure

What fact pattern best fits the reporting need?

1. Transaction fact: one row per source transaction/event
2. Periodic snapshot fact: one row per entity and period
3. Accumulating snapshot fact: one row per lifecycle instance
4. Aggregate fact: one row per confirmed summary grain
5. Factless fact: one row per coverage/eligibility/occurrence
6. Not sure yet

What grain should the primary fact table use?

1. Same grain as the source transaction/event
2. One row per business entity and reporting date
3. One row per business entity and accounting/operating period
4. One row per selected summary dimensions
5. Multiple facts at different grains
6. I will describe the exact grain
7. Not sure yet

Which dimensions should be included first?

1. Time/date plus core business entity dimensions
2. Organization, business unit, ledger, or territory dimensions
3. Product, item, service, or offering dimensions
4. Customer, supplier, person, or worker dimensions
5. Status, type, category, or hierarchy dimensions
6. All relevant dimensions from source
7. I will provide the dimension list
8. Not sure yet

Which measures should be included first?

1. Source numeric amounts/quantities only
2. Source measures plus calculated KPIs
3. Balance measures with opening, activity, and closing values
4. Counts, durations, and status aging metrics
5. Reconciliation/control metrics
6. I will provide a metric catalog
7. Not sure yet

What refresh mode should the PL/SQL package support?

1. Full refresh
2. Incremental refresh by date or last-update timestamp
3. Incremental refresh by period, ledger, business unit, or partition key
4. Full plus incremental refresh options
5. Append-only load with no update/delete
6. Not sure yet

What target object naming standard should be used?

1. Use project prefix plus domain abbreviations
2. Use customer-provided prefix
3. Use source-system prefix
4. Use `dim_`, `fact_`, `stg_`, and `v_` without a custom prefix
5. I will provide exact naming standards
6. Not sure yet

## ERP Financials

Which Financials balance/reporting need are we targeting?

1. General Ledger trial balance
2. General Ledger account balances by period
3. Profit & Loss / income statement
4. Balance sheet
5. Cash flow reporting
6. Intercompany balances
7. Budget vs actuals
8. Journal-level drilldown from balances
9. Other Financials balance/report

Which source system are we querying?

1. Oracle Fusion Cloud Financials
2. Oracle E-Business Suite R12
3. PeopleSoft Financials
4. Custom Oracle GL schema
5. Not sure yet

For EBS R12 GL trial balance, what level of detail should the report show?

1. Ledger, period, full account combination
2. Ledger, period, natural account only
3. Ledger, period, company, cost center, natural account
4. Ledger, period, full account combination with journal drilldown
5. Summary only by account type: Assets, Liabilities, Equity, Revenue, Expense
6. Not sure yet

For a summary trial balance by account type, what should the main reporting purpose be?

1. Period-end financial statement preparation
2. High-level controller review
3. Balance sheet / P&L summary by accounting period
4. Ledger comparison across companies or ledgers
5. Audit reconciliation summary before drilling into details
6. Data mart foundation with summary facts only

Which accounting periods should the model support?

1. Single selected accounting period only
2. Period range, with one row per period
3. Year-to-date and period-to-date balances
4. Quarter-to-date, year-to-date, and period-to-date balances
5. All of the above
6. Not sure yet

Which ledger scope should the report support?

1. One selected ledger only
2. Multiple selected ledgers
3. Ledger set / group of ledgers
4. All ledgers, secured by user access
5. Primary ledger only
6. Not sure yet

Which currency basis should the summary trial balance use?

1. Ledger functional currency only
2. Entered transaction currency only
3. Both entered currency and functional currency
4. Reporting currency / translated balances
5. Functional currency, with optional reporting currency later
6. Not sure yet

Which balance amount columns should be shown for the selected period?

1. Opening balance, period debit, period credit, closing balance
2. Period debit, period credit, net period movement only
3. Opening balance and closing balance only
4. Closing balance only
5. Debit balance and credit balance columns only
6. Not sure yet

How should account type summary be derived?

1. Use `GL_CODE_COMBINATIONS.ACCOUNT_TYPE`
2. Use natural account segment value ranges
3. Use a parent-child account hierarchy / rollup group
4. Use an FSG-style financial statement mapping
5. Use a custom reporting mapping table
6. Not sure yet

Do you need drilldown from the account type summary?

1. No drilldown, summary by account type only
2. Drilldown to natural account
3. Drilldown to full GL account combination
4. Drilldown to journal batches/headers/lines
5. Drilldown to subledger source transactions
6. Not sure yet

Which balance type should the report include?

1. Actual balances only
2. Budget balances only
3. Encumbrance balances only
4. Actual and budget balances
5. Actual, budget, and encumbrance balances
6. Not sure yet

Which posting/status rule should apply?

1. Posted balances only
2. Include unposted journals
3. Posted balances, with optional separate unposted adjustment view
4. Include translated balances as posted, even if translation status differs
5. Not sure yet

How should zero-balance rows be handled?

1. Exclude rows where opening, debit, credit, and closing are all zero
2. Include all account types even if zero
3. Include all natural accounts even if zero
4. Include zero rows only for accounts with prior-year activity
5. Not sure yet

Where should the reporting logic be implemented?

1. BI Publisher SQL data model
2. Oracle database view only
3. Materialized view for faster reporting
4. ETL/ELT process into dimensional fact and dimension tables
5. PL/SQL package that refreshes reporting tables
6. Not sure yet

For a PL/SQL refresh package, what refresh mode should be supported?

1. Full refresh for one selected ledger and period
2. Incremental refresh by ledger and period
3. Full refresh for all open/recent periods
4. Incremental refresh based on source last-update dates
5. Both full refresh and incremental refresh options
6. Not sure yet

What reporting table grain should the package populate?

1. One fact row per ledger, period, account type
2. One fact row per ledger, period, account type, natural account
3. Two facts: account type summary fact plus natural account detail fact
4. One detailed fact by full GL code combination, with summary views on top
5. Not sure yet

Which deliverable should be created first?

1. Dimensional model design only
2. Source SQL query only
3. PL/SQL package specification and body
4. Table DDL plus PL/SQL refresh package plus source query
5. Full design: dimensional model, DDL, source SQL, PL/SQL package, reconciliation checks

Proceed to Part 2: SMML / Semantic Model BI component delivery?

1. Yes, Oracle Analytics Cloud Semantic Model Markup Language (SMML)
2. Yes, another semantic model target
3. Yes, but only create the semantic contract for now
4. No, Part 1 only for this run
5. Not sure yet

For Part 2 Oracle Analytics Cloud SMML, what baseline should be used?

1. I have an exported Semantic Modeler `.zip`
2. I have a Git-cloned Oracle SMML project folder
3. I have `rpdtojson` output from an existing `.rpd`
4. I do not have a baseline; create a semantic contract first
5. I will provide the baseline later
6. Not sure yet

If GitHub publishing is required, where should the Part 2 semantic-model files be written?

1. `semantic/`
2. `smml/`
3. `models/semantic/`
4. Inside the same transport package as the SQL and PDF
5. I will provide a GitHub path later
6. Not sure yet

Which GitHub repository should host the Part 2 OAC SMML artifacts?

1. Existing GitHub repository; I will provide the URL
2. Existing GitHub repository; I will provide `owner/repo`
3. Use the current local Git remote if one is configured
4. New GitHub repository to be created later
5. Organization-owned GitHub repository; I will provide the details
6. Not sure yet

If the user provides a GitHub URL, SSH remote, or `owner/repo` instead of an
option number, capture it directly as `oac_github_repository`.

Which Git branch should OAC Semantic Modeler use for the SMML project?

1. `main`
2. `develop`
3. A feature branch for this reporting model
4. I will provide the exact branch name
5. Use the current local branch
6. Not sure yet

Which repository path should contain the OAC SMML project or base spec?

1. `semantic/oracle-analytics-smml/`
2. `smml/`
3. `models/semantic/`
4. Repository root
5. I will provide the exact path
6. Not sure yet

Which Part 2 semantic-model output should be created first?

1. Semantic contract JSON only
2. Oracle Analytics SMML patch plan for an exported baseline
3. Oracle Analytics SMML files using a supplied baseline
4. Snowflake or custom semantic YAML
5. Not now
6. Not sure yet

## BI Component Delivery: Oracle Analytics Cloud SMML

Use this section when the user wants a BI semantic model delivery for Oracle
Analytics Cloud. Ask one question at a time and wait for the answer. Use the
answers to build an OAC Semantic Model Markup Language base spec, semantic
contract, or patch plan for a supplied SMML baseline.

What Oracle Analytics Cloud BI component should be produced?

1. SMML base specification only
2. Semantic contract JSON plus SMML implementation guidance
3. Patch plan for an existing Oracle Analytics SMML project
4. Importable SMML files using a supplied Oracle baseline
5. Presentation/subject-area design only
6. Not sure yet

What should the OAC semantic model be based on?

1. The generated dimensional schema and reporting views
2. The source backend tables directly
3. A mix of dimensional schema and selected source tables
4. An existing RPD or deployed semantic model to extend
5. A supplied custom semantic model design
6. Not sure yet

What Oracle Analytics starting point is available?

1. New Semantic Modeler model, no baseline yet
2. Exported Semantic Modeler `.zip`
3. Git-cloned Oracle Analytics SMML project folder
4. `rpdtojson` output from an existing `.rpd`
5. Existing deployed model to import or extend
6. Not sure yet

What should the semantic model or business model be called?

1. Use the reporting subject name
2. Use the application area and reporting subject
3. Use an enterprise naming standard
4. I will provide an exact name
5. Not sure yet

What should the OAC subject area expose?

1. One subject area for this reporting need only
2. One subject area covering multiple related facts
3. Separate subject areas by process or module
4. Extend an existing subject area
5. Not sure yet

Which physical-layer source strategy should OAC use?

1. Expose only business-ready reporting views
2. Expose dimensional fact and dimension tables directly
3. Expose both reporting views and base dimensional tables
4. Expose source backend tables directly
5. Use existing physical layer objects from an SMML/RPD baseline
6. Not sure yet

How should fact and dimension joins be represented?

1. Simple star joins from fact to dimensions
2. Multiple fact tables with conformed dimensions
3. Snowflake dimensions with secondary joins
4. Bridge tables or many-to-many relationships
5. Use existing baseline joins
6. Not sure yet

Which measure strategy should the OAC model use?

1. Stored measures only, aggregated by SUM
2. Stored measures plus calculated KPIs
3. Signed balances plus debit/credit presentation measures
4. Semi-additive balances by period
5. User will provide a metric catalog
6. Not sure yet

Which time model should be exposed?

1. Accounting period only
2. Calendar date only
3. Fiscal calendar hierarchy
4. Both accounting period and calendar date
5. No time hierarchy needed
6. Not sure yet

Which dimension hierarchy approach is needed?

1. No hierarchies initially
2. Simple display folders only
3. Natural hierarchies such as ledger, period, account, organization
4. Ragged or parent-child hierarchies
5. Use existing hierarchy definitions from baseline
6. Not sure yet

How should aggregation and content levels be handled?

1. Default aggregation at fact grain only
2. Explicit logical levels for dimensions
3. Multiple logical table sources at different grains
4. Non-additive or semi-additive rules required
5. Use existing baseline content levels
6. Not sure yet

Which presentation-layer layout should be used?

1. Folders by dimension and fact
2. Folders by business process
3. Executive-friendly folders with simplified names
4. Preserve existing presentation folders from baseline
5. I will provide exact folder names
6. Not sure yet

Do users need synonyms or natural-language aliases?

1. Yes, for all key facts and dimensions
2. Yes, only for executive metrics
3. Yes, only for common business acronyms
4. No, use clean display names only
5. Add later
6. Not sure yet

Which security model should be captured in the base spec?

1. No security rules in initial SMML spec
2. Row-level security by ledger, business unit, organization, or territory
3. Object-level access by subject area or presentation folder
4. Both row-level and object-level security
5. Use existing security rules from baseline
6. Not sure yet

What validation and deployment guidance should be included?

1. Check Consistency checklist only
2. Check Consistency and Advanced Check checklist
3. SMML-to-RPD conversion guidance with `jsontorpd`
4. GitHub branch/commit/pull-request workflow for OAC SMML
5. All of the above
6. Not sure yet
