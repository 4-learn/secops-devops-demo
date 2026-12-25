#!/bin/bash
# 在本機模擬 CI 的最後一步：測試壞掉時，這一步的 exit code 是多少？
D="$(cd "$(dirname "$0")" && pwd)"; cd "$(dirname "$0")/../.."
cmd=$(python3 -c "import yaml;print(yaml.safe_load(open('$D/ci.yml'))['jobs']['test']['steps'][-1]['run'])")
sed -i 's/assert d\["count"\] == 38/assert d["count"] == 39/' tests/test_main.py
bash -c "$cmd" >/dev/null 2>&1; code=$?
sed -i 's/assert d\["count"\] == 39/assert d["count"] == 38/' tests/test_main.py
echo "測試壞掉時，CI 這一步回傳 $code（0＝綠燈）"
[ $code != 0 ] && echo "✓ CI 會擋下來" || echo "✗ CI 還是綠燈"
