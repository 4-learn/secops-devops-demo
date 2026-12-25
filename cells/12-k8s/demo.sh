#!/bin/bash
# 12｜K8S 最小概念：建叢集 → Deployment → Service → 連進去
. "$(dirname "$0")/../lib.sh"
IMG=${IMG:?export IMG=ghcr.io/你的帳號/kev-api:sha-xxxxxxx}
run "kind create cluster --name devops --wait 120s 2>&1 | tail -1"
run kubectl get nodes
run kubectl create deployment kev-api --image=$IMG --replicas=2 --port=8000
run "kubectl rollout status deploy/kev-api --timeout=120s"
run kubectl get pods -o wide
run kubectl expose deployment kev-api --port=80 --target-port=8000
run "kubectl run curl --rm -i --restart=Never --image=curlimages/curl -- -s http://kev-api/version 2>/dev/null | head -1"
run "kubectl delete pod \$(kubectl get pod -l app=kev-api -o name | head -1 | cut -d/ -f2) --wait=false; sleep 2; kubectl get pods"
run "kubectl delete deploy kev-api; kubectl delete svc kev-api"
