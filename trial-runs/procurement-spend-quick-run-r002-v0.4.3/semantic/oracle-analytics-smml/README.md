# Oracle Analytics SMML Base Spec - Procurement Spend

Project: `adaptive-analytics-accelerator`

Created by: Hrushikesh Khopkar

## Status

This quick trial produces an Oracle Analytics Cloud semantic contract and base
spec, not directly importable Oracle SMML.

Direct importable SMML requires one of these baselines:

1. Exported Semantic Modeler `.zip`
2. Git-cloned Oracle Analytics SMML project folder
3. `rpdtojson` output generated from an existing `.rpd`

## GitHub Target

```text
Repository: ihrushi/adaptive-analytics-accelerator
Branch: main
Path: semantic/procurement-spend
```

## Semantic Model Summary

- Semantic model: Procurement Spend Analytics
- Business model: Procurement Spend
- Subject area: Procurement Spend Analytics
- Primary physical source: `AA_V_PO_SPEND`
- Fact grain: one row per purchase order line per accounting date

## Modeler Implementation Notes

- Use `AA_V_PO_SPEND` as the primary reporting view when building the physical
  layer.
- Create one logical fact table named `Purchase Order Spend`.
- Create logical dimensions for supplier, buyer, item, organization,
  accounting date, purchase order status, and currency.
- Hide surrogate keys and refresh-run keys from the presentation layer.
- Expose spend metrics in a `Spend Measures` folder.
- Run Check Consistency and Advanced Check before publishing.
