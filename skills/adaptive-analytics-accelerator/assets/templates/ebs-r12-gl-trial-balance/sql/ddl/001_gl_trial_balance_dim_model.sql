SET DEFINE OFF

PROMPT Creating sequences for GL trial balance dimensional model

CREATE SEQUENCE xxrg_dim_ledger_s START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE xxrg_dim_gl_period_s START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE xxrg_dim_account_type_s START WITH 100 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE xxrg_dim_bal_type_s START WITH 100 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE xxrg_dim_currency_s START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE xxrg_dim_refresh_run_s START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE xxrg_fact_gl_tb_atype_s START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

PROMPT Creating dimension tables

CREATE TABLE xxrg_dim_ledger (
    ledger_key               NUMBER(18)    NOT NULL,
    source_ledger_id         NUMBER(18)    NOT NULL,
    ledger_name              VARCHAR2(240) NOT NULL,
    ledger_short_name        VARCHAR2(30),
    chart_of_accounts_id     NUMBER(18),
    period_set_name          VARCHAR2(30),
    accounted_period_type    VARCHAR2(30),
    functional_currency_code VARCHAR2(15),
    created_by               VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date            DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by          VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date         DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_ledger_pk PRIMARY KEY (ledger_key),
    CONSTRAINT xxrg_ledger_u1 UNIQUE (source_ledger_id)
);

CREATE TABLE xxrg_dim_gl_period (
    period_key             NUMBER(18)   NOT NULL,
    period_set_name        VARCHAR2(30) NOT NULL,
    period_type            VARCHAR2(30) NOT NULL,
    period_name            VARCHAR2(30) NOT NULL,
    period_year            NUMBER(15),
    period_num             NUMBER(15),
    quarter_num            NUMBER(15),
    start_date             DATE,
    end_date               DATE,
    adjustment_period_flag VARCHAR2(1),
    created_by             VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date          DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by        VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date       DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_period_pk PRIMARY KEY (period_key),
    CONSTRAINT xxrg_period_u1 UNIQUE (period_set_name, period_type, period_name)
);

CREATE TABLE xxrg_dim_account_type (
    account_type_key         NUMBER(18)   NOT NULL,
    account_type_code        VARCHAR2(1)  NOT NULL,
    account_type_name        VARCHAR2(60) NOT NULL,
    financial_statement_type VARCHAR2(30) NOT NULL,
    normal_balance_side      VARCHAR2(10) NOT NULL,
    display_sequence         NUMBER(10)   NOT NULL,
    active_flag              VARCHAR2(1)  DEFAULT 'Y' NOT NULL,
    created_by               VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date            DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by          VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date         DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_atype_pk PRIMARY KEY (account_type_key),
    CONSTRAINT xxrg_atype_u1 UNIQUE (account_type_code),
    CONSTRAINT xxrg_atype_ck1 CHECK (account_type_code IN ('A', 'L', 'O', 'R', 'E')),
    CONSTRAINT xxrg_atype_ck2 CHECK (normal_balance_side IN ('DEBIT', 'CREDIT')),
    CONSTRAINT xxrg_atype_ck3 CHECK (active_flag IN ('Y', 'N'))
);

CREATE TABLE xxrg_dim_bal_type (
    balance_type_key  NUMBER(18)   NOT NULL,
    balance_type_code VARCHAR2(1)  NOT NULL,
    balance_type_name VARCHAR2(60) NOT NULL,
    active_flag       VARCHAR2(1)  DEFAULT 'Y' NOT NULL,
    created_by        VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date     DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by   VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date  DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_bal_type_pk PRIMARY KEY (balance_type_key),
    CONSTRAINT xxrg_bal_type_u1 UNIQUE (balance_type_code),
    CONSTRAINT xxrg_bal_type_ck1 CHECK (balance_type_code IN ('A', 'B', 'E')),
    CONSTRAINT xxrg_bal_type_ck2 CHECK (active_flag IN ('Y', 'N'))
);

