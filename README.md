# WordPress Security Audit Lab

A private, local-only lab for authorized WordPress security research. See
[`RUNBOOK.md`](RUNBOOK.md) for the full audit workflow and the safety and
authorization boundary that governs all work in this repo.

## Quick start

```bash
scripts/setup-lab.sh      # clone wordpress-develop into a gitignored directory
scripts/lab.sh start      # install dependencies and bring up the local WordPress environment
scripts/verify-lab.sh     # confirm the environment is healthy
scripts/write-manifest.sh # record the exact source revision and environment versions
```

## Scripts

- `scripts/setup-lab.sh` — clones `WordPress/wordpress-develop` (trunk) into `wordpress-develop/`, without ever overwriting an existing checkout
- `scripts/lab.sh` — wraps the official `npm run env:*` toolchain: `start`, `stop`, `reset --confirm`, `cli -- <args>`, `test`
- `scripts/verify-lab.sh` — checks that the local environment is up and healthy
- `scripts/write-manifest.sh` — records the environment/audit manifest under `.security-research/manifests/`

Research-process tooling — test accounts for every trust level, evidence
capture, the candidate register, and report templates — lives under
`.security-research/` and is documented in `RUNBOOK.md`.
