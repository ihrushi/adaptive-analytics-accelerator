CREATE OR REPLACE PACKAGE aa_po_spend_refresh_pkg AS
  PROCEDURE refresh_full(
    p_from_date     IN DATE DEFAULT NULL,
    p_to_date       IN DATE DEFAULT NULL,
    p_source_system IN VARCHAR2 DEFAULT 'CUSTOM_ERP'
  );

  PROCEDURE refresh_incremental(
    p_since_date    IN DATE,
    p_source_system IN VARCHAR2 DEFAULT 'CUSTOM_ERP'
  );
END aa_po_spend_refresh_pkg;
/

SHOW ERRORS PACKAGE aa_po_spend_refresh_pkg
