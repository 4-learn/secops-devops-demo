#!/bin/bash
cd "$(dirname "$0")"; cp ../../../secops-devops-config/kev-api/deployment.yaml /tmp/w15.yaml 2>/dev/null || printf 'image: ghcr.io/x/kev-api:sha-0000000\n' > /tmp/w15.yaml
before=$(grep -o 'kev-api:.*' /tmp/w15.yaml); bash update-tag.sh /tmp/w15.yaml sha-a1bf7ea; after=$(grep -o 'kev-api:.*' /tmp/w15.yaml)
echo "改之前：$before"; echo "改之後：$after"
[ "$after" = "kev-api:sha-a1bf7ea" ] && echo "✓ 每次版本都不同，ArgoCD 看得出來" || echo "✗ 每次都一樣，ArgoCD 不知道要換版"
