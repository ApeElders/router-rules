# 时间线（CHANGELOG）

本仓库的所有**新增 / 更新 / 删减**都按时间顺序记在这里（旧 → 新，最新的在最后）。
自动任务（上游规则同步、ads-strong 更新、规则减法）由脚本自动追加；手动改动也在这里补一行。
每条后面是 commit 号，想看具体改了什么可以点进 git 历史。
---


## 版本一览（大改动）

| 版本 | 日期 | 做了什么 |
|---|---|---|
| **v1.5** | 2027-01-02 09:05 | 周巡检新增去广告源 adrules（Cats-Team/AdRules 的 adrules-mihomo.mrs，234,419 条 domain） |
| **v1.4** | 2026-12-26 13:13 | 新增仓库时间线 CHANGELOG.md + 自动记时间线 |
| **v1.3** | 2026-12-26 09:04 | 新增去广告源 adblockfilters（217heidai 合并规则，241,710 条） |
| **v1.2** | 2026-12-25 01:03 | 接入 ads-strong 强广告拦截（hagezi-pro + anti-ad，15 天没访问自动删） |
| **v1.1** | 2026-12-25 00:38 | 规则集 v2 上线路由器（21 个 MetaCubeX mrs + 24 条规则） |
| **v1.0** | 2026-12-24 14:21 | 初次导入：31 个 rule-provider + 脱敏配置 + 自定义规则 + 覆写段 |

> 版本号规则：大改动（换规则集 / 去广告源 / 功能）升一位小数（v1.4 → v1.5）；日常自动同步不升版本。
> git 里同一个版本也有同名 tag（v1.0 ~ v1.4）。

---

## 2026-12-24 14:20 · Initial commit · `a132076`
- 新增 `README.md`

## v1.0 · 2026-12-24 14:21 · 导入路由器 OpenClash 规则：31 个 rule-provider + 脱敏配置 + 自定义规则 + 覆写段 · `2ee3e21`
- 修改 1、新增 44（共 45 个文件）
  - `(根目录)/`: `README.md`、`manifest.json`
  - `backup/2026-12-24/`: 8 个文件
  - `openclash/`: `custom_overwrite.append.sh`、`custom_rules.list`、`custom_rules_2.list`、`dog.yaml.sanitized`
  - `rules/`: 31 个文件

## 2026-12-24 14:25 · 自动同步上游规则 2026-12-24 14:25 (1 个文件) · `5765135`
- 修改 `rules/hagezi-pro.mrs`

## 2026-12-24 14:28 · 加入维护脚本：上游同步 / 连接采集 / 规则减法 · `4d60362`
- 新增 `scripts/conn_record.py`
- 新增 `scripts/prune_unused.py`
- 新增 `scripts/sync_upstream.py`

## 2026-12-24 14:30 · conn_record: 关闭 ws 客户端 ping 保活（避免 1011 keepalive timeout 重连） · `d958340`
- 修改 `scripts/conn_record.py`

## 2026-12-24 23:05 · docs: 面向访问者的说明 + 使用步骤 + 免责声明 · `a12a873`
- 修改 `README.md`

## 2026-12-24 23:34 · 新增我的指令集 openclash/my-rules.yaml（直连/禁止/代理 一览）+ README 傻瓜式接入说明 · `7dba98d`
- 修改 `README.md`
- 新增 `openclash/my-rules.yaml`

## 2026-12-25 00:07 · 新增规则集定义(21个MetaCubeX mrs)+规则引用+完整配置模板+覆写模块；README 傻瓜式接入改版 · `596bc90`
- 修改 `README.md`
- 新增 `openclash/ApeElders-config.yaml`
- 新增 `openclash/overwrite-module.conf`
- 新增 `openclash/rule-providers.ruby`
- 新增 `openclash/rules-snippet.list`

## v1.1 · 2026-12-25 00:38 · v2 已上线路由器：custom_overwrite.append.sh 换成 21 个 MetaCubeX mrs + 24 条规则；dog.yaml.sanitized 刷新 · `a42321e`
- 修改 `README.md`
- 修改 `openclash/custom_overwrite.append.sh`
- 修改 `openclash/dog.yaml.sanitized`

