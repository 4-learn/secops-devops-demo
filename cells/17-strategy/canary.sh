#!/bin/bash
# 17｜Canary：舊版 3 份、新版 1 份，同一個 Service → 大約 1/4 的請求先給新版
. "$(dirname "$0")/../lib.sh"
sed "s#OLD_IMAGE#${OLD:?}#; s#NEW_IMAGE#${NEW:?}#; s#kev-api-bg#kev-api-cn#g; s#color: blue}}#color: blue}}#" bluegreen.yaml \
 | python3 -c "
import sys; s=sys.stdin.read()
s=s.replace('name: kev-api-blue}\nspec:\n  replicas: 2','name: kev-api-stable}\nspec:\n  replicas: 3')
s=s.replace('name: kev-api-green}\nspec:\n  replicas: 2','name: kev-api-canary}\nspec:\n  replicas: 1')
s=s.replace('  selector: {app: kev-api-cn, color: blue}','  selector: {app: kev-api-cn}')
print(s)" | kubectl apply -f - >/dev/null
kubectl wait --for=condition=available deploy/kev-api-stable deploy/kev-api-canary --timeout=180s >/dev/null
run kubectl get deploy -l app=kev-api-cn
echo "# 打 200 次，看新舊版本各幾次"
kubectl run qc --rm -i --restart=Never --image=curlimages/curl -- sh -c 'for i in $(seq 1 200); do curl -s http://kev-api-cn/version; echo; done' 2>/dev/null | grep version | sort | uniq -c
echo
kubectl delete deploy kev-api-stable kev-api-canary >/dev/null; kubectl delete svc kev-api-cn >/dev/null
