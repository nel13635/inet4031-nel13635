# Access Control policy

**Purpose:** Prevent unauthorized access to platform resources.

**Scope:** Harborlight statustracker, Local VM, repository and platform personnel.

## Policy statements
- Workloads must run without root or privilege escalation where supported.
- Application identities must not read Secrets or modify deployments unless explicitly authorized.
- Database access must be restricted to approved clients.
- Changes must use protected master pull requests.

**Roles:** Elena Brandt owns compliance; Sam Whitfield implements and verifies controls; Marcus Reyes approves residual risk.

**Verification:** C-06–C-17 in controls.csv.

**Exceptions:** Submit rationale, owner, compensating controls and expiry to Elena and Marcus; record approval in the risk register.

**Review:** Before contract renewal, then quarterly. Draft pending approval.