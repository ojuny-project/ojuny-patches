name: Cross-platform build
id: patch-cross-platform-build
tags: development, system, hardware
description: Enables x86_64 and aarch64 build compatibility on the opposite host by configuring binfmt emulation, Nix extra-platforms, and sandbox paths, using QEMU for aarch64 builds on x86_64 and FEX for x86_64 builds on aarch64.
dependencies:
version: 1

# Cross-platform build

This patch lets an Ojuny device build store items for the other supported
platform so they can be pre-built and distributed through a cache. It does not
run the built items on the host.

## What this patch configures

- On `x86_64-linux`, selecting `aarch64` adds `aarch64-linux` to
  `boot.binfmt.emulatedSystems`. NixOS adds the QEMU binfmt registration,
  `extra-platforms`, and sandbox paths needed by `nix build`.
- On `aarch64-linux`, selecting `x86_64` registers FEX x86_64 binfmt handlers
  with the package from `inputs.nixpkgs-fexwrapped`, adds `x86_64-linux` and
  `i686-linux` to `nix.settings.extra-platforms`, and adds `/run/binfmt` and the
  FEX package to `nix.settings.extra-sandbox-paths`.
- When the FEX input or package is unavailable, the aarch64 host falls back to
  QEMU binfmt for `x86_64-linux`.
- Selecting the current host platform has no effect.

## Options

- `ojuny.patch.cross-platform-build.enable`: turns the patch on. Default
  `false`.
- `ojuny.patch.cross-platform-build.x86_64`: build compatibility for
  `x86_64-linux`. Default `false`.
- `ojuny.patch.cross-platform-build.aarch64`: build compatibility for
  `aarch64-linux`. Default `false`.

## Requirements

- The host is `x86_64-linux` or `aarch64-linux`.
- On aarch64 with x86_64 selected, `nixpkgs-fexwrapped` is present in the host
  flake for FEX binfmt. Without it, the patch uses QEMU binfmt.
- Binary caches and a matching remote builder remain the normal Nix mechanisms
  for distributing and building store items.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-cross-platform-build`.
3. Rebuild again.

## Upstream

- FEX x86_64 binfmt registration and QEMU binfmt emulated systems.
