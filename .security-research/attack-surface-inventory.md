# Attack Surface Inventory

Checklist of entry-point categories to inventory during Phase A
(attack-surface mapping — see [`../RUNBOOK.md`](../RUNBOOK.md)). For each
category, record the concrete routes/hooks/functions found in the current
source revision and their permission callbacks. Update this file as the audit
progresses; it is a living document, not a one-time checklist.

- [ ] **REST API routes**, including batch and nested dispatch
  - Routes found:
  - Permission callbacks:
- [ ] **AJAX actions**, for authenticated and unauthenticated users
  - `wp_ajax_*` / `wp_ajax_nopriv_*` actions found:
  - Capability checks:
- [ ] **XML-RPC methods** where a concrete security impact exists
  - Methods found:
  - Auth requirements:
- [ ] **Upload, media, archive, image, and filesystem processing**
  - Entry points found:
  - Validation/sanitization in place:
- [ ] **Authentication, password reset, application passwords, and session handling**
  - Entry points found:
  - Notes:
- [ ] **Post metadata, options, object cache, cron, and background tasks**
  - Entry points found:
  - Capability checks:
- [ ] **Serialization/deserialization and dynamic callback behavior**
  - Entry points found (e.g. `call_user_func`, magic methods, `unserialize`):
  - Notes:
- [ ] **SQL query construction** and differences between scalar and array handling
  - Query builders/entry points found:
  - Notes:
- [ ] **Multisite-specific privilege boundaries**
  - Entry points found:
  - Notes:

## Source revision this inventory applies to

- Commit: (fill in from `.security-research/manifests/`)
- Date inventoried:
