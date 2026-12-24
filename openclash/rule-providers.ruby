# ============================================================================
# ApeElders · 规则集定义（粘贴到 OpenClash 覆写脚本 / 覆写模块 [Overwrite] 段）
# 规则集来源：MetaCubeX/meta-rules-dat（mihomo 官方维护，mrs 二进制，体积小加载快）
# 策略组名：用的是 OpenClash 默认组名（🚀 节点选择 / 🌍 国外媒体 / 📲 电报信息 /
#          Ⓜ️ 微软服务 / 🍎 苹果服务 / 🎯 全球直连 / 🛑 全球拦截 / 🐟 漏网之鱼）
# 配套的 RULE-SET 引用：见 openclash/rules-snippet.list
# ============================================================================

# private：局域网/私有地址 → 直连
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'private'=>{'type'=>'http', 'behavior'=>'ipcidr', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/private.mrs', 'path'=>'./rule_provider/private.mrs', 'interval'=>86400}"

# ads：广告/追踪（MetaCubeX 汇总）→ 拦截
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'ads'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/category-ads-all.mrs', 'path'=>'./rule_provider/ads.mrs', 'interval'=>86400}"

# ads-strong：强广告拦截（hagezi-pro + anti-ad 合并，仓库自己维护，15 天没访问的自动删）
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'ads-strong'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'yaml', 'url'=>'https://raw.githubusercontent.com/ApeElders/router-rules/main/rules/ads-strong.yaml', 'path'=>'./rule_provider/ads-strong.yaml', 'interval'=>86400}"

# cn-domain：国内域名 → 直连
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'cn-domain'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/cn.mrs', 'path'=>'./rule_provider/cn-domain.mrs', 'interval'=>86400}"

# cn-ip：国内 IP → 直连
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'cn-ip'=>{'type'=>'http', 'behavior'=>'ipcidr', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/cn.mrs', 'path'=>'./rule_provider/cn-ip.mrs', 'interval'=>86400}"

# openai：OpenAI / ChatGPT → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'openai'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/openai.mrs', 'path'=>'./rule_provider/openai.mrs', 'interval'=>86400}"

# anthropic：Anthropic / Claude → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'anthropic'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/anthropic.mrs', 'path'=>'./rule_provider/anthropic.mrs', 'interval'=>86400}"

# ai-non-cn：国外 AI 服务（汇总）→ 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'ai-non-cn'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/category-ai-!cn.mrs', 'path'=>'./rule_provider/ai-non-cn.mrs', 'interval'=>86400}"

# google：谷歌域名 → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'google'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/google.mrs', 'path'=>'./rule_provider/google.mrs', 'interval'=>86400}"

# google-ip：谷歌 IP → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'google-ip'=>{'type'=>'http', 'behavior'=>'ipcidr', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/google.mrs', 'path'=>'./rule_provider/google-ip.mrs', 'interval'=>86400}"

# youtube：YouTube → 国外媒体
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'youtube'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/youtube.mrs', 'path'=>'./rule_provider/youtube.mrs', 'interval'=>86400}"

# netflix：Netflix → 国外媒体
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'netflix'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/netflix.mrs', 'path'=>'./rule_provider/netflix.mrs', 'interval'=>86400}"

# spotify：Spotify → 国外媒体
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'spotify'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/spotify.mrs', 'path'=>'./rule_provider/spotify.mrs', 'interval'=>86400}"

# telegram：Telegram 域名 → 电报信息
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'telegram'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/telegram.mrs', 'path'=>'./rule_provider/telegram.mrs', 'interval'=>86400}"

# telegram-ip：Telegram IP → 电报信息
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'telegram-ip'=>{'type'=>'http', 'behavior'=>'ipcidr', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/telegram.mrs', 'path'=>'./rule_provider/telegram-ip.mrs', 'interval'=>86400}"

# twitter：X / Twitter → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'twitter'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/twitter.mrs', 'path'=>'./rule_provider/twitter.mrs', 'interval'=>86400}"

# facebook：Facebook → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'facebook'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/facebook.mrs', 'path'=>'./rule_provider/facebook.mrs', 'interval'=>86400}"

# instagram：Instagram → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'instagram'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/instagram.mrs', 'path'=>'./rule_provider/instagram.mrs', 'interval'=>86400}"

# github：GitHub → 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'github'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/github.mrs', 'path'=>'./rule_provider/github.mrs', 'interval'=>86400}"

# microsoft：微软 → 微软服务
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'microsoft'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/microsoft.mrs', 'path'=>'./rule_provider/microsoft.mrs', 'interval'=>86400}"

# apple：苹果 → 苹果服务
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'apple'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/apple.mrs', 'path'=>'./rule_provider/apple.mrs', 'interval'=>86400}"

# geolocation-non-cn：国外常见域名（大集合）→ 节点选择
ruby_merge_hash "$CONFIG_FILE" "['rule-providers']" "'geolocation-non-cn'=>{'type'=>'http', 'behavior'=>'domain', 'format'=>'mrs', 'url'=>'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/geolocation-!cn.mrs', 'path'=>'./rule_provider/geolocation-non-cn.mrs', 'interval'=>86400}"
