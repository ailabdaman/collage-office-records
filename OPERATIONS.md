# HP Z2 operations

Keep local testing and production separate. Install a clean copy of the original package on the Z2. Never use development passwords or data. These commands assume native Ubuntu 24.04 with Docker Compose v2. Use an authorized local administrator.

## Before staff access

1. Install locally, create Admin and test login. Reserve a private IPv4 address for the Z2. Configure a separate staff Wi-Fi subnet, deny guest and student access, and disable inbound internet forwarding. Use a wired server connection when available. A shared guest subnet cannot establish staff-only access.
2. Secure the host and disks. Store recovery keys separately. Enable Docker at boot, disable sleep and test after a restart. Keep the release folder in a protected location. Use existing campus policies for updates and account removal.
3. Run bash Enable-Office-Linux.sh from the release directory. It takes a backup, prompts for the reserved server IP and authorized staff CIDR, and publishes the HTTPS gateway only after you type ENABLE. It needs internet once to pull Caddy. Verify the local CA certificate staff-root.crt against the Z2 before distributing it to managed devices through IT. Protect the private CA volume. Never bypass a certificate warning.
4. Open https:// followed by the reserved IP from staff Wi-Fi. Test that guests and other networks are denied. Verify faculty scope, logouts, backup, restore and a reboot. If a gateway or NAT obscures client addresses, keep access disabled until network isolation is verified. To revert use bash Local-Only-Linux.sh. This stops the gateway and restores local HTTP on the loopback interface.
5. Disable a departing faculty member under Faculty → Remove faculty. Confirm assignments are transferred. Use Faculty → Reset password for active teachers.

## Backups

Linux and WSL state is in /var/lib/college-office-v1. With an existing Windows Docker engine, state is in %LOCALAPPDATA%\CollegeOfficeV1. Backups start in the backups subfolder. They are encrypted PostgreSQL custom archives. Preserve office.env separately in a secured recovery location. Losing VAULT_KEY makes recovery impossible. A same-disk backup does not protect against disk failure. For production mount separate storage, make the destination writable to UID 10001, change BACKUP_DIR in office.env and recreate services with Start. Keep an offline copy. Save the release files and gateway CA separately.

The scheduler checks every five minutes after the configured hour in India. It skips days that already have a backup. Encrypted files rotate after three calendar months by default. Authentication and archive listing are verified when a backup is created. A real restore test is still necessary. The backup process uses memory proportional to the size of the compressed database. Monitor disk space and memory.

## Restore drill on an isolated Z2 or test machine

Use only trusted archives. The sample uses a new target called rehearsal. Use a new name for each drill. On another host securely supply the original VAULT_KEY to its backup service before starting. Keep this test instance isolated.

From the release directory in a root Bash terminal define the following helper.

```bash
dc() { docker compose -p collegeoffice1 --env-file /var/lib/college-office-v1/office.env -f compose.yaml "$@"; }
dc exec vault ls /vault
dc exec db createdb -U postgres -O registrar rehearsal
dc exec vault python manage.py vault restore /vault/REPLACE_WITH_FILENAME.enc --target rehearsal
dc exec db psql -U postgres -d rehearsal -c 'SELECT count(*) FROM records_entry'
```

Compare all key counts and sample receipts, grades and histories with the source. To test the restored application offline, stop the isolated copy, add DB_NAME=rehearsal to its office.env and start the copy. It will apply any pending migrations. Recheck permissions, dates and expired records before allowing use. Removing DB_NAME returns to the original college database. Never switch a live database while users are writing. Restoring an older backup can bring back expired data or disabled accounts, so review them first.

## Retention review

Inspect Recovery and run dc exec vault python manage.py retention for a dry run. Only after college authorization, specify --confirm-count N with the reviewed number of expired enrollments. This command takes a backup and permanently removes eligible enrollments. Shared profiles remain while other enrollments exist. Historical backup copies follow their own rotation. Confirm applicable policy before purging receipts and academic records. Review unresolved applications separately.
