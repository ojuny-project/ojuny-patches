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
  module = helpers.nixosModule "patch-prismlauncher" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.prismlauncher.enable = lib.mkForce true; } extra);
  hasPrism =
    c: lib.any (p: lib.hasInfix "prismlauncher" (lib.getName p)) c.environment.systemPackages;
in
{
  # INVENTORY: patch-prismlauncher.1.1
  light-nix-patch-prismlauncher-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-prismlauncher.1.1" (
      !c.ojuny.patch.prismlauncher.enable
      && c.ojuny.patch.prismlauncher.extraJdks == [ ]
      && c.ojuny.patch.prismlauncher.msaClientID == null
    );

  # INVENTORY: patch-prismlauncher.1.2
  light-nix-patch-prismlauncher-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-prismlauncher.1.2" (!(hasPrism c));

  # INVENTORY: patch-prismlauncher.1.3
  light-nix-patch-prismlauncher-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-prismlauncher.1.3" (
      hasPrism c
      && lib.hasInfix "pkgs.jdk25" (builtins.readFile ../../modules/patches/patch-prismlauncher.nix)
      && lib.hasInfix "pkgs.jdk8" (builtins.readFile ../../modules/patches/patch-prismlauncher.nix)
    );

  # INVENTORY: patch-prismlauncher.1.4
  light-nix-patch-prismlauncher-1-4 =
    let
      c = enabled { ojuny.patch.prismlauncher.extraJdks = lib.mkForce [ pkgs.jdk ]; };
    in
    helpers.check "patch-prismlauncher.1.4" (
      c.ojuny.patch.prismlauncher.extraJdks == [ pkgs.jdk ]
      && lib.hasInfix "++ cfg.extraJdks" (builtins.readFile ../../modules/patches/patch-prismlauncher.nix)
    );

  # INVENTORY: patch-prismlauncher.1.5
  light-nix-patch-prismlauncher-1-5 =
    let
      builtin = enabled { };
      custom = enabled { ojuny.patch.prismlauncher.msaClientID = lib.mkForce "client-id"; };
      source = builtins.readFile ../../modules/patches/patch-prismlauncher.nix;
    in
    helpers.check "patch-prismlauncher.1.5" (
      builtin.ojuny.patch.prismlauncher.msaClientID == null
      && custom.ojuny.patch.prismlauncher.msaClientID == "client-id"
      && lib.hasInfix "inherit (cfg) msaClientID" source
    );

  # INVENTORY: patch-prismlauncher.1.6
  light-nix-patch-prismlauncher-1-6 =
    let
      extra = {
        ojuny.patch.prismlauncher.extraJdks = lib.mkForce [ pkgs.jdk ];
      };
      first = enabled extra;
      second = enabled extra;
    in
    helpers.check "patch-prismlauncher.1.6" (
      map lib.getName first.environment.systemPackages
      == map lib.getName second.environment.systemPackages
    );
}
