#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/5] Installing packages..."
apt-get update -y
apt-get install -y python3 python3-flask gunicorn nginx ufw curl dnsutils iproute2

echo "[2/5] Creating dedicated user and directories..."
if ! id -u svc_webapp >/dev/null 2>&1; then
  useradd --system --no-create-home --shell /usr/sbin/nologin svc_webapp
fi
mkdir -p /opt/webapp /etc/webapp /var/log/webapp

echo "[3/5] Deploying app and configuration..."
cp "$REPO_ROOT/app/app.py" /opt/webapp/app.py
cp "$REPO_ROOT/config/app.conf" /etc/webapp/app.conf

if [ ! -f /etc/webapp/webapp.env ]; then
  cat <<'ENVEOF' > /etc/webapp/webapp.env
APP_ENV=production
APP_PORT=8000
APP_CONFIG_PATH=/etc/webapp/app.conf
ENVEOF
fi

chown -R svc_webapp:svc_webapp /opt/webapp /var/log/webapp
chown -R root:svc_webapp /etc/webapp
chmod 750 /opt/webapp /var/log/webapp /etc/webapp
chmod 640 /etc/webapp/app.conf /etc/webapp/webapp.env

echo "[4/5] Configuring systemd and Nginx..."
cp "$REPO_ROOT/systemd/webapp.service" /etc/systemd/system/webapp.service
cp "$REPO_ROOT/nginx/webapp.conf" /etc/nginx/sites-available/webapp
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default

systemctl daemon-reload
systemctl enable --now webapp.service
nginx -t
systemctl reload nginx

echo "[5/5] Configuring UFW firewall..."
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

echo "Setup finished successfully."
