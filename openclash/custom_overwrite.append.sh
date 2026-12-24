# 把这一段追加进路由器的 /etc/openclash/custom/openclash_custom_overwrite.sh（在 exit 0 之前）
# 2026-12-24 v2：rule-providers=21 个 MetaCubeX mrs；rules=24 条；fake-ip-filter 指向 cn-domain；proxy-providers 走 DIRECT
# >>>>>>>>>> ApeElders/router-rules v2 (2026-12-24) >>>>>>>>>>
# 1) rule-providers：换成 21 个 MetaCubeX mrs 规则集（私有直连 / 广告拦截 / 国内直连 / AI·谷歌·油管·社交·GitHub 走节点）
# 2) rules：对应 RULE-SET 顺序 + GEOIP,CN + PT 直连 AND + MATCH
# 3) dns.fake-ip-filter：rule-set:oc-cn-domain -> rule-set:cn-domain
# 4) proxy-providers proxy=DIRECT（抓订阅不放节点出去）
ruby -ryaml -rYAML -I "/usr/share/openclash" -E UTF-8 -e "
begin
  cfg = YAML.load_file('$CONFIG_FILE')
  if cfg.is_a?(Hash)
    base = 'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo'
    provs = {
      'private' => ['ipcidr', 'geoip/private.mrs'],
      'ads' => ['domain', 'geosite/category-ads-all.mrs'],
      'cn-domain' => ['domain', 'geosite/cn.mrs'],
      'cn-ip' => ['ipcidr', 'geoip/cn.mrs'],
      'openai' => ['domain', 'geosite/openai.mrs'],
      'anthropic' => ['domain', 'geosite/anthropic.mrs'],
      'ai-non-cn' => ['domain', 'geosite/category-ai-!cn.mrs'],
      'google' => ['domain', 'geosite/google.mrs'],
      'google-ip' => ['ipcidr', 'geoip/google.mrs'],
      'youtube' => ['domain', 'geosite/youtube.mrs'],
      'netflix' => ['domain', 'geosite/netflix.mrs'],
      'spotify' => ['domain', 'geosite/spotify.mrs'],
      'telegram' => ['domain', 'geosite/telegram.mrs'],
      'telegram-ip' => ['ipcidr', 'geoip/telegram.mrs'],
      'twitter' => ['domain', 'geosite/twitter.mrs'],
      'facebook' => ['domain', 'geosite/facebook.mrs'],
      'instagram' => ['domain', 'geosite/instagram.mrs'],
      'github' => ['domain', 'geosite/github.mrs'],
      'microsoft' => ['domain', 'geosite/microsoft.mrs'],
      'apple' => ['domain', 'geosite/apple.mrs'],
      'geolocation-non-cn' => ['domain', 'geosite/geolocation-!cn.mrs'],
    }
    rp = {}
    provs.each { |n, v| rp[n] = { 'type' => 'http', 'behavior' => v[0], 'format' => 'mrs', 'url' => base + '/' + v[1], 'path' => './rule_provider/' + n + '.mrs', 'interval' => 86400 } }
    cfg['rule-providers'] = rp
    cfg['rules'] = [
      'RULE-SET,private,🎯 全球直连',
      'RULE-SET,ads,🛑 全球拦截',
      'RULE-SET,cn-domain,🎯 全球直连',
      'RULE-SET,openai,🚀 节点选择',
      'RULE-SET,anthropic,🚀 节点选择',
      'RULE-SET,ai-non-cn,🚀 节点选择',
      'RULE-SET,google,🚀 节点选择',
      'RULE-SET,google-ip,🚀 节点选择,no-resolve',
      'RULE-SET,youtube,🌍 国外媒体',
      'RULE-SET,netflix,🌍 国外媒体',
      'RULE-SET,spotify,🌍 国外媒体',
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
    YAML.LOG('router-rules v2: 21 mrs rule-providers + ' + cfg['rules'].length.to_s + ' rules applied')
  end
rescue Exception => e
  YAML.LOG_ERROR('router-rules v2 overwrite failed,【' + e.message + '】')
end
" >> $LOG_FILE 2>&1
# <<<<<<<<<< ApeElders/router-rules v2 <<<<<<<<<<
