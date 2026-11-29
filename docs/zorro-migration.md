# Alpine CT100 → zorro: state-preserving migration

`zorro` is a **new**, unprivileged Proxmox LXC, not an in-place conversion of CT100.
It uses a dedicated pinned **NixOS 26.11 stable** input and a compatible Home
Manager revision built against that same package set. The existing unstable hosts
and the separate 26.05 stable overlay stay on their current channels.

## What moves

Read-only inventory verified on 2026-11-29:

| Service | Source | Destination | Runtime / origin port |
| --- | --- | --- | --- |
| Synapse 1.164.1 | `/chat-online/matrix/synapse` | `/var/lib/matrix-synapse` | Native NixOS Synapse, `8008` |
| PostgreSQL 14.24 | `/chat-online/matrix/postgresdata` | Native PostgreSQL 17 data directory | Logical dump/restore, Unix socket only |
| OtterWiki 2.26.1 | `/otter-wiki` | `/var/lib/otterwiki` → container `/app-data` | Pinned upstream image under Podman, `5599` |
| Kavita 0.9.1.4 | `/kavita-online/data` | `/var/lib/kavita/config` | Native NixOS Kavita, `5066` |
| Kavita library | `/kavita-online/ttrpgs` → container `/ttrpgs` | `/ttrpgs` | Keep the database's absolute paths unchanged |

The stable pin provides Synapse 1.165.0, PostgreSQL 17.12 and **Kavita 0.9.1.4**,
matching the source Kavita version rather than downgrading its database. PostgreSQL
14 is EOL and removed from this stable release, so the database migrates logically
from 14 to 17; do not copy PGDATA or run an in-place binary swap.
OtterWiki has no package or service module in this pinned nixpkgs, so it keeps
its **existing exact image digest**, rather than introducing a custom package.
Portainer, its configuration and the stopped Watchtower do not move.

The Synapse module configures a database client and ordering; it does **not**
provision PostgreSQL automatically. `services/synapse.nix` declares the native
PostgreSQL service, database and peer-authenticated role alongside Synapse.

## What “users do not notice” can mean

Preserve the public hostnames, Cloudflare Access policies, paths and TLS endpoint;
user IDs, passwords, sessions, room history, E2EE device/key records, bookmarks,
reading progress, files and wiki history must come from the **existing state**.
Do not register replacement accounts or copy just the visible content.

A final write freeze is required for a consistent transfer. Existing browser
sessions can survive, but this is **not a zero-downtime or zero-reconnect promise**:
clients may briefly retry while the final dump is restored and origins are switched.
Do not run two writable copies of one Matrix identity. A simple tunnel change
without a final synchronized snapshot loses writes made after the initial copy.

## 1. Prepare the new guest, without changing CT100

1. Choose a free CT ID, a new unused LAN address and adequate storage. Do not reuse
   CT100's ID or `192.168.2.201`. Size storage from the actual source data plus
   private export/rehearsal space; include the entire `/ttrpgs` library.
2. On a **build machine with sufficient capacity**, from the intended merged commit:

   ```sh
   nix build .#nixosConfigurations.zorro.config.system.build.tarball
   ```

   Import the resulting `result/tarball/*.tar.xz` into Proxmox template storage.
   Create a new unprivileged CT using **`ostype=unmanaged`**, hostname `zorro`,
   `nesting=1,keyctl=1`, the normal LAN bridge and its new address. Proxmox supplies
   the network configuration; Nix supplies the hostname. Keep the new address private.
   Do not disable AppArmor globally or make the CT privileged to mask Podman errors.
3. Provision a SOPS age identity authorized for `secrets/secrets.yaml` at
   `/var/lib/sops-nix/key.txt`, root-owned mode `0600`, **before the first activation**.
   Use an authorized private-key transfer or add a new recipient and re-encrypt
   through the existing SOPS procedure; never put an age private key in Git or a
   world-readable store path. The reused Aigis user module needs the existing
   `maksym_hashed_password` secret. For a fresh CT, the Proxmox console/mounted
   rootfs is the bootstrap path before password-dependent sudo works.
