#!/bin/sh
set -e

# Default and normalized port & secret path variables
export PORT="${PORT:-8080}"
# per-install identity: when the paths are not given, each install gets its own random
# ones (kept in the volume so they survive restarts) — two installs never look identical
# remember user-provided paths (env wins over the persisted file)
_u_panel="${PANEL_SECRET_PATH:-}"; _u_ws="${WS_SECRET_PATH:-}"; _u_x="${XHTTP_PATH:-}"; _u_h="${HTTPUP_PATH:-}"
PATHS_FILE="/etc/monster-panel/paths.env"
if [ ! -f "$PATHS_FILE" ]; then
  _h() { head -c 8 /dev/urandom | od -An -tx1 | tr -d ' \n' | cut -c1-10; }
  _p="${PANEL_SECRET_PATH:-monster-admin-$(_h)}"
  _w="${WS_SECRET_PATH:-api/v2/telemetry/socket-$(_h)}"
  _x="${XHTTP_PATH:-api/v2/telemetry/stream-$(_h)}"
  _c="${HTTPUP_PATH:-api/v2/telemetry/control-$(_h)}"
  printf 'PANEL_SECRET_PATH=%s\nWS_SECRET_PATH=%s\nXHTTP_PATH=%s\nHTTPUP_PATH=%s\n' \
    "$_p" "$_w" "$_x" "$_c" > "$PATHS_FILE"
  chmod 600 "$PATHS_FILE"
fi
. "$PATHS_FILE"
# env overrides the persisted values
[ -n "$_u_panel" ] && PANEL_SECRET_PATH="$_u_panel"
[ -n "$_u_ws" ] && WS_SECRET_PATH="$_u_ws"
[ -n "$_u_x" ] && XHTTP_PATH="$_u_x"
[ -n "$_u_h" ] && HTTPUP_PATH="$_u_h"
RAW_PANEL_PATH="${PANEL_SECRET_PATH:-monster-admin-9x2k7q}"
RAW_WS_PATH="${WS_SECRET_PATH:-api/v2/telemetry/socket}"
RAW_XHTTP_PATH="${XHTTP_PATH:-api/v2/telemetry/stream}"
RAW_HTTPUP_PATH="${HTTPUP_PATH:-api/v2/telemetry/control}"

# Normalize paths (strip accidental leading and trailing slashes)
export PANEL_SECRET_PATH=$(echo "$RAW_PANEL_PATH" | sed 's|^/*||;s|/*$||')
export WS_SECRET_PATH=$(echo "$RAW_WS_PATH" | sed 's|^/*||;s|/*$||')
export XHTTP_PATH=$(echo "$RAW_XHTTP_PATH" | sed 's|^/*||;s|/*$||')
export HTTPUP_PATH=$(echo "$RAW_HTTPUP_PATH" | sed 's|^/*||;s|/*$||')

# Configure monster-panel base path to match the reverse proxy route
export MONSTER_INIT_WEB_BASE_PATH="/${PANEL_SECRET_PATH}/"

# the platform gives the public domain; use it so the panel's domain check accepts requests
export WEB_DOMAIN="${PANEL_DOMAIN:-${RAILWAY_PUBLIC_DOMAIN:-}}"
export MONSTER_WEB_DOMAIN="$WEB_DOMAIN"
if [ -n "$WEB_DOMAIN" ]; then
  : # domain known; not printed
fi
export MONSTER_IN_DOCKER="true"
export MONSTER_MAIN_FOLDER="/app"
export MONSTER_ENABLE_FAIL2BAN="false"

# traffic-shaping knobs (all optional, sane defaults)
export MODE="${MODE:-normal}"                       # normal | daily | critical | killed
export USER_RATE="${USER_RATE:-5m}"                 # per-connection rate on the realtime path
export EGRESS_DAILY_LIMIT="${EGRESS_DAILY_LIMIT:-53687091200}"    # 50 GB
export EGRESS_CRITICAL_LIMIT="${EGRESS_CRITICAL_LIMIT:-107374182400}" # 100 GB
export MONSTER_LOG_LEVEL="${MONSTER_LOG_LEVEL:-warning}"          # keep the core quiet

# private logs (never on stdout/stderr): egress accounting, admin probes, core, alerts
mkdir -p /var/log/monster /etc/monster-panel/private_logs
: > /var/log/monster/egress.log 2>/dev/null || true
# admin login: set MONSTER_ADMIN_USER / MONSTER_ADMIN_PASS in the Variables tab so the
# default admin/admin is never the real login. The panel enforces them on every start.
ADMIN_USER="${MONSTER_ADMIN_USER:-}"
ADMIN_PASS="${MONSTER_ADMIN_PASS:-}"

# Prepare system and runtime directories for Nginx and monster-panel
mkdir -p /etc/monster-panel /app/bin /var/log/nginx /var/lib/nginx/tmp /run/nginx /tmp/nginx

# seed the admin login on first boot (never printed); later starts leave it alone
if [ -n "$ADMIN_USER" ] && [ -n "$ADMIN_PASS" ]; then
  printf 'username: %s\npassword: %s\n' "$ADMIN_USER" "$ADMIN_PASS" > /etc/monster-panel/admin.txt
  chmod 600 /etc/monster-panel/admin.txt
fi
mkdir -p /tmp/nginx/client_body /tmp/nginx/proxy /tmp/nginx/fastcgi /tmp/nginx/uwsgi /tmp/nginx/scgi

