CREATE OR REPLACE PACKAGE BODY aa_po_spend_refresh_pkg AS
  g_refresh_run_key NUMBER;

  PROCEDURE start_run(
    p_refresh_type  IN VARCHAR2,
    p_source_system IN VARCHAR2,
    p_from_date     IN DATE,
    p_to_date       IN DATE,
    p_since_date    IN DATE
  ) IS
  BEGIN
    INSERT INTO aa_dim_refresh_run (
      refresh_type,
      source_system,
      from_date,
      to_date,
      since_date,
      run_status
    ) VALUES (
      p_refresh_type,
      p_source_system,
      p_from_date,
      p_to_date,
      p_since_date,
      'RUNNING'
    )
    RETURNING refresh_run_key INTO g_refresh_run_key;
  END start_run;

  PROCEDURE finish_run(
    p_staged_rows IN NUMBER,
    p_loaded_rows IN NUMBER
  ) IS
  BEGIN
    UPDATE aa_dim_refresh_run
       SET run_status = 'SUCCESS',
           ended_at = SYSTIMESTAMP,
           staged_rows = p_staged_rows,
           loaded_rows = p_loaded_rows
     WHERE refresh_run_key = g_refresh_run_key;
  END finish_run;

  PROCEDURE fail_run(
    p_error_message IN VARCHAR2
  ) IS
  BEGIN
    UPDATE aa_dim_refresh_run
       SET run_status = 'FAILED',
           ended_at = SYSTIMESTAMP,
           error_message = SUBSTR(p_error_message, 1, 4000)
     WHERE refresh_run_key = g_refresh_run_key;
  END fail_run;

  PROCEDURE validate_dates(
    p_from_date  IN DATE,
    p_to_date    IN DATE,
    p_since_date IN DATE
  ) IS
  BEGIN
    IF p_from_date IS NOT NULL
       AND p_to_date IS NOT NULL
       AND p_from_date > p_to_date THEN
      RAISE_APPLICATION_ERROR(-20001, 'From date must be before to date.');
    END IF;

    IF p_since_date IS NOT NULL AND p_since_date > SYSDATE THEN
      RAISE_APPLICATION_ERROR(-20002, 'Since date cannot be in the future.');
    END IF;
  END validate_dates;

  PROCEDURE stage_source(
    p_source_system IN VARCHAR2,
    p_from_date     IN DATE,
    p_to_date       IN DATE,
    p_since_date    IN DATE,
    p_staged_rows   OUT NUMBER
  ) IS
  BEGIN
    DELETE FROM aa_stg_po_spend;

    INSERT INTO aa_stg_po_spend (
      source_system,
      po_header_id,
      po_line_id,
      po_number,
      supplier_id,
      supplier_name,
      supplier_type,
      country_code,
      buyer_id,
      buyer_name,
      item_id,
      item_number,
      item_description,
      category_name,
      org_id,
      org_name,
      po_status,
      currency_code,
      accounting_date,
      ordered_qty,
      ordered_amt,
      received_amt,
      invoiced_amt,
      open_amt,
      source_last_update_at
    )
    SELECT
      p_source_system,
      TO_CHAR(ph.po_header_id),
      TO_CHAR(pl.po_line_id),
      ph.po_number,
      TO_CHAR(ph.supplier_id),
      s.supplier_name,
      s.supplier_type,
      s.country_code,
      TO_CHAR(ph.buyer_id),
      b.buyer_name,
      TO_CHAR(pl.item_id),
      i.item_number,
      i.item_description,
      i.category_name,
      TO_CHAR(ph.org_id),
      o.org_name,
      ph.po_status,
      ph.currency_code,
      TRUNC(ph.accounting_date),
      NVL(pl.ordered_quantity, 0),
      NVL(pl.ordered_amount, NVL(pl.ordered_quantity, 0) * NVL(pl.unit_price, 0)),
      NVL(pl.received_amount, 0),
      NVL(pl.invoiced_amount, 0),
      NVL(pl.ordered_amount, NVL(pl.ordered_quantity, 0) * NVL(pl.unit_price, 0))
        - NVL(pl.invoiced_amount, 0),
      GREATEST(
        NVL(ph.last_update_date, DATE '1900-01-01'),
        NVL(pl.last_update_date, DATE '1900-01-01')
      )
    FROM src_po_headers ph
    JOIN src_po_lines pl
      ON pl.po_header_id = ph.po_header_id
    JOIN src_suppliers s
      ON s.supplier_id = ph.supplier_id
    JOIN src_buyers b
      ON b.buyer_id = ph.buyer_id
    JOIN src_items i
      ON i.item_id = pl.item_id
    JOIN src_orgs o
      ON o.org_id = ph.org_id
    WHERE (p_from_date IS NULL OR TRUNC(ph.accounting_date) >= p_from_date)
      AND (p_to_date IS NULL OR TRUNC(ph.accounting_date) <= p_to_date)
      AND (
        p_since_date IS NULL OR
        GREATEST(
          NVL(ph.last_update_date, DATE '1900-01-01'),
          NVL(pl.last_update_date, DATE '1900-01-01')
        ) >= p_since_date
      );

    p_staged_rows := SQL%ROWCOUNT;
  END stage_source;

  PROCEDURE load_dimensions IS
  BEGIN
    MERGE INTO aa_dim_supplier d
    USING (
      SELECT DISTINCT source_system, supplier_id, supplier_name, supplier_type,
             country_code
      FROM aa_stg_po_spend
    ) s
    ON (d.source_system = s.source_system AND d.supplier_id = s.supplier_id)
    WHEN MATCHED THEN UPDATE SET
      d.supplier_name = s.supplier_name,
      d.supplier_type = s.supplier_type,
      d.country_code = s.country_code,
      d.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      source_system, supplier_id, supplier_name, supplier_type, country_code
    ) VALUES (
      s.source_system, s.supplier_id, s.supplier_name, s.supplier_type,
      s.country_code
    );

    MERGE INTO aa_dim_buyer d
    USING (
      SELECT DISTINCT source_system, buyer_id, buyer_name
      FROM aa_stg_po_spend
    ) s
    ON (d.source_system = s.source_system AND d.buyer_id = s.buyer_id)
    WHEN MATCHED THEN UPDATE SET
      d.buyer_name = s.buyer_name,
      d.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      source_system, buyer_id, buyer_name
    ) VALUES (
      s.source_system, s.buyer_id, s.buyer_name
    );

    MERGE INTO aa_dim_item d
    USING (
      SELECT DISTINCT source_system, item_id, item_number, item_description,
             category_name
      FROM aa_stg_po_spend
    ) s
    ON (d.source_system = s.source_system AND d.item_id = s.item_id)
    WHEN MATCHED THEN UPDATE SET
      d.item_number = s.item_number,
      d.item_description = s.item_description,
      d.category_name = s.category_name,
      d.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      source_system, item_id, item_number, item_description, category_name
    ) VALUES (
      s.source_system, s.item_id, s.item_number, s.item_description,
      s.category_name
    );

    MERGE INTO aa_dim_org d
    USING (
      SELECT DISTINCT source_system, org_id, org_name
      FROM aa_stg_po_spend
    ) s
    ON (d.source_system = s.source_system AND d.org_id = s.org_id)
    WHEN MATCHED THEN UPDATE SET
      d.org_name = s.org_name,
      d.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      source_system, org_id, org_name
    ) VALUES (
      s.source_system, s.org_id, s.org_name
    );

    MERGE INTO aa_dim_po_status d
    USING (
      SELECT DISTINCT source_system, po_status
      FROM aa_stg_po_spend
    ) s
    ON (d.source_system = s.source_system AND d.po_status = s.po_status)
    WHEN MATCHED THEN UPDATE SET
      d.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      source_system, po_status, status_description
    ) VALUES (
      s.source_system, s.po_status, INITCAP(REPLACE(s.po_status, '_', ' '))
    );

    MERGE INTO aa_dim_currency d
    USING (
      SELECT DISTINCT currency_code
      FROM aa_stg_po_spend
    ) s
    ON (d.currency_code = s.currency_code)
    WHEN MATCHED THEN UPDATE SET
      d.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      currency_code, currency_name
    ) VALUES (
      s.currency_code, s.currency_code
    );

    MERGE INTO aa_dim_date d
    USING (
      SELECT DISTINCT
        TO_NUMBER(TO_CHAR(accounting_date, 'YYYYMMDD')) AS date_key,
        accounting_date,
        TO_NUMBER(TO_CHAR(accounting_date, 'YYYY')) AS calendar_year,
        TO_NUMBER(TO_CHAR(accounting_date, 'Q')) AS calendar_quarter,
        TO_NUMBER(TO_CHAR(accounting_date, 'MM')) AS calendar_month,
        TO_CHAR(accounting_date, 'Month') AS month_name
      FROM aa_stg_po_spend
    ) s
    ON (d.date_key = s.date_key)
    WHEN NOT MATCHED THEN INSERT (
      date_key, calendar_date, calendar_year, calendar_quarter,
      calendar_month, month_name
    ) VALUES (
      s.date_key, s.accounting_date, s.calendar_year, s.calendar_quarter,
      s.calendar_month, TRIM(s.month_name)
    );
  END load_dimensions;

  PROCEDURE delete_full_scope(
    p_source_system IN VARCHAR2,
    p_from_date     IN DATE,
    p_to_date       IN DATE
  ) IS
  BEGIN
    DELETE FROM aa_fact_po_spend f
     WHERE f.source_system = p_source_system
       AND (
         p_from_date IS NULL OR
         f.accounting_date_key >= TO_NUMBER(TO_CHAR(p_from_date, 'YYYYMMDD'))
       )
       AND (
         p_to_date IS NULL OR
         f.accounting_date_key <= TO_NUMBER(TO_CHAR(p_to_date, 'YYYYMMDD'))
       );
  END delete_full_scope;

  PROCEDURE merge_facts(
    p_full_refresh IN VARCHAR2,
    p_loaded_rows  OUT NUMBER
  ) IS
  BEGIN
    IF p_full_refresh = 'Y' THEN
      INSERT INTO aa_fact_po_spend (
        source_system,
        po_header_id,
        po_line_id,
        po_number,
        accounting_date_key,
        supplier_key,
        buyer_key,
        item_key,
        org_key,
        po_status_key,
        currency_key,
        ordered_qty,
        ordered_amt,
        received_amt,
        invoiced_amt,
        open_amt,
        source_last_update_at,
        refresh_run_key
      )
      SELECT
        stg.source_system,
        stg.po_header_id,
        stg.po_line_id,
        stg.po_number,
        TO_NUMBER(TO_CHAR(stg.accounting_date, 'YYYYMMDD')),
        sup.supplier_key,
        buy.buyer_key,
        itm.item_key,
        org.org_key,
        sts.po_status_key,
        cur.currency_key,
        stg.ordered_qty,
        stg.ordered_amt,
        stg.received_amt,
        stg.invoiced_amt,
        stg.open_amt,
        stg.source_last_update_at,
        g_refresh_run_key
      FROM aa_stg_po_spend stg
      JOIN aa_dim_supplier sup
        ON sup.source_system = stg.source_system
       AND sup.supplier_id = stg.supplier_id
      JOIN aa_dim_buyer buy
        ON buy.source_system = stg.source_system
       AND buy.buyer_id = stg.buyer_id
      JOIN aa_dim_item itm
        ON itm.source_system = stg.source_system
       AND itm.item_id = stg.item_id
      JOIN aa_dim_org org
        ON org.source_system = stg.source_system
       AND org.org_id = stg.org_id
      JOIN aa_dim_po_status sts
        ON sts.source_system = stg.source_system
       AND sts.po_status = stg.po_status
      JOIN aa_dim_currency cur
        ON cur.currency_code = stg.currency_code;

      p_loaded_rows := SQL%ROWCOUNT;
      RETURN;
    END IF;

    MERGE INTO aa_fact_po_spend f
    USING (
      SELECT
        stg.source_system,
        stg.po_header_id,
        stg.po_line_id,
        stg.po_number,
        TO_NUMBER(TO_CHAR(stg.accounting_date, 'YYYYMMDD')) AS date_key,
        sup.supplier_key,
        buy.buyer_key,
        itm.item_key,
        org.org_key,
        sts.po_status_key,
        cur.currency_key,
        stg.ordered_qty,
        stg.ordered_amt,
        stg.received_amt,
        stg.invoiced_amt,
        stg.open_amt,
        stg.source_last_update_at
      FROM aa_stg_po_spend stg
      JOIN aa_dim_supplier sup
        ON sup.source_system = stg.source_system
       AND sup.supplier_id = stg.supplier_id
      JOIN aa_dim_buyer buy
        ON buy.source_system = stg.source_system
       AND buy.buyer_id = stg.buyer_id
      JOIN aa_dim_item itm
        ON itm.source_system = stg.source_system
       AND itm.item_id = stg.item_id
      JOIN aa_dim_org org
        ON org.source_system = stg.source_system
       AND org.org_id = stg.org_id
      JOIN aa_dim_po_status sts
        ON sts.source_system = stg.source_system
       AND sts.po_status = stg.po_status
      JOIN aa_dim_currency cur
        ON cur.currency_code = stg.currency_code
    ) s
    ON (
      f.source_system = s.source_system
      AND f.po_header_id = s.po_header_id
      AND f.po_line_id = s.po_line_id
    )
    WHEN MATCHED THEN UPDATE SET
      f.po_number = s.po_number,
      f.accounting_date_key = s.date_key,
      f.supplier_key = s.supplier_key,
      f.buyer_key = s.buyer_key,
      f.item_key = s.item_key,
      f.org_key = s.org_key,
      f.po_status_key = s.po_status_key,
      f.currency_key = s.currency_key,
      f.ordered_qty = s.ordered_qty,
      f.ordered_amt = s.ordered_amt,
      f.received_amt = s.received_amt,
      f.invoiced_amt = s.invoiced_amt,
      f.open_amt = s.open_amt,
      f.source_last_update_at = s.source_last_update_at,
      f.refresh_run_key = g_refresh_run_key,
      f.updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (
      source_system,
      po_header_id,
      po_line_id,
      po_number,
      accounting_date_key,
      supplier_key,
      buyer_key,
      item_key,
      org_key,
      po_status_key,
      currency_key,
      ordered_qty,
      ordered_amt,
      received_amt,
      invoiced_amt,
      open_amt,
      source_last_update_at,
      refresh_run_key
    ) VALUES (
      s.source_system,
      s.po_header_id,
      s.po_line_id,
      s.po_number,
      s.date_key,
      s.supplier_key,
      s.buyer_key,
      s.item_key,
      s.org_key,
      s.po_status_key,
      s.currency_key,
      s.ordered_qty,
      s.ordered_amt,
      s.received_amt,
      s.invoiced_amt,
      s.open_amt,
      s.source_last_update_at,
      g_refresh_run_key
    );

    p_loaded_rows := SQL%ROWCOUNT;
  END merge_facts;

  PROCEDURE refresh_full(
    p_from_date     IN DATE DEFAULT NULL,
    p_to_date       IN DATE DEFAULT NULL,
    p_source_system IN VARCHAR2 DEFAULT 'CUSTOM_ERP'
  ) IS
    l_staged_rows NUMBER;
    l_loaded_rows NUMBER;
  BEGIN
    validate_dates(p_from_date, p_to_date, NULL);
    start_run('FULL', p_source_system, p_from_date, p_to_date, NULL);
    stage_source(p_source_system, p_from_date, p_to_date, NULL, l_staged_rows);
    load_dimensions;
    delete_full_scope(p_source_system, p_from_date, p_to_date);
    merge_facts('Y', l_loaded_rows);
    finish_run(l_staged_rows, l_loaded_rows);
  EXCEPTION
    WHEN OTHERS THEN
      fail_run(SQLERRM);
      RAISE;
  END refresh_full;

  PROCEDURE refresh_incremental(
    p_since_date    IN DATE,
    p_source_system IN VARCHAR2 DEFAULT 'CUSTOM_ERP'
  ) IS
    l_staged_rows NUMBER;
    l_loaded_rows NUMBER;
  BEGIN
    IF p_since_date IS NULL THEN
      RAISE_APPLICATION_ERROR(-20003, 'Since date is required.');
    END IF;

    validate_dates(NULL, NULL, p_since_date);
    start_run('INCREMENTAL', p_source_system, NULL, NULL, p_since_date);
    stage_source(p_source_system, NULL, NULL, p_since_date, l_staged_rows);
    load_dimensions;
    merge_facts('N', l_loaded_rows);
    finish_run(l_staged_rows, l_loaded_rows);
  EXCEPTION
    WHEN OTHERS THEN
      fail_run(SQLERRM);
      RAISE;
  END refresh_incremental;
END aa_po_spend_refresh_pkg;
/

SHOW ERRORS PACKAGE BODY aa_po_spend_refresh_pkg
