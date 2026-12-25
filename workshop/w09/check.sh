#!/bin/bash
cd "$(dirname "$0")"
used=$(grep -oE 'secrets\.[A-Z_]+' release.yml | cut -d. -f2)
echo "workflow 用的 secret：$used；repo 設定的：CONFIG_REPO_TOKEN"
[ "$used" = CONFIG_REPO_TOKEN ] && echo "✓ 名字一致" || echo "✗ 名字對不上，GitHub 會給空字串（不會報錯）"
