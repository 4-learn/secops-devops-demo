#!/bin/bash
# 13｜裝 ArgoCD（同一個 kind 叢集）
. "$(dirname "$0")/../lib.sh"
run "kubectl create namespace argocd"
run "kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/v2.13.3/manifests/install.yaml | tail -2"
run "kubectl -n argocd wait --for=condition=available deploy --all --timeout=600s | tail -3"
run kubectl -n argocd get pods
run "docker stats --no-stream --format '{{.Name}} {{.MemUsage}}' devops-control-plane"
run "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d | wc -c"
