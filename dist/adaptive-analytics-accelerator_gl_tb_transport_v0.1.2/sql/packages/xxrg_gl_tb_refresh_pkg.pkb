SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY xxrg_gl_tb_refresh_pkg AS
    c_source_system       CONSTANT VARCHAR2(30) := 'EBS_R12';
    c_source_module       CONSTANT VARCHAR2(30) := 'GL';
    c_balance_type_actual CONSTANT VARCHAR2(1)  := 'A';

    PROCEDURE seed_static_dimensions IS
    BEGIN
        MERGE INTO xxrg_dim_account_type d
        USING (
            SELECT 1 account_type_key, 'A' account_type_code, 'Asset' account_type_name,
                   'BALANCE_SHEET' financial_statement_type, 'DEBIT' normal_balance_side,
                   10 display_sequence
            FROM dual
            UNION ALL
            SELECT 2, 'L', 'Liability', 'BALANCE_SHEET', 'CREDIT', 20 FROM dual
            UNION ALL
            SELECT 3, 'O', 'Equity', 'BALANCE_SHEET', 'CREDIT', 30 FROM dual
            UNION ALL
            SELECT 4, 'R', 'Revenue', 'PROFIT_AND_LOSS', 'CREDIT', 40 FROM dual
            UNION ALL
            SELECT 5, 'E', 'Expense', 'PROFIT_AND_LOSS', 'DEBIT', 50 FROM dual
        ) s
        ON (d.account_type_code = s.account_type_code)
        WHEN MATCHED THEN UPDATE SET
            d.account_type_name        = s.account_type_name,
            d.financial_statement_type = s.financial_statement_type,
            d.normal_balance_side      = s.normal_balance_side,
            d.display_sequence         = s.display_sequence,
            d.active_flag              = 'Y',
            d.last_updated_by          = USER,
            d.last_update_date         = SYSDATE
        WHEN NOT MATCHED THEN INSERT (
            account_type_key,
            account_type_code,
            account_type_name,
            financial_statement_type,
            normal_balance_side,
            display_sequence,
            active_flag,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date
        ) VALUES (
            s.account_type_key,
            s.account_type_code,
            s.account_type_name,
            s.financial_statement_type,
            s.normal_balance_side,
            s.display_sequence,
            'Y',
            USER,
            SYSDATE,
            USER,
            SYSDATE
        );

        MERGE INTO xxrg_dim_bal_type d
        USING (
            SELECT 1 balance_type_key, 'A' balance_type_code, 'Actual' balance_type_name
            FROM dual
        ) s
        ON (d.balance_type_code = s.balance_type_code)
        WHEN MATCHED THEN UPDATE SET
            d.balance_type_name = s.balance_type_name,
            d.active_flag       = 'Y',
            d.last_updated_by   = USER,
            d.last_update_date  = SYSDATE
        WHEN NOT MATCHED THEN INSERT (
            balance_type_key,
            balance_type_code,
            balance_type_name,
            active_flag,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date
        ) VALUES (
            s.balance_type_key,
            s.balance_type_code,
            s.balance_type_name,
            'Y',
            USER,
            SYSDATE,
            USER,
            SYSDATE
        );
    END seed_static_dimensions;

    PROCEDURE validate_inputs (
        p_ledger_id   IN NUMBER,
        p_period_name IN VARCHAR2
    ) IS
        l_count NUMBER;
    BEGIN
        IF p_ledger_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'Ledger id is required.');
        END IF;

        IF p_period_name IS NULL OR TRIM(p_period_name) IS NULL THEN
            RAISE_APPLICATION_ERROR(-20002, 'Period name is required.');
        END IF;

        SELECT COUNT(*)
        INTO l_count
        FROM gl_ledgers gl
        WHERE gl.ledger_id = p_ledger_id;

        IF l_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Ledger id ' || p_ledger_id || ' was not found in GL_LEDGERS.');
        END IF;

        SELECT COUNT(*)
        INTO l_count
        FROM gl_ledgers gl
        JOIN gl_periods gp
            ON gp.period_set_name = gl.period_set_name
           AND gp.period_type = gl.accounted_period_type
        WHERE gl.ledger_id = p_ledger_id
          AND gp.period_name = TRIM(p_period_name);

        IF l_count = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'Period ' || TRIM(p_period_name) || ' was not found for ledger id ' || p_ledger_id || '.'
            );
        END IF;
    END validate_inputs;

    FUNCTION start_run (
        p_ledger_id    IN NUMBER,
        p_period_name  IN VARCHAR2,
        p_refresh_mode IN VARCHAR2
    ) RETURN NUMBER IS
        l_refresh_run_key NUMBER;
    BEGIN
        INSERT INTO xxrg_dim_refresh_run (
            refresh_mode,
            source_system,
            source_module,
            source_ledger_id,
            source_period_name,
            refresh_start_ts,
            refresh_status,
            rows_staged,
            rows_merged,
            rows_deleted,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date
        ) VALUES (
            p_refresh_mode,
            c_source_system,
            c_source_module,
            p_ledger_id,
            TRIM(p_period_name),
            SYSTIMESTAMP,
            'RUNNING',
            0,
            0,
            0,
            USER,
            SYSDATE,
            USER,
            SYSDATE
        )
        RETURNING refresh_run_key INTO l_refresh_run_key;

        RETURN l_refresh_run_key;
    END start_run;

    PROCEDURE finish_run (
        p_refresh_run_key IN NUMBER,
        p_status          IN VARCHAR2,
        p_rows_staged     IN NUMBER,
        p_rows_merged     IN NUMBER,
        p_rows_deleted    IN NUMBER,
        p_error_message   IN VARCHAR2 DEFAULT NULL
    ) IS
    BEGIN
        IF p_refresh_run_key IS NOT NULL THEN
            UPDATE xxrg_dim_refresh_run
            SET refresh_end_ts   = SYSTIMESTAMP,
                refresh_status   = p_status,
                rows_staged      = NVL(p_rows_staged, 0),
                rows_merged      = NVL(p_rows_merged, 0),
                rows_deleted     = NVL(p_rows_deleted, 0),
                error_message    = SUBSTR(p_error_message, 1, 4000),
                last_updated_by  = USER,
                last_update_date = SYSDATE
            WHERE refresh_run_key = p_refresh_run_key;
        END IF;
    END finish_run;

    PROCEDURE upsert_runtime_dimensions (
        p_ledger_id   IN NUMBER,
        p_period_name IN VARCHAR2
    ) IS
    BEGIN
        MERGE INTO xxrg_dim_ledger d
        USING (
            SELECT
                gl.ledger_id source_ledger_id,
                gl.name ledger_name,
                gl.short_name ledger_short_name,
                gl.chart_of_accounts_id,
                gl.period_set_name,
                gl.accounted_period_type,
                gl.currency_code functional_currency_code
            FROM gl_ledgers gl
            WHERE gl.ledger_id = p_ledger_id
        ) s
        ON (d.source_ledger_id = s.source_ledger_id)
        WHEN MATCHED THEN UPDATE SET
            d.ledger_name              = s.ledger_name,
            d.ledger_short_name        = s.ledger_short_name,
            d.chart_of_accounts_id     = s.chart_of_accounts_id,
            d.period_set_name          = s.period_set_name,
            d.accounted_period_type    = s.accounted_period_type,
            d.functional_currency_code = s.functional_currency_code,
            d.last_updated_by          = USER,
            d.last_update_date         = SYSDATE
        WHEN NOT MATCHED THEN INSERT (
            source_ledger_id,
            ledger_name,
            ledger_short_name,
            chart_of_accounts_id,
            period_set_name,
            accounted_period_type,
            functional_currency_code,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date
        ) VALUES (
            s.source_ledger_id,
            s.ledger_name,
            s.ledger_short_name,
            s.chart_of_accounts_id,
            s.period_set_name,
            s.accounted_period_type,
            s.functional_currency_code,
            USER,
            SYSDATE,
            USER,
            SYSDATE
        );

        MERGE INTO xxrg_dim_gl_period d
        USING (
            SELECT
                gp.period_set_name,
                gp.period_type,
                gp.period_name,
                gp.period_year,
                gp.period_num,
                gp.quarter_num,
                gp.start_date,
                gp.end_date,
                gp.adjustment_period_flag
            FROM gl_ledgers gl
            JOIN gl_periods gp
                ON gp.period_set_name = gl.period_set_name
               AND gp.period_type = gl.accounted_period_type
            WHERE gl.ledger_id = p_ledger_id
              AND gp.period_name = TRIM(p_period_name)
        ) s
        ON (
            d.period_set_name = s.period_set_name
            AND d.period_type = s.period_type
            AND d.period_name = s.period_name
        )
        WHEN MATCHED THEN UPDATE SET
            d.period_year            = s.period_year,
            d.period_num             = s.period_num,
            d.quarter_num            = s.quarter_num,
            d.start_date             = s.start_date,
            d.end_date               = s.end_date,
            d.adjustment_period_flag = s.adjustment_period_flag,
            d.last_updated_by        = USER,
            d.last_update_date       = SYSDATE
        WHEN NOT MATCHED THEN INSERT (
            period_set_name,
            period_type,
            period_name,
            period_year,
            period_num,
            quarter_num,
            start_date,
            end_date,
            adjustment_period_flag,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date
        ) VALUES (
            s.period_set_name,
            s.period_type,
            s.period_name,
            s.period_year,
            s.period_num,
            s.quarter_num,
            s.start_date,
            s.end_date,
            s.adjustment_period_flag,
            USER,
            SYSDATE,
            USER,
            SYSDATE
        );

        MERGE INTO xxrg_dim_currency d
        USING (
            SELECT gl.currency_code
            FROM gl_ledgers gl
            WHERE gl.ledger_id = p_ledger_id
        ) s
        ON (d.currency_code = s.currency_code)
        WHEN MATCHED THEN UPDATE SET
            d.currency_name     = NVL(d.currency_name, s.currency_code),
            d.last_updated_by   = USER,
            d.last_update_date  = SYSDATE
        WHEN NOT MATCHED THEN INSERT (
            currency_code,
            currency_name,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date
        ) VALUES (
            s.currency_code,
            s.currency_code,
            USER,
            SYSDATE,
            USER,
            SYSDATE
        );
    END upsert_runtime_dimensions;

    PROCEDURE get_context_keys (
        p_ledger_id        IN  NUMBER,
        p_period_name      IN  VARCHAR2,
        x_ledger_key       OUT NUMBER,
        x_period_key       OUT NUMBER,
        x_currency_key     OUT NUMBER,
        x_balance_type_key OUT NUMBER
    ) IS
    BEGIN
        SELECT
            dl.ledger_key,
            dp.period_key,
            dc.currency_key,
            dbt.balance_type_key
        INTO
            x_ledger_key,
            x_period_key,
            x_currency_key,
            x_balance_type_key
        FROM gl_ledgers gl
        JOIN xxrg_dim_ledger dl
            ON dl.source_ledger_id = gl.ledger_id
        JOIN xxrg_dim_gl_period dp
            ON dp.period_set_name = gl.period_set_name
           AND dp.period_type = gl.accounted_period_type
           AND dp.period_name = TRIM(p_period_name)
        JOIN xxrg_dim_currency dc
            ON dc.currency_code = gl.currency_code
        JOIN xxrg_dim_bal_type dbt
            ON dbt.balance_type_code = c_balance_type_actual
        WHERE gl.ledger_id = p_ledger_id;
    END get_context_keys;

    FUNCTION load_stage (
        p_refresh_run_key IN NUMBER,
        p_ledger_id       IN NUMBER,
        p_period_name     IN VARCHAR2
    ) RETURN NUMBER IS
    BEGIN
        DELETE FROM xxrg_stg_gl_tb_atype;

        INSERT INTO xxrg_stg_gl_tb_atype (
            refresh_run_key,
            ledger_key,
            period_key,
            account_type_key,
            balance_type_key,
            currency_key,
            opening_balance,
            opening_balance_dr,
            opening_balance_cr,
            period_debit,
            period_credit,
            period_net_activity,
            closing_balance,
            closing_balance_dr,
            closing_balance_cr,
            source_ledger_id,
            source_period_name,
            source_account_type
        )
        WITH source_balances AS (
            SELECT
                gl.ledger_id,
                gl.period_set_name,
                gl.accounted_period_type period_type,
                gb.period_name,
                gb.currency_code,
                gcc.account_type,
                SUM(NVL(gb.begin_balance_dr, 0) - NVL(gb.begin_balance_cr, 0)) opening_balance,
                SUM(NVL(gb.period_net_dr, 0)) period_debit,
                SUM(NVL(gb.period_net_cr, 0)) period_credit
            FROM gl_balances gb
            JOIN gl_ledgers gl
                ON gl.ledger_id = gb.ledger_id
            JOIN gl_code_combinations gcc
                ON gcc.code_combination_id = gb.code_combination_id
               AND gcc.chart_of_accounts_id = gl.chart_of_accounts_id
            WHERE gb.ledger_id = p_ledger_id
              AND gb.period_name = TRIM(p_period_name)
              AND gb.actual_flag = c_balance_type_actual
              AND gb.currency_code = gl.currency_code
              AND gb.template_id IS NULL
              AND NVL(gcc.summary_flag, 'N') = 'N'
              AND gcc.account_type IN ('A', 'L', 'O', 'R', 'E')
            GROUP BY
                gl.ledger_id,
                gl.period_set_name,
                gl.accounted_period_type,
                gb.period_name,
                gb.currency_code,
                gcc.account_type
        ),
        calculated AS (
            SELECT
                sb.ledger_id,
                sb.period_set_name,
                sb.period_type,
                sb.period_name,
                sb.currency_code,
                sb.account_type,
                sb.opening_balance,
                sb.period_debit,
                sb.period_credit,
                sb.period_debit - sb.period_credit period_net_activity,
                sb.opening_balance + sb.period_debit - sb.period_credit closing_balance
            FROM source_balances sb
            WHERE ABS(sb.opening_balance)
                + ABS(sb.period_debit)
                + ABS(sb.period_credit)
                + ABS(sb.opening_balance + sb.period_debit - sb.period_credit) <> 0
        )
        SELECT
            p_refresh_run_key,
            dl.ledger_key,
            dp.period_key,
            dat.account_type_key,
            dbt.balance_type_key,
            dc.currency_key,
            c.opening_balance,
            CASE WHEN c.opening_balance >= 0 THEN c.opening_balance ELSE 0 END opening_balance_dr,
            CASE WHEN c.opening_balance < 0 THEN ABS(c.opening_balance) ELSE 0 END opening_balance_cr,
            c.period_debit,
            c.period_credit,
            c.period_net_activity,
            c.closing_balance,
            CASE WHEN c.closing_balance >= 0 THEN c.closing_balance ELSE 0 END closing_balance_dr,
            CASE WHEN c.closing_balance < 0 THEN ABS(c.closing_balance) ELSE 0 END closing_balance_cr,
            c.ledger_id,
            c.period_name,
            c.account_type
        FROM calculated c
        JOIN xxrg_dim_ledger dl
            ON dl.source_ledger_id = c.ledger_id
        JOIN xxrg_dim_gl_period dp
            ON dp.period_set_name = c.period_set_name
           AND dp.period_type = c.period_type
           AND dp.period_name = c.period_name
        JOIN xxrg_dim_account_type dat
            ON dat.account_type_code = c.account_type
        JOIN xxrg_dim_bal_type dbt
            ON dbt.balance_type_code = c_balance_type_actual
        JOIN xxrg_dim_currency dc
            ON dc.currency_code = c.currency_code;

        RETURN SQL%ROWCOUNT;
    END load_stage;

    FUNCTION delete_target_rows (
        p_ledger_id   IN NUMBER,
        p_period_name IN VARCHAR2
    ) RETURN NUMBER IS
        l_ledger_key       NUMBER;
        l_period_key       NUMBER;
        l_currency_key     NUMBER;
        l_balance_type_key NUMBER;
    BEGIN
        get_context_keys(
            p_ledger_id        => p_ledger_id,
            p_period_name      => p_period_name,
            x_ledger_key       => l_ledger_key,
            x_period_key       => l_period_key,
            x_currency_key     => l_currency_key,
            x_balance_type_key => l_balance_type_key
        );

        DELETE FROM xxrg_fact_gl_tb_atype f
        WHERE f.ledger_key = l_ledger_key
          AND f.period_key = l_period_key
          AND f.currency_key = l_currency_key
          AND f.balance_type_key = l_balance_type_key;

        RETURN SQL%ROWCOUNT;
    END delete_target_rows;

    FUNCTION insert_fact_from_stage (
        p_refresh_run_key IN NUMBER
    ) RETURN NUMBER IS
    BEGIN
        INSERT INTO xxrg_fact_gl_tb_atype (
            ledger_key,
            period_key,
            account_type_key,
            balance_type_key,
            currency_key,
            refresh_run_key,
            opening_balance,
            opening_balance_dr,
            opening_balance_cr,
            period_debit,
            period_credit,
            period_net_activity,
            closing_balance,
            closing_balance_dr,
            closing_balance_cr,
            source_ledger_id,
            source_period_name,
            source_account_type,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date,
            last_refresh_date
        )
        SELECT
            s.ledger_key,
            s.period_key,
            s.account_type_key,
            s.balance_type_key,
            s.currency_key,
            s.refresh_run_key,
            s.opening_balance,
            s.opening_balance_dr,
            s.opening_balance_cr,
            s.period_debit,
            s.period_credit,
            s.period_net_activity,
            s.closing_balance,
            s.closing_balance_dr,
            s.closing_balance_cr,
            s.source_ledger_id,
            s.source_period_name,
            s.source_account_type,
            USER,
            SYSDATE,
            USER,
            SYSDATE,
            SYSDATE
        FROM xxrg_stg_gl_tb_atype s
        WHERE s.refresh_run_key = p_refresh_run_key;

        RETURN SQL%ROWCOUNT;
    END insert_fact_from_stage;

    FUNCTION merge_fact_from_stage (
        p_refresh_run_key IN NUMBER
    ) RETURN NUMBER IS
    BEGIN
        MERGE INTO xxrg_fact_gl_tb_atype f
        USING (
            SELECT *
            FROM xxrg_stg_gl_tb_atype
            WHERE refresh_run_key = p_refresh_run_key
        ) s
        ON (
            f.ledger_key = s.ledger_key
            AND f.period_key = s.period_key
            AND f.account_type_key = s.account_type_key
            AND f.balance_type_key = s.balance_type_key
            AND f.currency_key = s.currency_key
        )
        WHEN MATCHED THEN UPDATE SET
            f.refresh_run_key      = s.refresh_run_key,
            f.opening_balance      = s.opening_balance,
            f.opening_balance_dr   = s.opening_balance_dr,
            f.opening_balance_cr   = s.opening_balance_cr,
            f.period_debit         = s.period_debit,
            f.period_credit        = s.period_credit,
            f.period_net_activity  = s.period_net_activity,
            f.closing_balance      = s.closing_balance,
            f.closing_balance_dr   = s.closing_balance_dr,
            f.closing_balance_cr   = s.closing_balance_cr,
            f.source_ledger_id     = s.source_ledger_id,
            f.source_period_name   = s.source_period_name,
            f.source_account_type  = s.source_account_type,
            f.last_updated_by      = USER,
            f.last_update_date     = SYSDATE,
            f.last_refresh_date    = SYSDATE
        WHEN NOT MATCHED THEN INSERT (
            ledger_key,
            period_key,
            account_type_key,
            balance_type_key,
            currency_key,
            refresh_run_key,
            opening_balance,
            opening_balance_dr,
            opening_balance_cr,
            period_debit,
            period_credit,
            period_net_activity,
            closing_balance,
            closing_balance_dr,
            closing_balance_cr,
            source_ledger_id,
            source_period_name,
            source_account_type,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date,
            last_refresh_date
        ) VALUES (
            s.ledger_key,
            s.period_key,
            s.account_type_key,
            s.balance_type_key,
            s.currency_key,
            s.refresh_run_key,
            s.opening_balance,
            s.opening_balance_dr,
            s.opening_balance_cr,
            s.period_debit,
            s.period_credit,
            s.period_net_activity,
            s.closing_balance,
            s.closing_balance_dr,
            s.closing_balance_cr,
            s.source_ledger_id,
            s.source_period_name,
            s.source_account_type,
            USER,
            SYSDATE,
            USER,
            SYSDATE,
            SYSDATE
        );

        RETURN SQL%ROWCOUNT;
    END merge_fact_from_stage;

    FUNCTION delete_stale_rows (
        p_refresh_run_key IN NUMBER,
        p_ledger_id       IN NUMBER,
        p_period_name     IN VARCHAR2
    ) RETURN NUMBER IS
        l_ledger_key       NUMBER;
        l_period_key       NUMBER;
        l_currency_key     NUMBER;
        l_balance_type_key NUMBER;
    BEGIN
        get_context_keys(
            p_ledger_id        => p_ledger_id,
            p_period_name      => p_period_name,
            x_ledger_key       => l_ledger_key,
            x_period_key       => l_period_key,
            x_currency_key     => l_currency_key,
            x_balance_type_key => l_balance_type_key
        );

        DELETE FROM xxrg_fact_gl_tb_atype f
        WHERE f.ledger_key = l_ledger_key
          AND f.period_key = l_period_key
          AND f.currency_key = l_currency_key
          AND f.balance_type_key = l_balance_type_key
          AND NOT EXISTS (
              SELECT 1
              FROM xxrg_stg_gl_tb_atype s
              WHERE s.refresh_run_key = p_refresh_run_key
                AND s.ledger_key = f.ledger_key
                AND s.period_key = f.period_key
                AND s.account_type_key = f.account_type_key
                AND s.balance_type_key = f.balance_type_key
                AND s.currency_key = f.currency_key
          );

        RETURN SQL%ROWCOUNT;
    END delete_stale_rows;

    PROCEDURE run_refresh (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_mode    IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER
    ) IS
        l_refresh_run_key NUMBER;
        l_rows_staged     NUMBER := 0;
        l_rows_merged     NUMBER := 0;
        l_rows_deleted    NUMBER := 0;
    BEGIN
        l_refresh_run_key := start_run(
            p_ledger_id    => p_ledger_id,
            p_period_name  => p_period_name,
            p_refresh_mode => p_refresh_mode
        );
        p_refresh_run_key := l_refresh_run_key;

        validate_inputs(
            p_ledger_id   => p_ledger_id,
            p_period_name => p_period_name
        );

        seed_static_dimensions;

        upsert_runtime_dimensions(
            p_ledger_id   => p_ledger_id,
            p_period_name => p_period_name
        );

        l_rows_staged := load_stage(
            p_refresh_run_key => l_refresh_run_key,
            p_ledger_id       => p_ledger_id,
            p_period_name     => p_period_name
        );

        IF p_refresh_mode = 'FULL' THEN
            l_rows_deleted := delete_target_rows(
                p_ledger_id   => p_ledger_id,
                p_period_name => p_period_name
            );

            l_rows_merged := insert_fact_from_stage(
                p_refresh_run_key => l_refresh_run_key
            );
        ELSE
            l_rows_merged := merge_fact_from_stage(
                p_refresh_run_key => l_refresh_run_key
            );

            l_rows_deleted := delete_stale_rows(
                p_refresh_run_key => l_refresh_run_key,
                p_ledger_id       => p_ledger_id,
                p_period_name     => p_period_name
            );
        END IF;

        finish_run(
            p_refresh_run_key => l_refresh_run_key,
            p_status          => 'SUCCESS',
            p_rows_staged     => l_rows_staged,
            p_rows_merged     => l_rows_merged,
            p_rows_deleted    => l_rows_deleted
        );
    EXCEPTION
        WHEN OTHERS THEN
            finish_run(
                p_refresh_run_key => l_refresh_run_key,
                p_status          => 'FAILED',
                p_rows_staged     => l_rows_staged,
                p_rows_merged     => l_rows_merged,
                p_rows_deleted    => l_rows_deleted,
                p_error_message   => SQLERRM
            );
            p_refresh_run_key := l_refresh_run_key;
            RAISE;
    END run_refresh;

    PROCEDURE refresh_full (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER
    ) IS
    BEGIN
        run_refresh(
            p_ledger_id       => p_ledger_id,
            p_period_name     => p_period_name,
            p_refresh_mode    => 'FULL',
            p_refresh_run_key => p_refresh_run_key
        );
    END refresh_full;

    PROCEDURE refresh_incremental (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER
    ) IS
    BEGIN
        run_refresh(
            p_ledger_id       => p_ledger_id,
            p_period_name     => p_period_name,
            p_refresh_mode    => 'INCREMENTAL',
            p_refresh_run_key => p_refresh_run_key
        );
    END refresh_incremental;

    PROCEDURE refresh (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER,
        p_refresh_mode    IN  VARCHAR2
    ) IS
        l_refresh_mode VARCHAR2(20);
    BEGIN
        l_refresh_mode := UPPER(TRIM(NVL(p_refresh_mode, 'INCREMENTAL')));
        p_refresh_run_key := NULL;

        IF l_refresh_mode = 'FULL' THEN
            refresh_full(
                p_ledger_id       => p_ledger_id,
                p_period_name     => p_period_name,
                p_refresh_run_key => p_refresh_run_key
            );
        ELSIF l_refresh_mode IN ('INCREMENTAL', 'INCR') THEN
            refresh_incremental(
                p_ledger_id       => p_ledger_id,
                p_period_name     => p_period_name,
                p_refresh_run_key => p_refresh_run_key
            );
        ELSE
            RAISE_APPLICATION_ERROR(
                -20005,
                'Unsupported refresh mode: ' || NVL(p_refresh_mode, '<null>')
            );
        END IF;
    END refresh;
END xxrg_gl_tb_refresh_pkg;
/

SHOW ERRORS PACKAGE BODY xxrg_gl_tb_refresh_pkg
