# adaptive-analytics-accelerator Semantic Model Assets

Project: `adaptive-analytics-accelerator`

Created by Hrushikesh Khopkar.

This folder is the GitHub-facing semantic-model area for
`adaptive-analytics-accelerator`.

Oracle Analytics Cloud SMML artifacts must ultimately live in the GitHub
repository, branch, and folder path selected during the Part 2 discovery flow.

## Files

- `gl_trial_balance.semantic-contract.json` describes the current GL trial
  balance dimensional model in a tool-neutral contract that can be applied to
  Oracle Analytics Semantic Model Markup Language (SMML).
- `oracle-analytics-smml/` is reserved for Oracle-exported or Git-cloned SMML
  files when an importable Oracle Analytics semantic model is created.

## Oracle Analytics SMML Use

Oracle Analytics SMML is JSON-based semantic model source. For a directly
importable Oracle model, start from one of these Oracle-generated baselines:

1. A Semantic Modeler exported `.zip`.
2. A Git-cloned Semantic Modeler project.
3. `rpdtojson` output generated from an existing `.rpd`.

Then use `gl_trial_balance.semantic-contract.json` to patch the physical,
logical, presentation, join, and measure objects in that baseline.

The contract file itself is not a direct Oracle import artifact. It is the
stable source-to-semantic mapping that keeps the generated SMML aligned to the
dimensional model.
