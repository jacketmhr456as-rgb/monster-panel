#!/bin/sh
set -e

# Default and normalized port & secret path variables
export PORT="${PORT:-8080}"
# per-install identity: when the paths are not given, each install gets its own random
# ones (kept in the volume so they survive restarts) — two installs never look identical
PATHS_FILE="/etc/monster-panel/paths.env"
if [ ! -f "$PATHS_FILE" ]; then
  R1=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' | cut -c1-16)
  R2=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' | cut -c1-16)
  printf 'PANEL_SECRET_PATH=admin-%s\nWS_SECRET_PATH=api/v2/telemetry/socket-%s\n' "$R1" "$R2" > "$PATHS_FILE"
  chmod 600 "$PATHS_FILE"
fi
. "$PATHS_FILE"
RAW_PANEL_PATH="${PANEL_SECRET_PATH:-admin-hub}"
RAW_WS_PATH="${WS_SECRET_PATH:-api/v2/stream}"

# Normalize paths (strip accidental leading and trailing slashes)
export PANEL_SECRET_PATH=$(echo "$RAW_PANEL_PATH" | sed 's|^/*||;s|/*$||')
export WS_SECRET_PATH=$(echo "$RAW_WS_PATH" | sed 's|^/*||;s|/*$||')

# Configure monster-panel base path to match the reverse proxy route
export MONSTER_INIT_WEB_BASE_PATH="/${PANEL_SECRET_PATH}/"

# the platform gives the public domain; use it so the panel's domain check accepts requests
export WEB_DOMAIN="${PANEL_DOMAIN:-${RAILWAY_PUBLIC_DOMAIN:-}}"
export MONSTER_WEB_DOMAIN="$WEB_DOMAIN"
if [ -n "$WEB_DOMAIN" ]; then
  echo "panel domain: $WEB_DOMAIN"
fi
export MONSTER_IN_DOCKER="true"
export MONSTER_MAIN_FOLDER="/app"
export MONSTER_ENABLE_FAIL2BAN="false"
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

# Render Nginx configuration
envsubst '${PORT} ${PANEL_SECRET_PATH} ${WS_SECRET_PATH}' < /app/nginx.conf.template > /etc/nginx/nginx.conf

# Validate and start Nginx reverse proxy
echo "Validating Nginx configuration for port ${PORT}..."
nginx -t

echo "Starting Camouflage Nginx gateway on port ${PORT}..."
nginx

# Start core application
echo "Starting monster-panel core service..."
exec /app/monster-panel
