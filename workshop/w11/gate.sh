#!/bin/bash
# Workshop 11｜掃到 KEV 漏洞，閘門卻放行（只壞一個地方）
cd "$(dirname "$0")"
python3 ../../scripts/kev_match.py scan-vulnerable.json kev-sample.json --gate
if [ $? -eq 0 ]; then echo "閘門：擋下（紅燈）"; else echo "閘門：放行（綠燈）"; fi
