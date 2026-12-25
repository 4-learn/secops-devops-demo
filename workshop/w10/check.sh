#!/bin/bash
cd "$(dirname "$0")"
python3 - <<'PY'
import yaml
d = yaml.safe_load(open("release.yml")); p = d.get("permissions", {})
print("GITHUB_TOKEN 權限：", p)
print("✓ 可以推 GHCR" if p.get("packages") == "write" else "✗ 沒有 packages: write，推 GHCR 會 403")
PY