## 2026-12-25 00:39 · 新增 openclash/ape-rules.json（路由器覆写脚本每次拉取的数据源：21 provider 定义 + 22 rules） · `95b1ecf`
- 修改 `README.md`
- 新增 `openclash/ape-rules.json`

## 2026-12-25 00:40 · 新增 openclash/ape-rules.yaml（同 ape-rules.json 的 YAML 版，raw 取用） · `162345a`
- 新增 `openclash/ape-rules.yaml`

## 2026-12-25 00:46 · 规则顺序调整：youtube/netflix/spotify 提到 google 之前（否则 youtube 被 geosite google 抢走，走不了国外媒体组） · `912879c`
- 修改 `openclash/ApeElders-config.yaml`
- 修改 `openclash/ape-rules.json`
- 修改 `openclash/ape-rules.yaml`
- 修改 `openclash/rules-snippet.list`

## 2026-12-25 00:47 · 规则顺序修正：youtube/netflix/spotify 放在 ai 之后、google 之前 · `616937d`
- 修改 `openclash/ApeElders-config.yaml`
- 修改 `openclash/ape-rules.json`
- 修改 `openclash/ape-rules.yaml`
- 修改 `openclash/rules-snippet.list`

## 2026-12-25 00:48 · 覆写脚本改为拉取 ape-rules.json（v2.1）；dog.yaml.sanitized 刷新 · `acef95c`
- 修改 `README.md`
- 修改 `openclash/custom_overwrite.append.sh`
- 修改 `openclash/dog.yaml.sanitized`

## 2026-12-25 01:03 · ads-strong: hagezi-pro + anti-ad 更新（291142 条） · `4f054a5`
- 修改 `manifest.json`
- 新增 `rules/ads-strong.yaml`

## v1.2 · 2026-12-25 01:03 · 接入 ads-strong 强广告拦截（hagezi-pro + anti-ad，15天没访问自动删）；覆写脚本 v2.2 支持 url/format 覆盖 · `7a6f1b2`
- 修改 6、新增 1（共 7 个文件）
  - `openclash/`: `ApeElders-config.yaml`、`ape-rules.json`、`ape-rules.yaml`、`custom_overwrite.append.sh`、`rule-providers.ruby`、`rules-snippet.list`
  - `scripts/`: `router_rules_ads.py`

## 2026-12-25 01:05 · README 改成访客视角；新增 openclash/ai-prompt.md（丢给 AI 的接入指令）；快照刷新（22 providers/25 rules） · `016cb2d`
- 修改 `README.md`
- 新增 `openclash/ai-prompt.md`
- 修改 `openclash/dog.yaml.sanitized`

## 2026-12-25 01:14 · 新增 prompts/（工作提示词公开版 + 用户视角介绍 + 一步到位命令） · `eab38e6`
- 修改 `README.md`
- 新增 `prompts/README.md`
- 新增 `prompts/工作提示词.md`

## 2026-12-25 01:24 · 工作提示词迁出到独立仓库 ApeElders/work-prompts（本仓库只留分流规则） · `63d4cee`
- 修改 `README.md`
- 删除 `prompts/README.md`
- 删除 `prompts/工作提示词.md`

## 2026-12-25 01:30 · README 开头改成人话版（简单易懂） · `1f72a32`
- 修改 `README.md`

## 2026-12-25 01:31 · 加声明：本仓库内容均由 AI 生成并上传，注意甄别 · `981220c`
- 修改 `README.md`

## 2026-12-25 01:34 · README 视角改为读者视角；15天措辞改为「我15天内没有访问过的」 · `4267ba5`
- 修改 `README.md`

## 2026-12-25 01:35 · README 删掉工作提示词相关段落（两个仓库互不指向） · `ec06eb1`
- 修改 `README.md`

## 2026-12-25 01:41 · README 全文重写：改成通顺自然的中文 · `78e7e23`
- 修改 `README.md`

## 2026-12-25 04:40 · 自动同步上游规则 2026-12-25 04:40 (1 个文件) · `4f19954`
- 修改 `rules/oc-cn-domain.mrs`

## 2026-12-26 04:40 · 自动同步上游规则 2026-12-26 04:40 (2 个文件) · `b2552db`
- 修改 `rules/hagezi-pro.mrs`
- 修改 `rules/oc-cn-domain.mrs`