CREATE TABLE xxrg_dim_currency (
    currency_key       NUMBER(18)   NOT NULL,
    currency_code      VARCHAR2(15) NOT NULL,
    currency_name      VARCHAR2(80),
    currency_precision NUMBER(10),
    created_by         VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date      DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by    VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date   DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_curr_pk PRIMARY KEY (currency_key),
    CONSTRAINT xxrg_curr_u1 UNIQUE (currency_code)
);

CREATE TABLE xxrg_dim_refresh_run (
    refresh_run_key   NUMBER(18)    NOT NULL,
    refresh_mode      VARCHAR2(20)  NOT NULL,
    source_system     VARCHAR2(30)  DEFAULT 'EBS_R12' NOT NULL,
    source_module     VARCHAR2(30)  DEFAULT 'GL' NOT NULL,
    source_ledger_id  NUMBER(18),
    source_period_name VARCHAR2(30),
    refresh_start_ts  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    refresh_end_ts    TIMESTAMP,
    refresh_status    VARCHAR2(20)  NOT NULL,
    rows_staged       NUMBER(18)    DEFAULT 0 NOT NULL,
    rows_merged       NUMBER(18)    DEFAULT 0 NOT NULL,
    rows_deleted      NUMBER(18)    DEFAULT 0 NOT NULL,
    error_message     VARCHAR2(4000),
    created_by        VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date     DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by   VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date  DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_refresh_run_pk PRIMARY KEY (refresh_run_key),
    CONSTRAINT xxrg_refresh_run_ck1 CHECK (refresh_mode IN ('FULL', 'INCREMENTAL')),
    CONSTRAINT xxrg_refresh_run_ck2 CHECK (refresh_status IN ('RUNNING', 'SUCCESS', 'FAILED'))
);

PROMPT Creating fact and staging tables

CREATE TABLE xxrg_fact_gl_tb_atype (
    gl_tb_atype_key      NUMBER(18)   NOT NULL,
    ledger_key           NUMBER(18)   NOT NULL,
    period_key           NUMBER(18)   NOT NULL,
    account_type_key     NUMBER(18)   NOT NULL,
    balance_type_key     NUMBER(18)   NOT NULL,
    currency_key         NUMBER(18)   NOT NULL,
    refresh_run_key      NUMBER(18)   NOT NULL,
    opening_balance      NUMBER       DEFAULT 0 NOT NULL,
    opening_balance_dr   NUMBER       DEFAULT 0 NOT NULL,
    opening_balance_cr   NUMBER       DEFAULT 0 NOT NULL,
    period_debit         NUMBER       DEFAULT 0 NOT NULL,
    period_credit        NUMBER       DEFAULT 0 NOT NULL,
    period_net_activity  NUMBER       DEFAULT 0 NOT NULL,
    closing_balance      NUMBER       DEFAULT 0 NOT NULL,
    closing_balance_dr   NUMBER       DEFAULT 0 NOT NULL,
    closing_balance_cr   NUMBER       DEFAULT 0 NOT NULL,
    source_ledger_id     NUMBER(18)   NOT NULL,
    source_period_name   VARCHAR2(30) NOT NULL,
    source_account_type  VARCHAR2(1)  NOT NULL,
    created_by           VARCHAR2(100) DEFAULT USER NOT NULL,
    creation_date        DATE          DEFAULT SYSDATE NOT NULL,
    last_updated_by      VARCHAR2(100) DEFAULT USER NOT NULL,
    last_update_date     DATE          DEFAULT SYSDATE NOT NULL,
    last_refresh_date    DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xxrg_fact_atype_pk PRIMARY KEY (gl_tb_atype_key),
    CONSTRAINT xxrg_fact_atype_u1 UNIQUE (
        ledger_key,
        period_key,
        account_type_key,
        balance_type_key,
        currency_key
    ),
    CONSTRAINT xxrg_fact_atype_fk_ledger FOREIGN KEY (ledger_key)
        REFERENCES xxrg_dim_ledger (ledger_key),
    CONSTRAINT xxrg_fact_atype_fk_period FOREIGN KEY (period_key)
        REFERENCES xxrg_dim_gl_period (period_key),
    CONSTRAINT xxrg_fact_atype_fk_atype FOREIGN KEY (account_type_key)
        REFERENCES xxrg_dim_account_type (account_type_key),
    CONSTRAINT xxrg_fact_atype_fk_bal FOREIGN KEY (balance_type_key)
        REFERENCES xxrg_dim_bal_type (balance_type_key),
    CONSTRAINT xxrg_fact_atype_fk_curr FOREIGN KEY (currency_key)
        REFERENCES xxrg_dim_currency (currency_key),
    CONSTRAINT xxrg_fact_atype_fk_run FOREIGN KEY (refresh_run_key)
        REFERENCES xxrg_dim_refresh_run (refresh_run_key)
);

