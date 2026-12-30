#!/bin/sh
# Copyright (C) 2026 syksu
# ShellCrash maintenance API — non-interactive, JSON output.
# usage: api.sh <command> [args...]
#
# Commands:
#   status                         运行状态/版本/端口 JSON
#   version                        版本 + 内核 JSON
#   start | stop | restart         服务控制
#   config get <key>               读配置项
#   config set <key> <value>       写配置项
#   config list                    全部配置项 JSON
#   proxies                        内核 clash API 的 /proxies 原始 JSON
#   select <group> <node>          切换策略组节点
#   test [url]                     经混合端口做一次连通性测试
#   log [n]                        最近 n 行 ShellCrash.log
#   task <func> [args...]          调用 task/task.sh 的函数（如 update_core/update_mmdb）
#   update check                   检查管理脚本是否有新版本
#   update scripts                 在线更新管理脚本（写回本目录）
#   help                           帮助

[ -z "$CRASHDIR" ] && CRASHDIR=$(cd "$(dirname "$0")" && pwd)
CFG_PATH="$CRASHDIR"/configs/ShellCrash.cfg
. "$CRASHDIR"/libs/get_config.sh
. "$CRASHDIR"/libs/set_config.sh
. "$CRASHDIR"/libs/check_cmd.sh
. "$CRASHDIR"/libs/urlencode.sh

json_esc() {
    printf '%s' "$1" | tr '\n\r\t' '   ' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'
}
jstr() { printf '"%s"' "$(json_esc "$1")"; }
fail() { printf '{"ok":false,"error":%s}\n' "$(jstr "$1")"; exit 1; }
need() { [ -n "$1" ] || fail "missing argument: $2"; }

cmd_status() {
    pid=$(pidof CrashCore | awk '{print $1}')
    rss=0
    [ -n "$pid" ] && rss=$(awk '/^VmRSS:/{print $2}' /proc/$pid/status 2>/dev/null)
    started=$(cat "$TMPDIR"/crash_start_time 2>/dev/null)
    up=0
    [ -n "$started" ] && up=$(( $(date +%s) - started ))
    [ -n "$pid" ] && running=true || running=false
    printf '{"ok":true,"version":%s,"running":%s,"pid":%s,"rss_kb":%s,"uptime_sec":%s,"core":%s,"core_v":%s,"redir_mod":%s,"dns_mod":%s,"firewall_area":%s,"start_old":%s,"ports":{"mix":%s,"redir":%s,"tproxy":%s,"dns":%s,"api":%s},"update_url":%s}\n' \
        "$(jstr "$(cat "$CRASHDIR"/version 2>/dev/null)")" "$running" \
        "${pid:-null}" "${rss:-0}" "$up" \
        "$(jstr "$crashcore")" "$(jstr "$core_v")" "$(jstr "$redir_mod")" "$(jstr "$dns_mod")" \
        "$(jstr "$firewall_area")" "$(jstr "$start_old")" \
        "$(jstr "$mix_port")" "$(jstr "$redir_port")" "$(jstr "$tproxy_port")" \
        "$(jstr "$dns_port")" "$(jstr "$db_port")" "$(jstr "$update_url")"
}

cmd_config_get() {
    key=$1; need "$key" key
    val=$(grep -m1 "^$key=" "$CFG_PATH" 2>/dev/null | sed "s/^$key=//")
    printf '{"ok":true,"key":%s,"value":%s}\n' "$(jstr "$key")" "$(jstr "$val")"
}

cmd_config_set() {
    key=$1; val=$2
    need "$key" key
    setconfig "$key" "$val"
    printf '{"ok":true,"key":%s,"value":%s}\n' "$(jstr "$key")" "$(jstr "$val")"
}

cmd_config_list() {
    printf '{"ok":true,"config":{'
    first=1
    while IFS= read -r line; do
        case "$line" in ''|'#'*) continue ;; esac
        case "$line" in *=*) ;; *) continue ;; esac
        k=${line%%=*}; v=${line#*=}
        [ "$first" = 1 ] || printf ','
        first=0
        printf '%s:%s' "$(jstr "$k")" "$(jstr "$v")"
    done < "$CFG_PATH"
    printf '}}\n'
}

cmd_proxies() {
    command -v curl >/dev/null 2>&1 || fail "curl not found"
    out=$(curl -s -m 10 "http://127.0.0.1:$db_port/proxies" 2>/dev/null)
    [ -n "$out" ] || fail "clash api not reachable on 127.0.0.1:$db_port"
    printf '%s\n' "$out"
}

cmd_select() {
    group=$1; node=$2
    need "$group" group; need "$node" node
    g=$(urlencode "$group")
    body="{\"name\":$(jstr "$node")}"
    code=$(curl -s -m 10 -o /dev/null -w '%{http_code}' -X PUT \
        "http://127.0.0.1:$db_port/proxies/$g" \
        -H 'Content-Type: application/json' -d "$body" 2>/dev/null)
    [ "$code" = 204 ] || [ "$code" = 200 ] || fail "select failed (http $code)"
    printf '{"ok":true,"group":%s,"node":%s,"http_code":%s}\n' "$(jstr "$group")" "$(jstr "$node")" "$code"
}

