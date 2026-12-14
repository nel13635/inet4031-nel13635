#!/usr/bin/env bash
set -u

# Restrict newly created files to the current user.
umask 077

# Navigate to the root of the Git repository.
cd "$(git rev-parse --show-toplevel)" || exit 1

# Define the location of the cybersecurity governance directory.
G=capstone/cybersecurity-governance

# Create a unique evidence directory using the current date and time.
E="$G/evidence/$(date -u +%Y-%m-%d-%H%M%S)"
mkdir -p "$E" || exit 1

# Record the starting time to calculate the script's total runtime.
start=$SECONDS

# Define the location of Checkov within virtual environment.
C="$HOME/cybersecurity-governance-venv/bin/checkov"

#Helper function to run a command and save its results
run(){ local name=$1; shift; "$@" > "$E/$name" 2> "$E/$name.stderr"; local rc=$?; printf '%s\t%s\n' "$name" "$rc" >> "$E/exit-codes.txt"; }

# Verify tools that checks for all command-line tools
for t in kubectl trivy gitleaks kube-score jq gh docker; do command -v "$t" >/dev/null || { echo "Missing $t"; exit 1; }; done
[[ -x "$C" ]] || { echo 'Missing Checkov'; exit 1; }

#Record tool versions (resourceful for replicating)
{ trivy --version; gitleaks version; kube-score version; "$C" --version; kubectl version --client; jq --version; git --version; lynis show version; } > "$G/TOOL-VERSIONS.txt" 2>&1

#Record packages
"$HOME/cybersecurity-governance-venv/bin/pip" freeze > "$G/requirements.txt"

#Kubernetes environment checkpoints
run nodes.txt kubectl get nodes
run pods.txt kubectl get pods -A
run policy.txt kubectl get networkpolicy -n default -o yaml
run accounts.txt kubectl get serviceaccounts -A

# App health and monitoring
ip=$(kubectl get svc web -o jsonpath='{.spec.clusterIP}')
run health.txt curl -fsS --max-time 10 "http://$ip:8080/health"

# Week 6 Prometheus query
run prometheus.txt ./week-6/pq.sh up

#GitHub Ruleset verification
run rulesets-list.json gh api 'repos/{owner}/{repo}/rulesets'
rule=$(jq -r '.[] | select(.name=="protect-master") | .id' "$E/rulesets-list.json" 2>/dev/null)
if [[ -n "$rule" ]]; then run rulesets.json gh api "repos/{owner}/{repo}/rulesets/$rule"; fi

# Kubernetes workload security
# Select only security-related fields; avoid dumping environment variables.
run workloads.txt kubectl get deploy web db -o 'custom-columns=NAME:.metadata.name,SA:.spec.template.spec.serviceAccountName,POD_SECURITY:.spec.template.spec.securityContext,CONTAINER_SECURITY:.spec.template.spec.containers[*].securityContext,RESOURCES:.spec.template.spec.containers[*].resources'

# Container image vulnerability scanning
image=$(kubectl get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}')

#Save image name
printf '%s\n' "$image" > "$E/image-tag.txt"

#Use Trivy to scan Docker image
run image.json trivy image --image-src docker --scanners vuln --format json "$image"

# Infrastructure configuration scanning
#Scan Week 5 OpenTofu configuration
run manifests.json trivy config --format json week-5

#Use Checkov to scan OpenTofu files
run checkov.json "$C" -d week-5 --framework terraform -o json

# Get the live web and db deployment info
kubectl get deploy web db -o yaml | kube-score score - > "$E/kube-score.txt" 2> "$E/kube-score.stderr"; printf 'kube-score\t%s\n' "$?" >> "$E/exit-codes.txt"

# Secrets scanner
# Scan the Git history for exposed secrets
run gitleaks.json gitleaks git --redact=100 --log-opts='--all' --report-format json --report-path "$E/gitleaks-report.json" .

#Scan the current repo for exposed secrets
run gitleaks-dir.json gitleaks dir --redact=100 --report-format json --report-path "$E/gitleaks-dir-report.json" .

# Keep reports at matrix paths, logs separately.
for n in gitleaks gitleaks-dir; do if [[ -f "$E/$n-report.json" ]]; then mv "$E/$n.json" "$E/$n.log"; mv "$E/$n-report.json" "$E/$n.json"; fi; done

# RBAC Testing
#Verifies ServiceAccounts follow least privilege with permissions
{
for sa in system:serviceaccount:default:default system:serviceaccount:monitoring:prometheus-server; do
 for check in 'get secrets' 'list secrets' 'create deployments' 'patch deployments'; do
  read -r verb resource <<< "$check"
  actual=$(kubectl auth can-i "$verb" "$resource" -n default --as="$sa" 2>&1); rc=$?
  printf '%s | %s %s | expected=no | actual=%s | exit=%s\n' "$sa" "$verb" "$resource" "$actual" "$rc"
 done
done
} > "$E/rbac.txt"

#Network policy testing
#Verify database and connectivity, then record policy
bash "$G/test-network.sh" > "$E/network.txt" 2>&1; printf 'network\t%s\n' "$?" >> "$E/exit-codes.txt"

# Finalize evidence collection
printf '%s seconds\n' "$((SECONDS-start))" > "$E/runtime.txt"
ln -sfn "$(basename "$E")" "$G/evidence/latest"
echo "Evidence: $E — review all reports and exit codes before publishing."