4. Confirm the expected `maksym` SSH public key and the new SSH host fingerprint
   through the Proxmox console. Pin that fingerprint on the transfer client. The
   user environment imports `home/maksym/aigis.nix`; it does not copy Aigis's ZFS,
   media services or extra users.
5. On zorro, hold deployments and application starts during restore:

   ```sh
   sudo systemctl mask --runtime --now comin.service
   sudo systemctl stop matrix-synapse kavita podman-otterwiki
   ```

   The three applications also require `/var/lib/zorro/restore-complete`, which is
   deliberately absent on a fresh guest. PostgreSQL can initialize its empty
   database, but applications must not create new identities before restore.
6. Pre-fetch the declared OtterWiki image on zorro before the outage:

   ```sh
   sudo podman pull docker.io/redimp/otterwiki:2.26.1@sha256:8728fb97719414be4790bf8e9eabc345d794876dcdf55dddd164fc9eb8e0cbcb
   ```

   Verify Podman works inside the new unprivileged CT. Check the new guest's disk,
   free inodes, PostgreSQL availability and service unit conditions before exporting.

7. **Before stopping any source application**, run this preflight in a root shell
   on the new guest. Do not rely on tools available only in Maksym's Home Manager
   profile; the restore uses the system/root environment.

   ```sh
   set -eu
   test "$(id -u)" = 0
   test "$(hostname)" = zorro
   for cmd in tar gzip sha256sum find chmod chown install stat sudo sqlite3 \
     jq git curl podman psql pg_restore dropdb createdb diff systemctl; do
     command -v "$cmd" > /dev/null
   done
   tar_version=$(tar --version)
   case "$tar_version" in
     *'GNU tar'*) ;;
     *) printf 'GNU tar is required on zorro\n' >&2; exit 1 ;;
   esac
   test ! -e /var/lib/zorro/restore-complete
   for unit in postgresql matrix-synapse kavita podman-otterwiki; do
     test "$(systemctl show "$unit" -p LoadState --value)" = loaded
   done
   systemctl is-active --quiet postgresql
   ```

   Confirm the target tar is GNU tar (the extraction flags below require it),
   the pinned image has been fetched, and the isolated rehearsal has passed.

Do not repoint Cloudflare, duplicate the production tunnel connector/token, or
change DNS during preparation. Record the current origins and all origin options
(HTTP Host override, TLS settings, Access policies) for rollback.

## 2. Rehearse with a disposable copy first

Before the final outage, take an application-consistent backup in a separately
agreed short freeze and follow sections 3–5 against an isolated copy. Restart the
old applications after that rehearsal export; production remains on CT100.

Keep the candidate inaccessible to ordinary users. Do not allow a restored Synapse
to send production pushes/emails or background traffic while the original is
running: use a separately isolated rehearsal guest/network, including egress
restrictions, and retain only the access required for checks. Test accounts on a
copy must not send messages to production. Keep federation disabled.

The source Kavita image revision identifies **0.9.1.4**, which matches the native
package. Its `latest` label and .NET project version `1.0.0` are not the application
version. Reconfirm this before cutover if the old container has changed; do not open
a newer database with an older binary. Synapse upgrades from
1.164.1 to 1.165.0 at the current pin. A successful restore/migration rehearsal
is a cutover gate, not something to assume from `nix eval`.

Never reuse a rehearsal database that has received test writes as the final
production snapshot. Restore the final fresh export into a clean target before
cutover; retain original exports separately because startup may upgrade schemas.

## 3. Final consistent export — on CT100 as root

**The following commands are for the approved migration window, not preparation.**
Leave Portainer and PostgreSQL running. Do not run `docker compose down -v`.
Use a fresh, private export directory for every attempt:

