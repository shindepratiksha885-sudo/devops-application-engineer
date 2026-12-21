#!/usr/bin/env bash
set -u

LOG_FILE="${HEALTHCHECK_LOG:-/var/log/webapp/healthcheck.log}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1:8000/health}"
DISK_WARN="${DISK_WARN:-80}"
MEM_WARN="${MEM_WARN:-85}"
CPU_WARN="${CPU_WARN:-85}"

mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || true

ts() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

emit() {
  local level="$1"
  local msg="$2"
  echo "[$(ts)] [$level] $msg" | tee -a "$LOG_FILE"
}

disk_pct=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')
mem_pct=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')

read -r _ u1 n1 s1 i1 w1 irq1 sirq1 _ < /proc/stat
idle1=$((i1 + w1))
total1=$((u1 + n1 + s1 + i1 + w1 + irq1 + sirq1))
sleep 1
read -r _ u2 n2 s2 i2 w2 irq2 sirq2 _ < /proc/stat
idle2=$((i2 + w2))
total2=$((u2 + n2 + s2 + i2 + w2 + irq2 + sirq2))
dt=$((total2 - total1))
di=$((idle2 - idle1))
if [ "$dt" -gt 0 ]; then
  cpu_pct=$(( (100 * (dt - di)) / dt ))
else
  cpu_pct=0
fi

http_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$HEALTH_URL" || echo "000")

emit "INFO" "disk=${disk_pct}% mem=${mem_pct}% cpu=${cpu_pct}% url=${HEALTH_URL} http=${http_code}"

[ "$disk_pct" -ge "$DISK_WARN" ] && emit "WARNING" "Disk usage ${disk_pct}% >= ${DISK_WARN}%"
[ "$mem_pct" -ge "$MEM_WARN" ]  && emit "WARNING" "Memory usage ${mem_pct}% >= ${MEM_WARN}%"
[ "$cpu_pct" -ge "$CPU_WARN" ]  && emit "WARNING" "CPU usage ${cpu_pct}% >= ${CPU_WARN}%"
[ "$http_code" != "200" ]       && emit "WARNING" "Health check failed (HTTP ${http_code}) for ${HEALTH_URL}"
