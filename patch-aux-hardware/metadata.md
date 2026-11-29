name: Auxiliary hardware
id: patch-aux-hardware
description: Enables OpenTabletDriver and uinput through the hardware.opentabletdriver and hardware.uinput options. The single tablet toggle is off until the patch and tablet options are enabled.
dependencies:
version: 2

# Auxiliary hardware

Enabling this patch adds drawing tablet support through OpenTabletDriver and
turns on the uinput kernel interface the driver uses. The patch is off by
default, and its single tablet switch is off as well, so nothing changes until
both the patch and the tablet option are enabled. The patch itself only toggles
two NixOS hardware options and leaves installation to the upstream modules.
Tablets that OpenTabletDriver does not support remain unusable, and the patch
installs no tablet configuration of its own.

## What this patch installs

- `hardware.opentabletdriver.enable`, set from the tablet switch, which hands
  the driver package, udev rules, and user service to the nixpkgs module.
- `hardware.uinput.enable`, set from the same switch, which provides the kernel
  input emulation device used by the driver.
- No extra packages, systemd units, or configuration files are written by the
  patch itself.

## Options

- `ojuny.patch.aux-hardware.enable`: master switch, default `false`.
- `ojuny.patch.aux-hardware.tablet`: enables OpenTabletDriver and uinput,
  default `false`. It is only effective while the master switch is on.

## Requirements

- A tablet supported by OpenTabletDriver. The patch does not add device
  definitions or model-specific configuration.
- The base system must provide the nixpkgs `hardware.opentabletdriver` and
  `hardware.uinput` modules, as a standard Ojuny system does.
- No patch dependencies, extra flake inputs, unfree packages, or service
  conflicts beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-aux-hardware`.
3. Rebuild again.

## Upstream

- OpenTabletDriver through the NixOS `hardware.opentabletdriver` module.
- The Linux `uinput` kernel module through `hardware.uinput`.