CREATE GLOBAL TEMPORARY TABLE xxrg_stg_gl_tb_atype (
    refresh_run_key      NUMBER(18)   NOT NULL,
    ledger_key           NUMBER(18)   NOT NULL,
    period_key           NUMBER(18)   NOT NULL,
    account_type_key     NUMBER(18)   NOT NULL,
    balance_type_key     NUMBER(18)   NOT NULL,
    currency_key         NUMBER(18)   NOT NULL,
    opening_balance      NUMBER       DEFAULT 0 NOT NULL,
    opening_balance_dr   NUMBER       DEFAULT 0 NOT NULL,
    opening_balance_cr   NUMBER       DEFAULT 0 NOT NULL,
    period_debit         NUMBER       DEFAULT 0 NOT NULL,
    period_credit        NUMBER       DEFAULT 0 NOT NULL,
    period_net_activity  NUMBER       DEFAULT 0 NOT NULL,
    closing_balance      NUMBER       DEFAULT 0 NOT NULL,
    closing_balance_dr   NUMBER       DEFAULT 0 NOT NULL,
    closing_balance_cr   NUMBER       DEFAULT 0 NOT NULL,
    source_ledger_id     NUMBER(18)   NOT NULL,
    source_period_name   VARCHAR2(30) NOT NULL,
    source_account_type  VARCHAR2(1)  NOT NULL
) ON COMMIT PRESERVE ROWS;

PROMPT Creating indexes

CREATE INDEX xxrg_fact_atype_n1 ON xxrg_fact_gl_tb_atype (ledger_key, period_key);
CREATE INDEX xxrg_fact_atype_n2 ON xxrg_fact_gl_tb_atype (account_type_key);
CREATE INDEX xxrg_fact_atype_n3 ON xxrg_fact_gl_tb_atype (refresh_run_key);
CREATE INDEX xxrg_stg_atype_n1 ON xxrg_stg_gl_tb_atype (
    refresh_run_key,
    ledger_key,
    period_key,
    account_type_key,
    balance_type_key,
    currency_key
);

PROMPT Creating insert triggers

CREATE OR REPLACE TRIGGER xxrg_dim_ledger_bir
BEFORE INSERT ON xxrg_dim_ledger
FOR EACH ROW
BEGIN
    IF :NEW.ledger_key IS NULL THEN
        SELECT xxrg_dim_ledger_s.NEXTVAL INTO :NEW.ledger_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
END;
/

CREATE OR REPLACE TRIGGER xxrg_dim_gl_period_bir
BEFORE INSERT ON xxrg_dim_gl_period
FOR EACH ROW
BEGIN
    IF :NEW.period_key IS NULL THEN
        SELECT xxrg_dim_gl_period_s.NEXTVAL INTO :NEW.period_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
END;
/

CREATE OR REPLACE TRIGGER xxrg_dim_account_type_bir
BEFORE INSERT ON xxrg_dim_account_type
FOR EACH ROW
BEGIN
    IF :NEW.account_type_key IS NULL THEN
        SELECT xxrg_dim_account_type_s.NEXTVAL INTO :NEW.account_type_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
