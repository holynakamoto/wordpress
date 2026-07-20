# Security Research Workspace

This directory holds research-process artifacts for the WordPress Security
Audit Lab: manifests, evidence, credentials, and templates. See
[`../RUNBOOK.md`](../RUNBOOK.md) for the full audit workflow.

## What lives here

- `manifests/` — committed. Timestamped environment/audit manifests written by
  `scripts/write-manifest.sh` (source commit, toolchain versions, container
  config). Contains no vulnerability details, so it is safe to commit.
- `evidence/` — **never committed** (gitignored). Request/response pairs,
  container log dumps from `scripts/capture-logs.sh`, and database
  before/after snapshots for candidates under investigation.
- `local-credentials.md` — **never committed** (gitignored). Generated
  passwords for the five test accounts, written by
  `scripts/create-test-users.sh`.
- `candidate-register.md` — committed template. One structured entry per
  hypothesis investigated, confirmed or not.
- `attack-surface-inventory.md` — committed template. Checklist of entry-point
  categories to inventory during Phase A.
- `eligibility-baseline.md` — committed reference doc. Current Wordfence and
  Patchstack eligibility thresholds, to be re-verified before use.
- `report-template.md` — committed template. Private HackerOne submission
  draft fields.

## Handling rules

- Never commit anything under `evidence/` or `local-credentials.md` — the
  top-level `.gitignore` enforces this, but do not work around it.
- Never publish candidate details, exploit code, screenshots, or evidence
  outside this machine before the relevant bug bounty program has approved
  coordinated disclosure.
- Treat everything in `evidence/` as containing potentially sensitive
  candidate detail, even before a finding is confirmed.
