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
  module = helpers.nixosModule "patch-aux-hardware" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
in
{
  # INVENTORY: patch-aux-hardware.1.1
  light-nix-patch-aux-hardware-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-aux-hardware.1.1" (
      !c.ojuny.patch.aux-hardware.enable && !c.ojuny.patch.aux-hardware.tablet
    );

  # INVENTORY: patch-aux-hardware.1.2
  light-nix-patch-aux-hardware-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-aux-hardware.1.2" (
      !c.hardware.opentabletdriver.enable && !c.hardware.uinput.enable
    );

  # INVENTORY: patch-aux-hardware.1.3
  light-nix-patch-aux-hardware-1-3 =
    let
      c = nixos {
        ojuny.patch.aux-hardware.enable = lib.mkForce true;
        ojuny.patch.aux-hardware.tablet = lib.mkForce true;
      };
    in
    helpers.check "patch-aux-hardware.1.3" (
      c.hardware.opentabletdriver.enable && c.hardware.uinput.enable
    );

  # INVENTORY: patch-aux-hardware.1.4
  light-nix-patch-aux-hardware-1-4 =
    let
      c = nixos { ojuny.patch.aux-hardware.enable = lib.mkForce true; };
    in
    helpers.check "patch-aux-hardware.1.4" (
      !c.hardware.opentabletdriver.enable && !c.hardware.uinput.enable
    );

  # INVENTORY: patch-aux-hardware.1.5
  light-nix-patch-aux-hardware-1-5 =
    let
      c = nixos {
        ojuny.patches = false;
        ojuny.patch.aux-hardware.enable = lib.mkForce true;
        ojuny.patch.aux-hardware.tablet = lib.mkForce true;
      };
    in
    helpers.check "patch-aux-hardware.1.5" (
      !c.hardware.opentabletdriver.enable && !c.hardware.uinput.enable
    );

  # INVENTORY: patch-aux-hardware.1.6
  light-nix-patch-aux-hardware-1-6 =
    let
      extra = {
        ojuny.patch.aux-hardware.enable = lib.mkForce true;
        ojuny.patch.aux-hardware.tablet = lib.mkForce true;
      };
      first = nixos extra;
      second = nixos extra;
    in
    helpers.check "patch-aux-hardware.1.6" (
      first.hardware.opentabletdriver.enable == second.hardware.opentabletdriver.enable
      && first.hardware.uinput.enable == second.hardware.uinput.enable
    );
}
