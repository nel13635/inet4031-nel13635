# Final QA report

**Author/tester:** Hope Nelson 
**Environment:** Local Ubuntu VM (`nelson-inet-4031`), k3s, `inet4031-nel13635`  
**Evidence location:** `capstone/cybersecurity-governance/evidence/latest/` (paths below are relative to this directory). Record the timestamped directory before another run changes the `latest` link.

## Test cases and results

| Test | Expected | Actual / evidence | Result |
|---|---|---|---|
| QA-01 No fixable CRITICAL vulnerabilities | No CRITICAL findings with a fix available | `image.json`: scan exit 0; FixedVersion and severity not reviewed | Pending review |
| QA-02 No CRITICAL vulnerabilities | Zero CRITICAL findings | `image.json`: scan exit 0; count not supplied | Pending review |
| QA-03 HIGH/CRITICAL findings triaged | Compare baseline and final reports | Before/after reports and triage results not supplied | Pending review |
| QA-04 No unresolved historical secrets | Review every fingerprint against triage | `gitleaks.json`: exit 1, consistent with findings; confirm report and resolve or document false positives | Fail (provisional) |
| QA-05 No unresolved working tree secrets | Review findings | `gitleaks-dir.json`: exit 1, consistent with findings; confirm report and triage | Fail (provisional) |
| QA-06 Web runs as UID 10001 and non-root | Inspect web security context | `workloads.txt`: exit 1; settings not verified | Inconclusive |
| QA-07 Web disallows privilege escalation | Inspect allowPrivilegeEscalation | `workloads.txt`: exit 1; settings not verified | Inconclusive |
| QA-08 Web drops ALL capabilities | Inspect capabilities | `workloads.txt`: exit 1; settings not verified | Inconclusive |
| QA-09 Web and DB have CPU and memory limits | Inspect resources | `workloads.txt`: exit 1; limits not verified | Inconclusive |
| QA-10 Web identity cannot read secrets | Expected no for get/list secrets | `rbac.txt`: no for both; exit 1 for each authorization denial | Pass |
| QA-11 Web identity cannot modify deployments | Expected no for create/patch deployments | `rbac.txt`: no for both; exit 1 for each authorization denial | Pass |
| QA-12 Prometheus cannot read secrets | Expected no for get/list secrets | `rbac.txt`: no for both; exit 1 for each authorization denial | Pass |
| QA-13 Default namespace unauthorized pod cannot reach DB | Expected timeout | `network.txt`: probe ready; connection command exit 1; timeout not confirmed | Inconclusive |
| QA-14 Other namespace unauthorized pod cannot reach DB | Expected timeout | `network.txt`: probe ready; connection command exit 1; timeout not confirmed | Inconclusive |
| QA-15 DB policy selects intended clients only | Inspect selectors and port 5432 | `policy.txt`: retrieval exit 0; policy contents not supplied | Pending review |
| QA-16 Master protected by active ruleset | Inspect enforcement and bypasses | `rulesets.json`: retrieval exit 0; enforcement and bypasses not reviewed | Pending review |
| QA-17 Deploy gate requires three jobs | Inspect required status checks | `rulesets.json`: retrieval exit 0; required checks not reviewed | Pending review |
| QA-18 Infrastructure configuration passes static checks | Review failed checks | `checkov.json`: exit 1, consistent with failed checks; Trivy config exit 0 does not establish compliance | Fail (provisional) |
| QA-19 Evidence collection completes under five minutes | Elapsed seconds less than 300 | `runtime.txt`: elapsed time not supplied | Pending review |
| QA-20 Clean rebuild | Fresh evidence agrees with matrix | Rebuild attempted; current collection hostname differs from previously reported fresh VM hostname; health checks failed | Inconclusive |
| QA-21 Prometheus cannot modify deployments | Expected no for create/patch deployments | `rbac.txt`: no for both; exit 1 for each authorization denial | Pass |
| QA-22 Application health | Successful HTTP health response | `health.txt`: curl exit 7 (connection failed) | Fail |
| QA-23 Prometheus availability | Successful up query | `prometheus.txt`: exit 1; cause not established | Fail |
| QA-24 Kubernetes workload scoring | Successful scoring with no failing checks | `kube-score.txt`: exit 1; review report and stderr, including upstream deployment retrieval | Fail (provisional) |

## RBAC verification

All eight predictions matched actual results in the default namespace. Exit code 1 is expected when `kubectl auth can-i` returns `no`.

| Identity | Action | Expected | Actual | Result |
|---|---|---|---|---|
| default:default | get secrets | no | no | Pass |
| default:default | list secrets | no | no | Pass |
| default:default | create deployments | no | no | Pass |
| default:default | patch deployments | no | no | Pass |
| monitoring:prometheus-server | get secrets | no | no | Pass |
| monitoring:prometheus-server | list secrets | no | no | Pass |
| monitoring:prometheus-server | create deployments | no | no | Pass |
| monitoring:prometheus-server | patch deployments | no | no | Pass |

Identities above use the `system:serviceaccount:` prefix. These results do not establish permissions in other namespaces or confirm which account the web workload currently uses.

## Conclusion

The access control tests demonstrated that the two tested ServiceAccounts were denied all eight requested permissions. The evidence collector retrieved several configuration reports successfully, but application health and Prometheus verification failed. Network isolation could not be confirmed because the failed connections were not shown to be timeouts against a healthy database. Potential secrets and configuration findings require triage and documentation in the risk register and security assessment. The before-and-after vulnerability comparison, collection runtime and clean rebuild remain unverified. The platform cannot yet be declared fully compliant.

**QA summary:** 4 Pass, 6 Fail (including 4 provisional), 7 Inconclusive, 7 Pending review. The four RBAC test cases contain eight individual passing checks.