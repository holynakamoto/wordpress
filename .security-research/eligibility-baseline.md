# Bug Bounty Eligibility Baseline

**Re-verify these rules against the live program pages immediately before
selecting a target, and again immediately before submission.** Program rules
change; this file is a starting reference, not a source of truth at
submission time.

- Wordfence Intelligence Bug Bounty Program: `https://www.wordfence.com/threat-intel/bug-bounty/`
- Patchstack Bug Bounty Program: `https://patchstack.com/bug-bounty/`
- WordPress Core disclosure route: `https://hackerone.com/wordpress`
- Official guidance: `https://make.wordpress.org/core/handbook/testing/reporting-security-vulnerabilities/`

## Wordfence

- High-threat classes — unauthenticated or Subscriber-level RCE, arbitrary PHP
  file operations, arbitrary options update, authentication bypass to
  administrator, and privilege escalation to administrator — are broadly
  eligible from **25 active installations**, subject to repository and asset
  exclusions.
- Stored XSS and SQL injection are broadly eligible from **500 active
  installations** when exploitable by an unauthenticated or low-level
  account.
- A new standard Wordfence researcher generally needs at least **50,000
  active installations** for vulnerability classes outside those special
  categories.

## Patchstack

- Generally requires at least **1,000 active installations**.
- The component must be at its **latest release**.
- The component must be **publicly obtainable**.
- The latest release must be **no older than three years**.

## Target selection guidance

- Prefer free WordPress.org components with at least 50,000 active
  installations for the first audit — this keeps more vulnerability classes
  eligible and makes the target easy for triage teams to reproduce.
- Exclude any product with its own bounty program until that program's rules
  have been reviewed and selected as the disclosure route.
- Do not submit the same finding to two programs unless both programs
  explicitly permit it and the ownership/disclosure terms are compatible.
- Plugins are excluded from the Core disclosure route unless explicitly
  listed as in-scope assets by the program.
