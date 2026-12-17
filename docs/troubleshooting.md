# Troubleshooting & Merge Conflict Log

## Deliberate Failure: Stopping `webapp.service`
- **Action:** Stopped `webapp.service` (`sudo systemctl stop webapp.service`).
- **Symptom:** Requesting `http://127.0.0.1/` returned `502 Bad Gateway`.
- **Diagnosis:** Checked `systemctl status webapp.service`, `journalctl -u webapp.service`, `/var/log/nginx/error.log` (`Connection refused` to `127.0.0.1:8000`), and `ss -tulpn`.
- **Fix:** Started `webapp.service` (`sudo systemctl start webapp.service`) and verified `HTTP/1.1 200 OK` on `/health`.
