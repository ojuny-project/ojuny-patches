name: Home snapshots
id: patch-home-snapshots
tags: storage, system
description: Adds the restic package and a systemd service and timer that back up /home paths to a restic repository, with configurable schedule, excludes, retention counts, repository path, and a password file generated with openssl when missing.
dependencies:
version: 1

# Home snapshots

Enabling this patch installs restic and schedules a oneshot service that backs up
paths under `/home` into a restic repository. The timer runs hourly, daily or
weekly, keeps a daily, weekly and monthly retention policy, and prunes old
snapshots on every run. The repository and its password file are created on the
first run if they are missing; the password is generated with `openssl rand`. The
patch is off by default. The main limitations are that the snapshot set is
restricted to `/home`, the default repository is a local directory on the same
machine, and the generated password file is not itself backed up by the patch,
so losing it makes the repository unreadable.

## What this patch installs

- `pkgs.restic` in the system packages.
- The oneshot systemd service `restic-home`, with `RESTIC_REPOSITORY` and
  `RESTIC_PASSWORD_FILE` taken from the options.
- A pre-start step that creates the repository directory and the password file
  directory with mode 0700, and writes a new base64 password with
  `openssl rand -base64 32` when the password file is absent.
- A main script that runs `restic init` when `restic snapshots` fails, then
  `restic backup --tag ojuny-home` over the configured paths and excludes, then
  `restic forget --tag ojuny-home` with the daily, weekly and monthly counts and
  `--prune`.
- The timer `restic-home`, wanted by `timers.target`, with `OnCalendar` set to
  `hourly`, `daily` or `weekly` and `Persistent = true` so a missed run catches
  up after boot.
- No restore command; restic itself is on the system path for manual restores.

## Options

- `ojuny.patch.home-snapshots.enable` (false): the master switch.
- `ojuny.patch.home-snapshots.repository` (`"/var/lib/ojuny/home-restic"`): the
  restic repository path.
- `ojuny.patch.home-snapshots.passwordFile`
  (`"/var/lib/ojuny/home-restic-password"`): the password file path, generated
  when missing.
- `ojuny.patch.home-snapshots.paths` (`[ "/home" ]`): the snapshot set.
- `ojuny.patch.home-snapshots.exclude` (`**/.cache`, `**/.local/share/Trash`,
  `**/node_modules`, `**/.gradle`, `**/.npm`): patterns passed as
  `--exclude` arguments.
- `ojuny.patch.home-snapshots.schedule` (`"daily"`): `hourly`, `daily` or
  `weekly`.
- `ojuny.patch.home-snapshots.keepDaily` (7), `.keepWeekly` (4) and
  `.keepMonthly` (6): retention counts for `restic forget`.

## Requirements

- Every path in `paths` must be `/home` or below it; an assertion rejects
  anything else.
- A non-empty `repository` and `passwordFile`, both enforced by assertions.
- Free space at the repository location. The default is a local path under
  `/var/lib/ojuny` on the same machine, not an external target.
- The service runs as root and creates the repository directory itself; a
  repository URI instead of a filesystem path is not handled by that step.
- Keep your own copy of the password file; without it the repository cannot be
  opened.
- No unfree packages and no extra flake input.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-home-snapshots`.
3. Rebuild again.

Existing snapshots and the repository stay on disk after removal.

## Upstream

- restic (`pkgs.restic`).
- OpenSSL (`pkgs.openssl`) for password generation.
- systemd timers and services.
