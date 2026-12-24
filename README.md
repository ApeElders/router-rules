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
| `openclash/custom_overwrite.append.sh` | 追加进路由器 `openclash_custom_overwrite.sh` 的覆写段：把 rule-provider URL 全部指向本仓库 |
| `openclash/my-rules.yaml` | **我的指令集**（直连 / 禁止 / 代理三类，126 条；classical 规则集，傻瓜式复制即用） |
| `backup/2026-12-24/` | 2026-12-24 从路由器扒下来的原始快照（已脱敏） |
| `scripts/` | 定时同步（扒上游）与规则减法 |

## 🥢 我的指令集 · 傻瓜式接入（最省事的用法）

**只要「哪些网址直连 / 禁止访问 / 走代理」这份清单的，复制下面这一段就行** —— 不用 Fork、不用下载。

文件：`openclash/my-rules.yaml`（mihomo 规则集，`behavior: classical`）
改动**自动同步**：文件在 `main` 分支，raw 地址永远返回最新版，OpenClash 按 `interval` 自动拉新版（想立刻生效就重载/重启 OpenClash）。

在 OpenClash 的「覆写设置 → 规则设置 → 自定义规则」（或你自己的覆写文件）里加上：

```yaml
rule-providers:
  ape-rules:
    type: http
    behavior: classical
    format: yaml
    url: "https://raw.githubusercontent.com/ApeElders/router-rules/main/openclash/my-rules.yaml"
    path: ./rule_provider/ape-rules.yaml
    interval: 86400

rules:
  - RULE-SET,ape-rules,🚀 节点选择
```

（把 `RULE-SET` 那行放在 `rules:` 的最前面，别放到 `MATCH` 后面；OpenClash 的「自定义规则」粘贴时注意缩进跟原来的 `rules:` 对齐。）

**这份指令集里有什么**（详见文件里的注释小节）：
1. **直连**：局域网 / 本机网段、`*.cn`、国内常用站（QQ、阿里、京东、百度、B 站、抖音…）
2. **禁止访问（拦截）**：广告关键词（adwords、appsflyer…）+ 常见广告/统计域名（doubleclick、googlesyndication、google-analytics…）
3. **走代理**：AI 服务（openai、claude、huggingface…）、谷歌/油管/社交、GitHub/维基/流媒体
4. **兜底**：`GEOIP,CN,DIRECT`

⚠️ 两件事要改：策略名用的是 OpenClash 默认组名（`🚀 节点选择` / `🛑 全球拦截`）——你的代理组不叫这个就替换成你自己的；
PT/BT 裸 IP 直连那条 AND 规则跟你家 NAS 的 IP 绑着，**没放进这个集合**（需要就去 `openclash/custom_rules_2.list` 照抄，把 `192.168.5.11` 改成你的 NAS IP）。

想要更狠的去广告，可再加同仓库的两份现成名单（`behavior: domain` + `format: mrs`）：
`rules/anti-ad.mrs`、`rules/hagezi-pro.mrs`（url 前缀同上）。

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

```
rule-providers.*.url = https://raw.githubusercontent.com/ApeElders/router-rules/main/rules/<文件名>
```

由路由器上的 `openclash_custom_overwrite.sh` 在每次生成配置时自动改写（不用手工改 yaml，订阅更新也冲不掉）。

回滚：`router-backup/2026-12-24/`（工作区本地） + 路由器 `/root/openclash-backup-20261224.tar.gz`。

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
