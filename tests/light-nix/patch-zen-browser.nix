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
  inputs = {
    zen-browser.packages.${system}.default = pkgs.hello;
  };
  module = helpers.nixosModule "patch-zen-browser" inputs;
  moduleWithoutInput = helpers.nixosModule "patch-zen-browser" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  missing =
    extra:
    (helpers.evalSystem {
      module = moduleWithoutInput;
      inherit extra;
    }).config;
in
{
  # INVENTORY: patch-zen-browser.1.1
  light-nix-patch-zen-browser-1-1 =
    let
      c = missing { };
    in
    helpers.check "patch-zen-browser.1.1" (
      !c.ojuny.patch.zen-browser.enable
      && c.ojuny.patch.zen-browser.defaultBrowser
      && c.ojuny.patch.zen-browser.browserBind
    );

  # INVENTORY: patch-zen-browser.1.2
  light-nix-patch-zen-browser-1-2 =
    let
      c = missing { ojuny.patch.zen-browser.enable = lib.mkForce true; };
    in
    helpers.check "patch-zen-browser.1.2" (
      !(lib.any (p: lib.getName p == "zen") c.environment.systemPackages)
      && !(lib.all (a: a.assertion) c.assertions)
    );

  # INVENTORY: patch-zen-browser.1.3
  light-nix-patch-zen-browser-1-3 =
    let
      c = nixos { ojuny.patch.zen-browser.enable = lib.mkForce true; };
    in
    helpers.check "patch-zen-browser.1.3" (
      lib.any (p: lib.getName p == "hello") c.environment.systemPackages
      && lib.any (p: lib.getName p == "hello") c.desktop.ojuny.defaultApps
    );

  # INVENTORY: patch-zen-browser.1.4
  light-nix-patch-zen-browser-1-4 =
    let
      c = nixos { ojuny.patch.zen-browser.enable = lib.mkForce true; };
    in
    helpers.check "patch-zen-browser.1.4" (
      c.xdg.mime.defaultApplications."text/html" == "zen.desktop"
      && c.xdg.mime.defaultApplications."application/pdf" == "zen.desktop"
      && c.xdg.mime.defaultApplications."x-scheme-handler/mailto" == "zen.desktop"
      && c.xdg.mime.addedAssociations."text/html" == "zen.desktop"
    );

  # INVENTORY: patch-zen-browser.1.5
  light-nix-patch-zen-browser-1-5 =
    let
      c = nixos {
        ojuny.patch.zen-browser.enable = lib.mkForce true;
        ojuny.patch.zen-browser.defaultBrowser = lib.mkForce false;
      };
    in
    helpers.check "patch-zen-browser.1.5" (!(c.xdg.mime.defaultApplications ? "text/html"));

  # INVENTORY: patch-zen-browser.1.6
  light-nix-patch-zen-browser-1-6 =
    let
      both = nixos {
        ojuny.patch.zen-browser.enable = lib.mkForce true;
        ojuny.patch.zen-browser.defaultBrowser = lib.mkForce false;
        ojuny.patch.zen-browser.browserBind = lib.mkForce true;
      };
      neither = nixos {
        ojuny.patch.zen-browser.enable = lib.mkForce true;
        ojuny.patch.zen-browser.defaultBrowser = lib.mkForce false;
        ojuny.patch.zen-browser.browserBind = lib.mkForce false;
      };
    in
    helpers.check "patch-zen-browser.1.6" (
      both.ojuny.browser.command == "zen --new-window" && neither.ojuny.browser.command == null
    );

  # INVENTORY: patch-zen-browser.1.7
  light-nix-patch-zen-browser-1-7 =
    let
      c = nixos { };
    in
    helpers.check "patch-zen-browser.1.7" c.xdg.mime.enable;
}
