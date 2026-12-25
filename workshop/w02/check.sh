#!/bin/bash
# Workshop 02｜把 pipeline.txt 排成正確順序（只有一行放錯位置）
cd "$(dirname "$0")"
want="開 PR
CI 跑 pytest
merge 到 main
build image
Trivy 掃描
推 GHCR
改 config repo 的 tag
ArgoCD sync"
diff <(echo "$want") pipeline.txt >/dev/null && echo "✓ 順序正確" || { echo "✗ 順序不對（左：正確、右：你的）："; paste -d'|' <(echo "$want") pipeline.txt | awk -F'|' '$1!=$2{print "  第 " NR " 步：" $1 "  ≠  " $2}'; }
