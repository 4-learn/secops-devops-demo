#!/bin/bash
# 學員 VM 一行安裝：kind、kubectl、argocd CLI（裝到 ~/bin，不需要 sudo）
set -e
mkdir -p ~/bin && cd ~/bin
curl -fsSLo kind https://kind.sigs.k8s.io/dl/v0.26.0/kind-linux-amd64
curl -fsSLo kubectl https://dl.k8s.io/release/v1.32.0/bin/linux/amd64/kubectl
curl -fsSLo argocd https://github.com/argoproj/argo-cd/releases/download/v2.13.3/argocd-linux-amd64
chmod +x kind kubectl argocd
grep -q 'HOME/bin' ~/.bashrc || echo 'export PATH=$HOME/bin:$PATH' >> ~/.bashrc
~/bin/kind version; ~/bin/kubectl version --client | head -1; ~/bin/argocd version --client --short
