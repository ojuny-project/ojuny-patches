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
  module = helpers.nixosModule "patch-moonlight-sunshine" { };
  nixos =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
  enabled =
    extra:
    nixos (lib.recursiveUpdate { ojuny.patch.moonlight-sunshine.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-moonlight-sunshine.1.1
  light-nix-patch-moonlight-sunshine-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-moonlight-sunshine.1.1" (
      !c.ojuny.patch.moonlight-sunshine.enable
      && c.ojuny.patch.moonlight-sunshine.client
      && !c.ojuny.patch.moonlight-sunshine.host
      && c.ojuny.patch.moonlight-sunshine.hostName == null
      && c.ojuny.patch.moonlight-sunshine.hostPort == 47989
      && c.ojuny.patch.moonlight-sunshine.openFirewall
      && c.ojuny.patch.moonlight-sunshine.capSysAdmin
    );

  # INVENTORY: patch-moonlight-sunshine.1.2
  light-nix-patch-moonlight-sunshine-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-moonlight-sunshine.1.2" (
      !c.programs.moonlight-qt.enable && !c.services.sunshine.enable
    );

  # INVENTORY: patch-moonlight-sunshine.1.3
  light-nix-patch-moonlight-sunshine-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-moonlight-sunshine.1.3" (
      c.programs.moonlight-qt.enable && !c.services.sunshine.enable
    );

  # INVENTORY: patch-moonlight-sunshine.1.4
  light-nix-patch-moonlight-sunshine-1-4 =
    let
      c = enabled { ojuny.patch.moonlight-sunshine.host = lib.mkForce true; };
    in
    helpers.check "patch-moonlight-sunshine.1.4" (
      c.services.sunshine.enable
      && c.services.sunshine.autoStart
      && c.services.sunshine.openFirewall
      && c.services.sunshine.capSysAdmin
    );

  # INVENTORY: patch-moonlight-sunshine.1.5
  light-nix-patch-moonlight-sunshine-1-5 =
    let
      c = enabled {
        ojuny.patch.moonlight-sunshine.host = lib.mkForce true;
        users.users.alice = {
          isNormalUser = true;
          home = "/home/alice";
        };
        users.users.system = {
          isSystemUser = true;
        };
      };
    in
    helpers.check "patch-moonlight-sunshine.1.5" (
      lib.elem "alice" c.users.groups.uinput.members && !(lib.elem "system" c.users.groups.uinput.members)
    );

  # INVENTORY: patch-moonlight-sunshine.1.6
  light-nix-patch-moonlight-sunshine-1-6 =
    let
      named = enabled {
        ojuny.patch.moonlight-sunshine.host = lib.mkForce true;
        ojuny.patch.moonlight-sunshine.hostName = lib.mkForce "desk";
      };
      unnamed = enabled { ojuny.patch.moonlight-sunshine.host = lib.mkForce true; };
    in
    helpers.check "patch-moonlight-sunshine.1.6" (
      named.services.sunshine.settings.sunshine_name == "desk"
      && !(unnamed.services.sunshine.settings ? sunshine_name)
    );

  # INVENTORY: patch-moonlight-sunshine.1.7
  light-nix-patch-moonlight-sunshine-1-7 =
    let
      custom = enabled {
        ojuny.patch.moonlight-sunshine.host = lib.mkForce true;
        ojuny.patch.moonlight-sunshine.hostPort = lib.mkForce 50000;
      };
      default = enabled { ojuny.patch.moonlight-sunshine.host = lib.mkForce true; };
    in
    helpers.check "patch-moonlight-sunshine.1.7" (
      custom.services.sunshine.settings.port == 50000
      && lib.hasInfix "cfg.hostPort != 47989" (
        builtins.readFile ../../modules/patches/patch-moonlight-sunshine.nix
      )
    );

  # INVENTORY: patch-moonlight-sunshine.1.8
  light-nix-patch-moonlight-sunshine-1-8 =
    let
      c = enabled {
        ojuny.patch.moonlight-sunshine.host = lib.mkForce true;
        ojuny.patch.moonlight-sunshine.hostPort = lib.mkForce 65515;
      };
    in
    helpers.check "patch-moonlight-sunshine.1.8" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-moonlight-sunshine.1.9
  light-nix-patch-moonlight-sunshine-1-9 =
    let
      c = enabled {
        ojuny.patch.moonlight-sunshine.client = lib.mkForce false;
        ojuny.patch.moonlight-sunshine.host = lib.mkForce true;
      };
    in
    helpers.check "patch-moonlight-sunshine.1.9" (
      !c.programs.moonlight-qt.enable && c.services.sunshine.enable
    );
}
