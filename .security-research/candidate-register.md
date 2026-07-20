# Candidate Register

One entry per security hypothesis investigated, whether it was confirmed or
rejected. Copy the template below for each new candidate. Keep rejected
candidates in this file — a documented rejection is evidence that the
research process considered and falsified it.

This file is committed (contains no exploit detail by convention — keep
concrete PoC payloads, requests/responses, and screenshots in
`evidence/candidate-<n>/` instead, and reference them by path here).

## Candidate template

```markdown
### Candidate <n>: <short title>

- Status: investigating | accepted | rejected
- Date opened: <YYYY-MM-DD>
- Date closed: <YYYY-MM-DD or blank>

**Source** (attacker-controlled input):


**Sink** (sensitive operation the input reaches):


**Attacker prerequisites** (auth level, role, config):


**Expected impact** (capability gained beyond what the attacker already had):


**Observed impact** (what was actually reproduced):


**Falsification attempts** (what was tried to disprove this, and the result):


**Evidence** (path under evidence/, e.g. evidence/candidate-<n>/):


**Notes**:

```

## Entries

<!-- Add candidates below, most recent first. -->
