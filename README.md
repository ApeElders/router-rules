# ApeElders · OpenClash 分流规则

一套给 **OpenClash（mihomo 内核）** 用的分流 + 去广告规则，外加把它们接进 OpenClash 的现成文件。

- 国内外分流：国内域名 / IP 直连，国外常用域名走节点（MetaCubeX 官方 mrs 规则集）
- AI 服务（OpenAI / Claude 等）单独走节点
- 去广告：`hagezi-pro` + `anti-ad` 合并的强拦截名单（29 万条），**15 天内没人访问过的条目自动删掉**
- 规则源在线更新：`rules/` 由脚本定期同步上游，路由器只从本仓库拉，不依赖别人的仓库地址

> ⚠️ 个人配置公开存档，不是一键脚本。请先读「怎么用」和文末**免责声明**，用出问题**后果自负**。

## 怎么用（三选一，不要叠加）

**前提**：路由器已装好 OpenClash + mihomo 内核；策略组名用的是 OpenClash 默认组
（`🚀 节点选择` / `🌍 国外媒体` / `📲 电报信息` / `Ⓜ️ 微软服务` / `🍎 苹果服务` / `🎯 全球直连` / `🛑 全球拦截`）。
你的不一样就整体替换成你自己的组名（一个 emoji、一个空格都不能差）。

### 方式 A · 两段复制（最省事）

把 **[`openclash/rule-providers.ruby`](openclash/rule-providers.ruby)** 整段粘到「覆写脚本」
（OpenClash → 覆写模块 → `[Overwrite]` 段，或 `/etc/openclash/custom/openclash_custom_overwrite.sh`），
把 **[`openclash/rules-snippet.list`](openclash/rules-snippet.list)** 整段粘到「自定义规则」。
保存后重启 OpenClash。

### 方式 B · 用整份配置

[`openclash/ApeElders-config.yaml`](openclash/ApeElders-config.yaml) 是一份能直接跑的 mihomo 配置
（含代理组、rule-providers、rules）。把里面 `proxy-providers → Airport → url` 换成你的机场订阅地址，
然后在 OpenClash「配置管理」上传 / 当订阅地址填。

### 方式 C · 覆写模块（自动同步）

在 OpenClash「运行状态 → 覆写模块 → + 添加新模块 → 订阅链接」填：
`https://raw.githubusercontent.com/ApeElders/router-rules/main/openclash/overwrite-module.conf`，
模块变量 `EN_KEY1` 填你的机场订阅地址。模块每天 05:00 自动拉最新模板、写入订阅地址并切换配置。

### 让 AI 帮你装

不想自己动手：把 **[`openclash/ai-prompt.md`](openclash/ai-prompt.md)** 整份复制给你的 AI
（Claude Code / Codex / Cursor 这类能操作你机器/文件的），它会自己读完再改。


## 我的工作提示词（AI 用）

[`prompts/README.md`](prompts/README.md) · [`prompts/工作提示词.md`](prompts/工作提示词.md)

一份宠物品牌驻地业务的工作提示词（拜访纪要、每日提醒、周报、月度、复购补登记、片区诊断、口径速查…），
`README.md` 里有一段可以直接丢给别的 AI 的「一步到位」命令。


## 怎么改规则、怎么生效

- 想让路由器跟着你的改动走：改 **`openclash/ape-rules.json`**（`rule-providers` 定义 + `rules` 顺序）。
  仓库里的覆写脚本每次生成配置时都来拉这个文件 —— **改完提交，重启 OpenClash 生效**。
- 用方式 A 的：直接改 `rule-providers.ruby` / `rules-snippet.list` 里对应那一行。
- ⚠️ **顺序＝优先级**：`youtube` / `netflix` / `spotify` 必须排在 `google` 前面
  （`geosite/google` 里也含 youtube 域名），否则 youtube 会走 `🚀 节点选择` 而不是 `🌍 国外媒体`。
- ⚠️ 改完要**重启 OpenClash**（`/etc/init.d/openclash restart`）。
  OpenClash 有「quick start」：自定义覆写脚本没变化时，重启**不会**重跑覆写；
  想让它重新拉 `ape-rules.json`：touch 一下覆写脚本或重新生成配置再重启。
- 验证：`/providers/rules` 里能数出全部规则集；日志里能看到 `RULE-SET` 命中；curl 一下 google / baidu。

## 广告拦截的 15 天规则

`rules/ads-strong.yaml` = hagezi-pro + anti-ad 合并。每周日 04:50 拉一次上游；
同时从路由器连接记录里看：**15 天内没出现过的域名就删掉**（连接历史不满 15 天时不做减法，先保留完整清单）。
只对广告 / 追踪名单做减法，代理 / 直连 / 地区类规则不动。

## 文件清单

| 路径 | 是什么 |
|---|---|
| `openclash/rule-providers.ruby` | 规则集定义（`ruby_merge_hash` 一行一条）→ 贴覆写脚本 |
| `openclash/rules-snippet.list` | 规则引用（`- RULE-SET,名字,策略组`，顺序即优先级）→ 贴自定义规则 |
| `openclash/ape-rules.json` / `.yaml` | 上面两段的**数据版**：rule-provider 定义 + rules 顺序 |
| `openclash/ApeElders-config.yaml` | 完整 mihomo 配置模板（订阅地址要填） |
| `openclash/overwrite-module.conf` | OpenClash 覆写模块（`EN_KEY1` 注入订阅地址） |
| `openclash/ai-prompt.md` | 丢给 AI 的接入指令 |
| `prompts/` | 工作提示词（[README](prompts/README.md) + [工作提示词.md](prompts/工作提示词.md)） |
| `rules/` | 规则集文件：`ads-strong.yaml`（hagezi-pro+anti-ad 合并，15 天减法）+ 上游同步下来的其它规则集 |
| `manifest.json` | 每个规则文件的来源与用途 |
| `scripts/` | 同步上游 / 规则减法 / 连接采集 脚本 |
| `openclash/custom_rules_2.list` | PT/BT 裸 IP 直连的 AND 规则样例（改你自己的 NAS IP） |

## 免责声明

- 本仓库按「现状」提供，**不附带任何明示或暗示的担保**，不保证正确性、完整性、时效性或适用于任何特定用途。
- **风险自负**：请先备份路由器上的原配置与订阅。使用本仓库任何文件、规则或脚本，可能导致断网、分流异常、代理失效、误拦截等情况，**由此产生的一切后果由使用者自行承担，维护者不承担任何责任**。
- 本仓库不提供网络服务，也不分发任何代理节点、订阅或机场信息。
- 代理、分流与代理服务须遵守你所在地区的法律法规及运营商、机场、PT 站点条款，**合规责任由使用者自行确认**。
- `rules/` 下规则集来自 MetaCubeX、hagezi、anti-ad 等公开上游项目，版权与许可归原作者；本仓库仅做镜像、合并与裁剪。
- 本仓库与 OpenClash、mihomo、iStoreOS 及各上游项目**没有隶属或合作关系**，名称与商标归各自所有者。
- 继续使用本仓库内容，即视为你已阅读并接受以上全部条款。
