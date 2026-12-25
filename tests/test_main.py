from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_vendors_total():
    d = client.get("/vendors").json()
    assert d["count"] == 13
    assert d["total"] == 258


def test_vulns_by_vendor():
    d = client.get("/vulns", params={"vendor": "ivanti"}).json()
    assert d["vendor"] == "Ivanti"
    assert d["count"] == 39


def test_vulns_ransomware_filter():
    d = client.get("/vulns", params={"vendor": "ivanti", "ransomware": True}).json()
    assert d["count"] == 12


def test_unknown_vendor_404():
    assert client.get("/vulns", params={"vendor": "nobody"}).status_code == 404


def test_single_vuln():
    d = client.get("/vulns/cve-2024-23897").json()
    assert d["vendorProject"] == "Jenkins"


def test_version_has_snapshot():
    d = client.get("/version").json()
    assert d["kev_snapshot"] == "2026.12.23"
