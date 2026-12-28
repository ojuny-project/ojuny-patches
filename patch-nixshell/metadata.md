name: Nix Shell Shortcuts
id: patch-nixshell
tags: development, shell
description: Exports shell aliases that launch nix shell with preset nixpkgs packages for Python, TypeScript, Rust, Go, C and C++, Java, Nix, shell, debugging, network debugging and Android debugging, with an alias list configurable under ojuny.apps.nixshell.
dependencies:
version: 1

# Nix Shell Shortcuts

Enabling the Nix Shell Shortcuts patch exports shell aliases that open an
ephemeral `nix shell` with a preset package set for a language or task. Each
alias expands to `nix shell nixpkgs#<package>` for every package in its list, so
the tools appear only inside that shell and are not added to the system profile.
The patch is off by default. It installs no packages itself and needs network
access the first time an alias fetches its packages, and the aliases exist only
in shells that read `environment.shellAliases`.

## What this patch installs

- `environment.shellAliases` entries for each non-empty alias under
  `ojuny.apps.nixshell.aliases`.
- Default alias `pydev` with `python3`, `pyright`, `pylint`, `black`, and `uv`.
- Default alias `tsdev` with `nodejs`, `typescript-language-server`, `prettier`,
  and `eslint`.
- Default alias `rsdev` with `rustc`, `cargo`, `rust-analyzer`, and `rustfmt`.
- Default alias `godev` with `go`, `gopls`, and `golangci-lint`.
- Default alias `cppdev` with `gcc`, `clang-tools`, `cmake`, `gdb`, and
  `cppcheck`.
- Default alias `javadev` with `jdk`, `jdt-language-server`, `maven`, and
  `gradle`.
- Default alias `nixdev` with `nixd`, `nixfmt`, `statix`, and `deadnix`.
- Default alias `shdev` with `bash`, `shellcheck`, and `shfmt`.
- Default alias `dbgtools` with `gdb`, `strace`, `ltrace`, `valgrind`, and `rr`.
- Default alias `netdbg` with `tcpdump`, `wireshark`, `nmap`, and `dnsutils`.
- Default alias `androiddbg` with `android-tools`, `jdk`, `gradle`, `apktool`,
  and `scrcpy`.
- An assertion that every alias package entry is a string package name rather
  than a package value.

## Options

- `ojuny.patch.nixshell.enable`: master switch, off by default.
- `ojuny.apps.nixshell.enable`: declared with default true and set to true
  whenever the patch is active. The alias export is gated by the patch switch;
  the module does not read this option before writing
  `environment.shellAliases`.
- `ojuny.apps.nixshell.aliases`: attribute set keyed by alias name, each with a
  `packages` list of package names. Empty by default; the default aliases above
  are defined when the patch is active. An alias with an empty package list is
  skipped.
- The GUI adds aliases through the `nixshell-alias` snippet, which sets
  `ojuny.apps.nixshell.aliases."<name>".packages`.

## Requirements

- No extra hardware, flake inputs, or core services beyond a standard Ojuny
  system.
- `nix` with flakes must be available in the shell, and the first use of an
  alias needs network access to fetch its packages.
- Package entries must be nixpkgs attribute names as strings; passing package
  values fails the assertion.
- The packages are not installed system-wide, so tools are unavailable outside
  the alias shell unless installed separately.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-nixshell`.
3. Rebuild again.

## Upstream

- Nix, through the `nix shell` command with `nixpkgs#` installables.
- nixpkgs package attributes `python3`, `pyright`, `pylint`, `black`, `uv`,
  `nodejs`, `typescript-language-server`, `prettier`, `eslint`, `rustc`,
  `cargo`, `rust-analyzer`, `rustfmt`, `go`, `gopls`, `golangci-lint`, `gcc`,
  `clang-tools`, `cmake`, `gdb`, `cppcheck`, `jdk`, `jdt-language-server`,
  `maven`, `gradle`, `nixd`, `nixfmt`, `statix`, `deadnix`, `bash`, `shellcheck`,
  `shfmt`, `strace`, `ltrace`, `valgrind`, `rr`, `tcpdump`, `wireshark`, `nmap`,
  `dnsutils`, `android-tools`, `apktool`, and `scrcpy`.
