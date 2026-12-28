name: Multi-kernel
id: patch-multi-kernel
tags: system, hardware
description: Selects the default kernel from default, latest, lts, zen, or hardened package sets, optionally builds kernel specialisations for additional boot menu entries, and sets systemd-boot or GRUB generation limits with a configurable kernel list and generation count.
dependencies:
version: 1

# Multi-kernel

Enabling the Multi-kernel patch forces `boot.kernelPackages` to the package set
chosen by name, so the next generation boots a different kernel. With multi-boot
enabled it also builds one specialisation per extra kernel, which gives each
extra kernel a separate boot menu entry without changing the base generation.
The patch is off by default. It selects and builds kernel sets but does not
install firmware, microcode, or out-of-tree modules, and it needs a reboot before
the running kernel changes. Kernel specialisations and extra generations consume
space on `/boot`, so the generation limit should be lowered on a small EFI
partition.

## What this patch installs

- `boot.kernelPackages`, set with `lib.mkForce` to
  `ojuny.patch.multi-kernel.kernelPackages.<selected>`.
- Kernel specialisations named `kernel-<name>` for every entry in `kernels`
  other than the selected one, created only when `multiBoot` is true.
- `boot.loader.systemd-boot.configurationLimit` and
  `boot.loader.grub.configurationLimit`, set with `lib.mkDefault` to
  `generationLimit` when `multiBoot` is true and the matching loader is
  enabled.
- Kernel package sets under the default `kernelPackages` attribute: `default`
  from `pkgs.linuxPackages`, `latest` from `pkgs.linuxPackages_latest`, `lts`
  from `pkgs.linuxPackages_lts`, `zen` from `pkgs.linuxPackages_zen`, and
  `hardened` from `pkgs.linuxPackages_hardened` when that attribute exists.
- A fallback for `lts` to `pkgs.linuxPackages_6_12` when
  `pkgs.linuxPackages_lts` is not available.

## Options

- `ojuny.patch.multi-kernel.enable`: master switch, off by default.
- `ojuny.patch.multi-kernel.selected`: kernel set for the generation that boots
  by default; one of `default`, `latest`, `lts`, `zen`, and `hardened` when
  available, default `default`. The GUI dropdown offers the first four.
- `ojuny.patch.multi-kernel.multiBoot`: build specialisations for the extra
  kernels, default false.
- `ojuny.patch.multi-kernel.kernels`: kernel sets to expose when `multiBoot` is
  true, default `[ "default" "latest" ]`. The selected kernel is the base
  generation and is not duplicated.
- `ojuny.patch.multi-kernel.generationLimit`: boot menu generations kept when
  `multiBoot` is true, default 5.
- `ojuny.patch.multi-kernel.kernelPackages`: attribute set of kernel package
  sets keyed by selector name, defaulting to the sets above. Overriding a value
  replaces the kernel behind that name, and the keys must match the selector
  names.

## Requirements

- No extra flake inputs or unfree packages beyond a standard Ojuny system.
- A reboot is required before the selected kernel is running; the option only
  changes the next generation.
- `multiBoot` needs a boot loader and free space on `/boot` for each
  specialisation and kept generation.
- Assertions require `selected` and every entry in `kernels` to exist in
  `kernelPackages`, `kernels` to contain no duplicates, and `generationLimit` to
  be at least 1.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-multi-kernel`.
3. Rebuild again.

## Upstream

- nixpkgs kernel package sets `linuxPackages`, `linuxPackages_latest`,
  `linuxPackages_lts`, `linuxPackages_zen`, `linuxPackages_hardened`, and
  `linuxPackages_6_12`.
- The Linux kernel, built through those nixpkgs attributes.
