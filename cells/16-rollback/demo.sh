#!/bin/bash
# 16｜退版：在 config repo 用 git revert，ArgoCD 自動把叢集退回去
# 需要：CONFIG_DIR＝config repo 的本機 clone（可以 push）
. "$(dirname "$0")/../lib.sh"
cd "${CONFIG_DIR:?export CONFIG_DIR=config repo 的資料夾}"
run "git log --oneline -3"
run "grep image: kev-api/deployment.yaml"
run "git revert --no-edit HEAD | head -2"
run "grep image: kev-api/deployment.yaml"
run "git push -q && echo pushed"
s=$(date +%s); want=$(grep -oE 'sha-[0-9a-f]+' kev-api/deployment.yaml)
kubectl -n argocd patch application kev-api --type merge -p '{"metadata":{"annotations":{"argocd.argoproj.io/refresh":"normal"}}}' >/dev/null
until kubectl get deploy kev-api -o jsonpath='{.spec.template.spec.containers[0].image}' | grep -q "$want"; do sleep 3; [ $(( $(date +%s) - s )) -gt 300 ] && break; done
kubectl rollout status deploy/kev-api --timeout=120s >/dev/null
echo "叢集退回 $want：約 $(( $(date +%s) - s )) 秒（按了 Refresh；不按要等最多 3 分鐘）"; echo
run "kubectl run curl --rm -i --restart=Never --image=curlimages/curl -- -s http://kev-api/version 2>/dev/null | head -1"
