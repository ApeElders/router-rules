#!/usr/bin/env python3
"""从路由器 OpenClash 的日志流（ws://192.168.5.1:9090/logs）抓取每条连接命中记录，
写入 sqlite，供「规则减法」判断哪些条目 15 天没人连过。

由 cron 每分钟拉起一次，每次跑 ~50 秒后退出。
"""
import asyncio
import json
import re
import sqlite3
import sys
import time

WS = "/vol5/@appshare/octop-native/data/.octop/agents/CEG64E"
DB = f"{WS}/generated/router_rules/conn_history.sqlite"
API_HOST = "192.168.5.1:9090"
SECRET = ""
for line in open(f"{WS}/secrets/router_clash_api.env"):
    if line.startswith("CLASH_SECRET="):
        SECRET = line.split("=", 1)[1].strip()

INFO_RE = re.compile(r"^\[(TCP|UDP)\] (.+?) --> (.+?):(\d+) match (.*) using (.+)$")
WARN_RE = re.compile(r"\(match (.*)\)\s+\S+:\d+ --> ([^:]+):(\d+) error")

BUCKET = 300  # 5 分钟一个窗口


def init_db():
    c = sqlite3.connect(DB, timeout=30)
    c.execute(
        """CREATE TABLE IF NOT EXISTS hits(
            bucket INTEGER NOT NULL,
            dest TEXT NOT NULL,
            dport INTEGER NOT NULL,
            rule TEXT NOT NULL,
            PRIMARY KEY(bucket, dest, dport, rule)
        )"""
    )
    c.execute("CREATE INDEX IF NOT EXISTS idx_dest ON hits(dest)")
    c.commit()
    return c


def parse_payload(payload: str):
    """返回 (dest, dport, rule) 或 None"""
    m = INFO_RE.match(payload)
    if m:
        dest, dport, rule = m.group(3), int(m.group(4)), m.group(5)
        return dest, dport, rule[:300]
    m = WARN_RE.search(payload)
    if m:
        rule = m.group(1)
        dest, dport = m.group(2), int(m.group(3))
        return dest, dport, ("dialerr:" + rule)[:300]
    return None


async def run(seconds: float):
    import websockets

    conn = init_db()
    url = f"ws://{API_HOST}/logs?level=info"
    end = time.time() + seconds
    n = 0
    try:
        while time.time() < end:
            try:
                async with websockets.connect(
                    url,
                    additional_headers={"Authorization": f"Bearer {SECRET}"},
                    open_timeout=5,
                    close_timeout=1,
                    ping_interval=None,
                    ping_timeout=None,
                ) as ws:
                    while time.time() < end:
                        try:
                            raw = await asyncio.wait_for(ws.recv(), timeout=min(10, max(1, end - time.time())))
                        except asyncio.TimeoutError:
                            continue
                        try:
                            msg = json.loads(raw)
                        except Exception:
                            continue
                        payload = msg.get("payload") or ""
                        parsed = parse_payload(payload)
                        if not parsed:
                            continue
                        dest, dport, rule = parsed
                        bucket = int(time.time()) // BUCKET
                        conn.execute(
                            "INSERT OR IGNORE INTO hits(bucket,dest,dport,rule) VALUES(?,?,?,?)",
                            (bucket, dest, dport, rule),
                        )
                        n += 1
                        if n % 20 == 0:
                            conn.commit()
            except Exception as e:
                print(f"[{time.strftime('%H:%M:%S')}] ws reconnect: {e}", file=sys.stderr)
                await asyncio.sleep(2)
    finally:
        conn.commit()
        conn.close()


if __name__ == "__main__":
    secs = 50
    for i, a in enumerate(sys.argv):
        if a == "--seconds":
            secs = float(sys.argv[i + 1])
    asyncio.run(run(secs))