## v1.3 · 2026-12-26 09:04 · 新增去广告源 adblockfilters（217heidai 合并规则，241710 条）+ manifest · `6ab1e71`
- 修改 `manifest.json`
- 新增 `rules/adblockfilters-domain-921b504746433ed1.yaml`


## v1.4 · 2026-12-26 13:13 · 新增仓库时间线 CHANGELOG.md；同步 / ads-strong / 规则减法脚本自动记录
- 新增 `CHANGELOG.md`（补记本仓库全部历史改动）
- 修改 `scripts/sync_upstream.py`、`scripts/router_rules_ads.py`、`scripts/prune_unused.py`：每次改动自动追加时间线
- 修改 `README.md`：写明「所有更新 / 操作 / 删减都记在 CHANGELOG.md」

## 2026-12-26 13:17 · CHANGELOG 补版本号（v1.0 ~ v1.4）+ 打 git tag
- CHANGELOG.md 顶部加「版本一览」表；5 个大改动节点的标题补上 v1.0 ~ v1.4
- 给对应提交打同名带注释 git tag：v1.0=2ee3e21、v1.1=a42321e、v1.2=7a6f1b2、v1.3=6ab1e71、v1.4=47afbb0

## 2026-12-27 04:41 · 自动同步上游规则
- 更新 `rules/anti-ad.mrs`（anti-ad，877 KB）

## 2026-12-27 04:50 · ads-strong 更新（hagezi-pro + anti-ad）
- 更新 `rules/ads-strong.yaml`：291142 → 292100 条（增 958）

## 2026-12-27 14:35 · 修 Google Play 更新：4 个必需域名白名单提前（避开 ads-strong / cn-domain）
- 起因：用户反馈手机 Google Play 更新不了（访问不了更新服务器）
- 日志里 ads-strong 拦了 `clientservices.googleapis.com`、`beacons.gvt2.com`、`gvt2.com`、`gvt3.com`（gvt2/gvt3 = Play 连接检测域名）
- `services.googleapis.cn` 被 `cn-domain` 判直连（国行 Google Play 下载域名）
- 在 `private` 之后、`ads` 之前加 5 条 DOMAIN 规则 → `🚀 节点选择`：
  `DOMAIN,clientservices.googleapis.com`、`DOMAIN-SUFFIX,gvt1.com`、`gvt2.com`、`gvt3.com`、`googleapis.cn`
- 同步改 `ape-rules.json` / `ape-rules.yaml` / `ApeElders-config.yaml` / `rules-snippet.list`

## 2026-12-27 21:42 · 加 qichiyu.com 走代理
- 用户要求：`www.qichiyu.com` 走代理（原来落 MATCH → 🐟 漏网之鱼 → DIRECT）
- 在 googleapis.cn 白名单后面加 `DOMAIN-SUFFIX,qichiyu.com,🚀 节点选择`（ape-rules.json / ape-rules.yaml / ApeElders-config.yaml / rules-snippet.list）

## 2026-12-28 04:41 · 自动同步上游规则
- 更新 `rules/hagezi-pro.mrs`（hagezi-pro，2047 KB）

## 2027-01-02 04:41 · 自动同步上游规则
- 更新 `rules/oc-cn-domain.mrs`（oc-cn-domain，509 KB）
- 更新 `rules/anti-ad.mrs`（anti-ad，902 KB）
- 更新 `rules/hagezi-pro.mrs`（hagezi-pro，2069 KB）

## v1.5 · 2027-01-02 09:05 · 周巡检：新增去广告源 adrules（Cats-Team/AdRules，adrules-mihomo.mrs，234419 条 domain）
- 新增 `rules/adrules.mrs`（mrs / domain；234,419 条 `+.域名`；来源 https://raw.githubusercontent.com/Cats-Team/AdRules/main/adrules-mihomo.mrs）
- 修改 `manifest.json`：providers 加 adrules，updated → 2027-01-02
- 修改 `README.md`：免责声明上游名单补 Cats-Team/AdRules、217heidai/adblockfilters
- 验证：200 下载 2,252,085 字节；mihomo `convert-ruleset domain mrs` 解码 234,419 行全部合法 domain；与 ads-strong(292,100) 重叠 120,090 / 新增 114,329
- 未动路由器配置、未动 ads-strong、未动 PT 直连 AND 规则
