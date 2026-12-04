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
  module = helpers.nixosModule "patch-dictation" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.dictation.enable = lib.mkForce true; } extra);
  source = builtins.readFile ../../modules/patches/patch-dictation.nix;
in
{
  # INVENTORY: patch-dictation.1.1
  light-nix-patch-dictation-1-1 =
    let
      c = nixos { };
      v = c.ojuny.patch.dictation.voxtype;
    in
    helpers.check "patch-dictation.1-1" (
      !c.ojuny.patch.dictation.enable
      && c.ojuny.patch.dictation.backend == "voxtype"
      && v.device == "default"
      && v.model == "base.en"
      && v.modelFile == null
      && v.downloadModel
      && v.pauseMedia
      && v.language == "en"
    );

  # INVENTORY: patch-dictation.1.2
  light-nix-patch-dictation-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-dictation.1-2" (
      c.ojuny.patch.dictation.voxtype.outputMode == "type"
      && c.ojuny.patch.dictation.voxtype.maxDurationSecs == 60
      && c.ojuny.patch.dictation.superwhisper.package == null
      && c.ojuny.patch.dictation.hotkey.enable
      && c.ojuny.patch.dictation.indicator.barWidget
    );

  # INVENTORY: patch-dictation.1.3
  light-nix-patch-dictation-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-dictation.1-3" (
      !(c.systemd.user.services ? voxtype)
      && !(((c.desktop.ojuny.mango or { }).binds or { }) ? common)
      && !(((c.desktop.ojuny.dux or { }).barConfigs or { }) ? default)
    );

  # INVENTORY: patch-dictation.1.4
  light-nix-patch-dictation-1-4 = helpers.check "patch-dictation.1-4" (
    lib.hasInfix "sample_rate" source
    && lib.hasInfix "max_duration_secs" source
    && lib.hasInfix "pause_media" source
    && lib.hasInfix "[output]" source
  );

  # INVENTORY: patch-dictation.1.5
  light-nix-patch-dictation-1-5 = helpers.check "patch-dictation.1-5" (
    lib.hasInfix "modelFile" source && lib.hasInfix "model" source
  );

  # INVENTORY: patch-dictation.1.6
  light-nix-patch-dictation-1-6 = helpers.check "patch-dictation.1-6" (
    lib.hasInfix "--download" source && lib.hasInfix "ExecStartPre" source
  );

  # INVENTORY: patch-dictation.1.14
  light-nix-patch-dictation-1-14 =
    let
      c = enabled { };
    in
    helpers.check "patch-dictation.1-14" (
      lib.hasInfix "spawn_shell" source && lib.hasInfix "ojuny-dictation toggle" source
    );

  # INVENTORY: patch-dictation.1.15
  light-nix-patch-dictation-1-15 =
    let
      c = enabled { };
    in
    helpers.check "patch-dictation.1-15" (
      c.desktop.ojuny.dux.barConfigs.default.rightWidgets ? privacyIndicator
      && lib.hasInfix "microphone" source
    );

  # INVENTORY: patch-dictation.1.16
  light-nix-patch-dictation-1-16 = helpers.check "patch-dictation.1-16" (
    lib.hasInfix "is not defined" source && lib.hasInfix "hotkey" source
  );

  # INVENTORY: patch-dictation.1.19
  light-nix-patch-dictation-1-19 = helpers.check "patch-dictation.1-19" (
    lib.hasInfix "lib.types.ints.between 5 600" source && lib.hasInfix "lib.types.enum" source
  );
}
