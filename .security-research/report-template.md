# Private HackerOne Report Template

Copy this template into the disclosure program's own submission form once the
candidate has passed adversarial review (Phase D). Do not submit until the
human account owner has reviewed and explicitly approved the final report.

```
## Summary


## Severity rationale


## Affected revision / version

- WordPress source commit (or plugin/theme version):

## Prerequisites

- Attacker authentication level / role required:
- Configuration required (default vs. non-default):

## Reproduction steps

1.
2.
3.

## Expected result


## Actual result


## Impact


## Evidence

(Attach or reference request/response captures, logs, and screenshots from
`.security-research/evidence/candidate-<n>/`. Never attach evidence with
unrelated user data.)

## Remediation direction


## AI assistance disclosure

AI assistance was used for: <source analysis | drafting | both | none>.
The researcher manually reproduced this finding from a clean environment and
personally reviewed every claim in this report before submission.
```

## Pre-submission checklist

- [ ] Candidate is reproducible twice from a clean install at the recorded commit.
- [ ] Candidate crosses a real privilege boundary (not administrator-equivalent behavior, not public-data disclosure, not low-impact version/path disclosure, not denial of service).
- [ ] Public advisories and HackerOne Hacktivity checked without revealing the candidate.
- [ ] Behavior confirmed unpatched at the current supported revision.
- [ ] Eligibility re-verified against the live program page (see `eligibility-baseline.md`).
- [ ] Not submitted to a second program unless both programs explicitly permit it.
- [ ] AI assistance and its extent disclosed in the report.
- [ ] Human account owner has reviewed and explicitly approved this report.
