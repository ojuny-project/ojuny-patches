name: Kernel parameters
id: patch-kernel-config
tags: system, hardware
description: Validates extra kernel command-line parameters against an allowed character pattern, warns when init, root, or resume parameters are present, appends accepted parameters to boot.kernelParams, and exports the assembled command line through /etc/ojuny/kernel-params and system.build.ojunyKernelCommandLine.
dependencies:
version: 1

# Kernel parameters

Enabling the Kernel parameters patch adds a validated list of extra kernel
command-line parameters and appends it to `boot.kernelParams`. Entries are
checked against a character pattern before the build proceeds, and boot-critical
names are reported as warnings rather than rejected. The patch is off by
default. The tradeoff is that an accepted parameter is applied to the next
generation with no further review, so a wrong value can affect boot and an older
generation should be kept available. The module adds no parameter source of its
own beyond the list under `ojuny.kernel.params`, while the exported file reflects
the full assembled `boot.kernelParams`. Parameters that must survive removal
have to be declared in the host configuration.

## What this patch installs

- The option `ojuny.kernel.params`, appended with `lib.mkAfter` to
  `boot.kernelParams` when the patch is enabled.
- An assertion that rejects any parameter failing the pattern
  `[A-Za-z0-9_][A-Za-z0-9_.-]*(=[A-Za-z0-9_.,:/@%+~=-]*)?`, with a message
  listing each invalid entry.
- A warning when a parameter starts with `init=`, `root=`, or `resume=`, naming
  the boot-critical entries.
- The file `/etc/ojuny/kernel-params`, containing the assembled
  `boot.kernelParams` joined by spaces with a trailing newline.
- `system.build.ojunyKernelCommandLine`, set to the same assembled command line.
- The internal, read-only options `ojuny.kernel.invalidParams` and
  `ojuny.kernel.commandLine`, which expose the validation result and the
  assembled line to other modules.

## Options

- `ojuny.patch.kernel-config.enable`: master switch, off by default.
- `ojuny.kernel.params`: list of strings, empty by default. Each entry is a bare
  name or `name=value`; the GUI shows it as a list with one parameter per row.
- `ojuny.kernel.invalidParams`: internal read-only list of the entries that fail
  validation, defaulting to the computed result.
- `ojuny.kernel.commandLine`: internal read-only string of the assembled
  command line, defaulting to the computed result.

## Requirements

- No extra hardware, flake inputs, or core services beyond a standard Ojuny
  system.
- Parameter names may use letters, digits, underscore, dot, and hyphen; values
  may additionally use comma, colon, slash, at sign, percent, plus, tilde, and
  equals. Anything else fails the assertion.
- Boot-critical parameters are accepted but warned about; keep an older
  generation in the boot menu before adding them.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-kernel-config`.
3. Rebuild again.

## Upstream

- No upstream project or nixpkgs package attribute is used. The module only
  writes NixOS boot options and an `/etc` file.
