# OpenClash 分流规则

> 本仓库内容均由 AI 生成并上传，注意甄别。

这是一套给 **OpenClash（mihomo 内核）** 用的分流 + 去广告规则。仓库里还备好了现成文件，复制粘贴，就能接到你自己的 OpenClash 上。

- 国内网站和 IP 走直连，常用国外网站走代理
- ChatGPT、Claude 等 AI 服务单独走代理
- 去广告：hagezi 和 anti-ad 合并成的强力名单；**我 15 天内没有访问过的会自动删掉**
- 规则由脚本定期从上游更新，路由器只从这个仓库拉取

> ⚠️ 这是维护者自己在用的配置，公开出来供参考，**不是一键脚本**。先看下面的「怎么用」，文末有**免责声明**——用出问题后果自负。

## 怎么用（三种方式选一种，别叠着用）

**前提**：路由器已经装好 OpenClash + mihomo 内核。
下面的策略组名用的是 OpenClash 默认组（`🚀 节点选择` / `🌍 国外媒体` / `📲 电报信息` / `Ⓜ️ 微软服务` / `🍎 苹果服务` / `🎯 全球直连` / `🛑 全球拦截`）。
你的组名不一样，就统一替换成你自己的（emoji 和空格都不能差）。

另外还需要一个自建策略组 **`🇭🇰 谷歌香港`**（`url-test`，`filter: (?i)hong kong|香港`，只要香港节点）——
`google` / `google-ip` / `youtube` 三条规则都走它，**谷歌系全部固定走香港 IP**。
定义见 `openclash/ape-rules.json` 的 `proxy-groups` 段（`use_from` = 抄哪个组的 provider 列表）。
不想自建组：把这三条规则改成走 `🚀 节点选择`，再在面板把节点选择固定成香港节点。

### 方式 A · 两段复制（最省事）

把 [openclash/rule-providers.ruby](openclash/rule-providers.ruby) 整段复制到「覆写脚本」里
（OpenClash 的覆写模块 `[Overwrite]` 段，或路由器的 `/etc/openclash/custom/openclash_custom_overwrite.sh`）；
再把 [openclash/rules-snippet.list](openclash/rules-snippet.list) 整段贴进「自定义规则」。
保存后重启 OpenClash 即可。

### 方式 B · 用整份配置

[openclash/ApeElders-config.yaml](openclash/ApeElders-config.yaml) 是一份可以直接跑的 mihomo 配置（含代理组、rule-providers、rules）。
把里面 `proxy-providers → Airport → url` 改成你的机场订阅地址，然后在 OpenClash「配置管理」里上传，或者直接当订阅地址填。

### 方式 C · 覆写模块（自动同步）

在 OpenClash「运行状态 → 覆写模块 → + 添加新模块 → 订阅链接」里填：
`https://raw.githubusercontent.com/ApeElders/router-rules/main/openclash/overwrite-module.conf`
再把模块变量 `EN_KEY1` 填成你自己的机场订阅地址。模块每天 05:00 自动拉最新模板、写入订阅地址，并切换配置。

### 让 AI 帮你装

不想自己动手：把 [openclash/ai-prompt.md](openclash/ai-prompt.md) 整份复制给你的 AI
（Claude Code、Codex、Cursor 这类能读写你电脑文件、能执行命令的）。它读完后会自己动手改。

## 怎么改规则、怎么生效

> 所有新增 / 更新 / 删减都会记进仓库的 **`CHANGELOG.md`（时间线）**；手动改完也在这里补一行。

- 想让路由器跟着你的改动走：改 **`openclash/ape-rules.json`**（rule-provider 定义 + rules 顺序）。
  仓库里的覆写脚本每次生成配置时都会来拉这个文件——**改完提交，重启 OpenClash 就生效**。
- 用方式 A 的：直接改 `rule-providers.ruby` / `rules-snippet.list` 里对应的那一行。
- ⚠️ **顺序就是优先级**：`youtube` 要排在 `google` 前面（`geosite/google` 里也包含 youtube 的域名）。
  2026-12-27 起 `youtube` / `google` / `google-ip` 三条都指向 `🇭🇰 谷歌香港`，谷歌系全部走香港 IP。
- ⚠️ 改完要**重启 OpenClash**（`/etc/init.d/openclash restart`）。
  OpenClash 有「quick start」机制：覆写脚本没变化时，重启**不会**重跑覆写。
  想让它重新拉 `ape-rules.json`：先 touch 一下覆写脚本（或重新生成一次配置），再重启。
- 验证：`/providers/rules` 里能看到全部规则集；日志里能看到 `RULE-SET` 命中；再 curl 一下 google 和 baidu。

## 广告拦截的 15 天规则

`rules/ads-strong.yaml` 是 hagezi-pro 和 anti-ad 合并的名单。每周日 04:50 从上游拉一次更新；
同时对着路由器的连接记录看：**我 15 天内没有访问过的域名就删掉**
（连接历史不满 15 天时先不做减法，保留完整清单）。
只对广告 / 追踪名单做减法，代理、直连、地区类规则不动。

## 文件清单

| 路径 | 是什么 |
|---|---|
| `openclash/rule-providers.ruby` | 规则集定义（`ruby_merge_hash`，一行一条）→ 贴覆写脚本 |
| `openclash/rules-snippet.list` | 规则引用（`- RULE-SET,名字,策略组`，顺序即优先级）→ 贴自定义规则 |
| `openclash/ape-rules.json` / `.yaml` | 上面两段的**数据版**：rule-provider 定义 + rules 顺序 |
| `openclash/ApeElders-config.yaml` | 完整 mihomo 配置模板（订阅地址要自己填） |
| `openclash/overwrite-module.conf` | OpenClash 覆写模块（用 `EN_KEY1` 注入订阅地址） |
| `openclash/ai-prompt.md` | 丢给 AI 的接入指令 |
| `rules/` | 规则集文件：`ads-strong.yaml`（hagezi-pro + anti-ad 合并，15 天减法）和上游同步下来的其它规则集 |
| `manifest.json` | 每个规则文件的来源与用途 |
| `CHANGELOG.md` | 时间线：所有更新 / 操作 / 删减都按时间记在这里 |
| `scripts/` | 同步上游 / 规则减法 / 连接采集 脚本 |
| `openclash/custom_rules_2.list` | PT/BT 裸 IP 直连的 AND 规则样例（改你自己的 NAS IP） |

## 免责声明

- 本仓库按「现状」提供，**不附带任何明示或暗示的担保**，不保证正确、完整、及时，也不保证适用于任何特定用途。
- **风险自负**：请先备份路由器上的原配置和订阅。使用本仓库的任何文件、规则或脚本，都可能导致断网、分流异常、代理失效、误拦截等问题，**由此产生的一切后果由使用者自行承担，维护者不承担任何责任**。
- 本仓库不提供网络服务，也不分发任何代理节点、订阅或机场信息。
- 代理和分流请遵守你所在地区的法律法规，以及运营商、机场、PT 站点的条款，**合规责任由使用者自行确认**。
- `rules/` 下的规则集来自 MetaCubeX、hagezi、anti-ad 等公开上游项目，版权和许可归原作者；本仓库只做镜像、合并和裁剪。
- 本仓库与 OpenClash、mihomo、iStoreOS 及各上游项目**没有隶属或合作关系**，相关名称和商标归各自所有者。
- 继续使用本仓库内容，即视为你已阅读并接受以上全部条款。