cmd_test() {
    url=${1:-https://www.google.com/generate_204}
    command -v curl >/dev/null 2>&1 || fail "curl not found"
    out=$(curl -s -m 10 -x "http://127.0.0.1:$mix_port" -o /dev/null -w '%{http_code} %{time_total}' "$url" 2>/dev/null)
    code=${out%% *}
    t=${out#* }
    case "$code" in
        2??|3??) ok=true ;;
        *) ok=false ;;
    esac
    printf '{"ok":%s,"url":%s,"http_code":%s,"time_sec":%s}\n' "$ok" "$(jstr "$url")" "$(jstr "$code")" "$(jstr "$t")"
}

cmd_log() {
    n=${1:-40}
    file="$TMPDIR"/ShellCrash.log
    [ -f "$file" ] || fail "log not found"
    printf '{"ok":true,"lines":['
    tail -n "$n" "$file" | awk '{
        gsub(/\\/,"\\\\"); gsub(/"/,"\\\""); gsub(/\t/," ");
        printf "%s\"%s\"", (NR>1?" ,":""), $0
    }'
    printf ']}\n'
}

cmd_task() {
    name=$1
    need "$name" function
    shift
    [ -f "$CRASHDIR"/task/task.sh ] || fail "task.sh not found"
    out=$("$CRASHDIR"/task/task.sh "$name" "$@" 2>&1)
    rc=$?
    printf '{"ok":%s,"exit":%s,"output":%s}\n' "$([ "$rc" = 0 ] && echo true || echo false)" "$rc" "$(jstr "$out")"
}

# ---- 在线更新管理脚本 ----
update_check() {
    . "$CRASHDIR"/libs/web_get_bin.sh
    get_bin "$TMPDIR"/api_version_new version echooff || fail "check update failed (download version)"
    new=$(cat "$TMPDIR"/api_version_new 2>/dev/null)
    rm -f "$TMPDIR"/api_version_new
    cur=$(cat "$CRASHDIR"/version 2>/dev/null)
    [ -n "$new" ] || fail "empty version file"
    [ "$new" != "$cur" ] && avail=true || avail=false
    printf '{"ok":true,"current":%s,"latest":%s,"update_available":%s}\n' "$(jstr "$cur")" "$(jstr "$new")" "$avail"
}

update_scripts() {
    . "$CRASHDIR"/libs/web_get_bin.sh
    cur=$(cat "$CRASHDIR"/version 2>/dev/null)
    get_bin "$TMPDIR"/api_version_new version echooff || fail "download version failed"
    new=$(cat "$TMPDIR"/api_version_new 2>/dev/null)
    rm -f "$TMPDIR"/api_version_new
    [ -n "$new" ] || fail "empty version file"
    if [ "$new" = "$cur" ]; then
        printf '{"ok":true,"updated":false,"version":%s}\n' "$(jstr "$cur")"
        return 0
    fi
    get_bin "$TMPDIR"/api_ShellCrash.tar.gz ShellCrash.tar.gz echooff || fail "download script tar failed"
    tar -zxf "$TMPDIR"/api_ShellCrash.tar.gz -C "$CRASHDIR" 2>/dev/null || fail "extract failed"
    rm -f "$TMPDIR"/api_ShellCrash.tar.gz
    my_alias="$my_alias" CRASHDIR="$CRASHDIR" /bin/sh "$CRASHDIR"/init.sh >/dev/null 2>&1
    rc=$?
    now=$(cat "$CRASHDIR"/version 2>/dev/null)
    printf '{"ok":true,"updated":true,"from":%s,"to":%s,"init_rc":%s}\n' "$(jstr "$cur")" "$(jstr "$now")" "$rc"
}

usage() {
    cat <<'EOF'
ShellCrash maintenance API (JSON)
  api.sh status
  api.sh version
  api.sh start|stop|restart
  api.sh config get <key>
  api.sh config set <key> <value>
  api.sh config list
  api.sh proxies
  api.sh select <group> <node>
  api.sh test [url]
  api.sh log [n]
  api.sh task <func> [args...]
  api.sh update check
  api.sh update scripts
EOF
}

case "$1" in
    status) cmd_status ;;
    version) printf '{"ok":true,"version":%s,"core":%s,"core_v":%s}\n' "$(jstr "$(cat "$CRASHDIR"/version 2>/dev/null)")" "$(jstr "$crashcore")" "$(jstr "$core_v")" ;;
    start) "$CRASHDIR"/start.sh start >/dev/null 2>&1; printf '{"ok":true,"action":"start"}\n' ;;
    stop) "$CRASHDIR"/start.sh stop >/dev/null 2>&1; printf '{"ok":true,"action":"stop"}\n' ;;
    restart) "$CRASHDIR"/start.sh restart >/dev/null 2>&1; printf '{"ok":true,"action":"restart"}\n' ;;
    config)
        case "$2" in
            get) cmd_config_get "$3" ;;
            set) cmd_config_set "$3" "$4" ;;
            list) cmd_config_list ;;
            *) fail "usage: config get|set|list" ;;
        esac
        ;;
    proxies) cmd_proxies ;;
    select) cmd_select "$2" "$3" ;;
    test) cmd_test "$2" ;;
    log) cmd_log "$2" ;;
    task) shift; cmd_task "$@" ;;
    update)
        case "$2" in
            check) update_check ;;
            scripts) update_scripts ;;
            *) fail "usage: update check|scripts" ;;
        esac
        ;;
    help|""|-h|--help) usage ;;
    *) fail "unknown command: $1 (try: api.sh help)" ;;
esac
