{
  pkgs,
  lib,
  nixpkgs,
  home-manager,
  system,
}:
let
  helpers = import ./lib.nix {
    inherit
      pkgs
      lib
      nixpkgs
      home-manager
      system
      ;
  };
  module = helpers.nixosModule "patch-nixshell" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.nixshell.enable = lib.mkForce true; } extra);
  hasAlias = c: name: c.environment.shellAliases ? ${name};
  aliasContains =
    c: name: package:
    lib.hasInfix "nixpkgs#${package}" c.environment.shellAliases.${name};
in
{
  # INVENTORY: patch-nixshell.1.1
  light-nix-patch-nixshell-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-nixshell.1.1" (
      !c.ojuny.patch.nixshell.enable
      && c.ojuny.apps.nixshell.enable
      && c.ojuny.apps.nixshell.aliases == { }
    );

  # INVENTORY: patch-nixshell.1.2
  light-nix-patch-nixshell-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-nixshell.1.2" (!(hasAlias c "pydev"));

  # INVENTORY: patch-nixshell.1.3
  light-nix-patch-nixshell-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-nixshell.1.3" (
      aliasContains c "pydev" "python3" && aliasContains c "nixdev" "nixd"
    );

  # INVENTORY: patch-nixshell.1.4
  light-nix-patch-nixshell-1-4 =
    let
      c = enabled { };
    in
    helpers.check "patch-nixshell.1.4" (
      aliasContains c "pydev" "pyright"
      && aliasContains c "tsdev" "typescript-language-server"
      && aliasContains c "rsdev" "rust-analyzer"
      && aliasContains c "godev" "gopls"
      && aliasContains c "cppdev" "clang-tools"
      && aliasContains c "javadev" "jdt-language-server"
      && aliasContains c "nixdev" "statix"
      && aliasContains c "shdev" "shellcheck"
      && aliasContains c "dbgtools" "valgrind"
      && aliasContains c "netdbg" "wireshark"
      && aliasContains c "androiddbg" "scrcpy"
    );

  # INVENTORY: patch-nixshell.1.5
  light-nix-patch-nixshell-1-5 =
    let
      c = enabled {
        ojuny.apps.nixshell.aliases.empty.packages = [ ];
      };
    in
    helpers.check "patch-nixshell.1.5" (!(hasAlias c "empty"));

  # INVENTORY: patch-nixshell.1.6
  light-nix-patch-nixshell-1-6 =
    let
      value = builtins.tryEval (
        (enabled {
          ojuny.apps.nixshell.aliases.bad.packages = lib.mkForce [ pkgs.hello ];
        }).environment.shellAliases
      );
    in
    helpers.check "patch-nixshell.1.6" (!value.success);

  # INVENTORY: patch-nixshell.1.7
  light-nix-patch-nixshell-1-7 =
    let
      c = enabled { ojuny.apps.nixshell.enable = lib.mkForce false; };
    in
    helpers.check "patch-nixshell.1.7" (hasAlias c "pydev");

  # INVENTORY: patch-nixshell.1.8
  light-nix-patch-nixshell-1-8 =
    let
      c = enabled {
        ojuny.apps.nixshell.aliases.custom.packages = [ "hello" ];
      };
    in
    helpers.check "patch-nixshell.1.8" (c.environment.shellAliases.custom == "nix shell nixpkgs#hello");

  # INVENTORY: patch-nixshell.1.9
  light-nix-patch-nixshell-1-9 =
    let
      extra = {
        ojuny.apps.nixshell.aliases.custom.packages = [ "hello" ];
      };
      first = enabled extra;
      second = enabled extra;
    in
    helpers.check "patch-nixshell.1.9" (
      first.environment.shellAliases == second.environment.shellAliases
    );
}
