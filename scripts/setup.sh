#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/6] Installing required packages..."
apt-get update -y
apt-get install -y python3 python3-flask gunicorn nginx ufw openssh-server curl dnsutils iputils-ping iproute2

echo "[2/6] Creating dedicated service user and directories..."
if ! id -u svc_webapp >/dev/null 2>&1; then
  useradd --system --no-create-home --shell /usr/sbin/nologin svc_webapp
fi
mkdir -p /opt/webapp /etc/webapp /var/log/webapp

echo "[3/6] Deploying app and external configuration..."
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

echo "[4/6] Configuring systemd service and Nginx reverse proxy..."
cp "$REPO_ROOT/systemd/webapp.service" /etc/systemd/system/webapp.service
cp "$REPO_ROOT/nginx/webapp.conf" /etc/nginx/sites-available/webapp
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default

systemctl daemon-reload
systemctl enable --now webapp.service
nginx -t
systemctl enable --now nginx
systemctl reload nginx

echo "[5/6] Hardening SSH (key-only login, password login disabled)..."
mkdir -p /etc/ssh/sshd_config.d
cat <<'SSHEOF' > /etc/ssh/sshd_config.d/99-hardening.conf
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
SSHEOF
install -d -m 0755 /run/sshd
sshd -t
systemctl enable --now ssh
systemctl restart ssh

echo "[6/6] Configuring UFW firewall (SSH, HTTP, HTTPS only)..."
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

echo "Setup finished successfully."
