# ApeElders · 路由器分流 / 去广告规则（OpenClash · mihomo）

一套给 **OpenClash（mihomo 内核）** 用的分流 + 去广告规则的「母本」仓库：

- 上游规则集（去广告、国内直连、代理列表）由定时脚本同步进 `rules/`，路由器**只拉本仓库地址**，不再直接依赖别人的仓库；
- 附带**脱敏**的运行配置快照、OpenClash 自定义规则、覆写脚本，以及一套「规则减法」清理脚本。

> ⚠️ 这是个人自用的配置仓库，**不是通用规则集，也不是一键脚本**。别人可以照下面的说明拿去参考或改造，但请先读完「怎么用」和文末的**免责声明**——风险后果自负。

## 它解决什么问题

1. **PT / BT 流量不走代理**：NAS 上 qBittorrent 的下载、做种流量（非 80 / 443 / 8080 / 8443 端口的裸 IP 连接）强制 `DIRECT` 直连 —— 不绕代理、不烧机场流量，也避免 PT 的 peer / tracker 连接被当成代理流量。
2. **去广告**：anti-ad、hagezi 等广告 / 追踪域名直接 `REJECT`。
3. **国内外分流**：国内域名 / IP 直连；明确需要代理的国外域名走节点。
4. **规则源自持**：所有 rule-provider 由本仓库提供，上游内容由定时脚本扒下来存到 `rules/`，路由器只认本仓库地址。

## 目录结构

| 路径 | 说明 |
|---|---|
| `rules/` | 全部 rule-provider 规则集文件（路由器实际拉取的文件） |
| `manifest.json` | 每个规则文件的来源（文件 → 上游 URL → 用途） |
| `openclash/dog.yaml.sanitized` | 运行配置快照（**脱敏**：secret、订阅地址、认证已打码，不能直接当配置用） |
| `openclash/custom_rules.list` | OpenClash 自定义规则（去广告规则集、本地网段直连等） |
| `openclash/custom_rules_2.list` | 底部插入的规则（PT 直连的 AND 规则） |
| `openclash/custom_overwrite.append.sh` | 追加进路由器 `openclash_custom_overwrite.sh` 的覆写段（**v2**）：rule-providers 换成 21 个 MetaCubeX mrs + rules 换成 24 条（含 PT 直连 AND / GEOIP,CN / MATCH）+ fake-ip-filter 指 cn-domain + proxy-providers 走 DIRECT |
| `openclash/my-rules.yaml` | 备选·手写版指令集（classical，126 条：直连 / 禁止 / 代理；v1，已被下面两件取代） |
| `openclash/rule-providers.ruby` | **规则集定义**（21 条 `ruby_merge_hash`，MetaCubeX mrs）→ 贴覆写脚本 / `[Overwrite]` |
| `openclash/rules-snippet.list` | **规则引用**（`- RULE-SET,名,策略组` + 兜底）→ 贴「自定义规则」 |
| `openclash/ApeElders-config.yaml` | **完整配置模板**（代理组 + 21 个 rule-providers + 规则；订阅地址留空待填） |
| `openclash/ape-rules.json` / `.yaml` | **指令集数据版**（21 个 rule-provider 定义 + 22 条 rules；路由器覆写脚本每次拉这个，**改它=改分流**） |
| `openclash/overwrite-module.conf` | **覆写模块**：自动下载上面的模板 + 用 `EN_KEY1` 注入订阅地址 + 切换配置（每天 05:00） |
| `backup/2026-12-24/` | 2026-12-24 从路由器扒下来的原始快照（已脱敏） |
| `scripts/` | 定时同步（扒上游）与规则减法 |

## 🥢 傻瓜式接入：我的分流指令集（复制即用）

**只想「哪些网址直连 / 禁止访问 / 走代理」，复制下面两段就行**——不用 Fork、不用下载。
规则集用 **MetaCubeX 官方 mrs 规则集**（体积小加载快），策略组名用 OpenClash 默认组名
（`🚀 节点选择` / `🌍 国外媒体` / `📲 电报信息` / `Ⓜ️ 微软服务` / `🍎 苹果服务` / `🎯 全球直连` / `🛑 全球拦截`）。

