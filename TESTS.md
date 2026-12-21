# RC6 pilot checks

A fresh ZIP extraction passed 58 Django tests on PostgreSQL 16.2 and 58 on SQLite. Six new tests cover access to live readings, simulated Kubernetes responses, missing readings, disk alerts, spreadsheet row errors and a missing course choice. Django check, migrations check, lint on the modified application files and Bash syntax checks passed. Chromium checked live Linux readings, the walkthrough and six mobile pages at 390 pixels. The guide has 11 screenshots from a fictional local example.

All 16 Kubernetes resources passed schema checks against Kubernetes 1.34. The web deployment starts at three replicas. The autoscaler targets three to six at 65% of requested CPU. An isolated shell test reproduced init.sh from the embedded Compose command. The database still uses the named data volume.

No actual K3s cluster, Docker engine, Windows command interpreter or HP Z2 was available here. Test real scaling, rollout, Windows repair and startup, recovery from backup, disk usage, CPU and memory under normal office load before entering real data. See START-HERE.txt and OFFICE-DEPLOYMENT.md. Earlier results follow.

# RC5 verification · 21 December 2026

52 tests passed on PostgreSQL 16.2 and 52 on SQLite from a fresh ZIP extraction. The 8 new tests cover guide permissions, calendar and phone search, maintenance, logo, session termination, self-service password change, bulk retention and recovery, stale selection, import feedback and the latest examination result. Django check, migration consistency, modified application lint and shell syntax checks passed. Chromium opened the walkthrough and advanced a step. Register, Guide, Application, System and Calendar fit a 390-pixel screen in the smoke test. The eight in-app screenshots use synthetic records.

The 11 Kubernetes resources passed strict Kubernetes 1.34 schema validation. No running K3s, Docker daemon, Windows machine or HP Z2 was available. Actual image builds, launchers, probes, pod replacement, automatic boot, Caddy certificate trust, firewall, external backups and recovery on the office network must be verified before production. This is a pilot release. Read OFFICE-DEPLOYMENT.md before installation. Earlier results below apply to previous release candidates only.

# RC4 verification

44 Django tests passed on PostgreSQL 16.2 and again on SQLite from the extracted release. Nine new tests cover administrator permissions, confirmation, stale requests, protected results, linked courses and imports, backup age, shared profiles, recovery and deletion. The tests use fictional records and simulate the backup timestamp. No schema changes from RC3. Windows, Docker upgrade, office networking and the physical HP Z2 still need local verification.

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
