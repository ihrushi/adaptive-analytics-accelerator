# Adaptive Analytics Accelerator - Dimensional ER Diagram

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

Artifact revision: `r004`

## Procurement Spend Star Schema

```mermaid
erDiagram
    AA_DIM_DATE ||--o{ AA_FACT_PO_SPEND : accounting_date_key
    AA_DIM_SUPPLIER ||--o{ AA_FACT_PO_SPEND : supplier_key
    AA_DIM_BUYER ||--o{ AA_FACT_PO_SPEND : buyer_key
    AA_DIM_ITEM ||--o{ AA_FACT_PO_SPEND : item_key
    AA_DIM_ORG ||--o{ AA_FACT_PO_SPEND : org_key
    AA_DIM_PO_STATUS ||--o{ AA_FACT_PO_SPEND : po_status_key
    AA_DIM_CURRENCY ||--o{ AA_FACT_PO_SPEND : currency_key
    AA_DIM_REFRESH_RUN ||--o{ AA_FACT_PO_SPEND : refresh_run_key

    AA_FACT_PO_SPEND {
        number po_spend_key PK
        string source_system UK
        string po_header_id UK
        string po_line_id UK
        number accounting_date_key FK
        number supplier_key FK
        number buyer_key FK
        number item_key FK
        number org_key FK
        number po_status_key FK
        number currency_key FK
        number refresh_run_key FK
        number ordered_qty
        number ordered_amt
        number received_amt
        number invoiced_amt
        number open_amt
    }

    AA_DIM_DATE {
        number date_key PK
        date calendar_date UK
        number calendar_year
        number calendar_quarter
        number calendar_month
    }

    AA_DIM_SUPPLIER {
        number supplier_key PK
        string source_system UK
        string supplier_id UK
        string supplier_name
        string supplier_type
    }

    AA_DIM_BUYER {
        number buyer_key PK
        string source_system UK
        string buyer_id UK
        string buyer_name
    }

    AA_DIM_ITEM {
        number item_key PK
        string source_system UK
        string item_id UK
        string item_number
        string category_name
    }

    AA_DIM_ORG {
        number org_key PK
        string source_system UK
        string org_id UK
        string org_name
    }

    AA_DIM_PO_STATUS {
        number po_status_key PK
        string source_system UK
        string po_status UK
        string status_description
    }

    AA_DIM_CURRENCY {
        number currency_key PK
        string currency_code UK
        string currency_name
    }

    AA_DIM_REFRESH_RUN {
        number refresh_run_key PK
        string refresh_type
        string run_status
        timestamp started_at
        timestamp ended_at
    }
```

## Diagram Notes

- Fact grain: one row per purchase order line per accounting date.
- Central fact: `AA_FACT_PO_SPEND`.
- Business dimensions: date, supplier, buyer, item, organization, purchase
  order status, and currency.
- Technical dimension: `AA_DIM_REFRESH_RUN` supports refresh audit and lineage.
- Staging table `AA_STG_PO_SPEND` is intentionally omitted from the business
  star-schema view because it is an ETL working table.
