#!/bin/bash
# 用 Python 讀 YAML：讀得懂、有 jobs.test.steps，才可能跑
cd "$(dirname "$0")"
python3 - <<'PY'
import yaml
try:
    d = yaml.safe_load(open("ci.yml"))
    steps = d["jobs"]["test"]["steps"]
    print("✓ YAML 正確，steps 有", len(steps), "步：", [s.get("uses") or s.get("run") for s in steps])
except Exception as e:
    print("✗ YAML 讀不懂：", str(e).splitlines()[0])
PY