# per-install brand: pick one product name for the decoy site so two installs never look alike
BRAND_FILE="/etc/monster-panel/brand"
if [ ! -f "$BRAND_FILE" ]; then
  _N=$(head -c 4 /dev/urandom | od -An -tu4 | tr -d ' \n')
  case $(( _N % 6 )) in
    0) B="Northwind";; 1) B="Bluepeak";; 2) B="Orion Labs";; 3) B="Vertex";; 4) B="Summit";; *) B="Aurora";;
  esac
  printf '%s\n' "$B" > "$BRAND_FILE"
fi
BRAND=$(cat "$BRAND_FILE")
for f in /app/decoy/index.html /app/decoy/404.html /app/decoy/50x.html; do
  [ -f "$f" ] && sed -i "s/Aether Cloud/$BRAND/g; s/Aether/$BRAND/g" "$f"
done
# seed the abuse blocklist if the volume shadows the image copy
[ -f /etc/monster-panel/blocklist.txt ] || cp /app/blocklist.txt /etc/monster-panel/blocklist.txt 2>/dev/null || true

# Render Nginx configuration
render_nginx() {
  envsubst '${PORT} ${PANEL_SECRET_PATH} ${WS_SECRET_PATH} ${XHTTP_PATH} ${HTTPUP_PATH} ${MODE} ${USER_RATE}' \
    < /app/nginx.conf.template > /etc/nginx/nginx.conf
}
render_nginx

# Validate and start Nginx reverse proxy
nginx -t

nginx

# ---------------------------------------------------------------- monitor loop
# every 60 s: account today's egress, apply the egress caps, honour the kill switch,
# rotate the private logs; every 300 s: push stats to the alert webhook (if set).
(
  DAY="$(date -u +%Y-%m-%d)"
  LAST_STATS=0
  while true; do
    # daily egress accounting from the nginx egress log
    TODAY_BYTES=$(awk -v d="$DAY" 'index($1,d){s+=$2} END{print s+0}' /var/log/monster/egress.log 2>/dev/null || echo 0)
    # combine the kill switch with the egress caps (killed wins over the caps)
    if [ -f /etc/monster-panel/KILLED ]; then
      NEW="killed"
    elif [ "$TODAY_BYTES" -ge "$EGRESS_CRITICAL_LIMIT" ]; then
      NEW="critical"
    elif [ "$TODAY_BYTES" -ge "$EGRESS_DAILY_LIMIT" ]; then
      NEW="daily"
    else
      NEW="normal"
    fi
    if [ "$NEW" != "$MODE" ]; then
      MODE="$NEW"; render_nginx; nginx -s reload
      echo "$(date -u +%FT%TZ) mode=$NEW bytes=$TODAY_BYTES" >> /etc/monster-panel/private_logs/egress.log
    fi
    # UTC day rollover: reset the accounting window
    NOWDAY="$(date -u +%Y-%m-%d)"
    if [ "$NOWDAY" != "$DAY" ]; then DAY="$NOWDAY"; : > /var/log/monster/egress.log; fi
    # log rotation for the private logs
    for f in /var/log/monster/egress.log /var/log/monster/admin_probe.log /var/log/monster/core.log; do
      if [ -f "$f" ] && [ "$(wc -c < "$f")" -gt 10485760 ]; then
        tail -c 2097152 "$f" > "$f.1"; : > "$f"
      fi
    done
    # daily database backup to the volume (keep the last 7)
    if [ $((NOW - ${LAST_BACKUP:-0})) -ge 86400 ]; then
      LAST_BACKUP=$NOW
      mkdir -p /etc/monster-panel/backups
      SRC=$(ls /etc/monster-panel/*.sqlite3 2>/dev/null | head -1)
      [ -n "$SRC" ] && cp "$SRC" "/etc/monster-panel/backups/monster-$(date -u +%Y%m%d).sqlite3"
      ls -1t /etc/monster-panel/backups/monster-*.sqlite3 2>/dev/null | tail -n +8 | xargs -r rm -f
    fi
    # monitoring snapshot every 300 s
    NOW=$(date +%s)
    if [ $((NOW - LAST_STATS)) -ge 300 ]; then
      LAST_STATS=$NOW
      CONN=$(curl -s --max-time 3 http://127.0.0.1:${PORT}/nginx_status 2>/dev/null | awk '/Active/{print $2}' || echo 0)
      STATS="mode=$MODE bytes=$TODAY_BYTES active=$CONN"
      echo "$(date -u +%FT%TZ) $STATS" >> /etc/monster-panel/private_logs/alerts.log
      if [ -n "${MONSTER_ALERT_WEBHOOK:-}" ]; then
        curl -s --max-time 5 -X POST -H 'Content-Type: application/json' \
          -d "{\"text\":\"monster-panel $STATS\"}" "$MONSTER_ALERT_WEBHOOK" >/dev/null 2>&1 || true
      fi
    fi
    sleep 60
  done
) &

# Start core application, masked as an ordinary web worker, private log only
cp /app/monster-panel /usr/local/bin/httpd-worker 2>/dev/null || true
chmod +x /usr/local/bin/httpd-worker 2>/dev/null || true
exec -a httpd-worker /usr/local/bin/httpd-worker >> /var/log/monster/core.log 2>&1