END;
/

CREATE OR REPLACE TRIGGER xxrg_dim_bal_type_bir
BEFORE INSERT ON xxrg_dim_bal_type
FOR EACH ROW
BEGIN
    IF :NEW.balance_type_key IS NULL THEN
        SELECT xxrg_dim_bal_type_s.NEXTVAL INTO :NEW.balance_type_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
END;
/

CREATE OR REPLACE TRIGGER xxrg_dim_currency_bir
BEFORE INSERT ON xxrg_dim_currency
FOR EACH ROW
BEGIN
    IF :NEW.currency_key IS NULL THEN
        SELECT xxrg_dim_currency_s.NEXTVAL INTO :NEW.currency_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
END;
/

CREATE OR REPLACE TRIGGER xxrg_dim_refresh_run_bir
BEFORE INSERT ON xxrg_dim_refresh_run
FOR EACH ROW
BEGIN
    IF :NEW.refresh_run_key IS NULL THEN
        SELECT xxrg_dim_refresh_run_s.NEXTVAL INTO :NEW.refresh_run_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
END;
/

CREATE OR REPLACE TRIGGER xxrg_fact_gl_tb_atype_bir
BEFORE INSERT ON xxrg_fact_gl_tb_atype
FOR EACH ROW
BEGIN
    IF :NEW.gl_tb_atype_key IS NULL THEN
        SELECT xxrg_fact_gl_tb_atype_s.NEXTVAL INTO :NEW.gl_tb_atype_key FROM dual;
    END IF;

    :NEW.created_by := NVL(:NEW.created_by, USER);
    :NEW.creation_date := NVL(:NEW.creation_date, SYSDATE);
    :NEW.last_updated_by := NVL(:NEW.last_updated_by, USER);
    :NEW.last_update_date := NVL(:NEW.last_update_date, SYSDATE);
    :NEW.last_refresh_date := NVL(:NEW.last_refresh_date, SYSDATE);
END;
/

PROMPT Creating reporting view

CREATE OR REPLACE VIEW xxrg_v_gl_tb_atype AS
SELECT
    f.gl_tb_atype_key,
    l.source_ledger_id,
    l.ledger_name,
    l.ledger_short_name,
    l.chart_of_accounts_id,
    p.period_set_name,
    p.period_type,
    p.period_name,
    p.period_year,
    p.period_num,
    at.account_type_code,
    at.account_type_name,
    at.financial_statement_type,
    at.normal_balance_side,
    bt.balance_type_code,
    bt.balance_type_name,
    c.currency_code,
    f.opening_balance,
    f.opening_balance_dr,
    f.opening_balance_cr,
    f.period_debit,
    f.period_credit,
    f.period_net_activity,
    f.closing_balance,
    f.closing_balance_dr,
    f.closing_balance_cr,
    f.last_refresh_date,
    rr.refresh_run_key,
    rr.refresh_mode,
    rr.refresh_status
FROM xxrg_fact_gl_tb_atype f
JOIN xxrg_dim_ledger l
    ON l.ledger_key = f.ledger_key
JOIN xxrg_dim_gl_period p
    ON p.period_key = f.period_key
JOIN xxrg_dim_account_type at
    ON at.account_type_key = f.account_type_key
JOIN xxrg_dim_bal_type bt
    ON bt.balance_type_key = f.balance_type_key
JOIN xxrg_dim_currency c
    ON c.currency_key = f.currency_key
JOIN xxrg_dim_refresh_run rr
    ON rr.refresh_run_key = f.refresh_run_key;

COMMENT ON TABLE xxrg_fact_gl_tb_atype IS
    'EBS R12 GL trial balance fact at ledger, period, account type, balance type, and currency grain.';

COMMENT ON TABLE xxrg_stg_gl_tb_atype IS
    'Session-private staging table used by XXRG_GL_TB_REFRESH_PKG.';

PROMPT GL trial balance dimensional model DDL complete
