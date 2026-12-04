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
  module = helpers.nixosModule "patch-password-manager" { };
  nixos =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
  enabled =
    extra:
    nixos (lib.recursiveUpdate { ojuny.patch.password-manager.enable = lib.mkForce true; } extra);
  has = c: name: lib.any (p: lib.hasPrefix name (lib.getName p)) c.environment.systemPackages;
in
{
  # INVENTORY: patch-password-manager.1.1
  light-nix-patch-password-manager-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-password-manager.1.1" (
      !c.ojuny.patch.password-manager.enable
      && c.ojuny.patch.password-manager.keepassxc.enable
      && c.ojuny.patch.password-manager.cli == "none"
      && !c.ojuny.patch.password-manager.browserIntegration
    );

  # INVENTORY: patch-password-manager.1.2
  light-nix-patch-password-manager-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-password-manager.1.2" (
      !(has c "keepassxc")
      && (c.desktop.ojuny.defaultApps or [ ]) == [ ]
      && !(c.xdg.mime.defaultApplications ? "application/x-keepass2")
    );

  # INVENTORY: patch-password-manager.1.3
  light-nix-patch-password-manager-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-password-manager.1.3" (
      has c "keepassxc"
      && lib.any (p: lib.hasInfix "keepassxc" (lib.getName p)) c.desktop.ojuny.defaultApps
      && c.xdg.mime.defaultApplications."application/x-keepass2" == "org.keepassxc.KeePassXC.desktop"
    );

  # INVENTORY: patch-password-manager.1.4
  light-nix-patch-password-manager-1-4 =
    let
      c = enabled {
        ojuny.patch.password-manager.keepassxc.enable = lib.mkForce false;
        ojuny.patch.password-manager.cli = lib.mkForce "none";
      };
    in
    helpers.check "patch-password-manager.1.4" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-password-manager.1.5
  light-nix-patch-password-manager-1-5 =
    let
      pass = enabled { ojuny.patch.password-manager.cli = lib.mkForce "pass"; };
      gopass = enabled { ojuny.patch.password-manager.cli = lib.mkForce "gopass"; };
      none = enabled { };
    in
    helpers.check "patch-password-manager.1.5" (
      has pass "pass" && has gopass "gopass" && !(has none "pass") && !(has none "gopass")
    );

  # INVENTORY: patch-password-manager.1.6
  light-nix-patch-password-manager-1-6 =
    let
      c = enabled {
        ojuny.patch.password-manager.keepassxc.enable = lib.mkForce false;
        ojuny.patch.password-manager.cli = lib.mkForce "pass";
        ojuny.patch.password-manager.browserIntegration = lib.mkForce true;
      };
    in
    helpers.check "patch-password-manager.1.6" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-password-manager.1.7
  light-nix-patch-password-manager-1-7 =
    let
      c = enabled {
        ojuny.patch.password-manager.browserIntegration = lib.mkForce true;
        programs.firefox.enable = lib.mkForce true;
        programs.chromium.enable = lib.mkForce true;
      };
      user = c.home-manager.users.test;
    in
    helpers.check "patch-password-manager.1.7" (
      user.programs.firefox.nativeMessagingHosts != [ ]
      && user.programs.chromium.nativeMessagingHosts != [ ]
    );

  # INVENTORY: patch-password-manager.1.8
  light-nix-patch-password-manager-1-8 =
    let
      c = enabled { ojuny.patch.password-manager.browserIntegration = lib.mkForce true; };
      user = c.home-manager.users.test;
    in
    helpers.check "patch-password-manager.1.8" (
      (user.programs.firefox.nativeMessagingHosts or [ ]) == [ ]
    );

  # INVENTORY: patch-password-manager.1.9
  light-nix-patch-password-manager-1-9 =
    let
      source = builtins.readFile ../../modules/patches/patch-password-manager.nix;
    in
    helpers.check "patch-password-manager.1.9" (
      !(lib.hasInfix "systemd.tmpfiles" source) && !(lib.hasInfix "system.activationScripts" source)
    );
}
