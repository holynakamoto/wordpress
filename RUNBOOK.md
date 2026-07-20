# Audit Runbook

This is the step-by-step process for using the WordPress Security Audit Lab.
It restates the safety and authorization boundary that governs all work in
this repo, then walks through the four audit phases.

## Safety and authorization boundary

- Test only the local Docker environment set up by this repo, or another
  system for which the researcher has explicit written authorization.
- Do not scan, probe, modify, or exploit public WordPress installations.
- Prefer source analysis and narrowly scoped local requests over broad
  automated scanning.
- Do not publish candidate details, exploit code, screenshots, or reports
  before coordinated disclosure permits it.
- Manually validate all AI-generated hypotheses — an AI suggestion is a
  starting point, never a finding.
- Disclose AI assistance and its extent in any HackerOne report.
- Preserve an evidence trail containing the exact source revision,
  configuration, request, response, and reproduction steps.

## Before you start

1. Stand up the lab: `scripts/setup-lab.sh`, then `scripts/lab.sh start`.
2. Confirm it's healthy: `scripts/verify-lab.sh`.
3. Record the environment: `scripts/write-manifest.sh`.
4. Create test identities: `scripts/create-test-users.sh`. This creates one
   account per trust boundary — Subscriber, Contributor, Author, Editor, and
   Administrator — with generated passwords written to
   `.security-research/local-credentials.md` (gitignored, local-only).
5. Re-verify current eligibility rules in
   `.security-research/eligibility-baseline.md` before selecting a target.

## Phase A: Attack-surface mapping

Inventory attacker-controlled entry points and their permission callbacks
using `.security-research/attack-surface-inventory.md`:

- REST API routes, including batch and nested dispatch.
- AJAX actions for authenticated and unauthenticated users.
- XML-RPC methods where a concrete security impact exists.
- Upload, media, archive, image, and filesystem processing.
- Authentication, password reset, application passwords, and session handling.
- Post metadata, options, object cache, cron, and background tasks.
- Serialization/deserialization and dynamic callback behavior.
- SQL query construction and differences between scalar and array handling.
- Multisite-specific privilege boundaries.

## Phase B: Candidate triage

For every candidate, open an entry in
`.security-research/candidate-register.md` and answer:

1. What input can the attacker control?
2. What exact code path carries it to the sensitive operation?
3. What authentication or role is required?
4. Does the default or common configuration expose it?
5. What capability does the attacker gain that they did not already possess?
6. Can it be reproduced twice from a clean state?
7. What benign explanation or existing security control could invalidate it?

Reject scanner-only output, theoretical sinks without reachability, self-XSS,
administrator-equivalent behavior, public-data disclosure, low-impact
version/path disclosure, denial of service, and other program exclusions.
Log rejections in the candidate register too — a documented rejection is part
of the research record.

## Phase C: Local validation

- Reproduce against a clean installation at the recorded commit. Preserve
  evidence first, then restore `wordpress-develop` to the exact commit
  recorded in the manifest with `git -C wordpress-develop checkout
  <commit>` (or delete `wordpress-develop` and re-run `scripts/setup-lab.sh`
  followed by the same checkout) — never rely on `scripts/lab.sh reset` or a
  plain `scripts/setup-lab.sh` rerun alone, since neither pins the source to
  that commit and either could leave Phase C validating modified source.
  Once the source is pinned, `scripts/lab.sh reset --confirm` may still be
  used to reset the containers and database.
- Use the least privileged attacker account possible (see the test identities
  created in step 4 above).
- Demonstrate only the minimum impact required to prove the boundary
  crossing.
- Never use persistence, destructive payloads, reverse shells, or data
  unrelated to the proof.
- Capture evidence with `scripts/capture-logs.sh` and store request/response
  pairs and DB snapshots under `.security-research/evidence/`.
- Add a focused regression test when feasible.
- Re-test after resetting the environment.

## Phase D: Duplicate check and report preparation

- Check public advisories and HackerOne Hacktivity without revealing the
  candidate.
- Confirm the behavior remains unpatched at the current supported revision.
- Prepare the private report using
  `.security-research/report-template.md` — summary, severity rationale,
  affected revision/version, prerequisites, exact reproduction, expected
  versus actual result, impact, evidence, remediation direction, and the
  AI-assistance disclosure statement.
- Submit only after the human account owner reviews and explicitly approves
  the final report.

## Operational commands

```bash
scripts/lab.sh start              # bring up the lab
scripts/lab.sh stop               # stop the lab without deleting its data
scripts/lab.sh cli -- core version  # run WP-CLI inside the lab
scripts/lab.sh test                # run the WordPress PHP test suite
scripts/lab.sh reset --confirm    # destructively reset lab containers and data
scripts/capture-logs.sh           # dump container logs into evidence/logs/
```

`scripts/lab.sh reset` is destructive and must not be run until evidence and
any needed database state have been preserved.
