#!/bin/bash
export PATH=$HOME/bin:$PATH; cd "$(dirname "$0")"
kubectl apply -f deploy.yaml >/dev/null; sleep 25
kubectl get pods -l app=w12 --no-headers | awk '{print $1, $3}'
kubectl delete -f deploy.yaml >/dev/null
