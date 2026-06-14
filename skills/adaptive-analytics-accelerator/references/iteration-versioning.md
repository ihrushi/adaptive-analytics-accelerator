# Iteration and Versioning

Project: `adaptive-analytics-accelerator`

Use this reference when the user reviews generated output and wants to change
an earlier answer, fine tune the dimensional model, regenerate SQL/PLSQL, or
produce another semantic-model revision.

## Revision Model

Keep two version concepts separate:

- Skill version: the version of `adaptive-analytics-accelerator` itself.
- Artifact revision: the generated output revision for a specific user run.

Use artifact revisions such as `r001`, `r002`, and `r003`. The first generated
package is `r001`. Each answer correction or model fine-tuning cycle creates the
next revision unless the user explicitly asks to overwrite the prior output.

Recommended package folder:

```text
dist/adaptive-analytics-accelerator_<subject>_r<revision>_v<package_version>/
```

For working folders, use:

```text
runs/<subject>/r001/
runs/<subject>/r002/
```

or the project-specific equivalent. Keep prior revisions available for
comparison.

## Required Revision Fields

Track these fields in `docs/iteration_history.md`:

- run identifier
- skill version
- package version
- artifact revision
- parent artifact revision
- answer-set version
- changed question numbers
- previous answer and revised answer
- normalized requirement-state field changed
- impact analysis
- stale artifacts
- regenerated artifacts
- assumptions carried forward
- validation performed

## Correction Workflow

When the user changes an earlier answer:

1. Locate the existing question-and-answer log and confirmed scope when
   available.
2. Preserve the original answer in the log and append the correction with date,
   revised option, and normalized state.
3. Identify downstream fields affected by the changed answer.
4. Mark dependent artifacts as stale before editing or regenerating.
5. Ask only the additional questions required by the changed answer.
6. Create the next artifact revision.
7. Regenerate only the affected outputs unless the user requests a full
   regeneration.
8. Update `docs/question_answer_log.md`, `docs/iteration_history.md`, manifest,
   semantic contract, SQL, PL/SQL, and PDF/zip package as needed.
9. Summarize what changed, what stayed the same, and what should be validated.

## Impact Rules

Use these defaults unless the user's project requires a stricter approach:

```text
domain or source system changed
  -> regenerate the full model, SQL, PL/SQL, semantic contract, docs, and zip

source object changed
  -> regenerate extraction SQL, staging, affected dimensions/facts, PL/SQL,
     semantic lineage, docs, and zip

fact grain changed
  -> regenerate dimensional model, fact table, keys, indexes, PL/SQL load logic,
     semantic model, docs, and zip

dimension set changed
  -> regenerate affected dimensions, joins, fact foreign keys, PL/SQL dimension
     upserts, semantic dimensions, docs, and zip

measure or formula changed
  -> regenerate fact measures, PL/SQL transforms, semantic measures, docs, and
     reconciliation checks

refresh mode changed
  -> regenerate PL/SQL refresh procedures, audit logic, runbook, manifest, and
     validation notes

GitHub repository, branch, or path changed
  -> regenerate semantic contract placement notes, SMML README, manifest, and
     package metadata

presentation names, folders, synonyms, or descriptions changed
  -> regenerate semantic contract and documentation only unless physical names
     also change
```

## Question Log Requirements

In `docs/question_answer_log.md`, show both the original and corrected values:

```text
Question 4
Original answer: 2. <label>
Correction in r002: 5. <label>
Normalized state changed from <old_field_value> to <new_field_value>.
Downstream impact: <summary>
```

Do not delete the original answer. The purpose of the log is auditability.

## Iteration History Format

Use a concise table:

```markdown
| Revision | Parent | Change Request | Changed Questions | Impact | Regenerated Artifacts | Validation |
| --- | --- | --- | --- | --- | --- | --- |
| r001 | None | Initial generation | All | Baseline | All | Static checks |
| r002 | r001 | Changed Q4 to option 5 | Q4 | Fact grain and semantic joins | DDL, PL/SQL, semantic contract, docs | Static checks |
```

After the table, include short sections for:

- current active answer set
- open decisions
- validation gaps

## User Interaction Pattern

When the user asks to revise output, respond with a short revision menu:

```text
Which revision action do you want?

1. Change an earlier question answer
2. Add a new dimension or measure
3. Change the fact grain
4. Change refresh or source extraction logic
5. Change OAC SMML / semantic model settings
6. Regenerate the full package from the current answers
```

Then continue one question at a time.
