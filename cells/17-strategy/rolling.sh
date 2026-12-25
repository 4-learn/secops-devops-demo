#!/bin/bash
# 17｜Rolling update：換版時每 0.5 秒打一次 /version，看新舊版本怎麼交替、有沒有失敗
. "$(dirname "$0")/../lib.sh"
NEW=${NEW:?export NEW=新的 image}
kubectl run watcher --image=curlimages/curl --restart=Never --command -- sh -c 'for i in $(seq 1 80); do curl -s -m 1 http://kev-api/version || echo FAIL; echo; sleep 0.5; done' >/dev/null
sleep 3
run "kubectl set image deploy/kev-api kev-api=$NEW"
run "kubectl rollout status deploy/kev-api --timeout=180s"
sleep 30
echo "# watcher 看到的回應（每 0.5 秒一次，共 80 次）："
kubectl logs watcher | grep -v '^$' | uniq -c
kubectl delete pod watcher --wait=false >/dev/null
