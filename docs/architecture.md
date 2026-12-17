# Architecture Notes
- **Firewall:** UFW allows SSH (22), HTTP (80), and HTTPS (443) and denies unsolicited inbound traffic by default.
- **Reverse Proxy:** Nginx listens on port 80 and forwards requests to `http://127.0.0.1:8000`.
- **Application:** Gunicorn runs Flask as the `svc_webapp` system user with settings loaded from `/etc/webapp/app.conf` and `/etc/webapp/webapp.env`.
- **Monitoring:** `scripts/healthcheck.sh` checks disk, memory, CPU, and `/health`, logging timestamps and threshold warnings.
