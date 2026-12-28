name: Helix
id: patch-helix
tags: editors, development
description: Installs Helix through Home Manager with an optional default editor setting, a raw config.toml editor, per-language selection among twelve languages, extra packages, and Stylix theming for the editor.
dependencies:
version: 1

# Helix

Enabling this patch installs the Helix editor through Home Manager, themes it
with Stylix, and configures a language server for each selected language. The
settings field takes the `config.toml` contents directly, and the language list
decides which servers are written into the config and installed as packages. The
patch is off by default, and `defaultEditor` is off by default so it does not
compete with another editor patch for `EDITOR` and `VISUAL`. The theme key
belongs to Stylix rather than to the settings field. The main
tradeoff is that only the twelve listed languages get a managed server entry;
anything else needs a hand-written config or an extra package.

## What this patch installs

- `programs.helix` with `settings`, `languages` and `extraPackages` populated
  from the patch options.
- A `language-server` entry per selected language that points at the server's
  store path with the module's fixed arguments.
- A `language` entry per selected language that binds it to that server name.
- Server packages on `programs.helix.extraPackages`: `nixd`, `pyright`,
  `rust-analyzer`, `clang-tools`, `gopls`, `typescript-language-server`,
  `lua-language-server`, `bash-language-server`, `yaml-language-server`,
  `vscode-json-languageserver` and `marksman`, deduplicated.
- Any packages listed in `ojuny.patch.helix.extraPackages`, added after the
  servers.
- `stylix.targets.helix.enable` set to true by default through `mkDefault`.

## Options

- `ojuny.patch.helix.enable` (false): the master switch.
- `ojuny.patch.helix.defaultEditor` (false): sets `EDITOR` and `VISUAL` to
  `hx`.
- `ojuny.patch.helix.settings` (relative line numbers and LSP messages on): the
  raw `config.toml` contents. The theme is owned by Stylix.
- `ojuny.patch.helix.languages` (`nix`, `python`, `rust`, `bash`): the allowed
  values are `nix`, `python`, `rust`, `c`, `cpp`, `go`, `typescript`, `lua`,
  `bash`, `yaml`, `json` and `markdown`.
- `ojuny.patch.helix.extraPackages` (empty): packages made available to `hx`,
  given as packages rather than names.

## Requirements

- Stylix, because the patch sets `stylix.targets.helix.enable`. A host without
  Stylix fails evaluation on that option.
- Home Manager wired through `home-manager.sharedModules`, as the Ojuny template
  does.
- `defaultEditor` must stay off when another editor patch or the shell already
  sets `EDITOR` and `VISUAL`.
- No unfree packages and no extra flake input.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-helix`.
3. Rebuild again.

## Upstream

- Helix, through `programs.helix`.
- Language servers: `nixd`, `pyright`, `rust-analyzer`, `clang-tools`,
  `gopls`, `typescript-language-server`, `lua-language-server`,
  `bash-language-server`, `yaml-language-server`, `vscode-json-languageserver`
  and `marksman`.
- Stylix for the Helix theme target.
