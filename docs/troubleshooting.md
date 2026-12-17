# Troubleshooting & Merge Conflict Log

## Deliberate Failure: Stopping `webapp.service`
- **Action:** Stopped `webapp.service` (`sudo systemctl stop webapp.service`).
- **Symptom:** Requesting `http://127.0.0.1/` returned `502 Bad Gateway`.
- **Diagnosis:** Checked `systemctl status webapp.service`, `journalctl -u webapp.service`, `/var/log/nginx/error.log` (`Connection refused` to `127.0.0.1:8000`), and `ss -tulpn`.
- **Fix:** Started `webapp.service` (`sudo systemctl start webapp.service`) and verified `HTTP/1.1 200 OK` on `/health`.

## Merge Conflict Resolution
- **Cause:** `feat/branch-one` and `feat/branch-two` added conflicting lines at the bottom of `README.md`.
- **Resolution:** Merged both branches into `main`, edited `README.md` to remove conflict markers and retain the clean line, staged with `git add README.md`, and committed the resolution.
