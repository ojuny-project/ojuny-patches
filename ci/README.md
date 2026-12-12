# ojuny-patches CI targets

`ci/checks` runs the product checks plus the checks in
`tests/light-nix/default.nix`.

There is no `ci/build` target. This repository has no packages or NixOS
configurations, so an aggregate build job would be empty.

`ci/checks` exposes one job per system: `hydraJobs.<system>.full` for
`x86_64-linux` and `aarch64-linux`.

## x86-only checks

Three checks handle x86-only packages and are system-aware:

- `patch-advanced-hardware-tools` 1.20 asserts `services.thermald`. nixpkgs
  `thermald` 2.5.13 declares
  `meta.platforms = [ "x86_64-linux" "i686-linux" ]`, so evaluating the enabled
  service on aarch64 fails. The check is skipped on aarch64.
- `patch-audio-advanced` 1.9 asserts `wineasio` and `wine`. The module only
  installs them on x86_64 and asserts `WineASIO is only packaged for
  x86_64-linux`. On aarch64 the check asserts that the module rejects the
  option.
- `patch-battlenet` 1.15 asserts `hardware.graphics.enable32Bit`. The module
  sets it only on x86_64, where 32-bit graphics libraries exist. On aarch64 the
  check asserts the option stays disabled.

Every other check runs on both systems.

## Run locally

Build the aggregate from inside the target directory:

```sh
cd ci/checks
nix build .#hydraJobs.x86_64-linux.full
```

Use `aarch64-linux` in place of `x86_64-linux` for the other system. An aarch64
build needs an aarch64 builder in `nix.buildMachines`; evaluation does not.

## Check the target shape without building

```sh
nix eval --option allow-import-from-derivation true --option pure-eval true \
  --option flake-registry "" --no-write-lock-file \
  "git+file://$PWD?dir=ci/checks#hydraJobs" --apply builtins.attrNames
```

The result is `[ "aarch64-linux" "x86_64-linux" ]`.

## Lock file

`ci/<target>/flake.lock` is generated once with `nix flake lock` inside the
target directory. It locks `target` to `path:../..` with no `narHash`, `rev` or
`lastModified`, so a parent source change stays visible without a lock update.
Do not run `nix flake update` and do not edit the lock.
