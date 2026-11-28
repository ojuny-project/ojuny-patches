name: Home snapshots
id: patch-home-snapshots
description: Adds the restic package and a systemd service and timer that back up /home paths to a restic repository, with configurable schedule, excludes, retention counts, repository path, and a password file generated with openssl when missing.
dependencies:
version: 1
