name: Nixvim
id: patch-nixvim
tags: editors, development
description: Installs Neovim through Nixvim with LSP servers for twelve languages, treesitter, telescope, lualine, gitsigns and which-key, plus optional Stylix theming. Falls back to native Neovim when the nixvim flake input is absent, with engine, default editor, language and extra plugin options.
dependencies:
inputs: nixvim
version: 1

# Nixvim

Enabling the Nixvim patch installs Neovim through Nixvim with a language server
for each selected language, treesitter, telescope, lualine, gitsigns, and
which-key. When the `nixvim` flake input is present, the editor is configured
through the Nixvim Home Manager module; otherwise the patch falls back to native
Neovim with the same servers, plugins, options, and keymaps. The patch is off by
default. The tradeoff is that the editor is configured in a Home Manager module,
so the host must use Home Manager, and the Nixvim engine needs the
`nixvim` input while the native fallback installs stock Neovim plugins instead.

## What this patch installs

- `programs.nixvim` with `enable`, `viAlias`, `vimAlias`, leader key set to
  space, and the options `number`, `relativenumber`, `shiftwidth = 2`,
  `expandtab`, `termguicolors`, and `signcolumn = "yes"`.
- The Nixvim plugins `lsp` with the selected servers, `treesitter`, `telescope`,
  `lualine`, `gitsigns`, and `which-key`.
- Keymaps `<leader>ff` for `Telescope find_files`, `<leader>fg` for
  `Telescope live_grep`, and `<leader>fb` for `Telescope buffers`.
- `programs.neovim` when the native engine is used, with the language-server
  packages in `extraPackages` and the plugins `nvim-lspconfig`, `telescope-nvim`,
  `lualine-nvim`, `gitsigns-nvim`, and `which-key-nvim`.
- An `extraLuaConfig` for the native engine that sets the same editor options,
  leader key, `vim.lsp.enable` for the selected servers, plugin setup calls, and
  the three telescope keymaps.
- Stylix targets `stylix.targets.nixvim.enable` or
  `stylix.targets.neovim.enable` when a `stylix` option exists in the
  configuration.
- LSP servers for `nix`, `python`, `rust`, `go`, `c`, `cpp`, `typescript`,
  `lua`, `bash`, `yaml`, `json`, and `markdown`: `nixd`, `pyright`,
  `rust_analyzer`, `gopls`, `clangd`, `ts_ls`, `lua_ls`, `bashls`, `yamlls`,
  `jsonls`, and `marksman`.
- The language-server packages `nixd`, `pyright`, `rust-analyzer`, `gopls`,
  `clang-tools`, `typescript-language-server`, `lua-language-server`,
  `bash-language-server`, `yaml-language-server`, `vscode-json-languageserver`,
  and `marksman`, plus any packages in `extraPlugins`.

## Options

- `ojuny.patch.nixvim.enable`: master switch, off by default.
- `ojuny.patch.nixvim.engine`: `auto`, `nixvim`, or `native`, default `auto`.
  `auto` uses Nixvim when `inputs.nixvim` is present and native Neovim
  otherwise.
- `ojuny.patch.nixvim.defaultEditor`: set `EDITOR` and `VISUAL` to `nvim`,
  default false so the template's global `EDITOR` value of `micro` stays.
- `ojuny.patch.nixvim.languages`: language servers to enable, defaulting to all
  twelve supported languages.
- `ojuny.patch.nixvim.extraPlugins`: additional vim plugins as nixpkgs packages,
  empty by default and normally set through the advanced GUI field.

## Requirements

- The host must use Home Manager, because the editor configuration lives in
  `flake.modules.homeManager.nixvim-backend` and reads `osConfig`.
- `engine = "nixvim"` requires an `nixvim` flake input from
  `github:nix-community/nixvim`; the assertion fails without it. `auto` falls
  back to native Neovim and emits a warning when the input is missing.
- No unfree packages or additional core services are needed.
- Stylix theming applies only when the host configuration already defines a
  `stylix` option.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-nixvim`.
3. Rebuild again.

## Upstream

- Nixvim, `github:nix-community/nixvim`, through
  `inputs.nixvim.homeManagerModules.nixvim`.
- Neovim, through the Nixvim and nixpkgs `programs.neovim` modules.
- nixpkgs packages `nixd`, `pyright`, `rust-analyzer`, `gopls`, `clang-tools`,
  `typescript-language-server`, `lua-language-server`, `bash-language-server`,
  `yaml-language-server`, `vscode-json-languageserver`, and `marksman`.
- nixpkgs vim plugins `nvim-lspconfig`, `telescope-nvim`, `lualine-nvim`,
  `gitsigns-nvim`, and `which-key-nvim`.