```sh
set -eu
umask 077
test "$(id -u)" = 0
for cmd in docker tar sha256sum date mkdir; do
  command -v "$cmd" > /dev/null
done
EXPORT="/root/zorro-export-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -m 700 "$EXPORT"

# Export only the existing session/signing-related secrets, before stopping Synapse.
docker exec -i matrix-synapse-1 python - <<'PY' > "$EXPORT/synapse-secrets.yaml"
import yaml
c = yaml.safe_load(open('/data/homeserver.yaml'))
keys = ('macaroon_secret_key', 'form_secret', 'registration_shared_secret')
assert all(c.get(k) for k in keys), 'Missing existing Synapse secrets'
print(yaml.safe_dump({k: c[k] for k in keys}), end='')
PY

# Freeze all application writers; the database remains available for pg_dump.
docker stop matrix-synapse-1 otterwiki-otterwiki-1 kavita-online-kavita-1

docker exec matrix-postgres-1 pg_dump -U synapse -d synapse \
  --format=custom --no-owner --no-acl --exclude-table-data=e2e_one_time_keys_json \
  > "$EXPORT/synapse.dump"
test -s "$EXPORT/synapse.dump"
docker exec -i matrix-postgres-1 pg_restore --list \
  < "$EXPORT/synapse.dump" > "$EXPORT/synapse-catalog.txt"

docker exec matrix-postgres-1 psql -U synapse -d synapse -At -c \
  "SELECT 'users', count(*) FROM users UNION ALL SELECT 'rooms', count(*) FROM rooms UNION ALL SELECT 'events', count(*) FROM events UNION ALL SELECT 'devices', count(*) FROM devices UNION ALL SELECT 'access_tokens', count(*) FROM access_tokens ORDER BY 1" \
  > "$EXPORT/synapse-counts.txt"

tar -C /chat-online/matrix/synapse -czf "$EXPORT/synapse-data.tar.gz" .
tar -C /otter-wiki -czf "$EXPORT/otterwiki.tar.gz" .
tar -C /kavita-online/data -czf "$EXPORT/kavita-config.tar.gz" .
tar -C /kavita-online/ttrpgs -cf "$EXPORT/ttrpgs.tar" .

for f in synapse-data.tar.gz otterwiki.tar.gz kavita-config.tar.gz; do
  tar -tzf "$EXPORT/$f" > /dev/null
done
tar -tf "$EXPORT/ttrpgs.tar" > /dev/null
(cd "$EXPORT" && sha256sum synapse.dump synapse-secrets.yaml \
  synapse-counts.txt synapse-data.tar.gz otterwiki.tar.gz \
  kavita-config.tar.gz ttrpgs.tar > SHA256SUMS)
printf 'Private export: %s\n' "$EXPORT"
```

This intentionally favors a complete, verifiable copy over an unsafe live SQLite
copy. The library can dominate the outage: measure transfer time in rehearsal.
For a short window, arrange a separately verified pre-seed plus final file delta
in advance. The audited Alpine guest has no `rsync`; do not assume the command
exists or silently install tools during the window. Do not omit the final delta
or claim that an online pre-copy is the final consistent snapshot.

Transfer the **whole export directory**, including hidden files within the
archives, over a trusted private channel to `/root/zorro-import` on zorro. For example,
from a trusted workstation with both host keys pinned, use `scp -3 -r` from
`root@192.168.2.201:<printed-export-path>/.` to
`maksym@<ZORRO_IP>:zorro-import/`, then on zorro:

```sh
sudo test ! -e /root/zorro-import
sudo mv ~/zorro-import /root/zorro-import
sudo chmod -R go-rwx /root/zorro-import
sudo sh -c 'cd /root/zorro-import && sha256sum -c SHA256SUMS'
```

The export contains private databases and secrets. Keep it out of Git, chat
attachments, unencrypted public storage and command traces. For a rehearsal
export only, restart the old applications after export. For the **final** export,
leave them stopped until cutover succeeds or rollback is chosen.

