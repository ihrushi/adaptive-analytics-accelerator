# Transport Packaging

Project: `adaptive-analytics-accelerator`

Use this reference when creating a professional PDF guide and zip transport bundle.

## Folder Layout

Create a versioned folder under `dist/`. When output is regenerated after a
changed answer, include the artifact revision in the folder name:

```text
dist/adaptive-analytics-accelerator_<domain_or_subject>_r<revision>_v<version>/
  docs/
    dimensional_model_er_diagram.md
    question_answer_log.md
    iteration_history.md
  sql/
    ddl/
    packages/
  semantic/      # optional when semantic-model output is requested
  MANIFEST.md
```

Create PDF build files under:

```text
build/pdf/
```

## PDF Guide

The PDF should include:

- Heading: `Adaptive Analytics Accelerator`
- Creator credit: Hrushikesh Khopkar
- Package version and date
- Confirmed scope
- Dimensional model ER/star-schema diagram
- Question-and-answer log or summary of requirement choices
- Iteration history and changed-answer impact when the package is a regenerated revision
- Structured model summary
- Source extraction pattern
- Balance formulas
- Execution order
- Example refresh calls
- Controls and reconciliation checks
- Known limitations and extension path
- Transport package contents
- Semantic model or SMML contract when requested

When LaTeX is used, start from:

```text
assets/templates/ebs-r12-gl-trial-balance/transport/gl_trial_balance_transport_guide.tex
```

Compile the PDF with the LaTeX compile skill when available. If compilation is blocked by sandbox permissions, request escalation for the compile command rather than leaving the package incomplete.

## Manifest

Include:

- Package name
- Version
- Date
- Created by Hrushikesh Khopkar
- Purpose
- Contents
- Dimensional ER/star-schema diagram location
- Question-and-answer log location
- Iteration history location and active artifact revision
- SQL execution order
- Semantic-model contents and GitHub path when included
- Scope
- Deployment notes

Start from:

```text
assets/templates/ebs-r12-gl-trial-balance/transport/MANIFEST.md
```

Use that manifest only as a formatting example unless the confirmed live scope
is EBS R12 GL trial balance. Replace package name, source system, module, grain,
SQL files, semantic files, and deployment notes with the current user's selected
domain and source.

## Zip Verification

After creating or updating the zip:

```bash
unzip -l <zip-file>
file <pdf-file> <zip-file>
shasum -a 256 <zip-file>
git diff --check
```

If text extraction tooling is available, verify the PDF heading contains `Adaptive Analytics Accelerator`.
