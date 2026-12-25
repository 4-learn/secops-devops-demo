#!/bin/bash
# 作業對答案：bash homework/check.sh（三項各自 ✓／✗；任務 3 需要 kind 叢集，第 12 格建好的那個）
cd "$(dirname "$0")/kev-pipeline"; export PATH=$HOME/bin:$PATH; ok=0
r1=$(python3 - <<'PY'
import yaml
d = yaml.safe_load(open(".github/workflows/ci.yml")); on = d.get(True) or d.get("on") or {}
runs = " ".join(s.get("run", "") for s in d["jobs"]["test"]["steps"])
bad = []
if "pull_request" not in on: bad.append("沒有 pull_request 觸發")
if "pytest" not in runs: bad.append("沒有跑 pytest")
if "--cov-fail-under=90" not in runs: bad.append("沒有 --cov-fail-under=90")
if "|| true" in runs: bad.append("有 || true，失敗也會綠燈")
print("OK" if not bad else "；".join(bad))
PY
)
[ "$r1" = OK ] && { echo "✓ 任務 1：CI 有 PR 觸發、pytest、覆蓋率 90% 門檻"; ok=$((ok+1)); } || echo "✗ 任務 1：$r1"
r2=$(python3 - <<'PY'
import yaml
d = yaml.safe_load(open(".github/workflows/release.yml"))
steps = d["jobs"]["release"]["steps"]
def idx(f):
    for i, s in enumerate(steps):
        if f(s): return i
    return -1
b = idx(lambda s: "build-push-action" in s.get("uses", ""))
t = idx(lambda s: "trivy" in s.get("uses", "") or "trivy" in s.get("run", ""))
g = idx(lambda s: "kev_match.py" in s.get("run", "") and "--gate" in s.get("run", ""))
p = idx(lambda s: "docker push" in s.get("run", "") or s.get("with", {}).get("push") is True)
bad = []
if d.get("permissions", {}).get("packages") != "write": bad.append("permissions 少了 packages: write")
if t < 0: bad.append("沒有 Trivy 掃描")
if g < 0: bad.append("沒有 kev_match.py --gate")
if min(b, t, g, p) >= 0 and not (b < t < g < p): bad.append("順序要是 build → trivy → kev gate → push")
print("OK" if not bad else "；".join(bad))
PY
)
[ "$r2" = OK ] && { echo "✓ 任務 2：packages: write；build → Trivy → KEV 閘門 → push"; ok=$((ok+1)); } || echo "✗ 任務 2：$r2"
if kubectl get nodes >/dev/null 2>&1; then
  kubectl apply -f k8s/deployment.yaml >/dev/null
  kubectl rollout status deploy/kev-hw --timeout=60s >/dev/null 2>&1
  ready=$(kubectl get deploy kev-hw -o jsonpath='{.status.readyReplicas}')
  probe=$(kubectl get deploy kev-hw -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}')
  lim=$(kubectl get deploy kev-hw -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}')
  kubectl delete -f k8s/deployment.yaml >/dev/null
  if [ "$ready" = 2 ] && [ "$probe" = /health ] && [ -n "$lim" ]; then echo "✓ 任務 3：2 個 Pod READY、readinessProbe /health、limits memory $lim"; ok=$((ok+1))
  else echo "✗ 任務 3：READY ${ready:-0}/2、readinessProbe ${probe:-沒有}、limits memory ${lim:-沒有}"; fi
else echo "✗ 任務 3：連不到 K8S 叢集（先 kind create cluster --name devops）"; fi
echo; echo "$ok / 3 通過"; [ $ok = 3 ]
