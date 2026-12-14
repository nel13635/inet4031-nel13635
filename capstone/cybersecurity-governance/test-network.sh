#!/usr/bin/env bash
set -u

# Only test the DB service in this cluster. Unique temporary resources.
name="audit-probe-$$"; ns="audit-test-$$"
cleanup(){ kubectl delete pod "$name" -n default --ignore-not-found --wait=false >/dev/null 2>&1; kubectl delete namespace "$ns" --ignore-not-found --wait=false >/dev/null 2>&1; }
trap cleanup EXIT
ip=$(kubectl get svc db -n default -o jsonpath='{.spec.clusterIP}') || exit 1
[[ -n "$ip" && "$ip" != None ]] || exit 1
kubectl create namespace "$ns" || exit 1
for namespace in default "$ns"; do
 echo "namespace=$namespace expected=blocked (timeout) destination=db:5432"
 kubectl run "$name" -n "$namespace" --image=busybox:1.36 --restart=Never --overrides='{"spec":{"automountServiceAccountToken":false,"containers":[{"name":"probe","image":"busybox:1.36","command":["sleep","120"],"resources":{"requests":{"memory":"8Mi","cpu":"10m"},"limits":{"memory":"32Mi","cpu":"100m"}},"securityContext":{"allowPrivilegeEscalation":false}}]}}' || exit 1
 kubectl wait -n "$namespace" --for=condition=Ready "pod/$name" --timeout=45s || exit 1
 kubectl exec -n "$namespace" "$name" -- sh -c 'nc -w 3 "$1" 5432 </dev/null' sh "$ip"; rc=$?
 echo "actual exit=$rc (inspect output; refusal or exec error is not proof of policy denial)"
 kubectl delete pod "$name" -n "$namespace" --wait=false || exit 1
done
 echo 'Verify DB readiness and authorized web connectivity separately before marking blocked tests Pass.'