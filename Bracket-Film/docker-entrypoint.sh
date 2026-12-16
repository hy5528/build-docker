#!/bin/sh
#
# EcoHub All-in-One 容器入口脚本（替代 supervisord）
#
# 在同一容器内同时托管两个进程：
#   1) Go 后端       : $SERVER_BIN（默认 /app/server/main），监听 $SERVER_PORT
#   2) Next.js 前端  : node server.js（默认 /app/web），监听 $WEB_PORT
#
# 与原 supervisord.conf 的行为对照：
#   nodaemon + 日志到 /dev/stdout|/dev/stderr -> 两个进程直接继承本脚本的 stdout/stderr
#   autostart=true                            -> 脚本拉起后立即启动两个进程
#   autorestart=true                          -> 由 RESTART_POLICY=restart 等价实现（默认 fail-fast）
#   stopsignal=TERM / stopwaitsecs=3          -> 收到 TERM 先给子进程 TERM，等待 GRACE_SECONDS 秒后 KILL
#
# RESTART_POLICY=fail-fast（默认）：任一进程退出就停掉另一个并退出容器，
#   由容器的重启策略（docker run --restart / compose restart: unless-stopped）负责恢复；
# RESTART_POLICY=restart：等价于 supervisord 的 autorestart=true，就地重启退出的那一个进程。
#
set -u

SERVER_BIN="${SERVER_BIN:-/app/server/main}"
SERVER_DIR="${SERVER_DIR:-/app/server}"
WEB_DIR="${WEB_DIR:-/app/web}"
SERVER_PORT="${SERVER_PORT:-8080}"
WEB_PORT="${WEB_PORT:-3000}"
RESTART_POLICY="${RESTART_POLICY:-fail-fast}"
GRACE_SECONDS="${GRACE_SECONDS:-3}"

SERVER_PID=""
WEB_PID=""
STOPPING=0

log() { printf '[entrypoint] %s\n' "$*" >&2; }

is_alive() {
  _pid="$1"
  [ -n "$_pid" ] || return 1
  kill -0 "$_pid" 2>/dev/null
}

stop_pid() {
  _pid="$1"
  _sig="${2:-TERM}"
  is_alive "$_pid" || return 0
  kill "-$_sig" "$_pid" 2>/dev/null || true
}

start_server() {
  log "start go server: $SERVER_BIN (cwd=$SERVER_DIR, port=$SERVER_PORT)"
  (
    cd "$SERVER_DIR" || exit 1
    # 把脚本计算的端口显式传给后端，保证未在外部设置 ENV 时端口仍然一致
    SERVER_PORT="$SERVER_PORT"
    export SERVER_PORT
    exec "$SERVER_BIN"
  ) &
  SERVER_PID=$!
  log "go server pid=$SERVER_PID"
}

start_web() {
  log "start next.js web: node server.js (cwd=$WEB_DIR, port=$WEB_PORT)"
  (
    cd "$WEB_DIR" || exit 1
    # PORT 必须显式指定：镜像级 ENV PORT 是后端端口(8080)，直接继承会和 Go 服务撞端口。
    # HOSTNAME 也必须显式指定：Docker 运行时会注入 HOSTNAME=容器ID，
    # 而 Next.js standalone 会拿它当监听地址，不覆盖就会导致外部访问不到。
    PORT="$WEB_PORT"
    HOSTNAME="0.0.0.0"
    export PORT HOSTNAME
    exec node server.js
  ) &
  WEB_PID=$!
  log "web pid=$WEB_PID"
}

shutdown() {
  _code="${1:-0}"
  [ "$STOPPING" -eq 1 ] && return 0
  STOPPING=1

  log "shutting down (exit code=$_code): sending TERM to children"
  stop_pid "$WEB_PID" TERM
  stop_pid "$SERVER_PID" TERM

  _waited=0
  while [ "$_waited" -lt "$GRACE_SECONDS" ]; do
    if ! is_alive "$SERVER_PID" && ! is_alive "$WEB_PID"; then
      break
    fi
    sleep 1
    _waited=$((_waited + 1))
  done

  stop_pid "$WEB_PID" KILL
  stop_pid "$SERVER_PID" KILL
  wait 2>/dev/null || true
  log "all children stopped"
  exit "$_code"
}

trap 'shutdown 0' TERM INT QUIT

# --- 启动前的存在性检查 ---
[ -d "$SERVER_DIR" ] || { log "FATAL: server dir not found: $SERVER_DIR"; exit 1; }
[ -x "$SERVER_BIN" ] || { log "FATAL: go binary missing or not executable: $SERVER_BIN"; exit 1; }
[ -f "$WEB_DIR/server.js" ] || { log "FATAL: next.js standalone server.js not found: $WEB_DIR/server.js"; exit 1; }

start_server
start_web

rc=0
while :; do
  sleep 1

  if ! is_alive "$SERVER_PID"; then
    wait "$SERVER_PID" 2>/dev/null
    _st=$?
    if [ "$RESTART_POLICY" = "restart" ]; then
      log "go server exited (status=$_st), restarting in 1s"
      sleep 1
      start_server
    else
      log "go server exited (status=$_st), stopping container"
      rc=1
      break
    fi
  fi

  if ! is_alive "$WEB_PID"; then
    wait "$WEB_PID" 2>/dev/null
    _st=$?
    if [ "$RESTART_POLICY" = "restart" ]; then
      log "web exited (status=$_st), restarting in 1s"
      sleep 1
      start_web
    else
      log "web exited (status=$_st), stopping container"
      rc=1
      break
    fi
  fi
done

shutdown "$rc"
