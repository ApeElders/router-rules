# ApeElders · 路由器规则仓库（自用）

> **以我（ApeElders）为中心的个人自用仓库。**
> 这些规则只为我家里这台 iStoreOS 路由器上的 OpenClash（mihomo）服务，按我的网络、我的设备、
> 我的使用习惯维护。不是通用规则集，不保证适合任何人；别人拿去用，后果自负。

## 我用这些规则干什么

家里路由器（iStoreOS 24.10.8，`192.168.5.1`）跑 OpenClash，全屋设备都走它分流。
这个仓库是路由器上那套规则的「母本」：

1. **规避 PT / BT 流量走代理**：NAS（`192.168.5.11`）上的 qBittorrent 下载、做种流量
   （非 80 / 443 / 8080 / 8443 端口的裸 IP 连接）强制 `DIRECT` 直连 —— 不绕代理、不烧机场流量，
   也别让 PT 的 peer / tracker 连接被当成代理流量。
2. **去广告**：anti-ad、hagezi 等广告 / 追踪域名直接 `REJECT`。
3. **国内外分流**：国内域名 / IP 直连；明确需要代理的国外域名走节点。
4. **规则源自持**：所有 rule-provider 由本仓库提供，路由器不再直接指向别人的仓库地址；
   上游内容由定时脚本扒下来存到 `rules/`，路由器只认本仓库地址。

## 目录结构

| 路径 | 说明 |
|---|---|
| `rules/` | 全部 rule-provider 规则集文件（路由器实际拉取的文件） |
| `manifest.json` | 每个规则文件的来源（文件 → 上游 URL → 用途） |
| `openclash/dog.yaml.sanitized` | 运行配置快照（脱敏：secret、订阅地址、认证已打码） |
| `openclash/custom_rules.list` | OpenClash 自定义规则（去广告规则集、本地网段直连等） |
| `openclash/custom_rules_2.list` | 底部插入的规则（PT 直连的 AND 规则） |
| `openclash/custom_overwrite.append.sh` | 追加进路由器 `openclash_custom_overwrite.sh` 的覆写段：把 rule-provider URL 全部指向本仓库 |
| `backup/2026-12-24/` | 2026-12-24 从路由器扒下来的原始快照（已脱敏） |
| `scripts/` | 定时同步（扒上游）与规则减法 |

## 路由器怎么用它

```
rule-providers.*.url = https://raw.githubusercontent.com/ApeElders/router-rules/main/rules/<文件名>
```

由路由器上的 `openclash_custom_overwrite.sh` 在每次生成配置时自动改写
（不用手工改 yaml，订阅更新也冲不掉）。

回滚：`router-backup/2026-12-24/`（工作区本地） + 路由器 `/root/openclash-backup-20261224.tar.gz`。

## 规则减法（定期清理）

- 只对**拦截类**规则集（广告 / 追踪）做减法：15 天内在连接记录里从没出现过的条目删掉；
- **代理类 / 直连类 / 地区类规则不动** —— 明确需要代理的国外地址不删；
- 判断依据是路由器连接记录库（`/connections` 每分钟采样）；
- 历史不满 15 天时脚本只报告、不动手。
