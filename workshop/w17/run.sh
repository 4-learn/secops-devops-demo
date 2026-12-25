#!/bin/bash
export PATH=$HOME/bin:$PATH; cd "$(dirname "$0")"
kubectl apply -f deploy.yaml >/dev/null
kubectl rollout status deploy/w17 --timeout=40s 2>&1 | tail -1
kubectl get pods -l app=w17 --no-headers | awk '{print $1, $2, $3}'
kubectl delete -f deploy.yaml >/dev/null
