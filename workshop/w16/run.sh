#!/bin/bash
# Workshop 16｜想退版，這支腳本卻把「別人之後的 commit」也一起弄丟了（只壞一個地方）
cd "$(mktemp -d)"; git init -q --bare origin.git; git clone -q origin.git a 2>/dev/null; cd a; git config user.name A; git config user.email a@x
echo v1 > tag.txt; git add .; git commit -qm "deploy v1"; echo v2 > tag.txt; git commit -qam "deploy v2（有 bug）"; git push -q origin HEAD:main
cd ..; git clone -q origin.git b; cd b; git config user.name B; git config user.email b@x; echo "replicas: 3" > replicas.txt; git add .; git commit -qm "B：replicas 改 3"; git push -q
cd ../a; git pull -q origin main
# 退掉 v2
git reset --hard HEAD~2 -q 2>/dev/null; git push -qf origin HEAD:main
git log --oneline origin/main 2>/dev/null | head -5; git fetch -q; echo "origin/main："; git log --oneline origin/main | cat
git ls-tree --name-only origin/main | grep -q replicas.txt && echo "✓ B 的 commit 還在" || echo "✗ B 的「replicas 改 3」不見了"
