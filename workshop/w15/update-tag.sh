#!/bin/bash
# Workshop 15｜CI 每次都把 tag 改成 latest：config repo 的檔案沒變，ArgoCD 永遠不會換版（只壞一個地方）
# 用法：bash update-tag.sh deployment.yaml sha-1234567
f=$1; TAG=$2
sed -i "s#image: \(.*kev-api\):.*#image: \1:latest#" "$f"
