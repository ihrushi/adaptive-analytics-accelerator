# EBS R12 GL Trial Balance Pattern

Project: `adaptive-analytics-accelerator`

Use this reference when the live selected source is Oracle E-Business Suite R12 General Ledger and the reporting subject is trial balance or GL account balances.

This pattern is not a default requirement. Apply it only after the current user confirms EBS R12 GL and the relevant GL balance/reporting need. Adapt grain, filters, dimensions, and deliverables to the current user's answers.

## Source Tables

- `GL_LEDGERS`: ledger metadata, chart of accounts, period set, period type, functional currency.
- `GL_PERIODS`: accounting period metadata.
- `GL_BALANCES`: posted summarized GL balances by ledger, period, currency, actual flag, and code combination.
- `GL_CODE_COMBINATIONS`: account type and accounting flexfield segments.

## Core Filters

Use these filters only when the live answers confirm posted actual functional-currency balances:

```sql
gb.actual_flag = 'A'
gb.currency_code = gl.currency_code
gb.template_id IS NULL
NVL(gcc.summary_flag, 'N') = 'N'
gcc.account_type IN ('A', 'L', 'O', 'R', 'E')
```

`GL_BALANCES` already represents posted balance activity. Do not join journals unless the selected requirement needs unposted journals or journal drilldown.

## Account Type Mapping

```text
A = Asset
L = Liability
O = Equity / Ownership
R = Revenue
E = Expense
```

Suggested reporting attributes:

```text
Asset     -> Balance Sheet, debit normal
Liability -> Balance Sheet, credit normal
Equity    -> Balance Sheet, credit normal
Revenue   -> P&L, credit normal
Expense   -> P&L, debit normal
```

## Balance Formulas

```text
opening_balance     = begin_balance_dr - begin_balance_cr
period_debit        = period_net_dr
period_credit       = period_net_cr
period_net_activity = period_debit - period_credit
closing_balance     = opening_balance + period_net_activity
```

For presentation:

```text
debit amount  = amount when amount >= 0 else 0
credit amount = abs(amount) when amount < 0 else 0
```

## Account-Type Summary Star

Fact grain:

```text
ledger, accounting period, account type, balance type, currency
```

Fact:

```text
FACT_GL_TB_ACCT_TYPE_BAL
```

Dimensions:

```text
DIM_LEDGER
DIM_GL_PERIOD
DIM_ACCOUNT_TYPE
DIM_BALANCE_TYPE
DIM_CURRENCY
DIM_REFRESH_RUN
```

If true natural-account drilldown is required, add a lower-grain fact. Do not claim natural-account drilldown is supported by an account-type-only fact.

## Template Assets

For the account-type summary scope, use:

```text
assets/templates/ebs-r12-gl-trial-balance/sql/ddl/001_gl_trial_balance_dim_model.sql
assets/templates/ebs-r12-gl-trial-balance/sql/packages/xxrg_gl_tb_refresh_pkg.pks
assets/templates/ebs-r12-gl-trial-balance/sql/packages/xxrg_gl_tb_refresh_pkg.pkb
assets/templates/ebs-r12-gl-trial-balance/docs/gl_trial_balance_dimensional_model.md
assets/templates/ebs-r12-gl-trial-balance/transport/gl_trial_balance_transport_guide.tex
assets/templates/ebs-r12-gl-trial-balance/transport/MANIFEST.md
```

Copy these templates to the user's project and adapt names, grain, columns, filters, refresh mode, documentation, and transport contents based on the live confirmed answers. If the live answers do not match account-type summary grain, do not use these templates as-is.