## 4. Restore — on zorro as root

Confirm this is **zorro, not CT100**, and that the import is verified. The target
must be clean: if rehearsed on this guest, retain its changed state separately,
remove the restore-complete marker and reset the target applications before
restoring the final export. Never overlay a final dump onto a running/rehearsed DB.

```sh
set -eu
umask 077
test "$(id -u)" = 0
test "$(hostname)" = zorro
cd /root/zorro-import
sha256sum -c SHA256SUMS
test ! -e /var/lib/zorro/restore-complete
systemctl stop matrix-synapse kavita podman-otterwiki
for dir in /var/lib/matrix-synapse /var/lib/kavita/config /var/lib/otterwiki /ttrpgs; do
  test ! -L "$dir"
  if test -e "$dir"; then
    test -d "$dir"
    remaining=$(find "$dir" -mindepth 1 -print -quit)
    test -z "$remaining"
  fi
done

install -d -m 0700 -o matrix-synapse -g matrix-synapse /var/lib/matrix-synapse
install -d -m 0700 -o kavita -g kavita /var/lib/kavita/config /ttrpgs
install -d -m 0700 -o 33 -g 33 /var/lib/otterwiki

tar --no-same-owner --no-same-permissions -xzf synapse-data.tar.gz -C /var/lib/matrix-synapse
# Do not use the old Docker homeserver.yaml: it contains /data and host=postgres.
install -m 0600 -o matrix-synapse -g matrix-synapse \
  synapse-secrets.yaml /var/lib/matrix-synapse/secrets.yaml
test -s /var/lib/matrix-synapse/matrix.laufin.online.signing.key
chown -R matrix-synapse:matrix-synapse /var/lib/matrix-synapse
find /var/lib/matrix-synapse -type d -exec chmod 0700 {} +
find /var/lib/matrix-synapse -type f -exec chmod 0600 {} +
chmod 0600 /var/lib/matrix-synapse/homeserver.yaml \
  /var/lib/matrix-synapse/secrets.yaml \
  /var/lib/matrix-synapse/matrix.laufin.online.signing.key

tar --no-same-owner --no-same-permissions -xzf otterwiki.tar.gz -C /var/lib/otterwiki
test -s /var/lib/otterwiki/settings.cfg
test -s /var/lib/otterwiki/db.sqlite
test -d /var/lib/otterwiki/repository/.git
chown -R 33:33 /var/lib/otterwiki
find /var/lib/otterwiki -type d -exec chmod 0700 {} +
find /var/lib/otterwiki -type f -exec chmod 0600 {} +
chmod 0600 /var/lib/otterwiki/settings.cfg /var/lib/otterwiki/db.sqlite

tar --no-same-owner --no-same-permissions -xzf kavita-config.tar.gz -C /var/lib/kavita/config
tar --no-same-owner --no-same-permissions -xf ttrpgs.tar -C /ttrpgs
# Extract the ORIGINAL JWT signing key; do not generate a replacement.
jq -erj '.TokenKey | select(type == "string" and length > 0)' \
  /var/lib/kavita/config/appsettings.json > /var/lib/kavita/token.key
chmod 0600 /var/lib/kavita/token.key
chown -R kavita:kavita /var/lib/kavita /ttrpgs
find /var/lib/kavita /ttrpgs -type d -exec chmod 0700 {} +
find /var/lib/kavita /ttrpgs -type f -exec chmod 0600 {} +
chmod 0600 /var/lib/kavita/token.key /var/lib/kavita/config/appsettings.json

test "$(sqlite3 /var/lib/otterwiki/db.sqlite 'PRAGMA integrity_check;')" = ok
test "$(sqlite3 /var/lib/kavita/config/kavita.db 'PRAGMA integrity_check;')" = ok
git -C /var/lib/otterwiki/repository -c safe.directory=/var/lib/otterwiki/repository fsck --full
```

