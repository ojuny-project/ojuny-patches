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
  module = helpers.nixosModule "patch-flatpak" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  hasBazaar = c: lib.any (p: lib.getName p == "bazaar") c.environment.systemPackages;
in
{
  # INVENTORY: patch-flatpak.1.1
  light-nix-patch-flatpak-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-flatpak.1.1" (!c.ojuny.patch.flatpak.enable);

  # INVENTORY: patch-flatpak.1.2
  light-nix-patch-flatpak-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-flatpak.1.2" (!c.services.flatpak.enable && !(hasBazaar c));

  # INVENTORY: patch-flatpak.1.3
  light-nix-patch-flatpak-1-3 =
    let
      c = nixos { ojuny.patch.flatpak.enable = lib.mkForce true; };
    in
    helpers.check "patch-flatpak.1.3" c.services.flatpak.enable;

  # INVENTORY: patch-flatpak.1.4
  light-nix-patch-flatpak-1-4 =
    let
      c = nixos { ojuny.patch.flatpak.enable = lib.mkForce true; };
    in
    helpers.check "patch-flatpak.1.4" (hasBazaar c);

  # INVENTORY: patch-flatpak.1.5
  light-nix-patch-flatpak-1-5 =
    let
      c = nixos { ojuny.patch.flatpak.enable = lib.mkForce true; };
    in
    helpers.check "patch-flatpak.1.5" (!(c.services.flatpak ? remotes));

  # INVENTORY: patch-flatpak.1.6
  light-nix-patch-flatpak-1-6 =
    let
      extra = {
        ojuny.patch.flatpak.enable = lib.mkForce true;
      };
      first = nixos extra;
      second = nixos extra;
    in
    helpers.check "patch-flatpak.1.6" (
      first.services.flatpak.enable == second.services.flatpak.enable
      && hasBazaar first == hasBazaar second
    );
}
