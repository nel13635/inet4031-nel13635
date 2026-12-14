#!/usr/bin/env bash
set -u
umask 077
cd "$(git rev-parse --show-toplevel)" || exit 1
G=capstone/cybersecurity-governance
E="$G/evidence/$(date -u +%Y-%m-%d-%H%M%S)"
mkdir -p "$E" || exit 1
start=$SECONDS
C="$HOME/cybersecurity-governance-venv/bin/checkov"
run(){ local name=$1; shift; "$@" > "$E/$name" 2> "$E/$name.stderr"; local rc=$?; printf '%s\t%s\n' "$name" "$rc" >> "$E/exit-codes.txt"; }
for t in kubectl trivy gitleaks kube-score jq gh docker; do command -v "$t" >/dev/null || { echo "Missing $t"; exit 1; }; done
[[ -x "$C" ]] || { echo 'Missing Checkov'; exit 1; }
{ trivy --version; gitleaks version; kube-score version; "$C" --version; kubectl version --client; jq --version; git --version; lynis show version; } > "$G/TOOL-VERSIONS.txt" 2>&1
"$HOME/cybersecurity-governance-venv/bin/pip" freeze > "$G/requirements.txt"
run nodes.txt kubectl get nodes
run pods.txt kubectl get pods -A
run policy.txt kubectl get networkpolicy -n default -o yaml
run accounts.txt kubectl get serviceaccounts -A
ip=$(kubectl get svc web -o jsonpath='{.spec.clusterIP}')
run health.txt curl -fsS --max-time 10 "http://$ip:8080/health"
run prometheus.txt ./week-6/pq.sh up
run rulesets-list.json gh api 'repos/{owner}/{repo}/rulesets'
rule=$(jq -r '.[] | select(.name=="protect-master") | .id' "$E/rulesets-list.json" 2>/dev/null)
if [[ -n "$rule" ]]; then run rulesets.json gh api "repos/{owner}/{repo}/rulesets/$rule"; fi

# Select only security-related fields; avoid dumping environment variables.
run workloads.txt kubectl get deploy web db -o 'custom-columns=NAME:.metadata.name,SA:.spec.template.spec.serviceAccountName,POD_SECURITY:.spec.template.spec.securityContext,CONTAINER_SECURITY:.spec.template.spec.containers[*].securityContext,RESOURCES:.spec.template.spec.containers[*].resources'
image=$(kubectl get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}')
printf '%s\n' "$image" > "$E/image-tag.txt"
run image.json trivy image --image-src docker --scanners vuln --format json "$image"
run manifests.json trivy config --format json week-5
run checkov.json "$C" -d week-5 --framework terraform -o json
kubectl get deploy web db -o yaml | kube-score score - > "$E/kube-score.txt" 2> "$E/kube-score.stderr"; printf 'kube-score\t%s\n' "$?" >> "$E/exit-codes.txt"
run gitleaks.json gitleaks git --redact=100 --log-opts='--all' --report-format json --report-path "$E/gitleaks-report.json" .
run gitleaks-dir.json gitleaks dir --redact=100 --report-format json --report-path "$E/gitleaks-dir-report.json" .

# Keep reports at matrix paths, logs separately.
for n in gitleaks gitleaks-dir; do if [[ -f "$E/$n-report.json" ]]; then mv "$E/$n.json" "$E/$n.log"; mv "$E/$n-report.json" "$E/$n.json"; fi; done
{
for sa in system:serviceaccount:default:default system:serviceaccount:monitoring:prometheus-server; do
 for check in 'get secrets' 'list secrets' 'create deployments' 'patch deployments'; do
  read -r verb resource <<< "$check"
  actual=$(kubectl auth can-i "$verb" "$resource" -n default --as="$sa" 2>&1); rc=$?
  printf '%s | %s %s | expected=no | actual=%s | exit=%s\n' "$sa" "$verb" "$resource" "$actual" "$rc"
 done
done
} > "$E/rbac.txt"
bash "$G/test-network.sh" > "$E/network.txt" 2>&1; printf 'network\t%s\n' "$?" >> "$E/exit-codes.txt"
printf '%s seconds\n' "$((SECONDS-start))" > "$E/runtime.txt"
ln -sfn "$(basename "$E")" "$G/evidence/latest"
echo "Evidence: $E — review all reports and exit codes before publishing."