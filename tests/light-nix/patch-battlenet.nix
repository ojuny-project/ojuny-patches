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
  module = helpers.nixosModule "patch-battlenet" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.battlenet.enable = lib.mkForce true; } extra);
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) c.environment.systemPackages;
  onX86 = system == "x86_64-linux";
in
{
  # INVENTORY: patch-battlenet.1.1
  light-nix-patch-battlenet-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-battlenet.1-1" (
      !c.ojuny.patch.battlenet.enable
      && c.ojuny.patch.battlenet.prefix == "$HOME/Games/battlenet"
      && !c.ojuny.patch.battlenet.mangohud
    );

  # INVENTORY: patch-battlenet.1.2
  light-nix-patch-battlenet-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-battlenet.1-2" (
      !(has c "battlenet")
      && !(lib.any (p: lib.hasInfix "battlenet" (toString p)) c.environment.systemPackages)
    );

  # INVENTORY: patch-battlenet.1.3
  light-nix-patch-battlenet-1-3 =
    let
      c = enabled { };
      source = builtins.readFile ../../modules/patches/patch-battlenet.nix;
    in
    helpers.check "patch-battlenet.1-3" (
      lib.hasInfix "battlenet-install" source
      && lib.hasInfix "battlenet-reset" source
      && lib.hasInfix "battlenet" source
    );

  # INVENTORY: patch-battlenet.1.4
  light-nix-patch-battlenet-1-4 =
    let
      c = enabled { };
      text = builtins.readFile ../../modules/patches/patch-battlenet.nix;
    in
    helpers.check "patch-battlenet.1-4" (
      c.ojuny.patch.battlenet.enable
      && lib.hasInfix "applications-games" text
      && lib.hasInfix "startupWMClass = \"battle.net.exe\"" text
    );

  # INVENTORY: patch-battlenet.1.15
  light-nix-patch-battlenet-1-15 =
    let
      c = enabled { };
    in
    helpers.check "patch-battlenet.1-15" (
      if onX86 then c.hardware.graphics.enable32Bit else !c.hardware.graphics.enable32Bit
    );
}
