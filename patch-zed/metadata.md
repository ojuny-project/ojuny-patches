name: Zed
id: patch-zed
tags: editors, development
description: Installs Zed through home-manager with Stylix theming, configurable settings.json containing telemetry and vim mode, startup extensions defaulting to nix with nixd, extra packages, and an optional default editor setting for EDITOR and VISUAL.
dependencies:
version: 1

# Zed

Enabling this patch installs the Zed editor through the Home Manager module and
turns on the Stylix target for Zed theming. It writes `settings.json` from the
configurable settings attribute set, installs startup extensions and adds extra
packages to the editor environment. The defaults disable telemetry metrics and
leave vim mode off, and the default extension list contains only `nix`. It is
off by default, and setting Zed as the default editor is a separate toggle that
stays off. The main limitation is that `userSettings` replaces the settings
value as a whole and the theme key belongs to Stylix, not to this patch.

## What this patch installs

- `programs.zed-editor.enable = true` through the Home Manager module.
- `userSettings` written to Zed's `settings.json`, by default
  `telemetry.metrics = false` and `vim_mode = false`.
- The configured startup extensions, by default `nix`.
- `pkgs.nixd` in `programs.zed-editor.extraPackages` when the `nix` extension is
  in the extension list.
- Every entry of `extraPackages`, appended after the generated language-server
  package.
- `stylix.targets.zed.enable = lib.mkDefault true` so the host can override the
  theming target.
- `EDITOR` and `VISUAL` set to `zeditor --wait` when the default-editor toggle
  is on.

## Options

- `ojuny.patch.zed.enable`: turns the patch on. Default `false`.
- `ojuny.patch.zed.defaultEditor`: sets `EDITOR` and `VISUAL` to
  `zeditor --wait`. Default `false`.
- `ojuny.patch.zed.userSettings`: `settings.json` contents as a raw attribute
  set. Default `{ telemetry.metrics = false; vim_mode = false; }`.
- `ojuny.patch.zed.extensions`: extensions installed on startup, by extension
  repository name. Default `[ "nix" ]`.
- `ojuny.patch.zed.extraPackages`: additional packages made available to Zed.
  Default `[ ]`.

## Requirements

- Home Manager, because the editor is configured through
  `programs.zed-editor`.
- The Stylix Home Manager module, because the patch sets
  `stylix.targets.zed.enable`; the host can override the target but the option
  must exist.
- The default-editor toggle should stay off when another editor patch or the
  shell configuration already owns `EDITOR` and `VISUAL`.
- The `nix` extension defaults on, which adds `pkgs.nixd` automatically; other
  extensions do not add their language servers.
- No extra flake inputs, unfree packages or conflicts beyond a standard Ojuny
  system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-zed`.
3. Rebuild again.

## Upstream

- Zed, through the Home Manager `programs.zed-editor` module.
- Stylix, through the `stylix.targets.zed` target.
- nixd, as `pkgs.nixd`, for the `nix` extension.
- The Zed `nix` extension, installed by extension repository name.
