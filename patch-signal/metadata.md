name: Signal
id: patch-signal
tags: apps
description: Signal Desktop installed from nixpkgs with optional extra launch flags, default handling for sgnl and signalcaptcha URI schemes, and registration in desktop.ojuny.defaultApps for launcher and default-app resolution.
dependencies:
version: 1

# Signal

Enabling this patch installs Signal Desktop from nixpkgs as a system package
and wires it into the desktop. Optionally it wraps the binary with extra launch
flags, sets Signal as the handler for `sgnl://` and `signalcaptcha://` links,
and adds the package to `desktop.ojuny.defaultApps`. The patch is off by
default. The desktop file ID depends on the Signal version: releases before
8.0.0 ship `signal-desktop.desktop` and later releases ship `signal.desktop`,
and the module derives the value from `cfg.package.version`. When extra flags
are set the package is replaced by a `symlinkJoin` wrapper, so an expired
nixpkgs `signal-desktop` still has to be overridden through the package option.

## What this patch installs

- Signal Desktop in `environment.systemPackages`, from
  `ojuny.patch.signal.package`, which defaults to `pkgs.signal-desktop`.
- When `extraFlags` is non-empty, a `pkgs.symlinkJoin` named
  `signal-desktop-<version>` that wraps `$out/bin/signal-desktop` with
  `--add-flags` for each non-empty entry.
- `xdg.mime.defaultApplications` entries for `x-scheme-handler/sgnl` and
  `x-scheme-handler/signalcaptcha`, both pointing at the selected desktop file,
  when default URI handling is on.
- A `desktop.ojuny.defaultApps` entry with the Signal package when the launcher
  toggle is on.
- An assertion that `ojuny.patch.signal.desktopFile` ends in `.desktop`.

## Options

- `ojuny.patch.signal.enable`: turns the patch on. Default `false`.
- `ojuny.patch.signal.setDefaultUriHandler`: sets Signal as the handler for
  `sgnl://` and `signalcaptcha://` links. Default `true`.
- `ojuny.patch.signal.addToDefaultApps`: adds Signal to
  `desktop.ojuny.defaultApps`. Default `true`.
- `ojuny.patch.signal.package`: Signal Desktop package. Default
  `pkgs.signal-desktop`, exposed as a hidden advanced field in the GUI.
- `ojuny.patch.signal.extraFlags`: extra arguments passed to `signal-desktop`,
  for example `--ozone-platform=x11`. Default `[ ]`, hidden advanced field.
- `ojuny.patch.signal.desktopFile`: desktop file ID used for URI defaults,
  derived as `signal-desktop.desktop` below version 8.0.0 and `signal.desktop`
  from 8.0.0 on. Not exposed in the frontend menu.

## Requirements

- The host must declare the `desktop.ojuny.defaultApps` option; the patch
  assigns it directly when the launcher toggle is on.
- `extraFlags` replaces the package with a wrapper, so a newer nixpkgs has to be
  supplied through `ojuny.patch.signal.package` when the host package is
  expired.
- `desktopFile` must end in `.desktop` or evaluation fails on the assertion.
- No extra flake inputs or unfree packages beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-signal`.
3. Rebuild again.

## Upstream

- Signal Desktop, as the nixpkgs attribute `signal-desktop`.
- `makeWrapper` and `symlinkJoin` from nixpkgs for the extra-flags wrapper.
