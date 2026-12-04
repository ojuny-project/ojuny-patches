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
  module = helpers.nixosModule "patch-gaming-launchers" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra:
    nixos (lib.recursiveUpdate { ojuny.patch.gaming-launchers.enable = lib.mkForce true; } extra);
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) c.environment.systemPackages;
in
{
  # INVENTORY: patch-gaming-launchers.1.1
  light-nix-patch-gaming-launchers-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-gaming-launchers.1.1" (
      !c.ojuny.patch.gaming-launchers.enable
      && c.ojuny.patch.gaming-launchers.lutris.enable
      && c.ojuny.patch.gaming-launchers.heroic.enable
      && c.ojuny.patch.gaming-launchers.wine.winetricks
      && c.ojuny.patch.gaming-launchers.protonGE
      && !c.ojuny.patch.gaming-launchers.wine.protontricks
    );

  # INVENTORY: patch-gaming-launchers.1.2
  light-nix-patch-gaming-launchers-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-gaming-launchers.1.2" (
      c.ojuny.patch.gaming-launchers.wine.package == pkgs.wineWow64Packages.stable
    );

  # INVENTORY: patch-gaming-launchers.1.3
  light-nix-patch-gaming-launchers-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-gaming-launchers.1.3" (
      !(has c "lutris") && !(has c "heroic") && !(has c "wine") && !(has c "protontricks")
    );

  # INVENTORY: patch-gaming-launchers.1.4
  light-nix-patch-gaming-launchers-1-4 =
    let
      c = enabled {
        ojuny.patch.gaming-launchers.lutris.enable = lib.mkForce false;
        ojuny.patch.gaming-launchers.heroic.enable = lib.mkForce false;
      };
    in
    helpers.check "patch-gaming-launchers.1.4" (
      !(has c "lutris") && !(has c "heroic") && !(has c "umu-launcher")
    );

  # INVENTORY: patch-gaming-launchers.1.5
  light-nix-patch-gaming-launchers-1-5 =
    let
      lutris = enabled {
        ojuny.patch.gaming-launchers.heroic.enable = lib.mkForce false;
      };
      heroic = enabled {
        ojuny.patch.gaming-launchers.lutris.enable = lib.mkForce false;
      };
    in
    helpers.check "patch-gaming-launchers.1.5" (
      has lutris "lutris"
      && !(has lutris "heroic")
      && has heroic "heroic"
      && !(has heroic "lutris")
      && has lutris "umu-launcher"
      && has lutris "wine"
    );

  # INVENTORY: patch-gaming-launchers.1.6
  light-nix-patch-gaming-launchers-1-6 =
    let
      both = enabled {
        ojuny.patch.gaming-launchers.wine.winetricks = lib.mkForce true;
        ojuny.patch.gaming-launchers.wine.protontricks = lib.mkForce true;
      };
      neither = enabled {
        ojuny.patch.gaming-launchers.wine.winetricks = lib.mkForce false;
        ojuny.patch.gaming-launchers.wine.protontricks = lib.mkForce false;
      };
    in
    helpers.check "patch-gaming-launchers.1.6" (
      has both "winetricks"
      && has both "protontricks"
      && !(has neither "winetricks")
      && !(has neither "protontricks")
    );

  # INVENTORY: patch-gaming-launchers.1.7
  light-nix-patch-gaming-launchers-1-7 =
    let
      steam = enabled { programs.steam.enable = lib.mkForce true; };
      noSteam = enabled { };
    in
    helpers.check "patch-gaming-launchers.1.7" (
      lib.any (p: lib.hasInfix "proton-ge" (lib.getName p)) steam.programs.steam.extraCompatPackages
      && noSteam.programs.steam.extraCompatPackages == [ ]
      && !(has steam "proton-ge")
    );

  # INVENTORY: patch-gaming-launchers.1.8
  light-nix-patch-gaming-launchers-1-8 =
    let
      c = enabled { };
    in
    helpers.check "patch-gaming-launchers.1.8" c.hardware.graphics.enable;

  # INVENTORY: patch-gaming-launchers.1.9
  light-nix-patch-gaming-launchers-1-9 =
    let
      c = enabled {
        ojuny.patch.gaming-launchers.wine.package = lib.mkForce pkgs.wineWow64Packages.staging;
      };
    in
    helpers.check "patch-gaming-launchers.1.9" (
      has c "wine" && c.ojuny.patch.gaming-launchers.wine.package == pkgs.wineWow64Packages.staging
    );
}
