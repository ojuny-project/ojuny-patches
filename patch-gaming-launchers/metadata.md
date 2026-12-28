name: Gaming Launchers
id: patch-gaming-launchers
tags: gaming
description: Installs Lutris and Heroic Games Launcher with a selectable Wine build, winetricks, optional protontricks, the umu-launcher runtime, hardware graphics, and Proton GE added to Steam Play when Steam is enabled; switches cover each launcher and the Wine tooling.
dependencies:
version: 1

# Gaming Launchers

Enabling this patch installs Lutris and Heroic Games Launcher together with a
system Wine build, `winetricks`, the `umu-launcher` runtime and optional
`protontricks`. It also turns on `hardware.graphics.enable` and can offer Proton
GE to Steam Play. The patch is off by default, and both launchers default to on
once it is enabled. The main limitation is that the launchers download their own
DXVK, VKD3D, Wine and Proton runtimes on first use, so the patch only supplies
the system-level tooling and needs network access the first time a game runs.
Proton GE is added to Steam Play only, never to the system packages, and only
when Steam is already enabled.

## What this patch installs

- `pkgs.lutris` and `pkgs.heroic` according to their switches.
- `pkgs.umu-launcher` and the selected Wine package
  (`pkgs.wineWow64Packages.stable` by default).
- `pkgs.winetricks` and, when enabled, `pkgs.protontricks`.
- `hardware.graphics.enable = true` whenever at least one launcher is on.
- `pkgs.proton-ge-bin` appended to `programs.steam.extraCompatPackages` when
  `protonGE` is on and Steam is enabled.
- No packages at all when both launchers are off; the shared Wine and
  `umu-launcher` packages are gated on the same condition.

## Options

- `ojuny.patch.gaming-launchers.enable` (false): the master switch.
- `ojuny.patch.gaming-launchers.lutris.enable` (true): install Lutris.
- `ojuny.patch.gaming-launchers.heroic.enable` (true): install Heroic for Epic,
  GOG and Amazon titles.
- `ojuny.patch.gaming-launchers.wine.package`
  (`pkgs.wineWow64Packages.stable`): the system Wine build; staging or
  `stableFull` are documented alternatives.
- `ojuny.patch.gaming-launchers.wine.winetricks` (true): install
  `winetricks`.
- `ojuny.patch.gaming-launchers.wine.protontricks` (false): install
  `protontricks`, which needs Steam's runtime.
- `ojuny.patch.gaming-launchers.protonGE` (true): offer Proton GE to Steam Play
  when Steam is enabled.

## Requirements

- Steam enabled through `programs.steam.enable` for Proton GE and for
  `protontricks`; the patch does not enable Steam.
- `hardware.graphics.enable` is set by the patch, but GPU drivers and kernel
  modules still come from the host configuration.
- Network access on first launch, because Lutris and Heroic fetch their runtimes
  themselves.
- No unfree packages and no extra flake input.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-gaming-launchers`.
3. Rebuild again.

## Upstream

- Lutris (`pkgs.lutris`).
- Heroic Games Launcher (`pkgs.heroic`).
- Wine (`pkgs.wineWow64Packages`).
- `winetricks`, `protontricks` and `umu-launcher`.
- Proton GE (`pkgs.proton-ge-bin`) added to Steam Play.
