name: Emacs
id: patch-emacs
tags: editors, development
description: Installs the Emacs pgtk or gtk GUI package with Stylix theming, Eglot language server entries for twelve selectable languages, an optional defaultEditor setting for EDITOR and VISUAL, and extraPackages resolved from the nixpkgs emacsPackages set.
dependencies:
version: 1

# Emacs

Enabling this patch installs a GUI Emacs through Home Manager and configures
Eglot for the languages you select. The default `pgtk` variant is the native
Wayland build; `gtk` selects the X11 build instead. Stylix themes the editor, and
each selected language gets an Eglot server entry, a hook that starts Eglot on
that major mode, and the language server package on `home.packages`. The patch
is off by default, and `defaultEditor` is off by default because another editor
patch or a shell configuration may already own `EDITOR` and `VISUAL`. The main
tradeoff is that `extraPackages` are looked up by name in `emacsPackages` at
evaluation time, so a typo fails the build rather than being ignored.

## What this patch installs

- `programs.emacs` with `pkgs.emacs-pgtk` for the `pgtk` variant or `pkgs.emacs`
  for the `gtk` variant.
- Eglot configuration: `eglot-autoshutdown`, an `eglot-server-programs` entry
  per selected mode, and an `eglot-ensure` hook on that mode's hook.
- Language server and formatter packages for the selected languages: `nixd`,
  `nixfmt`, `pyright`, `rust-analyzer`, `rustfmt`, `clang-tools` (clangd),
  `gopls`, `typescript-language-server`, `lua-language-server`,
  `bash-language-server`, `shellcheck`, `shfmt`, `yaml-language-server`,
  `vscode-json-languageserver` and `marksman`.
- Major mode packages from the nixpkgs `emacsPackages` set where Emacs has no
  built-in mode: `nix-mode`, `rust-mode`, `go-mode`, `typescript-mode`,
  `lua-mode`, `yaml-mode`, `json-mode` and `markdown-mode`. Python, C, C++ and
  shell modes ship with Emacs.
- `stylix.targets.emacs.enable` set to true by default through `mkDefault`.

## Options

- `ojuny.patch.emacs.enable` (false): the master switch.
- `ojuny.patch.emacs.variant` (`"pgtk"`): `pgtk` for the Wayland build or `gtk`
  for the X11 build.
- `ojuny.patch.emacs.defaultEditor` (false): sets `EDITOR` and `VISUAL` to
  Emacs through `programs.emacs.defaultEditor`.
- `ojuny.patch.emacs.languages` (`nix`, `python`, `rust`, `c`, `cpp`, `bash`):
  the allowed values are `nix`, `python`, `rust`, `c`, `cpp`, `go`,
  `typescript`, `lua`, `bash`, `yaml`, `json` and `markdown`.
- `ojuny.patch.emacs.extraPackages` (empty): additional names from the selected
  nixpkgs `emacsPackages` set, for example `magit`.

## Requirements

- Stylix, because the patch sets `stylix.targets.emacs.enable`. A host without
  Stylix fails evaluation on that option.
- Home Manager wired through `home-manager.sharedModules`, as the Ojuny template
  does.
- `defaultEditor` must stay off when another editor patch or the shell already
  sets `EDITOR` and `VISUAL`.
- The `gtk` variant needs an X11 session; `pgtk` is the Wayland choice.
- No unfree packages and no extra flake input.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-emacs`.
3. Rebuild again.

## Upstream

- GNU Emacs (`pkgs.emacs`, `pkgs.emacs-pgtk`) and the `emacsPackages` set from
  nixpkgs.
- Eglot, bundled with Emacs.
- Language servers: `nixd`, `pyright`, `rust-analyzer`, `clang-tools`,
  `gopls`, `typescript-language-server`, `lua-language-server`,
  `bash-language-server`, `yaml-language-server`, `vscode-json-languageserver`
  and `marksman`.
- Stylix for the Emacs theme target.
