#!/usr/bin/env python3
"""去广告强规则集（ads-strong）：上游定期更新 + 15 天没访问过的条目自动删掉。

来源（都有人定期维护）：
  - hagezi DNS blocklists · pro（wildcard/pro-onlydomains.txt）
  - anti-ad（anti-ad.net/domains.txt）

规则（与「规则减法」同一口径，用户 2026-12-24 定）：
  - 15 天内路由器连接记录（conn_history.sqlite）里出现过的域名才保留；没出现过 → 删
  - 连接历史不满 15 天 → 只报告、不动手（先写成完整上游清单，等满 15 天再开始删）
  - 结果写到 rules/ads-strong.yaml（behavior: domain 的 mihomo 规则集）
  - manifest.json 里记一条在 "ads_strong"（不是 providers，避免 sync_upstream 去拉文本上游）

用法：router_rules_ads.py [--dry-run]
"""
import json
import os
import sqlite3
import subprocess
import sys
import time
import urllib.request

import yaml

WS = "/vol5/@appshare/octop-native/data/.octop/agents/CEG64E"
REPO = f"{WS}/generated/router_rules/repo"
DB = f"{WS}/generated/router_rules/conn_history.sqlite"
LOG = f"{WS}/generated/router_rules/ads.log"
OUT_REL = "rules/ads-strong.yaml"
SSH_KEY = f"{WS}/secrets/github_deploy_ed25519"
KNOWN_HOSTS = f"{WS}/secrets/github_known_hosts"

WINDOW = 15 * 86400
SOURCES = [
    ("hagezi-pro", "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/pro-onlydomains.txt"),
    ("anti-ad", "https://anti-ad.net/domains.txt"),
]
UA = "Mozilla/5.0 (OpenClash rule-set builder)"


def log(msg):
    line = time.strftime("%Y-%m-%d %H:%M:%S ") + msg
    print(line)
    with open(LOG, "a") as f:
        f.write(line + "\n")

CHANGELOG = f"{REPO}/CHANGELOG.md"


def changelog_add(title, bullets):
    """把一条变更记进仓库时间线 CHANGELOG.md（旧 → 新，追加在文件末尾）。"""
    try:
        t = open(CHANGELOG, encoding="utf-8").read() if os.path.exists(CHANGELOG) else "# 时间线（CHANGELOG）\n"
        if t and not t.endswith("\n"):
            t += "\n"
        lines = [f"## {time.strftime('%Y-%m-%d %H:%M')} · {title}"]
        lines += [f"- {b}" for b in bullets]
        open(CHANGELOG, "w", encoding="utf-8").write(t + "\n" + "\n".join(lines) + "\n")
    except Exception as e:
        log(f"changelog write fail: {e}")




def git(*args):
    env = dict(os.environ)
    env["GIT_SSH_COMMAND"] = (
        f"ssh -i {SSH_KEY} -o IdentitiesOnly=yes -o StrictHostKeyChecking=no "
        f"-o UserKnownHostsFile={KNOWN_HOSTS}"
    )
    return subprocess.run(["git", "-C", REPO, *args], capture_output=True, text=True, env=env)


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read().decode("utf-8", errors="ignore")


def parse_domains(text):
    out = set()
    for line in text.splitlines():
        line = line.strip().lower()
        if not line or line.startswith("#") or line.startswith("!") or " " in line:
            continue
        out.add(line.rstrip("."))
    return out


def seen_domains(cutoff_bucket):
    """连接记录里出现过的域名（含所有上级后缀），以及 IP 列表（这里用不上 IP）。"""
    c = sqlite3.connect(DB)
    dests = [r[0] for r in c.execute("SELECT DISTINCT dest FROM hits WHERE bucket>=?", (cutoff_bucket,))]
    c.close()
    doms = set()
    for d in dests:
        d = (d or "").strip().lower().rstrip(".")
        if not d:
            continue
        parts = d.split(".")
        for i in range(len(parts)):
            doms.add(".".join(parts[i:]))
    return doms


