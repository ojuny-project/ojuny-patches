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
  module = helpers.nixosModule "patch-secondary-desktop" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra:
    nixos (lib.recursiveUpdate { ojuny.patch.secondary-desktop.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-secondary-desktop.1.1
  light-nix-patch-secondary-desktop-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-secondary-desktop.1-1" (
      !c.ojuny.patch.secondary-desktop.enable
      && !c.ojuny.patch.secondary-desktop.plasma
      && !c.ojuny.patch.secondary-desktop.gnome
      && !c.ojuny.patch.secondary-desktop.xfce
      && !c.ojuny.patch.secondary-desktop.cosmic
      && !c.ojuny.patch.secondary-desktop.cinnamon
      && c.ojuny.patch.secondary-desktop.appindicator
      && !c.ojuny.patch.secondary-desktop.games
      && c.ojuny.patch.secondary-desktop.excludePackages
      && c.ojuny.patch.secondary-desktop.gcrSshAgent
    );

  # INVENTORY: patch-secondary-desktop.1.2
  light-nix-patch-secondary-desktop-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-secondary-desktop.1-2" (
      !c.services.desktopManager.gnome.enable
      && !c.services.desktopManager.plasma6.enable
      && !c.services.gnome.gcr-ssh-agent.enable
      && c.services.displayManager.defaultSession != "ojuny"
    );

  # INVENTORY: patch-secondary-desktop.1.3
  light-nix-patch-secondary-desktop-1-3 =
    let
      plasma = enabled { ojuny.patch.secondary-desktop.plasma = lib.mkForce true; };
      gnome = enabled { ojuny.patch.secondary-desktop.gnome = lib.mkForce true; };
      cosmic = enabled { ojuny.patch.secondary-desktop.cosmic = lib.mkForce true; };
      xfce = enabled { ojuny.patch.secondary-desktop.xfce = lib.mkForce true; };
      cinnamon = enabled { ojuny.patch.secondary-desktop.cinnamon = lib.mkForce true; };
    in
    helpers.check "patch-secondary-desktop.1-3" (
      plasma.services.desktopManager.plasma6.enable
      && gnome.services.desktopManager.gnome.enable
      && cosmic.services.desktopManager.cosmic.enable
      && xfce.services.xserver.desktopManager.xfce.enable
      && cinnamon.services.xserver.desktopManager.cinnamon.enable
    );

  # INVENTORY: patch-secondary-desktop.1.4
  light-nix-patch-secondary-desktop-1-4 =
    let
      xfce = enabled { ojuny.patch.secondary-desktop.xfce = lib.mkForce true; };
      cinnamon = enabled { ojuny.patch.secondary-desktop.cinnamon = lib.mkForce true; };
      plasma = enabled { ojuny.patch.secondary-desktop.plasma = lib.mkForce true; };
      gnome = enabled { ojuny.patch.secondary-desktop.gnome = lib.mkForce true; };
      cosmic = enabled { ojuny.patch.secondary-desktop.cosmic = lib.mkForce true; };
    in
    helpers.check "patch-secondary-desktop.1-4" (
      xfce.services.xserver.enable
      && cinnamon.services.xserver.enable
      && !plasma.services.xserver.enable
      && !gnome.services.xserver.enable
      && !cosmic.services.xserver.enable
    );

  # INVENTORY: patch-secondary-desktop.1.5
  light-nix-patch-secondary-desktop-1-5 =
    let
      c = enabled { };
    in
    helpers.check "patch-secondary-desktop.1-5" (c.services.displayManager.defaultSession == "ojuny");

  # INVENTORY: patch-secondary-desktop.1.6
  light-nix-patch-secondary-desktop-1-6 =
    let
      on = enabled {
        ojuny.patch.secondary-desktop.gnome = lib.mkForce true;
        ojuny.patch.secondary-desktop.games = lib.mkForce true;
      };
      off = enabled { ojuny.patch.secondary-desktop.gnome = lib.mkForce true; };
    in
    helpers.check "patch-secondary-desktop.1-6" (
      on.services.gnome.games.enable && !off.services.gnome.games.enable
    );

  # INVENTORY: patch-secondary-desktop.1.7
  light-nix-patch-secondary-desktop-1-7 =
    let
      on = enabled { ojuny.patch.secondary-desktop.gnome = lib.mkForce true; };
      off = enabled {
        ojuny.patch.secondary-desktop.gnome = lib.mkForce true;
        ojuny.patch.secondary-desktop.excludePackages = lib.mkForce false;
      };
    in
    helpers.check "patch-secondary-desktop.1-7" (
      lib.any (p: lib.hasInfix "gnome-tour" (lib.getName p)) on.environment.gnome.excludePackages
      && off.environment.gnome.excludePackages == [ ]
    );

  # INVENTORY: patch-secondary-desktop.1.8
  light-nix-patch-secondary-desktop-1-8 =
    let
      on = enabled { ojuny.patch.secondary-desktop.gnome = lib.mkForce true; };
      off = enabled {
        ojuny.patch.secondary-desktop.gnome = lib.mkForce true;
        ojuny.patch.secondary-desktop.appindicator = lib.mkForce false;
      };
      gnomeOff = enabled { ojuny.patch.secondary-desktop.appindicator = lib.mkForce true; };
      indicator =
        c: lib.any (p: lib.hasInfix "appindicator" (lib.getName p)) c.environment.systemPackages;
    in
    helpers.check "patch-secondary-desktop.1-8" (
      indicator on
      && !(indicator off)
      && !(indicator gnomeOff)
      && on.programs.dconf.profiles.user.databases != [ ]
      && gnomeOff.programs.dconf.profiles.user.databases == [ ]
    );

  # INVENTORY: patch-secondary-desktop.1.9
  light-nix-patch-secondary-desktop-1-9 =
    let
      on = enabled { ojuny.patch.secondary-desktop.gnome = lib.mkForce true; };
      off = enabled {
        ojuny.patch.secondary-desktop.gnome = lib.mkForce true;
        ojuny.patch.secondary-desktop.gcrSshAgent = lib.mkForce false;
      };
    in
    helpers.check "patch-secondary-desktop.1-9" (
      on.services.gnome.gcr-ssh-agent.enable && !off.services.gnome.gcr-ssh-agent.enable
    );
}
