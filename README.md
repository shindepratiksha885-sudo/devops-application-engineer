# STDE202 DevOps Web Application

## Purpose
Deploys a Flask web application managed by `systemd` under a dedicated `svc_webapp` user behind an Nginx reverse proxy, secured with SSH key login and UFW, and monitored via a health-check script.

## Architecture
Client -> UFW Firewall (SSH, HTTP, HTTPS) -> Nginx (:80) -> Gunicorn/Flask (127.0.0.1:8000, user `svc_webapp`) -> `/etc/webapp/app.conf`, `/etc/webapp/webapp.env`, and `/var/log/webapp`.

## Setup Steps
1. Clone the repository and enter the directory.
2. Run `sudo ./scripts/setup.sh` on a fresh Ubuntu machine.
3. Verify with `curl -i http://127.0.0.1/health` and run `./scripts/healthcheck.sh`.
<<<<<<< HEAD
Environment: Ubuntu Linux
=======
Environment: Ubuntu Linux behind Nginx reverse proxy
>>>>>>> feat/branch-two
