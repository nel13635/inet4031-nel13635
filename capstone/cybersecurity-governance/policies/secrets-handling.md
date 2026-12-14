# Secrets Handling policy

**Purpose:** Prevent disclosure of credentials in the public repository.

**Scope:** Harborlight statustracker, Local VM, repository and platform personnel.

## Policy statements
- Credentials must never be committed or included in audit documents.
- Full git history and working tree must be scanned with redaction.
- Confirmed exposed credentials must be rotated and reported to the TA.
- False positives must be documented by fingerprint without secret values.

**Roles:** Elena Brandt owns compliance; Sam Whitfield implements and verifies controls; Marcus Reyes approves residual risk.

**Verification:** C-04–C-05 in controls.csv.

**Exceptions:** Submit rationale, owner, compensating controls and expiry to Elena and Marcus; record approval in the risk register.

**Review:** Before contract renewal, then quarterly. Draft pending approval.