Both SQLite checks must return `ok`; compare archive and restored file inventories.
The archives contain `.`: extraction can reset the destination directory's mode.
Keep `umask 077` and `--no-same-permissions`, then explicitly reapply permissions
after every extraction, including the old **secret-bearing** `homeserver.yaml`.
All restored directories are owner-only and regular files mode `0600`. Synapse
and Kavita own their trees; OtterWiki's pinned full image runs its application as
UID/GID **33:33** (PUID/PGID), so its entire `/app-data` tree must belong to 33:33,
not root. Keep the image's root entrypoint; do not override the service's user.
The numeric tmpfiles owner preserves this ownership on later activations.
Copy the entire Kavita config directory, including covers, bookmarks, keys,
sidecar files and any SQLite WAL/SHM files. Its module regenerates `appsettings.json`
with the declared port `5066`, existing BaseUrl `/`, Cache `50`, framing disabled
and the **restored TokenKey**. It does not intentionally replace the database.
Keep `/ttrpgs` unchanged so a scan does not treat books as new paths.

Restore PostgreSQL **logically**, not by copying the Alpine/musl cluster files:

```sh
set -eu
test "$(id -u)" = 0
test "$(hostname)" = zorro
test ! -e /var/lib/zorro/restore-complete
systemctl start postgresql
test "$(sudo -u postgres psql -d matrix-synapse -At -c \
  "SELECT count(*) FROM pg_tables WHERE schemaname='public'")" = 0
# Target only the deliberately empty/copy-only zorro database, never the source.
sudo -u postgres dropdb --if-exists matrix-synapse
sudo -u postgres createdb --template=template0 --encoding=UTF8 \
  --lc-collate=C --lc-ctype=C --owner=matrix-synapse matrix-synapse
sudo -u postgres pg_restore --exit-on-error --single-transaction \
  --no-owner --no-acl --role=matrix-synapse --dbname=matrix-synapse \
  < /root/zorro-import/synapse.dump

sudo -u postgres psql -d matrix-synapse -At -c \
  "SELECT 'users', count(*) FROM users UNION ALL SELECT 'rooms', count(*) FROM rooms UNION ALL SELECT 'events', count(*) FROM events UNION ALL SELECT 'devices', count(*) FROM devices UNION ALL SELECT 'access_tokens', count(*) FROM access_tokens ORDER BY 1" \
  > /root/zorro-import/restored-synapse-counts.txt
diff -u /root/zorro-import/synapse-counts.txt /root/zorro-import/restored-synapse-counts.txt
sudo -u postgres psql -d matrix-synapse -c \
  "SELECT datname, pg_encoding_to_char(encoding), datcollate, datctype FROM pg_database WHERE datname = 'matrix-synapse'"
```

A full consistent dump preserves Matrix accounts, devices, tokens and E2EE state.
The export deliberately excludes **one-time key rows**, following Synapse's backup
recommendation to avoid reissuing consumed keys after restoration; clients upload
fresh one-time keys. This is not removal of device identity or cross-signing keys.

The PostgreSQL 14 → 17 logical restore also changes `en_US.utf8` with
`allow_unsafe_locale=true` to UTF8/C, avoiding that exception across libc
implementations. Validate extensions, restored object ownership and row counts
before allowing Synapse to run schema migrations.
The role/database change from `synapse` to `matrix-synapse` changes only local
PostgreSQL authentication/ownership, not Matrix user IDs or the homeserver name.
Do not restore old global roles/passwords or reuse the Docker database password:
the native connection uses local peer authentication and no network PostgreSQL port.

## 5. Validate before routing users to zorro

Only after all restore/integrity/count checks pass:

