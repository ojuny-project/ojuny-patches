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
  module = helpers.nixosModule "patch-fido2" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled = extra: nixos (lib.recursiveUpdate { ojuny.patch.fido2.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-fido2.1.1
  light-nix-patch-fido2-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-fido2.1-1" (
      !c.ojuny.patch.fido2.enable
      && c.ojuny.patch.fido2.authFile == "/etc/fido2/fido2"
      && c.ojuny.patch.fido2.origin == "pam://ojuny"
      && c.ojuny.patch.fido2.appid == "pam://ojuny"
      && c.ojuny.patch.fido2.control == "sufficient"
      && c.ojuny.patch.fido2.cue
    );

  # INVENTORY: patch-fido2.1.2
  light-nix-patch-fido2-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-fido2.1-2" (
      c.ojuny.patch.fido2.services.login
      && c.ojuny.patch.fido2.services.greetd
      && c.ojuny.patch.fido2.services.lock
      && !c.ojuny.patch.fido2.services.sudo
      && !c.ojuny.patch.fido2.services.polkit
    );

  # INVENTORY: patch-fido2.1.3
  light-nix-patch-fido2-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-fido2.1-3" (
      !c.security.pam.services.login.u2fAuth
      && !(lib.any (rule: lib.hasInfix "fido2" rule) c.systemd.tmpfiles.rules)
      && !(lib.any (p: lib.hasInfix "fido2" (lib.getName p)) c.environment.systemPackages)
    );

  # INVENTORY: patch-fido2.1.4
  light-nix-patch-fido2-1-4 =
    let
      source = builtins.readFile ../../modules/patches/patch-fido2.nix;
    in
    helpers.check "patch-fido2.1-4" (
      lib.hasInfix "authfile=\${cfg.authFile}" source
      && lib.hasInfix "origin=\${cfg.origin}" source
      && lib.hasInfix "appid=\${cfg.appid}" source
      && lib.hasInfix "lib.optional cfg.cue \"cue\"" source
    );

  # INVENTORY: patch-fido2.1.5
  light-nix-patch-fido2-1-5 =
    let
      c = enabled {
        ojuny.patch.fido2.services.sudo = lib.mkForce true;
        ojuny.patch.fido2.services.polkit = lib.mkForce true;
      };
    in
    helpers.check "patch-fido2.1-5" (
      c.security.pam.services.login.u2fAuth
      && c.security.pam.services.greetd.u2fAuth
      && c.security.pam.services.sudo.u2fAuth
      && c.security.pam.services.polkit-1.u2fAuth
    );

  # INVENTORY: patch-fido2.1.6
  light-nix-patch-fido2-1-6 =
    let
      c = enabled { };
      source = builtins.readFile ../../modules/patches/patch-fido2.nix;
    in
    helpers.check "patch-fido2.1-6" (
      lib.hasInfix "pam_permit" source
      && lib.hasInfix "pam_deny" source
      && c.desktop.ojuny.dux.settings.enableU2f
    );

  # INVENTORY: patch-fido2.1.7
  light-nix-patch-fido2-1-7 =
    let
      sufficient = enabled { };
      required = enabled { ojuny.patch.fido2.control = lib.mkForce "required"; };
    in
    helpers.check "patch-fido2.1-7" (
      sufficient.desktop.ojuny.dux.settings.u2fMode == "or"
      && required.desktop.ojuny.dux.settings.u2fMode == "and"
    );

  # INVENTORY: patch-fido2.1.8
  light-nix-patch-fido2-1-8 =
    let
      c = enabled { ojuny.patch.fido2.control = lib.mkForce "required"; };
    in
    helpers.check "patch-fido2.1-8" (
      lib.any (warning: lib.hasInfix "/etc/fido2/fido2" warning) c.warnings
    );

  # INVENTORY: patch-fido2.1.9
  light-nix-patch-fido2-1-9 =
    let
      source = builtins.readFile ../../modules/patches/patch-fido2.nix;
    in
    helpers.check "patch-fido2.1-9" (
      lib.hasInfix "absolute" source
      && lib.hasInfix "/etc/fido2" source
      && lib.hasInfix "assertion" source
    );

  # INVENTORY: patch-fido2.1.10
  light-nix-patch-fido2-1-10 =
    let
      c = enabled { };
      rules = c.systemd.tmpfiles.rules;
    in
    helpers.check "patch-fido2.1-10" (
      lib.any (rule: lib.hasInfix "fido2" rule) rules
      && lib.any (rule: lib.hasInfix "0755" rule) rules
      && lib.any (rule: lib.hasInfix "0644" rule) rules
    );
}
