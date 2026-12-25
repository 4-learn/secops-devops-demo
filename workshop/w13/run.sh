#!/bin/bash
# Workshop 13｜port-forward 之後打不開 ArgoCD 網頁（只壞一個地方）
export PATH=$HOME/bin:$PATH
kubectl -n argocd port-forward svc/argocd-server 8443:8080 >/dev/null 2>&1 &
pf=$!; sleep 4
code=$(curl -sk -o /dev/null -w '%{http_code}' -m 5 https://localhost:8443/)
kill $pf 2>/dev/null
echo "https://localhost:8443/ → HTTP $code"
[ "$code" = 200 ] && echo "✓ 打得開" || echo "✗ 打不開（argocd-server 這個 Service 開的是哪個 port？kubectl -n argocd get svc argocd-server）"
