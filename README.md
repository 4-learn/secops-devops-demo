# secops-devops-demo

雲端班「DevOps 入門」（18 小時，Google 簡報講義）的程式 repo。承接爬蟲課、Docker 課的 SecOps 情境：
`kev-api`（FastAPI，查 CISA KEV 漏洞）從 PR 自動測試 → 合併後 build＋Trivy 掃描（有 KEV 就擋）＋推 GHCR →
自動改 [secops-devops-config](https://github.com/4-learn/secops-devops-config) 的 image tag → ArgoCD 部署到 K8S。

## 檔案
- `app/`、`tests/`：kev-api 與測試（覆蓋率門檻 90%）
- `.github/workflows/ci.yml`：PR／push 跑 pytest（Python 3.11、3.12 matrix、pip cache）
- `.github/workflows/release.yml`：build → Trivy → KEV 閘門 → 推 GHCR → 改 config repo（需要 repo 變數 `CONFIG_REPO`、secret `CONFIG_REPO_TOKEN`）
- `scripts/kev_match.py`：Trivy 結果對照 CISA KEV，`--gate` 有 KEV 就回傳 1
- `cells/`：第 5、12～17 格的示範腳本（`cells/setup.sh` 一行裝 kind、kubectl、argocd）
- `workshop/w01～w17`：每支只壞一個地方（第 18 格是總和驗收）
- `homework/kev-pipeline`＋`homework/check.sh`：作業，三項各自 ✓／✗
- tag `v0-vulnerable`：fastapi 0.115.6（starlette 0.41.3 有 KEV CVE-2026-48710），第 11 格示範被閘門擋下

## 學員怎麼用
1. fork 這個 repo 和 secops-devops-config
2. `bash cells/setup.sh`；`kind create cluster --name devops`
3. 照簡報每一格做；Actions、GHCR 都用你自己的帳號
