name: Hooks
id: patch-hooks
tags: system
description: Installs typed pre-rebuild, post-boot, and post-update lifecycle hooks with argv commands, run order, timeouts, retries, failure policy, and optional user switching, plus per-attempt logs with retention, a prune timer, and an ojuny-rebuild wrapper that records a degraded generation on failure.
dependencies:
version: 1

# Hooks

Enabling the Hooks patch adds a typed lifecycle system for commands that run
before a rebuild, at boot, and after a successful update. Each hook is
declared as an attribute with an argv command, run order, timeout, retry count,
failure policy, and optional user switch. The patch generates a runner, one
systemd oneshot unit per enabled hook, a dispatcher, and an `ojuny-rebuild`
wrapper that fires the events and records a degraded generation when an
aborting post-update hook fails. It is off by default. The main limitation is
that pre-rebuild and post-update hooks only run when rebuilds are started
through `ojuny-rebuild`; calling `nixos-rebuild` directly bypasses them, and the
module emits a warning when those events are configured.

## What this patch installs

- `ojuny-hook-runner`, which locks per event and hook, applies the timeout,
  retries with a delay, captures stdout and stderr, and writes one log file per
  attempt.
- One oneshot systemd unit per enabled hook, named
  `ojuny-hook-<event>-<hook>.service`, with a start timeout derived from the
  hook timeout, retry count, and retry delay.
- `ojuny-hooks-run`, the dispatcher that runs hooks in order and honours each
  hook's `abort` or `continue` failure policy, with a guard against recursive
  calls from inside a hook.
- `ojuny-hooks-status`, which prints the recorded status of every hook and any
  degraded-generation marker.
- `ojuny-hooks-clean`, which deletes log files older than the retention period
  and removes empty log directories.
- `ojuny-hooks-pending`, which runs post-update hooks left pending by a `boot`
  rebuild and writes the degraded marker when they fail.
- `ojuny-rebuild`, a wrapper around `nixos-rebuild` that runs pre-rebuild hooks,
  records the previous generation, runs post-update hooks for `switch` and
  `test`, and defers post-update hooks to the next boot after `boot`.
- `ojuny-hooks-postboot.service`, created only when post-boot hooks exist and
  wanted by `multi-user.target`, plus `ojuny-hooks-pending-postupdate.service`
  for post-update hooks deferred by a `boot` rebuild.
- `ojuny-hooks-prune.service` and the daily persistent
  `ojuny-hooks-prune.timer`.
- Tmpfiles entries for the log directory at `/var/log/ojuny/hooks` with mode
  `0750`, and for `/var/lib/ojuny/hooks` plus its `status` subdirectory.
- Status, lock, previous-generation, pending, and degraded files under
  `/var/lib/ojuny/hooks`.

## Options

- `ojuny.patch.hooks.enable`: master switch, off by default.
- `ojuny.patch.hooks.events.preRebuild`, `.postBoot`, `.postUpdate`: attribute
  sets keyed by hook name. All three are empty by default; hooks named in the
  set run only when their own `enable` is true.
- Per-hook fields: `command` (argv list, empty by default), `order` (100),
  `as` (`root` or `user`, default `root`), `user` (null), `timeoutSeconds`
  (30), `retries` (0), `retryDelaySeconds` (5), `onFailure` (`abort` or
  `continue`, default `abort`), `environment` (empty), and `enable` (true).
- `ojuny.patch.hooks.logging.directory`: root directory for per-attempt logs,
  default `/var/log/ojuny/hooks`.
- `ojuny.patch.hooks.logging.retainDays`: age at which the daily prune removes
  logs, default 30.
- `ojuny.patch.hooks.logging.includeCommand`: writes the argv list into each
  attempt log; false by default because arguments can contain secrets.
- `ojuny.patch.hooks.rollback.markDegraded`: writes the previous generation to
  the degraded marker when an aborting post-update hook fails, default true.

## Requirements

- No extra hardware, flake inputs, or core services beyond a standard Ojuny
  system.
- Rebuilds must be started with `ojuny-rebuild` for the pre-rebuild and
  post-update events to fire. A direct `nixos-rebuild` call skips them.
- A hook with `as = "user"` needs a non-empty `user` that exists in
  `users.users`; assertions reject an unknown user.
- Every enabled hook needs a non-empty argv list whose first element is not an
  empty string, hook names must match `[A-Za-z0-9][A-Za-z0-9_-]*`, environment
  variable names must match `[A-Za-z_][A-Za-z0-9_]*`, and the log directory
  must be absolute.
- A failing aborting post-update hook exits with status 2 and prints the
  previous generation and the rollback command.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-hooks`.
3. Rebuild again.

## Upstream

- nixpkgs packages `coreutils`, `findutils`, `gnugrep`, `util-linux`, and
  `systemd`, plus the `nixos-rebuild` package.
- No third-party project is used beyond systemd and the NixOS tooling.
