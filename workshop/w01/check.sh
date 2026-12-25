#!/bin/bash
# Workshop 01｜哪些是 DevOps（流程）能改善的問題？每行「編號 是／不是 題目」，改 answer.txt 後 bash check.sh
cd "$(dirname "$0")"; want=(是 是 不是 是 是 是); ok=0
while read -r n a _; do [ "$a" = "${want[$((n-1))]}" ] && ok=$((ok+1)) || echo "✗ 第 $n 題"; done < answer.txt
echo "$ok / 6 答對"
