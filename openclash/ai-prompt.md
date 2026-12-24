# 给 AI 的接入指令（复制下面整段发给你用的 AI）

> 把下面这段整段复制给你的 AI（能读写文件 / 能执行命令的那种：Claude Code、Codex、Cursor…）。
> 它会先看你机器上的 OpenClash 配置，再照着改、备份、验证。

```text
我在用 OpenClash（mihomo 内核）的路由器，想把下面这个仓库里的分流 + 去广告规则用上，请你帮我改好并生效。

仓库：https://github.com/ApeElders/router-rules
要用的文件：
- 规则集定义：openclash/rule-providers.ruby（每行一条 ruby_merge_hash，往运行配置的 rule-providers 里加集合）
- 规则引用：openclash/rules-snippet.list（每行一条 - RULE-SET,名字,策略组，顺序就是优先级）
- 数据版（可选，等价）：openclash/ape-rules.json

请按下面顺序做：

1. 先读我路由器上正在用的 OpenClash 配置（/etc/openclash/dog.yaml 或 /etc/openclash/config/*.yaml），
   把里面 proxy-groups 的 name 列出来。规则里用到的策略组名要和我的配置完全一致（含 emoji、空格）。
   模板里默认是：🚀 节点选择 / 🌍 国外媒体 / 📲 电报信息 / Ⓜ️ 微软服务 / 🍎 苹果服务 / 🎯 全球直连 / 🛑 全球拦截。
   我这边如果没有同名策略组，按语义换成我有的，并把所有出现处一起替换。
2. 备份原文件：/etc/openclash/custom/openclash_custom_overwrite.sh 和 /etc/openclash/custom/openclash_custom_rules.list。
3. 把 rule-providers.ruby 的内容（去掉注释行也行）追加到
   /etc/openclash/custom/openclash_custom_overwrite.sh 的 exit 0 之前；
   把 rules-snippet.list 的 - RULE-SET 行追加到 /etc/openclash/custom/openclash_custom_rules.list。
   （如果你的 OpenClash 用的是覆写模块，也可以把 ruby_merge_hash 行放进模块的 [Overwrite] 段）
4. 检查规则顺序：youtube / netflix / spotify 必须排在 google 前面（geosite/google 里也含 youtube 域名），
   否则 youtube 会落到 🚀 节点选择 而不是 🌍 国外媒体。
   另外 rules-snippet.list 里那条 AND 规则（SRC-IP-CIDR,192.168.5.11/32）是别人的 NAS IP，
   我没有 NAS 就直接删掉这条；有就改成我的 NAS IP。
5. 生效：运行 /etc/init.d/openclash restart。
   注意 OpenClash 的「quick start」：覆写脚本没变化时重启不会重跑覆写。
   刚改过 openclash_custom_overwrite.sh 会触发；如果没触发，就 touch 一下这个脚本再重启。
6. 验证并告诉我结果：
   - 配置能过：删掉 external-ui 字段后跑 /etc/openclash/core/clash_meta -t -d /etc/openclash -f <配置>
   - 打开 OpenClash 后，在面板/接口里看所有 rule-provider 都加载成功
   - 日志里能看到 RULE-SET 命中（例如 google → 🚀 节点选择）
   - curl 一下 www.google.com 和 www.baidu.com 都通
   任何一步失败就停手，把原文件还原并告诉我错在哪。

以后我要改规则的生效方式：
- 改「规则集定义」→ 改 openclash_custom_overwrite.sh 里对应的 ruby_merge_hash 那一行；
- 改「分流顺序 / 增删规则」→ 改 openclash_custom_rules.list 里对应的 - RULE-SET 行；
- 改完都要：重启 OpenClash（必要时候 touch 一下覆写脚本让它重跑）。
```
