#!/usr/bin/env python3
"""定时任务：把上游公开规则集（ACL4SSR / MetaCubeX / anti-ad / hagezi）扒下来更新到
ApeElders/router-rules 仓库的 rules/ 目录，并 push。路由器只从自己仓库拉规则。

用法：
  router_rules_sync.py [--dry-run] [--only NAME]
日志：generated/router_rules/sync.log
"""
import json
import os
import subprocess
import sys
import time
import urllib.request

WS = "/vol5/@appshare/octop-native/data/.octop/agents/CEG64E"
REPO = f"{WS}/generated/router_rules/repo"
MANIFEST = f"{REPO}/manifest.json"
PRUNED_STATE = f"{REPO}/state/pruned.json"


def load_pruned():
    """被减法删掉过的条目（按文件）：同步上游时要把它们再滤掉，避免复活。"""
    try:
        return json.load(open(PRUNED_STATE)).get("files", {})
    except Exception:
        return {}


def apply_pruned_yaml(data: bytes, drop: set):
    import yaml
    if not drop:
        return data
    d = yaml.safe_load(data)
    pl = d.get("payload") or []
    d["payload"] = [x for x in pl if str(x) not in drop]
    return yaml.safe_dump(d, allow_unicode=True, sort_keys=False, width=100000).encode()
LOG = f"{WS}/generated/router_rules/sync.log"
SSH_KEY = f"{WS}/secrets/github_deploy_ed25519"
KNOWN_HOSTS = f"{WS}/secrets/github_known_hosts"
UA = "Mozilla/5.0 (clash-verge/v2.4.5) router-rules-sync/1.0"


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




def fetch(url, timeout=40):
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def validate_yaml_payload(data: bytes, old_count: int):
    import yaml
    try:
        d = yaml.safe_load(data)
    except Exception as e:
        return None, f"yaml parse error: {e}"
    if not isinstance(d, dict) or not isinstance(d.get("payload"), list):
        return None, "no payload list"
    n = len(d["payload"])
    if n == 0:
        return None, "empty payload"
    if old_count and n < old_count * 0.5:
        return None, f"payload shrunk too much: {old_count} -> {n}"
    return n, None


def validate_mrs(data: bytes, old_size: int):
    # mihomo mrs 文件为二进制；简单按大小 + 非文本判断
    if len(data) < 500:
        return None, f"too small: {len(data)}"
    if old_size and len(data) < old_size * 0.3:
        return None, f"shrunk too much: {old_size} -> {len(data)}"
    if data[:1] in (b"<", b"{") or b"<html" in data[:200].lower():
        return None, "looks like html/json error page"
    return len(data), None


def git(*args):
    env = dict(os.environ)
    env["GIT_SSH_COMMAND"] = (
        f"ssh -i {SSH_KEY} -o IdentitiesOnly=yes -o StrictHostKeyChecking=no "
        f"-o UserKnownHostsFile={KNOWN_HOSTS}"
    )
    return subprocess.run(["git", "-C", REPO, *args], capture_output=True, text=True, env=env)


def main():
    dry = "--dry-run" in sys.argv
    only = None
    for i, a in enumerate(sys.argv):
        if a == "--only":
            only = sys.argv[i + 1]

    mf = json.load(open(MANIFEST))
    changed, ok, fail = [], 0, []
    changed_detail = []
    for p in mf["providers"]:
        if only and only != p["name"]:
            continue
        path = f"{REPO}/{p['file']}"
        try:
            old = open(path, "rb").read()
        except FileNotFoundError:
            old = b""
        url = p.get("upstream")
        if not url:
            fail.append((p["name"], "no upstream"))
            continue
        try:
            data = fetch(url)
        except Exception as e:
            fail.append((p["name"], f"fetch: {e}"))
            continue
        if p.get("format", "yaml") == "mrs":
            n, err = validate_mrs(data, len(old))
        else:
            import yaml
            try:
                oc = len(yaml.safe_load(old).get("payload", [])) if old else 0
            except Exception:
                oc = 0
            n, err = validate_yaml_payload(data, oc)
        if err:
            fail.append((p["name"], err))
            continue
        if p.get("format", "yaml") != "mrs":
            drop = set(load_pruned().get(p["file"], []))
            if drop:
                data = apply_pruned_yaml(data, drop)
        ok += 1
        if data != old:
            changed.append(p["name"])
            if p.get("format", "yaml") == "mrs":
                changed_detail.append(f"更新 `{p['file']}`（{p['name']}，{n/1024:.0f} KB）")
            else:
                changed_detail.append(f"更新 `{p['file']}`（{p['name']}，{n} 条）")
            if not dry:
                open(path, "wb").write(data)
                log(f"updated {p['file']} ({p['name']}) -> {n}")

    log(f"sync done: ok={ok} fail={len(fail)} changed={len(changed)} dry={dry}")
    for n, e in fail:
        log(f"  FAIL {n}: {e}")
    if dry:
        for c in changed:
            log(f"  would update: {c}")
        return

    if changed:
        changelog_add("自动同步上游规则", changed_detail)
        git("add", "-A", "rules", "CHANGELOG.md")
        r = git("commit", "-m", f"自动同步上游规则 {time.strftime('%Y-%m-%d %H:%M')} ({len(changed)} 个文件)")
        if r.returncode != 0:
            log("commit failed: " + (r.stderr or r.stdout)[:300])
            return
        r = git("push", "origin", "HEAD:main")
        log("push " + ("ok" if r.returncode == 0 else "FAIL: " + (r.stderr or r.stdout)[:300]))


if __name__ == "__main__":
    main()
