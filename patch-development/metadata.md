name: Development
id: patch-development
tags: development, editors, ai
description: Installs VSCodium with per-language LSP servers and formatters, opt-in OpenCode, Claude Code, Codex and Gemini CLI agents, the projects picker bound to Super+Shift+Tab, ojuny-agent and ojuny-agent-usage, and ojuny-devshell-new project scaffolding; option groups cover Languages, Editor, AI, Projects and Aliases.
dependencies:
version: 11

## Install, enable, remove

```sh
ojuny-patches sync
ojuny-patches install patch-development
```

Installation copies one Nix module and enables nothing. Open the settings GUI, go to Patches, turn on Development, choose languages, editor, agents, and projects, then rebuild.

To remove, turn Development off, rebuild, run `ojuny-patches remove patch-development`, and rebuild again. Removing the file while the switch is still on leaves an option set without a declaration and fails evaluation.

## Languages

Each language row installs its LSP server, formatter, VSCodium extension when one exists, and OpenCode LSP entry. Defaults: Nix, Python, Rust, C, C++, Bash. Go, TypeScript, Lua, YAML, JSON, and Markdown are opt-in.

## Editor

VSCodium uses the `nix` profile as the default launcher. The profile is themed by Stylix. Extensions and settings are selected from the language table. The wrapped package keeps the desktop entry and icons, and its integrated terminal defaults to zsh.

The package comes from the flake's locked nixpkgs. The template lock currently provides 1.140.06880. Check the resolved binary with `readlink -f "$(command -v codium)"` and `codium --version`; a different version means the Home Manager profile is stale, another profile shadows it, or the host also installs `pkgs.vscodium` in `environment.systemPackages`. The patch owns the Home Manager package and its `--profile nix` wrapper, so do not add a second VSCodium to the host package list. The patch does not pin a VSCodium release.

## Coding agents

No agent is in the base image. OpenCode is the default agent for this patch. Claude Code, Codex, and Gemini CLI are opt-in. `ojuny-agent` launches the selected default. `ojuny-agent-usage` is installed whenever the usage switch is on and runs `ccusage`, which reads Claude Code, Codex, OpenCode, and other detected coding-agent logs.

## Projects

`SUPER+SHIFT+Tab` opens the `projects` picker. The bind uses the mango `spawn` dispatcher and starts `projects` directly; it does not wrap the DMS dmenu overlay in a terminal. It lists git repositories under the search root, displayed relative to that root, with their branch and last commit, then asks for an action: editor, terminal, coding agent, Obsidian vault, or cancel. The coding agent action is listed only when an agent is enabled and its command is on `PATH`; it starts the agent inside the configured terminal and runs the agent through `nix develop -c` when the devshell provides its command. The Obsidian action is listed only when the repository, or a directory up to three levels below it, contains `.obsidian`; it opens the resolved vault through an `obsidian://open?path=` URI with every path segment percent-encoded. Actions run through `nix develop -c` when the repository has a `flake.nix` or `shell.nix` and the devshell evaluates. Before opening the editor, the picker shows the devshell evaluation in a temporary terminal that exits after evaluation; the editor is launched separately, not from that terminal. The picker needs `dms` for `dms dmenu` and refuses to start without it. `dms dmenu` has no preview flag, so there is no file preview.

The picker reads an active repository list while a separate generated list is written. The generated list includes each repository's branch and last commit, so the menu opens without running git. A completed scan is moved into place on the next keypress, so the active list is never cleared while a scan runs. A user watcher watches the search root for directory structure changes and generates a new list when a repository directory appears or disappears. A user service refreshes the list at login and a user timer refreshes it every 15 minutes behind a cheap pre-check that skips the full scan when the search root has not changed. The active list lives at `$XDG_CACHE_HOME/ojuny/projects` and the completed pending list at `$XDG_CACHE_HOME/ojuny/projects.new`.

`ojuny-devshell-new <language> [directory]` creates a project shell. It walks `ojuny.patch.development.scaffold.templateRepos` in ascending `priority` order and runs `nix flake init -t <url>#<template>` for the first repository with a mapping for the language. The defaults are `the-nix-way/dev-templates` at commit `9ffac48` and `NixOS/templates` at commit `3348e5b`. A repository without a mapping is skipped.

Upstream templates keep their own nixpkgs pin. When no repository matches or every repository is unreachable, the command writes the built-in `flake.nix` pinned to `ojuny.patch.development.scaffold.nixpkgsRev`. The built-in flake is the offline path and the command never fails only because the network is down. Then run:

```sh
cd <directory>
nix flake lock
nix develop
```

Update the project runtime with `nix flake update`, not with a host-global runtime manager.