### ① 规则集定义 → 粘贴到「覆写脚本」（或覆写模块的 `[Overwrite]` 段）

整段在 [`openclash/rule-providers.ruby`](openclash/rule-providers.ruby)，21 条规则集：
`private`（私有地址直连）、`ads`（广告拦截）、`cn-domain` / `cn-ip`（国内直连）、
`openai` / `anthropic` / `ai-non-cn`（AI 走节点）、`google`、`google-ip`、`youtube`、`netflix`、`spotify`、
`telegram`、`telegram-ip`、`twitter`、`facebook`、`instagram`、`github`、`microsoft`、`apple`、
`geolocation-non-cn`（国外大集合）。

格式：每条一行 `ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'<名字>'=>{...}"`，
`behavior` 按 geosite → `domain`、geoip → `ipcidr`，`format` 统一 `mrs`，`interval` 86400。

### ② 规则引用 → 粘贴到「自定义规则」

整段在 [`openclash/rules-snippet.list`](openclash/rules-snippet.list)，**顺序＝优先级**：

```
- RULE-SET,private,🎯 全球直连
- RULE-SET,ads,🛑 全球拦截
- RULE-SET,cn-domain,🎯 全球直连
- RULE-SET,openai,🚀 节点选择
- RULE-SET,anthropic,🚀 节点选择
- RULE-SET,ai-non-cn,🚀 节点选择
- RULE-SET,google,🚀 节点选择
- RULE-SET,google-ip,🚀 节点选择,no-resolve
- RULE-SET,youtube,🌍 国外媒体
- RULE-SET,netflix,🌍 国外媒体
- RULE-SET,spotify,🌍 国外媒体
- RULE-SET,telegram,📲 电报信息
- RULE-SET,telegram-ip,📲 电报信息,no-resolve
- RULE-SET,twitter,🚀 节点选择
- RULE-SET,facebook,🚀 节点选择
- RULE-SET,instagram,🚀 节点选择
- RULE-SET,github,🚀 节点选择
- RULE-SET,microsoft,Ⓜ️ 微软服务
- RULE-SET,apple,🍎 苹果服务
- RULE-SET,geolocation-non-cn,🚀 节点选择
- RULE-SET,cn-ip,🎯 全球直连,no-resolve
- GEOIP,CN,🎯 全球直连
```

⚠️ 两处要改成你自己的：
- 策略组名用的是 OpenClash 默认组名，你的不叫这个就整体替换；
- PT/BT 裸 IP 直连那条 AND 规则绑着 NAS IP（`192.168.5.11`），在 `openclash/custom_rules_2.list`，需要就改 IP 照抄。

### ③ 进阶：连配置本身都直接用我的仓库（改仓库＝改分流，实时生效）

- **完整配置模板**：[`openclash/ApeElders-config.yaml`](openclash/ApeElders-config.yaml)
  —— 一份能直接跑的 mihomo 配置（含代理组、rule-providers、rules）。
  复制（或 fork）后把它里面 `proxy-providers → Airport → url` 换成你的机场订阅地址，
  在 OpenClash「配置管理」上传，或当订阅地址填。**以后仓库改规则，OpenClash 更新订阅/重启就同步**。
- **覆写模块（自动注入订阅地址）**：[`openclash/overwrite-module.conf`](openclash/overwrite-module.conf)
  —— 在 OpenClash「覆写模块」里用「订阅链接」添加这个文件（raw 地址），
  模块变量 `EN_KEY1` 填你自己的机场订阅地址；模块每天定时下载我的模板、把订阅地址写进去并切换配置。
- **备选（v1 手写版）**：`openclash/my-rules.yaml` 是一份 classical 规则集（直连/禁止/代理三类手写域名），
  用法：加一个 `rule-provider`（`behavior: classical`）指它 + 一行 `RULE-SET,ape-rules,🚀 节点选择`。
  已有 ①② 的情况下不需要它。

