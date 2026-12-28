name: Databases
id: patch-databases
tags: containers, development
description: Runs PostgreSQL 17 by default, plus optional MariaDB 11.4 and Redis 7, as local Docker containers on loopback ports, generates and stages passwords under a root credential directory, and installs ojuny-pg, ojuny-mysql, ojuny-redis and ojuny-db-password connection presets.
dependencies:
version: 1

# Databases

Enabling this patch runs local database servers as Docker containers managed by
`virtualisation.oci-containers`. The patch is off by default, and once it is on
PostgreSQL 17 is enabled while MariaDB 11.4 and Redis 7 are opt-in. Ports are
published only on `127.0.0.1`, and passwords are generated and staged under a
root credential directory. The stack is meant for local development, and it
leaves its Docker volumes and credential directory behind when the patch is
removed.

## What this patch installs

- Docker: `virtualisation.docker.enable` and `enableOnBoot` default to true when
  at least one engine is enabled, and the oci-containers backend defaults to
  `docker`.
- The `ojuny-postgres` container from `docker.io/library/postgres:17`, mapped
  by default from `127.0.0.1:5432`, with a named data volume and a read-only
  password secret.
- The `ojuny-mariadb` container from `docker.io/library/mariadb:11.4`, mapped
  by default from `127.0.0.1:3306`, with a data volume and separate user and
  root password secrets.
- The `ojuny-redis` container from `docker.io/library/redis:7-alpine`, mapped
  by default from `127.0.0.1:6379`, with a data volume and a generated
  `redis.conf` that sets append-only mode and `requirepass`.
- The `ojuny-databases-credentials` oneshot service, which creates
  `/var/lib/ojuny/databases` and stages passwords under
  `/run/ojuny-databases/<engine>` for the credential group. Generated passwords
  come from `openssl rand -hex 24`.
- Client tools `pkgs.postgresql`, `pkgs.mariadb`, and `pkgs.redis` for the
  enabled engines.
- Connection presets `ojuny-pg`, `ojuny-mysql`, and `ojuny-redis`, plus
  `ojuny-db-password postgres|mariadb|mariadb-root|redis` for reading a staged
  password.

## Options

- `ojuny.patch.databases.enable`: master switch, default `false`.
- `ojuny.patch.databases.credentialDir`: root-only directory for generated
  passwords, default `/var/lib/ojuny/databases`.
- `ojuny.patch.databases.credentialGroup`: group that can read staged passwords
  in `/run/ojuny-databases`, default `wheel`.
- `ojuny.patch.databases.postgres.enable`: default `true`. `.postgres.port`
  defaults to `5432`, `.postgres.user` and `.postgres.database` default to
  `ojuny`, and `.postgres.passwordFile` defaults to empty, which generates one.
- `ojuny.patch.databases.mariadb.enable`: default `false`. `.mariadb.port`
  defaults to `3306`, `.mariadb.user` and `.mariadb.database` default to
  `ojuny`, and the user and root password files default to empty.
- `ojuny.patch.databases.redis.enable`: default `false`. `.redis.port` defaults
  to `6379`, and `.redis.passwordFile` defaults to empty.
- Hidden advanced options set the container image and Docker volume name per
  engine.

## Requirements

- `virtualisation.docker.enable` must be true when any engine is enabled; the
  assertion fails if Docker is explicitly disabled. The oci-containers backend
  must be `docker`.
- Custom password files must be absolute paths outside the Nix store, must be
  mode 0400 or 0600, and must not be empty.
- The Redis password must contain only letters and digits, because it is written
  into `redis.conf`; generated hex passwords satisfy this.
- Members of `credentialGroup` can read the staged passwords and are
  administrator-equivalent. The default group is `wheel`.
- `credentialDir` must be an absolute path other than `/` and outside the Nix
  store, and systemd waits for its mount before staging credentials.
- No patch dependencies, extra flake inputs, unfree packages, or service
  conflicts beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-databases`.
3. Rebuild again.

## Upstream

- PostgreSQL 17, MariaDB 11.4, and Redis 7 container images from Docker Hub.
- NixOS `virtualisation.docker` and `virtualisation.oci-containers`.
- `psql` from PostgreSQL, the MariaDB client, and `redis-cli` from nixpkgs.
- OpenSSL for password generation and systemd for credential staging.
