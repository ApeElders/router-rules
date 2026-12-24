# >>>>>>>>>> ApeElders/router-rules >>>>>>>>>>
# 把 OpenClash 生成配置里的 rule-providers 全部指向自己的规则仓库
# repo: https://github.com/ApeElders/router-rules   （规则集文件在 rules/）
# 2026-12-24 加；每次 OpenClash 生成配置时自动生效（订阅更新也冲不掉）
ROUTER_RULES_BASE="https://raw.githubusercontent.com/ApeElders/router-rules/main/rules"
ruby -ryaml -rYAML -I "/usr/share/openclash" -E UTF-8 -e "
begin
  rrcfg = YAML.load_file('$CONFIG_FILE')
  if rrcfg.is_a?(Hash) && rrcfg['rule-providers'].is_a?(Hash)
    cnt = 0
    rrcfg['rule-providers'].each do |_rrname, rrp|
      next unless rrp.is_a?(Hash)
      next if rrp['type'].to_s != 'http'
      rrfn = File.basename(rrp['path'].to_s)
      next if rrfn.nil? || rrfn.empty? || rrfn == '.'
      rrp['url'] = '$ROUTER_RULES_BASE/' + rrfn
      cnt += 1
    end
    YAML.dump(rrcfg, '$CONFIG_FILE')
    YAML.LOG('router-rules: ' + cnt.to_s + ' rule-providers now point to own repo')
  end
rescue Exception => e
  YAML.LOG_ERROR('router-rules overwrite failed,【' + e.message + '】')
end
" >> $LOG_FILE 2>&1
# <<<<<<<<<< ApeElders/router-rules <<<<<<<<<<