```sh
set -eu
umask 077
test "$(id -u)" = 0
test "$(hostname)" = zorro
test ! -e /var/lib/zorro/restore-complete

# Check restored ownership/modes and effective application access before starting.
for spec in matrix-synapse:matrix-synapse:/var/lib/matrix-synapse \
  kavita:kavita:/var/lib/kavita kavita:kavita:/ttrpgs 33:33:/var/lib/otterwiki; do
  owner=${spec%%:*}; rest=${spec#*:}; group=${rest%%:*}; dir=${rest#*:}
  bad=$(find "$dir" \( -type d -o -type f \) \
    \( ! -user "$owner" -o ! -group "$group" -o -perm /0077 \) -print -quit)
  test -z "$bad"
done
sudo -u matrix-synapse sh -ec '
  test -x /var/lib/matrix-synapse
  test -w /var/lib/matrix-synapse
  test -r /var/lib/matrix-synapse/secrets.yaml
  test -r /var/lib/matrix-synapse/matrix.laufin.online.signing.key'
sudo -u kavita sh -ec '
  test -x /ttrpgs
  test -r /ttrpgs
  test -w /var/lib/kavita/config
  test -r /var/lib/kavita/config/kavita.db
  test -r /var/lib/kavita/token.key'
podman run --rm --network none --user 33:33 --entrypoint /bin/sh \
  --volume /var/lib/otterwiki:/app-data \
  docker.io/redimp/otterwiki:2.26.1@sha256:8728fb97719414be4790bf8e9eabc345d794876dcdf55dddd164fc9eb8e0cbcb \
  -ec 'test -x /app-data
       test -w /app-data
       test -r /app-data/settings.cfg
       test -w /app-data/settings.cfg
       test -r /app-data/db.sqlite
       test -w /app-data/db.sqlite
       test -x /app-data/repository/.git
       test -w /app-data/repository'
for file in /var/lib/matrix-synapse/homeserver.yaml \
  /var/lib/matrix-synapse/secrets.yaml \
  /var/lib/matrix-synapse/matrix.laufin.online.signing.key \
  /var/lib/kavita/token.key /var/lib/kavita/config/appsettings.json \
  /var/lib/otterwiki/settings.cfg /var/lib/otterwiki/db.sqlite; do
  test "$(stat -c %a "$file")" = 600
  if sudo -u nobody test -r "$file"; then
    printf 'Unexpected unprivileged read access: %s\n' "$file" >&2
    exit 1
  fi
done

install -d -m 0700 /var/lib/zorro
touch /var/lib/zorro/restore-complete
systemctl start matrix-synapse kavita podman-otterwiki
for unit in postgresql matrix-synapse kavita podman-otterwiki; do
  systemctl is-active --quiet "$unit"
done
journalctl -u matrix-synapse -u kavita -u podman-otterwiki --since '-10 minutes' --no-pager

curl --fail --silent --show-error --output /root/zorro-import/matrix-versions.json \
  http://127.0.0.1:8008/_matrix/client/versions
jq -e '.versions | type == "array" and length > 0' /root/zorro-import/matrix-versions.json
curl --fail --silent --show-error http://127.0.0.1:8008/health
curl --fail --silent --show-error --output /dev/null http://127.0.0.1:5599/
curl --fail --silent --show-error --output /dev/null http://127.0.0.1:5066/
```

Check the final effective generated Synapse config, not just copied files:
`server_name=matrix.laufin.online`, the **same signing key bytes**, the restored
three secrets, only the client listener, an empty federation whitelist, original
registration/token rules and media-retention settings. The module disables URL
previews, matching the source's unset upstream default rather than the NixOS
module's enabled default. Do not introduce federation, SMTP or registration changes.

From the **existing tunnel connector's network**, test zorro's three origin ports.
The previously audited Banana Pi connector (`192.168.5.5`) was in the DMZ with
specific permits to **`192.168.2.201`**, not arbitrary new server addresses. Re-read
the current router rules and, with separate approval, prepare narrow equivalent
TCP permits to `<ZORRO_IP>` on `8008`, `5599`, and `5066`. Keep the old permits for
rollback. Do not open the entire DMZ→Servers path or assume these historical rules
are the current router state. No router change is part of this repository update.
A curl on zorro alone does not prove connector reachability, firewall rules or
Proxmox bridge access. Preserve the production Host and X-Forwarded-Proto headers
in private origin checks. Do not change client URLs to raw IPs to test session
continuity; use an isolated proxy override that keeps the original HTTPS hostname.

