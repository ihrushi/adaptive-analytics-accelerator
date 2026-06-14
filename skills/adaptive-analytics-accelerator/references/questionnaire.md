# Requirement Questionnaire

Use this as a question bank. Ask one question at a time with numbered options, then wait.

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
10. Other / not sure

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
