# Runbook
## Prerequisites
Use your own Ubuntu VM and repository. Install jq, lynis, python3-venv; install Trivy, gitleaks and kube-score using the assignment's release archives and verified checksums. Create ~/cybersecurity-governance-venv and install checkov there. Authenticate gh and verify kubectl access. Ensure the web image exists in Docker as well as k3s.

## Check health
Run kubectl get nodes, kubectl get pods -A, kubectl get networkpolicy. Check web health using the service ClusterIP on port 8080. In a separate foreground terminal run `kubectl port-forward -n monitoring svc/prometheus-server 9090:80`; run `./week-6/pq.sh 'up'`. Fix unhealthy workloads before interpreting audit results. If DB is not ready, inspect pod events and logs locally; never delete PVCs as a troubleshooting shortcut.

## Collect
From repo root run `bash capstone/cybersecurity-governance/collect-evidence.sh`. First Trivy database download can exceed five minutes; warm the cache before the timed repeat. Review exit codes, reports and runtime. Run network tests only against your own DB. Update controls.csv with dated paths and verified Pass/Fail or approved Accepted Risk. Review reports for sensitive content before git add.

## Remediate
Preserve baseline image report. Inspect HIGH/CRITICAL findings, update base/dependencies, build a new version tag, import with `docker save NEW_IMAGE | sudo k3s ctr images import -`, update week-5/web.tf on a branch, open PR, wait for all required checks, merge and run week-7/deploy.sh according to existing README. Verify health, rescan, compare counts and log remaining CRITICAL findings. Never overwrite a running tag or bypass protect-master.

## Recover / rebuild
Create fresh VirtualBox Ubuntu VM, follow existing Week 7–9 README setup for k3s, OpenTofu variables, image build/import, deployment and backup cron. Install governance tools again using recorded versions. Clone repository, supply credentials outside git, run health checks and collector. Record actual gaps and fix via PR. Keep original VM until successful. Restore data using existing backup procedure if required; verify before switching service.