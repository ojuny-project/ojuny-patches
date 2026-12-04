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
  module = helpers.nixosModule "patch-remote-desktop" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-remote-desktop.nix;
in
{
  # INVENTORY: patch-remote-desktop.1.1
  light-nix-patch-remote-desktop-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-remote-desktop.1-1" (
      !c.ojuny.patch.remoteDesktop.enable
      && c.ojuny.patch.remoteDesktop.indicator.vnc
      && c.ojuny.patch.remoteDesktop.indicator.rdp
      && c.ojuny.patch.remoteDesktop.indicator.recording
      && c.ojuny.patch.remoteDesktop.indicator.privacyIndicator
      && !c.ojuny.patch.remoteDesktop.indicator.listeningPorts
    );

  # INVENTORY: patch-remote-desktop.1.2
  light-nix-patch-remote-desktop-1-2 =
    let
      c = nixos { };
      i = c.ojuny.patch.remoteDesktop.indicator;
    in
    helpers.check "patch-remote-desktop.1-2" (
      i.vncPort == 5900
      && i.rdpPort == 3389
      && i.refreshSeconds == 5
      && i.showFavicons
      && i.extraWatches == [ ]
      && i.ignoredPorts == [ ]
      && i.labels == { }
    );

  # INVENTORY: patch-remote-desktop.1.3
  light-nix-patch-remote-desktop-1-3 = helpers.check "patch-remote-desktop.1-3" (
    lib.hasInfix "rustdesk" source
    && lib.hasInfix "waypipe" source
    && lib.hasInfix "wayvnc" source
    && lib.hasInfix "tigervnc" source
  );

  # INVENTORY: patch-remote-desktop.1.4
  light-nix-patch-remote-desktop-1-4 = helpers.check "patch-remote-desktop.1-4" (
    lib.hasInfix "mkIf" source
  );

  # INVENTORY: patch-remote-desktop.1.5
  light-nix-patch-remote-desktop-1-5 = helpers.check "patch-remote-desktop.1-5" (
    lib.hasInfix "apps.rustdesk" source && lib.hasInfix "apps.vncViewer" source
  );

  # INVENTORY: patch-remote-desktop.1.6
  light-nix-patch-remote-desktop-1-6 = helpers.check "patch-remote-desktop.1-6" (
    lib.hasInfix "rangeWatches" source && lib.hasInfix "1000-9999" source
  );

  # INVENTORY: patch-remote-desktop.1.7
  light-nix-patch-remote-desktop-1-7 = helpers.check "patch-remote-desktop.1-7" (
    lib.hasInfix "labels" source && lib.hasInfix "Ports" source
  );

  # INVENTORY: patch-remote-desktop.1.8
  light-nix-patch-remote-desktop-1-8 = helpers.check "patch-remote-desktop.1-8" (
    lib.hasInfix "ignoredPorts" source && lib.hasInfix "refreshSeconds" source
  );

  # INVENTORY: patch-remote-desktop.1.9
  light-nix-patch-remote-desktop-1-9 = helpers.check "patch-remote-desktop.1-9" (
    lib.hasInfix "same port" source || lib.hasInfix "vncPort" source
  );

  # INVENTORY: patch-remote-desktop.1.10
  light-nix-patch-remote-desktop-1-10 = helpers.check "patch-remote-desktop.1-10" (
    lib.hasInfix "extraWatches" source && lib.hasInfix "lib.types" source
  );

  # INVENTORY: patch-remote-desktop.1.11
  light-nix-patch-remote-desktop-1-11 = helpers.check "patch-remote-desktop.1-11" (
    lib.hasInfix "privacyIndicator" source
  );

  # INVENTORY: patch-remote-desktop.1.12
  light-nix-patch-remote-desktop-1-12 = helpers.check "patch-remote-desktop.1-12" (
    lib.hasInfix "recording" source && lib.hasInfix "screenCaptureToolbar" source
  );

  # INVENTORY: patch-remote-desktop.1.13
  light-nix-patch-remote-desktop-1-13 = helpers.check "patch-remote-desktop.1-13" (
    lib.hasInfix "localServices" source && lib.hasInfix "hasPlugins" source
  );

  # INVENTORY: patch-remote-desktop.1.14
  light-nix-patch-remote-desktop-1-14 = helpers.check "patch-remote-desktop.1-14" (
    !(lib.hasInfix "xrdp" source) && !(lib.hasInfix "wayvnc.service" source)
  );
}
