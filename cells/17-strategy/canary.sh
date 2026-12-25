#!/bin/bash
# 17｜Canary：舊版 3 份、新版 1 份，同一個 Service → 大約 1/4 的請求先給新版
. "$(dirname "$0")/../lib.sh"
y() { sed "s#OLD_IMAGE#${OLD:?}#; s#NEW_IMAGE#${NEW:?}#" canary.yaml; }
y | kubectl apply -f - >/dev/null
kubectl wait --for=condition=available deploy/kev-api-stable deploy/kev-api-canary --timeout=180s >/dev/null
run kubectl get deploy -l app=kev-api-cn
echo "# 打 200 次，看新舊版本各幾次"
kubectl run qc --restart=Never --image=curlimages/curl -- sh -c 'for i in $(seq 1 200); do curl -s http://kev-api-cn/version; echo; done' >/dev/null
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/qc --timeout=120s >/dev/null
kubectl logs qc | grep -o '"version":"sha-[0-9a-f]*"' | sort | uniq -c
kubectl delete pod qc >/dev/null
echo
y | kubectl delete -f - >/dev/null
