name: Ojuny Pro Desktop
id: patch-ojuny-pro-desktop
tags: desktop, system
description: Installs the Ojuny Pro GNOME desktop from the ojuny-pro-desktop flake input alongside the normal Ojuny session, with limited test controls for layout preset, wallpaper and Stylix theming while keeping the normal display manager and default session.
dependencies:
inputs: ojuny-pro-desktop
version: 1

# Ojuny Pro Desktop

Enabling this patch adds the GNOME desktop from `ojuny-pro-desktop` next to the
normal MangoWM and Dux Modular Shell Ojuny session. The patch is off by default.
It keeps the existing display manager and forces
`services.displayManager.defaultSession` to `ojuny` with `lib.mkForce`, so the
normal Ojuny session stays the default and the Pro GNOME session is selected
from the session picker.

The patch exposes only the desktop settings needed for testing: layout preset,
bundled wallpaper and Stylix theming. The full `desktop.ojuny.pro.*` option
surface remains available in Nix when the input is present.

## What this patch installs

- The `ojuny-pro-desktop` NixOS module from
  `inputs.ojuny-pro-desktop.nixosModules.ojuny-pro-desktop-base` when available,
  falling back to `nixosModules.default` on older inputs.
- `desktop.ojuny.pro.enable = true`, adding GNOME, its session package, the
  reviewed extension packages, the dconf profile and the security defaults.
- `desktop.ojuny.pro.preset` set from `ojuny.patch.ojuny-pro-desktop.preset`.
- `desktop.ojuny.pro.wallpaper.preset` set from
  `ojuny.patch.ojuny-pro-desktop.wallpaper`.
- `desktop.ojuny.pro.stylix.enable` set from
  `ojuny.patch.ojuny-pro-desktop.stylix`.
- `desktop.ojuny.pro.gdm.enable = false` so the normal Ojuny display manager
  and greeter stay in place; GNOME provides its session package for the
  existing picker.
- `services.displayManager.defaultSession = lib.mkForce "ojuny"` so the
  normal Ojuny session remains the default.

## Options

- `ojuny.patch.ojuny-pro-desktop.enable`: turns the patch on. Default `false`.
- `ojuny.patch.ojuny-pro-desktop.preset`: `default`, `windows-like` or
  `macos-like`. Default `default`.
- `ojuny.patch.ojuny-pro-desktop.wallpaper`: `default`, `floyd`, `stripes`,
  `waves`, `abstract`, `retro`, `logo` or `city`. Default `default`.
- `ojuny.patch.ojuny-pro-desktop.stylix`: enable Stylix theming for the Pro
  session with override priority over host Stylix settings. Default `true`.

## Requirements

- The host flake must provide `inputs.ojuny-pro-desktop` from
  `github:ojuny-project/ojuny-pro-desktop`; the assertion fails without it.
- The host must import the Stylix NixOS module, as the mainline Ojuny template
  does. The patch uses `nixosModules.ojuny-pro-desktop-base` when available so
  it does not import a second Stylix module. For an older `ojuny-pro-desktop`
  input that lacks that output, set
  `inputs.ojuny-pro-desktop.inputs.stylix.follows = "stylix"` and update the
  patch to use an input that exposes the base module.
- The normal Ojuny desktop stays enabled and owns the display manager and
  default session. The patch does not enable GDM.
- With `ojuny.patch.ojuny-pro-desktop.stylix` off, the host Stylix theme applies.
  Enabling the toggle applies the Pro Google Dark palette, selected wallpaper
  and dark polarity with force priority so they override host Stylix settings.
- No extra host assumptions beyond a standard Ojuny template.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-ojuny-pro-desktop`.
3. Rebuild again.

## Upstream

- Ojuny Pro Desktop, `github:ojuny-project/ojuny-pro-desktop`, through its
  `nixosModules.default`.
- GNOME and the pinned nixpkgs GNOME extension packages, through the Pro
  desktop module.
