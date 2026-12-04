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
  module = helpers.nixosModule "patch-screenrecord" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-screenrecord.nix;
in
{
  # INVENTORY: patch-screenrecord.1.1
  light-nix-patch-screenrecord-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-screenrecord.1-1" (
      !c.ojuny.patch.screenrecord.enable
      && c.ojuny.patch.screenrecord.backend == "auto"
      && c.ojuny.patch.screenrecord.target == "region"
      && c.ojuny.patch.screenrecord.outputDir == "~/Videos"
      && c.ojuny.patch.screenrecord.frameRate == 60
      && c.ojuny.patch.screenrecord.resolution == ""
    );

  # INVENTORY: patch-screenrecord.1.2
  light-nix-patch-screenrecord-1-2 =
    let
      c = nixos { };
      a = c.ojuny.patch.screenrecord.audio;
      w = c.ojuny.patch.screenrecord.webcam;
    in
    helpers.check "patch-screenrecord.1-2" (
      a.desktop.enable
      && a.desktop.sink == ""
      && !a.desktop.mute
      && !a.microphone.enable
      && !a.levelMeter
      && !w.enable
      && w.size == "medium"
      && w.position == "bottom-right"
      && w.crop == "8:9"
      && w.format == null
      && w.resolution == null
    );

  # INVENTORY: patch-screenrecord.1.3
  light-nix-patch-screenrecord-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-screenrecord.1-3" (
      !c.ojuny.patch.screenrecord.buffer.enable
      && c.ojuny.patch.screenrecord.buffer.seconds == 30
      && c.ojuny.patch.screenrecord.indicator.enable
      && c.ojuny.patch.screenrecord.indicator.style == "plugin"
      && c.ojuny.patch.screenrecord.indicator.barId == "default"
      && !c.ojuny.patch.screenrecord.obs.enable
      && c.ojuny.patch.screenrecord.binds.enable
    );

  # INVENTORY: patch-screenrecord.1.4
  light-nix-patch-screenrecord-1-4 = helpers.check "patch-screenrecord.1-4" (
    lib.hasInfix "mkIf" source
  );

  # INVENTORY: patch-screenrecord.1.5
  light-nix-patch-screenrecord-1-5 = helpers.check "patch-screenrecord.1-5" (
    lib.hasInfix "PipeWire" source
    && lib.hasInfix "outputDir" source
    && lib.hasInfix "webcam.format" source
    && lib.hasInfix "WxH" source
  );

  # INVENTORY: patch-screenrecord.1.6
  light-nix-patch-screenrecord-1-6 = helpers.check "patch-screenrecord.1-6" (
    lib.hasInfix "gpu-screen-recorder" source
  );

  # INVENTORY: patch-screenrecord.1.25
  light-nix-patch-screenrecord-1-25 = helpers.check "patch-screenrecord.1-25" (
    lib.hasInfix "SUPER+ALT+R" source || lib.hasInfix "super+alt+r" source
  );

  # INVENTORY: patch-screenrecord.1.26
  light-nix-patch-screenrecord-1-26 = helpers.check "patch-screenrecord.1-26" (
    lib.hasInfix "WebcamOverlay" source && lib.hasInfix "window_rule" source
  );

  # INVENTORY: patch-screenrecord.1.27
  light-nix-patch-screenrecord-1-27 = helpers.check "patch-screenrecord.1-27" (
    lib.hasInfix "obs-studio" source && lib.hasInfix "globalBinds" source
  );

  # INVENTORY: patch-screenrecord.1.28
  light-nix-patch-screenrecord-1-28 = helpers.check "patch-screenrecord.1-28" (
    lib.hasInfix "plugin.json" source && lib.hasInfix "ScreenrecordWidget.qml" source
  );

  # INVENTORY: patch-screenrecord.1.29
  light-nix-patch-screenrecord-1-29 = helpers.check "patch-screenrecord.1-29" (
    lib.hasInfix "privacy" source && lib.hasInfix "indicator.style" source
  );
}
