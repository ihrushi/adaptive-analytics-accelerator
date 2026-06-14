# Transport Packaging

Use this reference when creating a professional PDF guide and zip transport bundle.

## Folder Layout

Create a versioned folder under `dist/`:

```text
dist/<package_name>_v<version>/
  docs/
  sql/
    ddl/
    packages/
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
- Dimensional model diagram or structured model summary
- Source extraction pattern
- Balance formulas
- Execution order
- Example refresh calls
- Controls and reconciliation checks
- Known limitations and extension path
- Transport package contents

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
- SQL execution order
- Scope
- Deployment notes

Start from:

```text
assets/templates/ebs-r12-gl-trial-balance/transport/MANIFEST.md
```

## Zip Verification

After creating or updating the zip:

```bash
unzip -l <zip-file>
file <pdf-file> <zip-file>
shasum -a 256 <zip-file>
git diff --check
```

If text extraction tooling is available, verify the PDF heading contains `Adaptive Analytics Accelerator`.
