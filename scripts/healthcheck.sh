#!/usr/bin/env bash
set -euo pipefail

APP_URL="${APP_URL:-http://127.0.0.1/health}"
LOG_FILE="${LOG_FILE:-/var/log/webapp/healthcheck.log}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
MEM_THRESHOLD="${MEM_THRESHOLD:-80}"
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"

if ! touch "$LOG_FILE" 2>/dev/null; then
  LOG_FILE="./healthcheck.log"
fi

log() {
  local level="$1"
  local msg="$2"
  printf "[%s] [%s] %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$level" "$msg" | tee -a "$LOG_FILE"
}

EXIT_CODE=0

DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
MEM_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')
CPU_USAGE=$(awk '{u=$2+$4; t=$2+$4+$5; if (NR==1){u1=u; t1=t} else {printf "%.0f", (u-u1)*100/(t-t1)}}' <(grep '^cpu ' /proc/stat; sleep 1; grep '^cpu ' /proc/stat))
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$APP_URL" || true)
[ -z "$HTTP_CODE" ] && HTTP_CODE="000"

log "INFO" "Metrics -> Disk: ${DISK_USAGE}% | Memory: ${MEM_USAGE}% | CPU: ${CPU_USAGE}% | /health HTTP: ${HTTP_CODE}"

if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
  log "WARNING" "Disk usage high: ${DISK_USAGE}% (threshold: ${DISK_THRESHOLD}%)"
  EXIT_CODE=1
fi

if [ "$MEM_USAGE" -ge "$MEM_THRESHOLD" ]; then
  log "WARNING" "Memory usage high: ${MEM_USAGE}% (threshold: ${MEM_THRESHOLD}%)"
  EXIT_CODE=1
fi

if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
  log "WARNING" "CPU usage high: ${CPU_USAGE}% (threshold: ${CPU_THRESHOLD}%)"
  EXIT_CODE=1
fi

if [ "$HTTP_CODE" != "200" ]; then
  log "WARNING" "Health check failed on ${APP_URL} (HTTP ${HTTP_CODE})"
  EXIT_CODE=1
fi

exit "$EXIT_CODE"
