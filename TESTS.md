# RC3 verification

35 Django tests passed on PostgreSQL. Checks include automatic dates and IDs, closed admissions, faculty removal, reassignment privacy, restoration, faculty reset restrictions and old-session invalidation, audit protections, record removal and IndiaAI duplicate handling. An existing RC2 event remained after migration. An encrypted archive was restored into a separate PostgreSQL database and a direct history deletion was rejected. An isolated test of the supplied CSV created two profiles and four applications, remained unchanged on retry and was rolled back. Only synthetic CSV data is packaged.

Chromium checks covered closed and open admissions, Save & enroll, password reset, removal, restoration and two-course CSV import. Ruff and migration consistency checks passed. Full Windows Docker update, Ubuntu setup, physical Z2 and staff Wi-Fi verification remain outstanding.

# RC2 checks

28 PostgreSQL tests passed. Chromium verified an existing course, creating a new course and faculty login together, editing without creating another login, and selecting the correct course in the student form. The course list, course editor and register fit a 390-pixel viewport. The previous intermittent HTTP 500 was not reproducible. No schema changes were required. Docker and Windows upgrade, K3s, Wi-Fi and physical host failover remain untested. The following notes describe the earlier baseline.

# Verification report · 21 December 2026

Tested directly on Linux using Python 3.12, Django 5.2.20, Gunicorn 27.0.1 and PostgreSQL 16.2. The database was isolated and populated with fictional records. No user equipment or office network was modified.

- 22 Django tests passed on PostgreSQL and all 22 passed again on SQLite with the listed requirements installed. They cover core enrollment, fee recording and reversal, exam bounds, stale writes, permission checks, shared profiles, individual assignments, restoration, imports and rollback, closed admission windows, retention dates and chart denominators.
- Chromium browser walkthrough passed for login, offering, application, enrollment, full payment, exam, completion and certificate display. Dashboard width matched 390 pixels at the mobile check. This is a smoke test, not a complete device matrix.
- 12 concurrent Django test clients returned 200 for dashboards with 6,000 fictional students and 7,500 enrollments. This does not measure office hardware or concurrent writes.
- PostgreSQL fresh initialization using init.sh, restricted application login, migrations, first administrator creation and encrypted restore into a separate database succeeded. The larger restore comparison matched students, entries, attempts, events and user rows. A truncated archive was rejected.
- Bash syntax, YAML structure, Python lint, Django system checks and migration consistency checked. Django's deployment check in office mode also flagged two HSTS recommendations related to subdomains and public preload. This private-IP configuration does not enable either.
- The Windows launcher, WSL bootstrap, Ubuntu package installation, Docker image builds, Caddy configuration, reboot behavior and Wi-Fi restrictions require checks on the target systems. Neither Docker nor Windows was available here. The scheduled backup loop was not observed over three months. No independent security review was performed.

For a quick isolated rerun, use Python 3.12 in a new virtual environment from web, install requirements.txt, set OFFICE_KEY to a temporary random string and leave DB_PASSWORD unset. Run python manage.py test for a disposable SQLite test database. For PostgreSQL use a separate isolated cluster, a registrar test role with CREATEDB, and DB_HOST, DB_PORT, DB_PASSWORD and DB_NAME. Never give the deployed role CREATEDB for testing.