Acceptance checks with existing user sessions (keep tokens/passwords out of logs):

- Matrix: existing access token `/whoami`, existing `/sync`, rooms and old media;
  existing devices, cross-signing/backup records and encrypted history remain.
  Server E2EE state does not replace a user's client-held recovery keys.
- OtterWiki: old signed browser session, account/permissions, page attachments,
  full Git history, configuration and email/integration settings from its DB.
- Kavita: old JWT session, existing library IDs, bookmarks, reading progress,
  covers and opening actual books from `/ttrpgs` without rescanning as a new library.
- Confirm federation is still unavailable and PostgreSQL is not LAN-exposed.

Do not accept a health page or login form alone as proof that accounts/sessions
survived. During the final validation, use read-only checks before accepting
production writes. Do not register new admins or regenerate session/signing keys.

## 6. Switch only the Cloudflare origin addresses

In the **existing** tunnel configuration, replace only the origin address for
routes currently pointing at `192.168.2.201` on these ports:

| Existing origin | New origin |
| --- | --- |
| `http://192.168.2.201:8008` | `http://<ZORRO_IP>:8008` |
| `http://192.168.2.201:5599` | `http://<ZORRO_IP>:5599` |
| `http://192.168.2.201:5066` | `http://<ZORRO_IP>:5066` |

Read the actual route records first; preserve any scheme or origin options that
differ from these HTTP examples. Preserve all public hostname/path matchers,
Cloudflare Access app/policy/cookie configuration, Host overrides and DNS records.
If several connectors serve the same tunnel, ensure every connector can reach
zorro and receives the same origin configuration. Do not point different connectors
at old and new writable databases as an accidental load-balancer.

Verify each saved route by reading it back, then check from outside the LAN with
the **same logged-in clients**. Matrix long-polls/WebSockets may reconnect. Check
for redirect loops, mixed-content URLs, unexpected login prompts and startup errors.
Only then unmask/start Comin on zorro:

```sh
sudo systemctl unmask --runtime comin.service
sudo systemctl start comin.service
```

Keep CT100, its old images/data and the verified final exports intact and stopped
for an agreed retention window. Do not delete the old cluster or change CT100's
boot/restart settings as part of this repository change. Decide separately how to
prevent an accidental old-guest/application restart after cutover.

## Rollback

**Before production writes reach zorro:** stop the three new applications, remove
`/var/lib/zorro/restore-complete`, return the exact recorded tunnel origins/options to
CT100, and start the original three application containers. Verify the original
public sessions and service responses. PostgreSQL and Portainer on CT100 should
still be running. Keep the failed candidate/export for diagnosis.

**After zorro accepts writes:** never simply repoint at the stale CT100 databases.
Freeze new writes, back up zorro, and decide whether to repair forward or perform a
verified compatible reverse migration. New Synapse/Kavita schemas might not be
readable by the old binaries; do not overwrite old data or downgrade in place.
A tunnel-only rollback at that point can lose messages, edits and reading progress.

## Reference behavior

- [Synapse PostgreSQL setup](https://element-hq.github.io/synapse/latest/postgres.html)
- [Synapse backup requirements](https://element-hq.github.io/synapse/latest/usage/administration/backups.html)
- [OtterWiki installation and persistent data](https://otterwiki.com/Installation)
- [Kavita native upgrade requirements](https://wiki.kavitareader.com/installation/updating/updating-native/)

The source of truth for Nix options is the **pinned** nixpkgs module, not a newer
online option search. This runbook is preparation: its export/restore and cutover
commands must be exercised in rehearsal before claiming a completed migration.
