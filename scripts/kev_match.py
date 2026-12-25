"""把 Trivy 的 JSON 結果和 CISA KEV 比對：哪些 CVE 是「已遭利用」的？
用法：python3 kev_match.py trivy結果.json kev.json
"""
import collections
import json
import sys

scan = json.load(open(sys.argv[1]))
kev = {v["cveID"]: v for v in json.load(open(sys.argv[2]))["vulnerabilities"]}
vulns = [v for r in scan.get("Results", []) for v in (r.get("Vulnerabilities") or [])]
sev = collections.Counter(v["Severity"] for v in vulns)
print(f"  CVE 共 {len(vulns)} 個：" + "、".join(f"{k} {sev[k]}" for k in ("CRITICAL", "HIGH", "MEDIUM", "LOW", "UNKNOWN") if sev[k]))
hit = sorted({v["VulnerabilityID"]: v for v in vulns if v["VulnerabilityID"] in kev}.values(), key=lambda v: v["VulnerabilityID"])
print(f"  其中在 KEV（已遭利用）：{len(hit)} 個")
for v in hit:
    k = kev[v["VulnerabilityID"]]
    print(f"    {v['VulnerabilityID']}  套件 {v['PkgName']} {v['InstalledVersion']}  KEV 加入 {k['dateAdded']}  {k['vendorProject']} {k['product']}")

# CI 閘門：加 --gate 時，有 KEV「已遭利用」的 CVE 就回傳 1（workflow 變紅燈）
if "--gate" in sys.argv:
    sys.exit(1 if hit else 0)