## 别人拿去怎么用

**前提**：路由器已经装好 OpenClash + mihomo 内核，能改自定义规则和覆写脚本。

1. **Fork 本仓库**（或下载 zip）到你自己的 GitHub 账号下 —— 因为规则要由你的路由器去拉，地址得是你的。
2. **改成你自己的网络**：把 `openclash/custom_rules*.list` 里的本地网段（如 `192.168.5.0/24`）、NAS IP（`192.168.5.11`）换成你自己环境的地址；`dog.yaml.sanitized` 只是脱敏快照，**只能当参考，不能当配置直接用**。
3. **指向你的仓库**：把 `openclash/custom_overwrite.append.sh` 里的 `rule-providers.*.url` 换成 `https://raw.githubusercontent.com/<你的用户名>/<你的仓库名>/main/rules/<文件名>`。
4. **应用**：
   - `custom_rules.list` / `custom_rules_2.list` → OpenClash「配置 → 自定义规则」里粘贴（或按你固件的路径放）；
   - `custom_overwrite.append.sh` 内容追加到路由器的 `openclash_custom_overwrite.sh`；
   - 重启 OpenClash 或重新生成配置，在面板/日志里确认 rule-providers 拉取成功。
5. **不想自持也可以**：`manifest.json` 里记了每个规则文件的上游 URL，可以自己写脚本同步，或直接改回上游地址（见下一节）。

## 规则源自持（本仓库自己怎么用）

**2026-12-24 已切到 v2**：路由器 `/etc/openclash/custom/openclash_custom_overwrite.sh` 的 v2 段每次生成配置时：
把 `rule-providers` 换成 21 个 MetaCubeX mrs 规则集、`rules` 换成 24 条
（21 条 RULE-SET + `GEOIP,CN` + NAS 的 PT 直连 AND + `MATCH,🐟 漏网之鱼`）、
`dns.fake-ip-filter` 的 `rule-set:oc-cn-domain` → `rule-set:cn-domain`、`proxy-providers.proxy=DIRECT`。
（旧版 31 个 ACL4SSR 规则集已不再引用，文件还留在路由器 `rule_provider/` 里没删。）

回滚：`router-backup/2026-12-24-v2/`（工作区本地） + 路由器 `/root/openclash-backup-20261224-v2.tar.gz` + `/root/oc-bak-v2/`。

## 规则减法（定期清理）

- 只对**拦截类**规则集（广告 / 追踪）做减法：15 天内在连接记录里从没出现过的条目删掉；
- **代理类 / 直连类 / 地区类规则不动** —— 明确需要代理的国外地址不删；
- 判断依据是路由器连接记录库（`/connections` 每分钟采样）；
- 历史不满 15 天时脚本只报告、不动手。

## 免责声明

- 本仓库是维护者个人配置的公开存档，**按「现状」提供，不附带任何明示或暗示的担保**，也不保证正确性、完整性、时效性或适用于任何特定用途。
- **使用者风险自负**：请先备份你路由器上的原配置与订阅。使用本仓库的任何文件、规则或脚本，可能导致断网、分流异常、代理失效、误拦截（广告规则误杀正常域名）、订阅被覆盖等问题，**由此产生的一切直接或间接后果由使用者自行承担，维护者不承担任何责任**。
- 本仓库不提供网络服务，也不分发任何代理节点、订阅或机场信息；配置中涉及的地址均已脱敏。
- 代理、分流与自建/使用代理服务须遵守你所在地区的法律法规以及你的运营商、机场、PT 站点的条款，**合规责任由使用者自行确认和承担**。
- `rules/` 下的规则集来自 anti-ad、hagezi 等公开上游项目，版权与许可归原作者，本仓库仅做镜像与合并；使用前请自行确认上游许可。
- 本仓库与 OpenClash、mihomo、iStoreOS 及各上游规则项目**没有隶属或合作关系**，相关名称与商标归各自所有者。
- 继续使用本仓库内容，即视为你已阅读并接受以上全部条款。
