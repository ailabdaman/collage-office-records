# College Office • Kubernetes and recovery plan
**HP Z2 | Single building | 10+ staff | Local network | 21 December 2026**

## Decision

Keep the existing Docker Compose installation for the RC2 update. Pilot K3s on a separate Ubuntu machine or isolated virtual machine before switching the Z2. The application now exposes two health endpoints. This document is a deployment plan. It does not install a cluster or change production data.

| Incident | What helps | Remaining limit |
|---|---|---|
| A web process exits | Compose already uses restart unless-stopped. A Kubernetes Deployment maintains the desired replica count. | Requests in flight can fail. |
| A running server hangs | Kubernetes checks liveness and can restart a stuck container. | A long legitimate request can trigger a poorly tuned probe. |
| A course page returns an error | Reproduce the failing request, review the traceback, test the fix and deploy a new image. | A working health endpoint cannot prove that every page works. |
| PostgreSQL is unavailable | Readiness removes the web pods from service until database access returns. | Two web replicas still share one database. |
| Z2 loses power or its drive fails | UPS, separate encrypted backups, spare host and tested recovery instructions. | Pods on the same workstation fail together. |

## Stage 1 • Keep the current system recoverable

1. Preserve the existing Compose project collegeoffice1 and its database volume. Apply RC2 with the Update launcher. Verify the saved courses and faculty assignments.
2. Check the encrypted backup timestamp, copy backups to separate storage and protect the recovery key independently. Perform a monthly test restore to a separate database. Retain the existing three-month backup rotation, two-year version window and three-year minimum hold after actual completion or withdrawal.
3. Test restarting the host while no staff are working. Record when login, student lookup and backup service return. Monitor HTTP 500 responses, disk usage and last successful backup separately from process health. Avoid logging passwords or student details.
4. Confirm that staff Wi-Fi can access the HTTPS gateway and guest devices cannot. Keep PostgreSQL and the Kubernetes management interface off the staff network.

## Stage 2 • K3s pilot on Ubuntu

1. Start a single-node K3s lab on an isolated Ubuntu VM. Do not install it alongside the live HTTPS gateway without planning ports 80 and 443. Use test data and private networking. Reserve enough CPU, memory and disk based on measurements of the Z2. Set requests and limits after load testing.
2. Build the supplied web Dockerfile once. Tag the image with the release and record its immutable digest. Load the image on the lab node or use a private registry. Retain the previous image for rollback.
3. Use a dedicated namespace. Put non-sensitive configuration in a ConfigMap and supply database credentials and OFFICE_KEY via restricted Secrets. Use the same OFFICE_KEY on both web replicas. Provide VAULT_KEY only to the backup workload. Enable secret encryption at rest and limit access by role.
4. Start with a separate PostgreSQL 16 database accessible only to the application and backup workloads. Supply DB_HOST, DB_PORT, DB_NAME and DB_PASSWORD for the registrar role. Never mount the live PostgreSQL data directory into two servers. Restore a test snapshot into an empty database and check the records.
5. Run one migration Job with python manage.py migrate --noinput before the web rollout. Stop on failure. Create the first administrator once with the interactive staff command only for a fresh installation. Restored systems already contain staff accounts.
6. Use a Deployment with two web replicas. Override the image startup command so every replica does not run migrations independently. Set rolling updates to maxUnavailable 0 and maxSurge 1, provided the node has room for three pods. Put the web pods behind a ClusterIP Service on port 8000.
7. Use a single ingress controller and internal TLS certificate. Forward the original host and HTTPS scheme from the trusted gateway. Set OFFICE_HOST to the reserved staff-facing address. Restrict ingress to the staff subnet at the network boundary and prevent direct client access to web pods or database ports.
8. Run the existing python manage.py vault schedule worker as a separate, single-replica Deployment using Recreate and a persistent /vault mount writable by UID 10001. Retain the existing scheduling behavior. Do not run two schedulers against one database. Keep independent backup copies beyond the node.
9. Configure alerts for repeated restarts, 500 responses, failed readiness, database connectivity, insufficient disk and stale backups. An authorized operator should review failures during office hours.

### Web container excerpt for the pilot

This is a fragment for a future Deployment, not a complete manifest. The Host header matches Django's allowed local host. Use HTTP probes on the pod network without exposing them publicly.

```yaml
command: ["gunicorn"]
args: ["--no-control-socket", "--workers", "2", "--bind", "0.0.0.0:8000", "office.wsgi:application"]
ports:
  - name: http
    containerPort: 8000
startupProbe:
  httpGet:
    path: /live/
    port: http
    httpHeaders:
      - name: Host
        value: localhost
  periodSeconds: 5
  timeoutSeconds: 3
  failureThreshold: 30
readinessProbe:
  httpGet:
    path: /health/
    port: http
    httpHeaders:
      - name: Host
        value: localhost
  periodSeconds: 10
  timeoutSeconds: 4
  failureThreshold: 3
livenessProbe:
  httpGet:
    path: /live/
    port: http
    httpHeaders:
      - name: Host
        value: localhost
  periodSeconds: 20
  timeoutSeconds: 5
  failureThreshold: 3
```

The live endpoint checks the HTTP process without querying PostgreSQL. The health endpoint also queries the enrollment table. A database outage should make the service unavailable while leaving responsive web processes running. Check these intervals with real imports and concurrent traffic before rollout.

## Stage 3 • Acceptance and cutover

- [ ] Compare all course, student, enrollment, payment, exam and faculty assignment counts after restoring a test backup.
- [ ] Verify that a new course with zero applications appears. Create and edit an offering, add a faculty login, and check the restricted roster.
- [ ] Run 12 staff sessions and a bulk import. Check response times and duplicate handling.
- [ ] In the lab, terminate one web pod and confirm another can serve requests and the missing replica is replaced.
- [ ] Pause the test database. Confirm readiness fails without a restart loop. Restore the connection and check recovery.
- [ ] Test a bad deployment and rollback with a compatible database schema. Restore from backup only with authorization and after accounting for changes made since the snapshot.
- [ ] Verify HTTPS, guest isolation, login after reboot and encrypted backups. Document measured downtime and data loss limits.
- [ ] Schedule a maintenance window. Stop writes, take a final verified backup, restore to the new database, verify counts and switch the gateway. Keep the old system stopped. Never accept writes on both copies. Reconcile any new data before reverting.

## Stage 4 • If the college requires host failover

K3s with embedded etcd needs at least three server nodes for a high-availability control plane. Place web replicas on separate hosts and provide a stable endpoint, database failover, independent storage and power. A volume tied to the failed Z2 cannot follow a pod to another host. Budget for these dependencies before promising uninterrupted service.

## References

- [Kubernetes startup, liveness and readiness probes](https://kubernetes.io/docs/concepts/configuration/liveness-readiness-startup-probes/)
- [K3s high availability with embedded etcd](https://docs.k3s.io/datastore/ha-embedded)
- [Kubernetes persistent volumes and node affinity](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
