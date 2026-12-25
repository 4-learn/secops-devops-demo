#!/bin/bash
export PATH=$HOME/bin:$PATH; cd "$(dirname "$0")"
kubectl apply -f app.yaml >/dev/null; sleep 40
kubectl -n argocd get application w14 -o jsonpath='{.status.sync.status} {.status.health.status}{"\n"}{.status.conditions[0].message}{"\n"}' | cut -c1-110
kubectl -n argocd delete application w14 >/dev/null; kubectl delete ns w14 --ignore-not-found >/dev/null
