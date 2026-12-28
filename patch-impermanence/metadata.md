name: Impermanence
id: patch-impermanence
tags: system, storage
description: Imports the impermanence flake input module and enables hidden mounts for a configurable persist path under environment.persistence, with a switch and an assertion that the impermanence input is present in the host flake.
dependencies:
inputs: impermanence
version: 1

# Impermanence

Enabling the Impermanence patch imports the upstream impermanence NixOS module
from the `impermanence` flake input and turns on `hideMounts` for one persist
path. The patch is off by default. It does not itself create the persistent
filesystem, convert the root filesystem, or declare which paths are persisted;
those come from the host configuration and from the upstream module. The main
tradeoff is that the patch fails evaluation when the flake input is missing, so
the input must be added before the option is switched on. Removal drops the
upstream import as well, so a host that keeps using impermanence afterwards must
carry both the import and `hideMounts` in its own configuration.

## What this patch installs

- The NixOS module from `inputs.impermanence.nixosModules.impermanence`, imported
  only when the input is present.
- `environment.persistence."<persistPath>".hideMounts = true` when the patch is
  enabled, which sets the upstream `hideMounts` flag for that persist path.
- An assertion that fails when `ojuny.patch.impermanence.enable` is true and
  `inputs.impermanence` is absent, with a message naming
  `github:nix-community/impermanence`.

## Options

- `ojuny.patch.impermanence.enable`: master switch, off by default.
- `ojuny.patch.impermanence.persistPath`: mount point that contains the
  persisted paths, default `/persist`. The value becomes the attribute name
  under `environment.persistence`.

## Requirements

- The host flake must provide an `impermanence` input from
  `github:nix-community/impermanence`. The metadata lists it as an input.
- A filesystem must be mounted at `persistPath`, and the host configuration
  must define the paths to persist under that attribute. The patch adds only
  `hideMounts`.
- No unfree packages or additional core services are needed.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-impermanence`.
3. Rebuild again.

## Upstream

- impermanence, `github:nix-community/impermanence`, through
  `inputs.impermanence.nixosModules.impermanence`.
- No nixpkgs package attributes are referenced by the module.
