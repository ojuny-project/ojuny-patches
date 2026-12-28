name: Secondary desktop
id: patch-secondary-desktop
tags: desktop, system
description: Independent login session toggles for KDE Plasma 6, GNOME, XFCE, COSMIC and Cinnamon, plus GNOME AppIndicator, GNOME games, excluded gnome-tour and gnome-user-docs packages, and a shared GCR SSH agent, while the default session is forced to ojuny.
dependencies:
version: 1

# Secondary desktop

Enabling this patch exposes KDE Plasma 6, GNOME, XFCE, COSMIC and Cinnamon as
additional login sessions next to the default Ojuny session. Each desktop is a
separate toggle, and the patch also controls a small GNOME extras group and a
shared GCR SSH agent. It is off by default, and every desktop toggle is off by
default as well. The patch installs each desktop at its own defaults and does
not manage that desktop's settings declaratively. It forces
`services.displayManager.defaultSession` to `ojuny` with `lib.mkForce`, so the
extra sessions appear in the greeter while Ojuny stays the default.

## What this patch installs

- KDE Plasma 6 through `services.desktopManager.plasma6.enable`.
- GNOME through `services.desktopManager.gnome.enable`.
- COSMIC through `services.desktopManager.cosmic.enable`.
- XFCE through `services.xserver.desktopManager.xfce.enable`, which also turns
  on `services.xserver.enable`.
- Cinnamon through `services.xserver.desktopManager.cinnamon.enable`, which also
  turns on `services.xserver.enable`.
- The GCR SSH agent through `services.gnome.gcr-ssh-agent.enable`.
- The GNOME games collection through `services.gnome.games.enable` when GNOME
  and the games toggle are both on.
- `environment.gnome.excludePackages` with `gnome-tour` and `gnome-user-docs`
  when GNOME and the exclusion toggle are both on.
- The AppIndicator GNOME extension through `pkgs.gnomeExtensions.appindicator`
  in `environment.systemPackages`, plus a dconf profile entry that enables the
  extension and sets `disable-user-extensions = false` when GNOME and the
  AppIndicator toggle are both on.
- `services.displayManager.defaultSession = lib.mkForce "ojuny"` whenever the
  patch is active.

## Options

- `ojuny.patch.secondary-desktop.enable`: turns the patch on. Default `false`.
- `ojuny.patch.secondary-desktop.plasma`: adds the KDE Plasma 6 session. Default
  `false`.
- `ojuny.patch.secondary-desktop.gnome`: adds the GNOME session. Default
  `false`.
- `ojuny.patch.secondary-desktop.xfce`: adds the XFCE session. Default `false`.
- `ojuny.patch.secondary-desktop.cosmic`: adds the COSMIC session. Default
  `false`.
- `ojuny.patch.secondary-desktop.cinnamon`: adds the Cinnamon session. Default
  `false`.
- `ojuny.patch.secondary-desktop.appindicator`: installs and enables the
  AppIndicator extension for GNOME. Default `true`, applied only when the GNOME
  toggle is on.
- `ojuny.patch.secondary-desktop.games`: installs the GNOME games collection.
  Default `false`.
- `ojuny.patch.secondary-desktop.excludePackages`: excludes `gnome-tour` and
  `gnome-user-docs` from GNOME. Default `true`.
- `ojuny.patch.secondary-desktop.gcrSshAgent`: enables the GCR SSH agent for any
  secondary session. Default `true`, applied whenever the patch is active.

## Requirements

- The GCR SSH agent turns on for every enabled patch, independent of which
  desktops are selected.
- XFCE and Cinnamon pull in the X server; Plasma, GNOME and COSMIC use their own
  Wayland sessions.
- The AppIndicator, games and exclusion toggles have no effect unless the GNOME
  toggle is also on.
- No extra flake inputs, unfree packages or host-specific assumptions beyond a
  standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-secondary-desktop`.
3. Rebuild again.

## Upstream

- KDE Plasma 6, GNOME, XFCE, COSMIC and Cinnamon, through their NixOS desktop
  manager modules.
- The GNOME AppIndicator extension, as `pkgs.gnomeExtensions.appindicator`.
- GCR, through `services.gnome.gcr-ssh-agent`.
