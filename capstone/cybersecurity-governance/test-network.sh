#!/usr/bin/env bash
set -u

# Initialize test resources
# Create variables
name="audit-probe-$$"; ns="audit-test-$$"

# Resource clean up to clean up temporary testing resources
cleanup(){ kubectl delete pod "$name" -n default --ignore-not-found --wait=false >/dev/null 2>&1; kubectl delete namespace "$ns" --ignore-not-found --wait=false >/dev/null 2>&1; }

# Automatically execute when the script ends
trap cleanup EXIT

# Identify database service
ip=$(kubectl get svc db -n default -o jsonpath='{.spec.clusterIP}') || exit 1
[[ -n "$ip" && "$ip" != None ]] || exit 1

# Create temporary namespace
kubectl create namespace "$ns" || exit 1

# Network policy testing for the default namespace and temporary audit namespace
for namespace in default "$ns"; do
 echo "namespace=$namespace expected=blocked (timeout) destination=db:5432"
 #Create a temporary busybox to host the connectivity test
 kubectl run "$name" -n "$namespace" --image=busybox:1.36 --restart=Never --overrides='{"spec":{"automountServiceAccountToken":false,"containers":[{"name":"probe","image":"busybox:1.36","command":["sleep","120"],"resources":{"requests":{"memory":"8Mi","cpu":"10m"},"limits":{"memory":"32Mi","cpu":"100m"}},"securityContext":{"allowPrivilegeEscalation":false}}]}}' || exit 1
 # Wait until the pod is ready
 kubectl wait -n "$namespace" --for=condition=Ready "pod/$name" --timeout=45s || exit 1
 # Database connectivity test
 kubectl exec -n "$namespace" "$name" -- sh -c 'nc -w 3 "$1" 5432 </dev/null' sh "$ip"; rc=$?
 echo "actual exit=$rc (inspect output; refusal or exec error is not proof of policy denial)"
 # Remove temporary test pod
 kubectl delete pod "$name" -n "$namespace" --wait=false || exit 1
done

# Final verification
 echo 'Verify DB readiness and authorized web connectivity separately before marking blocked tests Pass.'