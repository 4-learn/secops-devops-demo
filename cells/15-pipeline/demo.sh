#!/bin/bash
# 15｜完整串接：在程式 repo 改版號 → CI build／掃描／推 GHCR → 改 config repo → ArgoCD 部署
# 這支在叢集這邊觀察：config repo 的 image tag 變了，ArgoCD 多久跟上
. "$(dirname "$0")/../lib.sh"
run "kubectl get deploy kev-api -o jsonpath='{.spec.template.spec.containers[0].image}{\"\\n\"}'"
want=${WANT:?export WANT=新的 tag}
s=$(date +%s)
until kubectl get deploy kev-api -o jsonpath='{.spec.template.spec.containers[0].image}' | grep -q "$want"; do sleep 5; [ $(( $(date +%s) - s )) -gt 400 ] && break; done
echo "ArgoCD 看到新 tag：約 $(( $(date +%s) - s )) 秒（預設每 3 分鐘檢查一次 repo）"
run "kubectl rollout status deploy/kev-api --timeout=120s"
run "kubectl run curl --rm -i --restart=Never --image=curlimages/curl -- -s http://kev-api/version 2>/dev/null | head -1"
run "kubectl -n argocd get application kev-api -o jsonpath='{range .status.history[*]}{.id} {.revision} {.deployedAt}{\"\\n\"}{end}' | tail -3"
