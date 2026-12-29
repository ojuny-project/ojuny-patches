name: Obunny Desktop
id: patch-obunny-desktop
tags: desktop, system
description: Installs the Obunny desktop from the obunny-desktop flake input as an extra session alongside the normal Ojuny desktop, with controls for the greeter, session helpers, allowlisted applications and an optional nix-settings-gui launcher.
dependencies:
inputs: obunny-desktop
version: 1

# Obunny Desktop

Enabling this patch adds the Obunny desktop from `obunny-desktop` next to the
normal MangoWM and Dux Modular Shell Ojuny session. The patch is off by default.
It keeps the existing display manager and greeter, and forces
`services.displayManager.defaultSession` to `ojuny` with `lib.mkForce`, so the
normal Ojuny session stays the default and the Obunny session is selected from
the session picker.

The patch loads `inputs.obunny-desktop.nixosModules.default` with
`desktop.obunny.enable = true`. It comes without the Obunny GDM greeter by
default: `desktop.obunny.greeter.enable` is set from
`ojuny.patch.obunny-desktop.greeter`, which defaults to `false`, so the mainline
Ojuny greeter continues to own login. Enable the patch option only when GDM
should replace the host greeter.

## What this patch installs

- The `obunny-desktop` NixOS module from
  `inputs.obunny-desktop.nixosModules.obunny-desktop-base` when available,
  falling back to `nixosModules.default` on older inputs.
- `desktop.obunny.enable = true`, adding the `obunny` session package, the
  generated mango, waybar, drawer, power menu, lock, screenshot, clipboard, OSK
  and rotation configuration, and the allowlisted applications.
- `desktop.obunny.greeter.enable` from the patch greeter option, `false` by
  default.
- `desktop.obunny.gnomeApps.enable`, `desktop.obunny.apps`,
  `desktop.obunny.waybar.enable`, `desktop.obunny.drawer.*`,
  `desktop.obunny.powerMenu.enable`, `desktop.obunny.lock.enable`,
  `desktop.obunny.screenshot.enable`, `desktop.obunny.clipboard.enable`,
  `desktop.obunny.osk.enable` and `desktop.obunny.rotation.*` from the matching
  patch options.
- An optional `nix-settings-gui` application entry in the Obunny drawer when
  `ojuny.patch.obunny-desktop.nixSettingsGui` is enabled.
- `services.displayManager.defaultSession = lib.mkForce "ojuny"` so the normal
  Ojuny session remains the default.

## Options

- `ojuny.patch.obunny-desktop.enable`: turns the patch on. Default `false`.
- `ojuny.patch.obunny-desktop.greeter`: enable the Obunny GDM greeter and
  display manager. Default `false`.
- `ojuny.patch.obunny-desktop.stylix`: apply the Obunny Stylix defaults for
  palette, wallpaper, fonts and icons with override priority over host Stylix
  settings. Default `false`, leaving the host Ojuny theme in control.
- `ojuny.patch.obunny-desktop.waybar`: enable the Obunny bottom bar. Default
  `true`.
- `ojuny.patch.obunny-desktop.gnomeApps`: install and allowlist the basic GNOME
  application set. Default `true`.
- `ojuny.patch.obunny-desktop.apps`: extra drawer applications. Each row has
  `package` (a nixpkgs attribute path such as `firefox` or
  `gnome.nautilus`), `desktop`, `icon` and `category`. Default `[]`.
- `ojuny.patch.obunny-desktop.nixSettingsGui`: add `nix-settings-gui` to the
  Obunny drawer. Default `false`.
- `ojuny.patch.obunny-desktop.drawer`: enable the Obunny app drawer. Default
  `true`.
- `ojuny.patch.obunny-desktop.drawerColumns`: drawer icon columns. Default `6`.
- `ojuny.patch.obunny-desktop.drawerIconSize`: drawer icon size in pixels.
  Default `64`.
- `ojuny.patch.obunny-desktop.powerMenu`: enable the Obunny power menu. Default
  `true`.
- `ojuny.patch.obunny-desktop.lock`: enable the Obunny lock screen. Default
  `true`.
- `ojuny.patch.obunny-desktop.screenshot`: enable the Obunny screenshot helper.
  Default `true`.
- `ojuny.patch.obunny-desktop.clipboard`: enable clipboard history. Default
  `true`.
- `ojuny.patch.obunny-desktop.osk`: enable the on-screen keyboard. Default
  `true`.
- `ojuny.patch.obunny-desktop.rotation`: enable auto rotation. Default `true`.
- `ojuny.patch.obunny-desktop.rotationOutputs`: output names for rotation.
  Default `[]`.

## Security

The `nixSettingsGui` option adds `nix-settings-gui` to the Obunny drawer. The
settings GUI can edit the host flake and run the rebuild flow, which effectively
gives the Obunny session full system configuration access. Leave the option off
for a restricted session. The option requires the mainline
`services.nix-settings-gui` module; the patch asserts when it is enabled but the
module is unavailable.

## Requirements

- The host flake must provide `inputs.obunny-desktop` from
  `github:ojuny-project/obunny-desktop`; the assertion fails without it.
- The host must import the Stylix NixOS module, as the mainline Ojuny template
  does. The patch uses `nixosModules.obunny-desktop-base` when available so it
  does not import a second Stylix module. For an older `obunny-desktop` input
  that lacks that output, set `inputs.obunny-desktop.inputs.stylix.follows =
  "stylix"` and `inputs.obunny-desktop.inputs.nixpkgs.follows = "nixpkgs"`.
- The `obunny-desktop` input must provide `desktop.obunny.greeter.enable`.
- The normal Ojuny desktop stays enabled and owns the display manager and
  default session. The patch does not enable GDM unless its greeter option is
  turned on.
- With `ojuny.patch.obunny-desktop.stylix` off, the host Stylix theme applies to
  the session. Enabling the toggle applies the Obunny Stylix palette, wallpaper,
  fonts and icons with force priority so they override host Stylix settings.
- No extra host assumptions beyond a standard Ojuny template.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-obunny-desktop`.
3. Rebuild again.

## Upstream

- Obunny Desktop, `github:ojuny-project/obunny-desktop`, through its
  `nixosModules.default`.
- The Obunny session uses mangoWM, waybar, nwg-drawer, wvkbd, Stylix, dux-icons
  and the other packages pinned by the Obunny flake.
