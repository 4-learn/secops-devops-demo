#!/bin/bash
# 17｜Blue-Green：先把 green 準備好，一次把 Service 切過去；出事一行切回來
. "$(dirname "$0")/../lib.sh"
sed "s#OLD_IMAGE#${OLD:?}#; s#NEW_IMAGE#${NEW:?}#" bluegreen.yaml | kubectl apply -f - >/dev/null
kubectl rollout status deploy/kev-api-blue deploy/kev-api-green --timeout=180s >/dev/null 2>&1
kubectl wait --for=condition=available deploy/kev-api-blue deploy/kev-api-green --timeout=180s >/dev/null
q() { kubectl run q$RANDOM --rm -i --restart=Never --image=curlimages/curl -- sh -c 'for i in 1 2 3 4 5 6; do curl -s http://kev-api-bg/version; echo; done' 2>/dev/null | grep -o '"version":"sha-[0-9a-f]*"' | sort | uniq -c; }
run kubectl get deploy -l app=kev-api-bg
echo "# 切換前（Service → blue）"; q; echo
run "kubectl patch svc kev-api-bg -p '{\"spec\":{\"selector\":{\"color\":\"green\"}}}'"
echo "# 切換後（Service → green）"; q; echo
run "kubectl patch svc kev-api-bg -p '{\"spec\":{\"selector\":{\"color\":\"blue\"}}}'"
echo "# 出事切回來（Service → blue）"; q; echo
kubectl delete -f <(sed "s#OLD_IMAGE#$OLD#; s#NEW_IMAGE#$NEW#" bluegreen.yaml) >/dev/null
