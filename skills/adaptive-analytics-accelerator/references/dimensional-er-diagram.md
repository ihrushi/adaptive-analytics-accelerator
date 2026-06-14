# Dimensional ER Diagram

Project: `adaptive-analytics-accelerator`

Use this reference before generating or reviewing the birds-eye visual for the
dimensional model.

## Required Diagram Artifact

Every generated model package should include:

```text
docs/dimensional_model_er_diagram.md
```

The default diagram format is Mermaid because it stays editable in Markdown and
works well in GitHub. If a renderer is available and the user asks for a
transport-ready visual, also generate an SVG or PNG beside the Markdown file.

## Diagram Rules

The diagram must show:

- central fact table or fact tables
- surrounding dimension tables
- fact grain
- primary keys for facts and dimensions
- foreign-key relationships from facts to dimensions
- role-playing dimensions, such as accounting date versus invoice date
- bridge tables when many-to-many relationships are included
- note when staging, audit, or refresh-control tables are intentionally omitted
  from the business-facing star-schema view

Keep the diagram simple. It should be a birds-eye view, not a full column-by-
column data dictionary.

## Mermaid ER Pattern

Use this pattern for a single-fact star schema:

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_SALES : customer_key
    DIM_PRODUCT ||--o{ FACT_SALES : product_key
    DIM_DATE ||--o{ FACT_SALES : order_date_key

    FACT_SALES {
        number sales_key PK
        number customer_key FK
        number product_key FK
        number order_date_key FK
        number sales_amt
    }

    DIM_CUSTOMER {
        number customer_key PK
        string customer_id UK
        string customer_name
    }
```

Use table names from the generated DDL exactly. Use the same key names,
relationship labels, and naming convention used in SQL.

## Diagram Notes

After the diagram, include short notes:

- fact grain
- included dimensions
- omitted technical tables, usually staging and refresh audit
- known limitations or follow-up modeling decisions

If the generated package includes an OAC semantic model, the diagram should
align with the semantic contract and subject-area design.
