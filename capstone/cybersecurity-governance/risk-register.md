# Risk register — Harborlight Logistics
Draft assessment, not observed findings or approved exceptions. Score = likelihood × impact (1–5 each). Owners and scores are proposed. Elena reviews exceptions; Marcus approves residual risk. Review before renewal and monthly thereafter.

| ID | Risk | L | I | Score | Owner | Treatment |
|---|---|---:|---:|---:|---|---|
| R01 | Unpatched image vulnerabilities | 3 | 5 | 15 | Sam Whitfield | Upgrade dependencies/base; record each residual CRITICAL CVE separately |
| R02 | Credentials exposed in public git history | 3 | 5 | 15 | Sam Whitfield | Rotate, remove, redact evidence; notify TA |
| R03 | Shared default ServiceAccount | 3 | 4 | 12 | Sam Whitfield | Dedicated account and disable token mounting through OpenTofu |
| R04 | No namespace-wide default deny | 4 | 4 | 16 | Marcus Reyes | Propose temporary acceptance; plan explicit allows before isolation |
| R05 | Pod label impersonation bypasses DB client selection | 3 | 5 | 15 | Sam Whitfield | Restrict pod creation/label changes; consider admission policy |
| R06 | Single VM failure interrupts service | 3 | 5 | 15 | Marcus Reyes | Verify backups and clean rebuild; propose residual acceptance |
| R07 | Misconfigured deployment or gate bypass | 2 | 4 | 8 | Sam Whitfield | Maintain protect-master and required checks |
| R08 | Evidence becomes stale or exposes sensitive metadata | 3 | 4 | 12 | Elena Brandt | Repeat scans, review redaction before publishing |
| R09 | Database or web unavailable during audit | 3 | 4 | 12 | Sam Whitfield | Restore health before testing; verify database readiness |

## Finding and exception log
For each residual HIGH/CRITICAL finding record CVE, package, installed/fixed version, report path, owner, score, treatment, rationale, approval and expiry. No exceptions are approved by this draft.