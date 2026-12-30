name: Psuedoterm Desktop
id: patch-ojuny-psuedoterm-desktop
tags: desktop, system
description: Installs the Psuedoterm desktop from the ojuny-psuedoterm-desktop flake input as an extra session alongside the normal Ojuny desktop, with the cage, foot and zellij session, Stylix theming and the toolkit zsh configuration.
dependencies:
inputs: ojuny-psuedoterm-desktop
version: 1

# Psuedoterm Desktop

Enabling this patch adds the cage, foot and zellij desktop from
`ojuny-psuedoterm-desktop` next to the normal MangoWM and Dux Modular Shell
Ojuny session. The patch is off by default. It keeps the existing display
manager and forces `services.displayManager.defaultSession` to `ojuny` with
`lib.mkForce`, so the normal Ojuny session stays the default and the Psuedoterm
sessions are selected from the session picker.

The patch loads `inputs.ojuny-psuedoterm-desktop.nixosModules.psuedoterm-desktop-base`
with `desktop.psuedoterm.enable = true`, falls back to `nixosModules.default`
on older inputs, and adds the desktop's Home Manager module through
`home-manager.sharedModules`.

## What this patch installs

- The `ojuny-psuedoterm-desktop` NixOS module from
  `inputs.ojuny-psuedoterm-desktop.nixosModules.psuedoterm-desktop-base` when
  available, falling back to `nixosModules.default`.
- `desktop.psuedoterm.enable = true`, registering the `psuedoterm` and
  `psuedoterm-software` Wayland session packages and installing cage, foot and
  zellij.
- The toolkit Stylix theme, CaskaydiaCove Nerd Font, the system foot config and
  the toolkit zsh prompt configuration.
- The Home Manager module that configures foot, zellij with the toolkit theme
  and keybinds, yazi, btop, micro, fastfetch and the Stylix targets.
- `services.displayManager.defaultSession = lib.mkForce "ojuny"` so the normal
  Ojuny session remains the default.

## Options

- `ojuny.patch.ojuny-psuedoterm-desktop.enable`: turns the patch on. Default
  `false`.

## Requirements

- The host flake must provide `inputs.ojuny-psuedoterm-desktop` from
  `github:ojuny-project/ojuny-psuedoterm-desktop`; the assertion fails without
  it.
- The host must import the Stylix NixOS module and Home Manager, as the
  mainline Ojuny template does. The patch uses
  `nixosModules.psuedoterm-desktop-base` when available so it does not import a
  second Stylix module. To avoid duplicate inputs, follow the shared inputs
  from the host flake: `inputs.ojuny-psuedoterm-desktop.inputs.nixpkgs.follows =
  "nixpkgs"`, `inputs.ojuny-psuedoterm-desktop.inputs.home-manager.follows =
  "home-manager"`, `inputs.ojuny-psuedoterm-desktop.inputs.stylix.follows =
  "stylix"` and `inputs.ojuny-psuedoterm-desktop.inputs.flake-parts.follows =
  "flake-parts"`.
- The normal Ojuny desktop stays enabled and owns the display manager and
  default session.
- With the host Stylix theme active, the desktop uses the host palette in the
  Home Manager configuration. The runner package falls back to the
  everforest-dark-hard palette.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-ojuny-psuedoterm-desktop`.
3. Rebuild again.

## Upstream

- Ojuny Psuedoterm Desktop, `github:ojuny-project/ojuny-psuedoterm-desktop`,
  through its `nixosModules.default` and `homeManagerModules.default`.
- The session uses cage, foot, zellij, Stylix, CaskaydiaCove Nerd Font, yazi,
  btop, micro and fastfetch from nixpkgs.
