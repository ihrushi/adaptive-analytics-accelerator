SET DEFINE OFF

CREATE OR REPLACE PACKAGE xxrg_gl_tb_refresh_pkg AUTHID DEFINER AS
    /*
      Refreshes the EBS R12 GL trial balance dimensional model at account type
      grain for one ledger and one accounting period.

      The package does not COMMIT. The caller controls transaction boundaries.
    */

    PROCEDURE seed_static_dimensions;

    PROCEDURE refresh_full (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER
    );

    PROCEDURE refresh_incremental (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER
    );

    PROCEDURE refresh (
        p_ledger_id       IN  NUMBER,
        p_period_name     IN  VARCHAR2,
        p_refresh_run_key OUT NUMBER,
        p_refresh_mode    IN  VARCHAR2 DEFAULT 'INCREMENTAL'
    );
END xxrg_gl_tb_refresh_pkg;
/

SHOW ERRORS PACKAGE xxrg_gl_tb_refresh_pkg
