# 把这一段追加进路由器的 /etc/openclash/custom/openclash_custom_overwrite.sh（在 exit 0 之前）
# 2026-12-24 v2.2：每次生成配置时拉仓库 openclash/ape-rules.json（raw→jsdelivr 兜底，失败用内嵌兜底）
# 2026-12-27 v2.3：多读 ape-rules.json 的 proxy-groups（🇭🇰 谷歌香港 组）插到 proxy-groups 最前面
#   rule-providers：20 个 MetaCubeX mrs + ads-strong（仓库 yaml，hagezi-pro + anti-ad）
#   rules：ape-rules.json 的 rules + PT 直连 AND + MATCH；fake-ip-filter 指 cn-domain；proxy-providers DIRECT
# >>>>>>>>>> ApeElders/router-rules v2.3 (2026-12-27) >>>>>>>>>>
# 数据源：仓库 openclash/ape-rules.json（改仓库里的规则 → 路由器下次生成配置时自动跟着变）
#   1) rule-providers：20 个 MetaCubeX mrs + ads-strong（仓库自建 yaml，hagezi-pro + anti-ad，15 天没访问自动删）
#   2) rules：ape-rules.json 的 rules（22 条）+ PT 直连 AND + MATCH
#   3) dns.fake-ip-filter：rule-set:oc-cn-domain -> rule-set:cn-domain
#   4) proxy-providers proxy=DIRECT（抓订阅不放节点出去）
#   5) proxy-groups：ape-rules.json 的 proxy-groups（🇭🇰 谷歌香港 url-test 组，use_from 抄 provider）插到最前面
#   下载失败时用脚本里内嵌的同一份清单兜底，不会把路由器搞挂
APE_RULES_URL="https://raw.githubusercontent.com/ApeElders/router-rules/main/openclash/ape-rules.json"
APE_RULES_LOCAL="/tmp/ape-rules.json"
curl -fsSL --max-time 15 "$APE_RULES_URL" -o "$APE_RULES_LOCAL" 2>/dev/null || curl -fsSL --max-time 15 "https://cdn.jsdelivr.net/gh/ApeElders/router-rules@main/openclash/ape-rules.json" -o "$APE_RULES_LOCAL" 2>/dev/null || true

