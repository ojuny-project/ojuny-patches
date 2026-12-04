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
  module = helpers.nixosModule "patch-custom-fastfetch" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  withHome =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
in
{
  # INVENTORY: patch-custom-fastfetch.1.1
  light-nix-patch-custom-fastfetch-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-custom-fastfetch.1.1" (
      !c.ojuny.patch.custom-fastfetch.enable && c.ojuny.patch.custom-fastfetch.settings == { }
    );

  # INVENTORY: patch-custom-fastfetch.1.2
  light-nix-patch-custom-fastfetch-1-2 =
    let
      c = withHome { };
    in
    helpers.check "patch-custom-fastfetch.1.2" (
      !(c.home-manager.users.test.programs ? fastfetch)
      || c.home-manager.users.test.programs.fastfetch.settings == { }
    );

  # INVENTORY: patch-custom-fastfetch.1.3
  light-nix-patch-custom-fastfetch-1-3 =
    let
      c = withHome { ojuny.patch.custom-fastfetch.enable = lib.mkForce true; };
    in
    helpers.check "patch-custom-fastfetch.1.3" (
      c.home-manager.users.test.programs.fastfetch.settings == { }
    );

  # INVENTORY: patch-custom-fastfetch.1.4
  light-nix-patch-custom-fastfetch-1-4 =
    let
      settings = {
        logo = {
          type = "small";
        };
        display = {
          separator = " -> ";
        };
      };
      c = withHome {
        ojuny.patch.custom-fastfetch.enable = lib.mkForce true;
        ojuny.patch.custom-fastfetch.settings = lib.mkForce settings;
      };
    in
    helpers.check "patch-custom-fastfetch.1.4" (
      c.home-manager.users.test.programs.fastfetch.settings == settings
    );

  # INVENTORY: patch-custom-fastfetch.1.5
  light-nix-patch-custom-fastfetch-1-5 =
    let
      settings = {
        logo = {
          type = "small";
        };
        modules = [
          { type = "title"; }
          { type = "os"; }
        ];
      };
      c = withHome {
        ojuny.patch.custom-fastfetch.enable = lib.mkForce true;
        ojuny.patch.custom-fastfetch.settings = lib.mkForce settings;
      };
    in
    helpers.check "patch-custom-fastfetch.1.5" (
      c.home-manager.users.test.programs.fastfetch.settings == settings
    );

  # INVENTORY: patch-custom-fastfetch.1.6
  light-nix-patch-custom-fastfetch-1-6 =
    let
      extra = {
        ojuny.patch.custom-fastfetch.enable = lib.mkForce true;
        ojuny.patch.custom-fastfetch.settings = lib.mkForce { logo.type = "small"; };
      };
      first = withHome extra;
      second = withHome extra;
    in
    helpers.check "patch-custom-fastfetch.1.6" (
      first.home-manager.users.test.programs.fastfetch.settings
      == second.home-manager.users.test.programs.fastfetch.settings
    );
}
