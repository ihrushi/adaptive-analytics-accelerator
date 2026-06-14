# GL Trial Balance Dimensional Model

Project: `adaptive-analytics-accelerator`

Sample asset: this document reflects an EBS R12 GL trial balance trial run. The
skill is generic; new users should generate domain-specific documentation from
their live choices.

This folder contains Oracle SQL artifacts for an Oracle E-Business Suite R12
General Ledger trial balance model.

## Confirmed Scope

- Source: Oracle E-Business Suite R12
- Module: General Ledger
- Report: trial balance
- Grain: one row per ledger, period, account type, balance type, and currency
- Ledger scope: one selected ledger per refresh
- Period scope: one selected accounting period per refresh
- Balance type: actual balances only
- Currency: ledger functional currency only
- Posting rule: posted balances, sourced from `GL_BALANCES`
- Zero rows: excluded when opening, period debit, period credit, and closing are all zero
- Account type source: `GL_CODE_COMBINATIONS.ACCOUNT_TYPE`
- Account types: Asset, Liability, Equity, Revenue, Expense

## Files

Run these in order:

```sql
@sql/ddl/001_gl_trial_balance_dim_model.sql
@sql/packages/xxrg_gl_tb_refresh_pkg.pks
@sql/packages/xxrg_gl_tb_refresh_pkg.pkb
```

## Main Objects

- `XXRG_FACT_GL_TB_ATYPE`: trial balance fact at account type grain
- `XXRG_DIM_LEDGER`: EBS ledger dimension
- `XXRG_DIM_GL_PERIOD`: accounting period dimension
- `XXRG_DIM_ACCOUNT_TYPE`: standardized EBS account type dimension
- `XXRG_DIM_BAL_TYPE`: balance type dimension, seeded with actual balances
- `XXRG_DIM_CURRENCY`: functional currency dimension
- `XXRG_DIM_REFRESH_RUN`: refresh audit dimension
- `XXRG_STG_GL_TB_ATYPE`: session-private staging table
- `XXRG_V_GL_TB_ATYPE`: reporting view
- `XXRG_GL_TB_REFRESH_PKG`: refresh package

## Example Refresh

```sql
VAR l_refresh_run_key NUMBER

EXEC xxrg_gl_tb_refresh_pkg.refresh_full(
    p_ledger_id       => 2021,
    p_period_name     => 'JAN-24',
    p_refresh_run_key => :l_refresh_run_key
);

PRINT l_refresh_run_key

COMMIT;
```

Incremental refresh:

```sql
VAR l_refresh_run_key NUMBER

EXEC xxrg_gl_tb_refresh_pkg.refresh_incremental(
    p_ledger_id       => 2021,
    p_period_name     => 'JAN-24',
    p_refresh_run_key => :l_refresh_run_key
);

PRINT l_refresh_run_key

COMMIT;
```

The package does not issue `COMMIT`. The caller or scheduler controls the
transaction boundary.

## Source Tables

The refresh package reads from these EBS R12 GL tables:

- `GL_LEDGERS`
- `GL_PERIODS`
- `GL_BALANCES`
- `GL_CODE_COMBINATIONS`

The source filter is:

```sql
gb.actual_flag = 'A'
gb.currency_code = gl.currency_code
gb.template_id IS NULL
NVL(gcc.summary_flag, 'N') = 'N'
gcc.account_type IN ('A', 'L', 'O', 'R', 'E')
```

## Balance Calculations

```text
opening_balance     = begin_balance_dr - begin_balance_cr
period_debit        = period_net_dr
period_credit       = period_net_cr
period_net_activity = period_debit - period_credit
closing_balance     = opening_balance + period_net_activity
```

Debit and credit presentation columns are derived from the signed opening and
closing balances.

## Drilldown Note

This model is intentionally summarized at account type grain. It can support
summary financial statement reporting, but it cannot drill down to natural
account from the same fact table because natural account has been aggregated
away.

To add true natural-account drilldown later, add a second fact at this grain:

```text
ledger, period, account type, natural account, balance type, currency
```