ruby -ryaml -rYAML -I "/usr/share/openclash" -E UTF-8 -e "
begin
  cfg = YAML.load_file('$CONFIG_FILE')
  if cfg.is_a?(Hash)
    base = 'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo'
    provs = {
      'private' => {'behavior' => 'ipcidr', 'format' => 'mrs', 'file' => 'geoip/private.mrs'},
      'ads' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/category-ads-all.mrs'},
      'cn-domain' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/cn.mrs'},
      'cn-ip' => {'behavior' => 'ipcidr', 'format' => 'mrs', 'file' => 'geoip/cn.mrs'},
      'openai' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/openai.mrs'},
      'anthropic' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/anthropic.mrs'},
      'ai-non-cn' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/category-ai-!cn.mrs'},
      'google' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/google.mrs'},
      'google-ip' => {'behavior' => 'ipcidr', 'format' => 'mrs', 'file' => 'geoip/google.mrs'},
      'youtube' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/youtube.mrs'},
      'netflix' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/netflix.mrs'},
      'spotify' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/spotify.mrs'},
      'telegram' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/telegram.mrs'},
      'telegram-ip' => {'behavior' => 'ipcidr', 'format' => 'mrs', 'file' => 'geoip/telegram.mrs'},
      'twitter' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/twitter.mrs'},
      'facebook' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/facebook.mrs'},
      'instagram' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/instagram.mrs'},
      'github' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/github.mrs'},
      'microsoft' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/microsoft.mrs'},
      'apple' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/apple.mrs'},
      'geolocation-non-cn' => {'behavior' => 'domain', 'format' => 'mrs', 'file' => 'geosite/geolocation-!cn.mrs'},
      'ads-strong' => {'behavior' => 'domain', 'format' => 'yaml', 'url' => 'https://raw.githubusercontent.com/ApeElders/router-rules/main/rules/ads-strong.yaml'},
    }
    rules = [
      'RULE-SET,private,🎯 全球直连',
      'RULE-SET,ads,🛑 全球拦截',
      'RULE-SET,ads-strong,🛑 全球拦截',
      'RULE-SET,cn-domain,🎯 全球直连',
      'RULE-SET,openai,🚀 节点选择',
      'RULE-SET,anthropic,🚀 节点选择',
      'RULE-SET,ai-non-cn,🚀 节点选择',
      'RULE-SET,youtube,🌍 国外媒体',
      'RULE-SET,netflix,🌍 国外媒体',
      'RULE-SET,spotify,🌍 国外媒体',
      'RULE-SET,google,🚀 节点选择',
      'RULE-SET,google-ip,🚀 节点选择,no-resolve',
      'RULE-SET,telegram,📲 电报信息',
      'RULE-SET,telegram-ip,📲 电报信息,no-resolve',
      'RULE-SET,twitter,🚀 节点选择',
      'RULE-SET,facebook,🚀 节点选择',
      'RULE-SET,instagram,🚀 节点选择',
      'RULE-SET,github,🚀 节点选择',
      'RULE-SET,microsoft,Ⓜ️ 微软服务',
      'RULE-SET,apple,🍎 苹果服务',
      'RULE-SET,geolocation-non-cn,🚀 节点选择',
      'RULE-SET,cn-ip,🎯 全球直连,no-resolve',
      'GEOIP,CN,🎯 全球直连',
    ]
    src = 'inline'
    begin
      j = YAML.load_file('$APE_RULES_LOCAL')
      if j.is_a?(Hash) && j['rule-providers'].is_a?(Hash) && j['rules'].is_a?(Array) && !j['rules'].empty?
        pv = {}
        j['rule-providers'].each do |n, v|
          next unless v.is_a?(Hash) && v['behavior']
          if v['url'].is_a?(String) && !v['url'].empty?
            pv[n] = { 'behavior' => v['behavior'], 'format' => (v['format'].is_a?(String) && !v['format'].empty? ? v['format'] : 'yaml'), 'url' => v['url'] }
          elsif v['file'].is_a?(String)
            pv[n] = { 'behavior' => v['behavior'], 'format' => 'mrs', 'url' => base + '/' + v['file'] }
          end
        end
        if !pv.empty?
          provs = pv
          base = j['provider_base'] if j['provider_base'].is_a?(String) && !j['provider_base'].empty?
          rules = j['rules']
          src = 'repo'
        end
      end
    rescue Exception => e
      src = 'inline(fallback)'
    end
    rp = {}
    provs.each do |n, v|
      if v.is_a?(Hash)
        beh = v['behavior']
        fmt = v['format'] || 'mrs'
        url = v['url'] || (base + '/' + v['file'])
      else
        beh = v[0]
        fmt = 'mrs'
        url = base + '/' + v[1]
      end
      ext = (fmt == 'yaml' ? 'yaml' : fmt)
      rp[n] = { 'type' => 'http', 'behavior' => beh, 'format' => fmt, 'url' => url, 'path' => './rule_provider/' + n + '.' + ext, 'interval' => 86400 }
    end
    if cfg['proxy-groups'].is_a?(Array) && j.is_a?(Hash) && j['proxy-groups'].is_a?(Array)
      j['proxy-groups'].each do |pgx|
        next unless pgx.is_a?(Hash) && pgx['name']
        gd = pgx.dup
        sf = gd.delete('use_from')
        if gd['use'].nil? && sf.is_a?(String)
          bg = cfg['proxy-groups'].find { |x| x.is_a?(Hash) && x['name'] == sf }
          gd['use'] = bg['use'] if bg && bg['use'].is_a?(Array)
        end
        cfg['proxy-groups'].reject! { |x| x.is_a?(Hash) && x['name'] == gd['name'] }
        cfg['proxy-groups'].unshift(gd)
      end
    end
    cfg['rule-providers'] = rp
    cfg['rules'] = rules + [
      'AND,((SRC-IP-CIDR,192.168.5.11/32),(NOT,((DST-PORT,80))),(NOT,((DST-PORT,443))),(NOT,((DST-PORT,8080))),(NOT,((DST-PORT,8443)))),DIRECT',
      'MATCH,🐟 漏网之鱼',
    ]
    if cfg['dns'].is_a?(Hash) && cfg['dns']['fake-ip-filter'].is_a?(Array)
      cfg['dns']['fake-ip-filter'] = cfg['dns']['fake-ip-filter'].map { |x| x == 'rule-set:oc-cn-domain' ? 'rule-set:cn-domain' : x }
    end
    if cfg['proxy-providers'].is_a?(Hash)
      cfg['proxy-providers'].each { |_k, v| v['proxy'] = 'DIRECT' if v.is_a?(Hash) }
    end
    YAML.dump(cfg, '$CONFIG_FILE')
    YAML.LOG('router-rules v2 [' + src + ']: ' + rp.length.to_s + ' providers, ' + cfg['rules'].length.to_s + ' rules')
  end
rescue Exception => e
  YAML.LOG_ERROR('router-rules v2 overwrite failed,【' + e.message + '】')
end
" >> $LOG_FILE 2>&1
# <<<<<<<<<< ApeElders/router-rules v2.3 <<<<<<<<<<

exit 0
