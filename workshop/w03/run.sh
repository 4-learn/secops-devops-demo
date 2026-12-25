#!/bin/bash
# Workshop 03｜push 前先看 remote：這個 repo 會推到哪裡？（只壞一個地方）
cd "$(mktemp -d)"; git init -q -b main kev-notes; cd kev-notes
git remote add origin git@github.com:你的帳號/kev-notes
git remote -v | head -1
url=$(git remote get-url origin)
[[ "$url" =~ ^git@github\.com:[^/]+/[^/]+\.git$ ]] && echo "✓ remote 格式正確" || echo "✗ remote 格式不對：$url（少了什麼？）"