def kept(entry, doms):
    base = entry.lower()
    if base.startswith("+.") or base.startswith("*."):
        base = base[2:]
    return base.rstrip(".") in doms


def main():
    dry = "--dry-run" in sys.argv
    now = int(time.time())
    cutoff = (now - WINDOW) // 300

    # ---- 1. 拉上游并合并 ----
    union = set()
    per_src = {}
    for name, url in SOURCES:
        try:
            s = parse_domains(fetch(url))
        except Exception as e:
            log(f"fetch fail {name}: {e}")
            return
        per_src[name] = len(s)
        union |= s
    log("upstream: " + ", ".join(f"{k}={v}" for k, v in per_src.items()) + f", union={len(union)}")

    # ---- 2. 15 天窗口：见过才留 ----
    span_days = 0.0
    if os.path.exists(DB):
        c = sqlite3.connect(DB)
        mn = c.execute("SELECT MIN(bucket) FROM hits").fetchone()[0]
        c.close()
        if mn:
            span_days = (now - mn * 300) / 86400.0

    if span_days >= 15:
        doms = seen_domains(cutoff)
        final = sorted(d for d in union if kept(d, doms))
        log(f"prune on: span={span_days:.1f}d seen_suffix={len(doms)} -> keep {len(final)}/{len(union)}")
    else:
        final = sorted(union)
        log(f"prune skip: 连接历史 {span_days:.1f} 天 (<15 天)，先写完整上游清单 {len(final)} 条")

    payload = {"payload": final}

    # ---- 3. 写文件 + manifest + commit/push ----
    path = f"{REPO}/{OUT_REL}"
    old_txt = open(path, encoding="utf-8").read() if os.path.exists(path) else ""
    try:
        old_n = len((yaml.safe_load(old_txt) or {}).get("payload") or [])
    except Exception:
        old_n = 0
    new_txt = yaml.safe_dump(payload, allow_unicode=True, sort_keys=False, width=100000)
    changed = (new_txt != old_txt)
    log(f"file changed: {changed} ({len(new_txt)} bytes)")

    if dry:
        return
    if changed:
        open(path, "w", encoding="utf-8").write(new_txt)

    # manifest：放 ads_strong 键，不放进 providers
    mfp = f"{REPO}/manifest.json"
    mf = json.load(open(mfp, encoding="utf-8"))
    mf["ads_strong"] = {
        "name": "ads-strong",
        "file": OUT_REL,
        "behavior": "domain",
        "format": "yaml",
        "sources": [u for _, u in SOURCES],
        "rule": "15 天内连接记录见过才留，没见过删；不足 15 天不做减法",
        "updated": time.strftime("%Y-%m-%d"),
    }
    open(mfp, "w", encoding="utf-8").write(json.dumps(mf, ensure_ascii=False, indent=1) + "\n")

    if changed:
        b = f"更新 `{OUT_REL}`：{old_n} → {len(final)} 条"
        if old_n and old_n > len(final):
            b += f"（删 {old_n - len(final)}）"
        elif old_n and old_n < len(final):
            b += f"（增 {len(final) - old_n}）"
        changelog_add("ads-strong 更新（hagezi-pro + anti-ad）", [b])

    if git("status", "--porcelain", OUT_REL, "manifest.json", "CHANGELOG.md").stdout.strip() == "":
        log("nothing to commit")
        return
    git("add", OUT_REL, "manifest.json", "CHANGELOG.md")
    r = git("commit", "-m", f"ads-strong: hagezi-pro + anti-ad 更新（{len(final)} 条）")
    if r.returncode != 0:
        log("commit failed: " + (r.stderr or r.stdout)[:300])
        return
    r = git("push", "origin", "HEAD:main")
    log("push " + ("ok" if r.returncode == 0 else "FAIL: " + (r.stderr or r.stdout)[:300]))


if __name__ == "__main__":
    main()
