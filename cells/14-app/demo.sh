#!/bin/bash
# 14｜第一個 Application：ArgoCD 讀 config repo，讓叢集長得跟 repo 一樣
. "$(dirname "$0")/../lib.sh"
CONFIG=${CONFIG:-https://github.com/4-learn/secops-devops-config.git}
cat > /tmp/app.yaml <<YAML
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata: {name: kev-api, namespace: argocd}
spec:
  project: default
  source: {repoURL: $CONFIG, targetRevision: main, path: kev-api}
  destination: {server: https://kubernetes.default.svc, namespace: default}
YAML
run kubectl apply -f /tmp/app.yaml
sleep 10
run "kubectl -n argocd get application kev-api -o jsonpath='{.status.sync.status} {.status.health.status}{\"\\n\"}'"
run "kubectl -n argocd patch application kev-api --type merge -p '{\"operation\":{\"sync\":{}}}' >/dev/null; sleep 30; kubectl -n argocd get application kev-api -o jsonpath='{.status.sync.status} {.status.health.status}{\"\\n\"}'"
run "kubectl get deploy kev-api; kubectl get svc kev-api; kubectl get pods -l app=kev-api"
run "kubectl -n argocd patch application kev-api --type merge -p '{\"spec\":{\"syncPolicy\":{\"automated\":{\"prune\":true,\"selfHeal\":true}}}}'"
echo "# Self-Heal：有人手動把 replicas 改成 5，每秒看一次"
kubectl scale deploy kev-api --replicas=5 >/dev/null
for i in 0 1 2 3 4 5; do echo "第 $i 秒：replicas=$(kubectl get deploy kev-api -o jsonpath='{.spec.replicas}')"; sleep 1; done
echo
