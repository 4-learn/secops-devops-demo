"""kev-api：查詢已遭利用漏洞（CISA KEV 快照）的小服務。

    GET /health            健康檢查（K8S readinessProbe 用）
    GET /version           目前版本（部署策略看是哪一版在回應）
    GET /vendors           13 家廠商與漏洞數
    GET /vulns?vendor=x    某廠商的漏洞，可加 ransomware=true 只看勒索軟體已知利用
    GET /vulns/{cve_id}    單一漏洞
"""
import json
import os
import pathlib

from fastapi import FastAPI, HTTPException

VERSION = os.environ.get("APP_VERSION", "dev")
DATA = json.loads((pathlib.Path(__file__).parent / "kev.json").read_text(encoding="utf-8"))
VULNS = DATA["vulnerabilities"]

app = FastAPI(title="kev-api")


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/version")
def version():
    return {"version": VERSION, "kev_snapshot": DATA["source"]["catalogVersion"]}


@app.get("/vendors")
def vendors():
    counts = {}
    for v in VULNS:
        counts[v["vendorProject"]] = counts.get(v["vendorProject"], 0) + 1
    return {"count": len(counts), "total": len(VULNS),
            "vendors": [{"name": k, "vuln_count": n} for k, n in sorted(counts.items(), key=lambda x: -x[1])]}


@app.get("/vulns")
def vulns(vendor: str, ransomware: bool = False):
    rows = [v for v in VULNS if v["vendorProject"].lower() == vendor.lower()]
    if not rows:
        raise HTTPException(404, f"沒有這家廠商：{vendor}")
    if ransomware:
        rows = [v for v in rows if v["knownRansomwareCampaignUse"] == "Known"]
    return {"vendor": rows[0]["vendorProject"], "count": len(rows),
            "vulns": [{"cve_id": v["cveID"], "product": v["product"], "due_date": v["dueDate"]} for v in rows]}


@app.get("/vulns/{cve_id}")
def vuln(cve_id: str):
    for v in VULNS:
        if v["cveID"] == cve_id.upper():
            return v
    raise HTTPException(404, f"不在 KEV 清單：{cve_id}")
