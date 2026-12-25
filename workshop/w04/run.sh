#!/bin/bash
# Workshop 04｜合併有衝突，這支「解衝突」的腳本解完還留著衝突標記（只壞一個地方）
cd "$(mktemp -d)"; git init -q -b main r; cd r; git config user.name s; git config user.email s@x
echo "修補期限：2026-11-13" > due.txt; git add .; git commit -qm init
git switch -qc fix; echo "修補期限：2026-12-31" > due.txt; git commit -qam fix
git switch -q main; echo "修補期限：2026-11-20" > due.txt; git commit -qam main
git merge fix >/dev/null 2>&1
# 解衝突：採用 fix 分支的版本
sed -i '/^<<<<<<< /d; /^=======/d; /^>>>>>>> /d' due.txt
git add due.txt; git commit -qm "解衝突"
echo "due.txt："; cat due.txt
[ "$(cat due.txt)" = "修補期限：2026-12-31" ] && echo "✓ 只剩 12/31" || echo "✗ 內容不對"
