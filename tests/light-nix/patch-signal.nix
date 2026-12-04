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
  module = helpers.nixosModule "patch-signal" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.signal.enable = lib.mkForce true; } extra);
  hasSignal =
    c: lib.any (p: lib.hasInfix "signal-desktop" (lib.getName p)) c.environment.systemPackages;
in
{
  # INVENTORY: patch-signal.1.1
  light-nix-patch-signal-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-signal.1.1" (
      !c.ojuny.patch.signal.enable
      && c.ojuny.patch.signal.setDefaultUriHandler
      && c.ojuny.patch.signal.addToDefaultApps
      && c.ojuny.patch.signal.package == pkgs.signal-desktop
      && c.ojuny.patch.signal.extraFlags == [ ]
    );

  # INVENTORY: patch-signal.1.2
  light-nix-patch-signal-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-signal.1.2" (
      !(hasSignal c) && !(c.xdg.mime.defaultApplications ? "x-scheme-handler/sgnl")
    );

  # INVENTORY: patch-signal.1.3
  light-nix-patch-signal-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-signal.1.3" (
      hasSignal c
      && c.xdg.mime.defaultApplications."x-scheme-handler/sgnl" == c.ojuny.patch.signal.desktopFile
      &&
        c.xdg.mime.defaultApplications."x-scheme-handler/signalcaptcha" == c.ojuny.patch.signal.desktopFile
    );

  # INVENTORY: patch-signal.1.4
  light-nix-patch-signal-1-4 =
    let
      old = enabled { ojuny.patch.signal.package = lib.mkForce pkgs.hello; };
      new = enabled { };
    in
    helpers.check "patch-signal.1.4" (
      old.ojuny.patch.signal.desktopFile == "signal-desktop.desktop"
      && new.ojuny.patch.signal.desktopFile == "signal.desktop"
    );

  # INVENTORY: patch-signal.1.5
  light-nix-patch-signal-1-5 =
    let
      c = enabled { ojuny.patch.signal.desktopFile = lib.mkForce "signal"; };
    in
    helpers.check "patch-signal.1.5" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-signal.1.6
  light-nix-patch-signal-1-6 =
    let
      c = enabled {
        ojuny.patch.signal.extraFlags = lib.mkForce [
          ""
          "--ozone-platform=x11"
        ];
      };
    in
    helpers.check "patch-signal.1.6" (
      c.ojuny.patch.signal.extraFlags == [
        ""
        "--ozone-platform=x11"
      ]
      && lib.hasInfix "wrapProgram $out/bin/signal-desktop" (
        builtins.readFile ../../modules/patches/patch-signal.nix
      )
    );

  # INVENTORY: patch-signal.1.7
  light-nix-patch-signal-1-7 =
    let
      c = enabled { };
    in
    helpers.check "patch-signal.1.7" (
      lib.any (p: lib.getName p == lib.getName pkgs.signal-desktop) c.environment.systemPackages
    );

  # INVENTORY: patch-signal.1.8
  light-nix-patch-signal-1-8 =
    let
      c = enabled {
        ojuny.patch.signal.setDefaultUriHandler = lib.mkForce false;
        ojuny.patch.signal.addToDefaultApps = lib.mkForce false;
      };
    in
    helpers.check "patch-signal.1.8" (
      !(c.xdg.mime.defaultApplications ? "x-scheme-handler/sgnl") && c.desktop.ojuny.defaultApps == [ ]
    );
}
