#!/usr/bin/env python3
"""规则减法（15 天没连接过的拦截条目删掉）。

规则（按用户 2026-12-24 定的口径）：
  - 只动「拦截类」规则集（广告 / 追踪）：BanAD、BanProgramAD、BanEasyList、BanEasyListChina、BanEasyPrivacy
  - 代理类 / 直连类 / 地区分类规则集一律不动（明确需要代理的国外地址不删）
  - 判断依据：conn_history.sqlite（路由器 /logs 流采集）里最近 15 天出现过的 destination
  - 历史数据不满 15 天 → 只报告，不动手
  - 删掉的条目记到 state/pruned.json，sync 时不会复活

用法: router_rules_prune.py [--dry-run]
"""
import ipaddress
import json
import os
import sqlite3
import subprocess
import sys
import time

import yaml

WS = "/vol5/@appshare/octop-native/data/.octop/agents/CEG64E"
REPO = f"{WS}/generated/router_rules/repo"
DB = f"{WS}/generated/router_rules/conn_history.sqlite"
PRUNED_STATE = f"{REPO}/state/pruned.json"
LOG = f"{WS}/generated/router_rules/prune.log"
SSH_KEY = f"{WS}/secrets/github_deploy_ed25519"
KNOWN_HOSTS = f"{WS}/secrets/github_known_hosts"

WINDOW = 15 * 86400
BLOCK_PREFIXES = ("BanAD-", "BanProgramAD-", "BanEasyList-", "BanEasyListChina-", "BanEasyPrivacy-")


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


def build_seen(cutoff_bucket):
    c = sqlite3.connect(DB)
    dests = [r[0] for r in c.execute("SELECT DISTINCT dest FROM hits WHERE bucket>=?", (cutoff_bucket,))]
    c.close()
    doms = set()
    ips = []
    for d in dests:
        d = (d or "").strip().lower().rstrip(".")
        if not d:
            continue
        try:
            ips.append(ipaddress.ip_address(d))
            continue
        except ValueError:
            pass
        parts = d.split(".")
        for i in range(len(parts)):
            doms.add(".".join(parts[i:]))
    return doms, ips


def entry_kept(e, behavior, doms, ips):
    e = str(e).strip()
    if behavior == "domain":
        base = e.lower()
        if base.startswith("+.") or base.startswith("*."):
            base = base[2:]
        base = base.rstrip(".")
        return base in doms
    if behavior == "ipcidr":
        try:
            net = ipaddress.ip_network(e, strict=False)
        except ValueError:
            return True
        for ip in ips:
            if ip.version == net.version and ip in net:
                return True
        return False
    return True


def main():
    dry = "--dry-run" in sys.argv
    now = int(time.time())
    cutoff_bucket = (now - WINDOW) // 300

    c = sqlite3.connect(DB) if os.path.exists(DB) else None
    if c:
        mn = c.execute("SELECT MIN(bucket) FROM hits").fetchone()[0]
        c.close()
    else:
        mn = None

    mf = json.load(open(f"{REPO}/manifest.json"))
    targets = [p for p in mf["providers"]
               if p.get("format", "yaml") == "yaml"
               and os.path.basename(p["file"]).startswith(BLOCK_PREFIXES)]

    if mn is None:
        log("prune skip: 还没有连接历史数据（采集器刚启动）")
        return
    span_days = (now - mn * 300) / 86400.0
    if span_days < 15:
        log(f"prune skip: 连接历史只有 {span_days:.1f} 天 (<15 天)，只报告不动手")
        # 报告一下现在的情况也方便核对
        doms, ips = build_seen(cutoff_bucket)
        log(f"  目前窗口内见过 {len(doms)} 个域名后缀 / {len(ips)} 个 IP")
        for p in targets:
            n = len((yaml.safe_load(open(f"{REPO}/{p['file']}")) or {}).get("payload") or [])
            log(f"  [dry] {os.path.basename(p['file'])}: {n} 条")
        return

    doms, ips = build_seen(cutoff_bucket)
    log(f"prune run: window=15d seen_domains_suffix={len(doms)} seen_ips={len(ips)}")

    state = {"files": {}}
    if os.path.exists(PRUNED_STATE):
        state = json.load(open(PRUNED_STATE))
    state.setdefault("files", {})

    touched = []
    touched_detail = []
    for p in targets:
        path = f"{REPO}/{p['file']}"
        d = yaml.safe_load(open(path)) or {}
        payload = d.get("payload") or []
        kept, removed = [], []
        for e in payload:
            (kept if entry_kept(e, p.get("behavior", ""), doms, ips) else removed).append(e)
        log(f"  {os.path.basename(p['file'])}: {len(payload)} -> {len(kept)} (删 {len(removed)})")
        if removed:
            old = set(state["files"].get(p["file"], []))
            state["files"][p["file"]] = sorted(old | {str(x) for x in removed})
            touched.append(p["file"])
            touched_detail.append(f"`{p['file']}`：{len(payload)} → {len(kept)} 条（删 {len(removed)}）")
            if not dry:
                d["payload"] = kept
                with open(path, "w") as f:
                    f.write(yaml.safe_dump(d, allow_unicode=True, sort_keys=False, width=100000))

    if dry or not touched:
        return
    os.makedirs(f"{REPO}/state", exist_ok=True)
    json.dump(state, open(PRUNED_STATE, "w"), ensure_ascii=False, indent=1)
    changelog_add("规则减法：清理 15 天没连接过的拦截条目", touched_detail)
    git("add", "-A", "rules", "state", "CHANGELOG.md")
    r = git("commit", "-m", f"规则减法：清理 15 天未连接的拦截条目 ({len(touched)} 个文件)")
    if r.returncode != 0:
        log("commit failed: " + (r.stderr or r.stdout)[:300])
        return
    r = git("push", "origin", "HEAD:main")
    log("push " + ("ok" if r.returncode == 0 else "FAIL: " + (r.stderr or r.stdout)[:300]))


if __name__ == "__main__":
    main()
