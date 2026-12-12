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
  module = helpers.nixosModule "patch-audio-advanced" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra:
    nixos (
      lib.recursiveUpdate {
        ojuny.patch.audio-advanced.enable = lib.mkForce true;
        services.pipewire.enable = lib.mkForce true;
      } extra
    );
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) c.environment.systemPackages;
  onX86 = system == "x86_64-linux";
in
{
  # INVENTORY: patch-audio-advanced.1.1
  light-nix-patch-audio-advanced-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-audio-advanced.1-1" (
      !c.ojuny.patch.audio-advanced.enable
      && c.ojuny.patch.audio-advanced.easyeffects
      && c.ojuny.patch.audio-advanced.easyeffectsAutostart
      && !c.ojuny.patch.audio-advanced.carla
      && !c.ojuny.patch.audio-advanced.ardour
      && !c.ojuny.patch.audio-advanced.plugins
      && !c.ojuny.patch.audio-advanced.jack
      && !c.ojuny.patch.audio-advanced.wineasio
      && !c.ojuny.patch.audio-advanced.lowLatency
      && !c.ojuny.patch.audio-advanced.speakerTuning
    );

  # INVENTORY: patch-audio-advanced.1.2
  light-nix-patch-audio-advanced-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-audio-advanced.1-2" (
      c.ojuny.patch.audio-advanced.sampleRate == 48000
      && c.ojuny.patch.audio-advanced.quantum == 128
      && c.ojuny.patch.audio-advanced.realtimeGroupMembers == [ ]
      && c.ojuny.patch.audio-advanced.speakerTuningBass == 2.0
      && c.ojuny.patch.audio-advanced.speakerTuningTreble == -1.0
      && c.ojuny.patch.audio-advanced.speakerTuningTarget == ""
    );

  # INVENTORY: patch-audio-advanced.1.3
  light-nix-patch-audio-advanced-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-audio-advanced.1-3" (
      !(has c "easyeffects")
      && !(c.systemd.user.services ? easyeffects)
      && !(c.services.pipewire.extraConfig.pipewire ? "90-ojuny-audio-advanced")
    );

  # INVENTORY: patch-audio-advanced.1.4
  light-nix-patch-audio-advanced-1-4 =
    let
      on = enabled { };
      off = enabled { ojuny.patch.audio-advanced.easyeffects = lib.mkForce false; };
    in
    helpers.check "patch-audio-advanced.1-4" (has on "easyeffects" && !(has off "easyeffects"));

  # INVENTORY: patch-audio-advanced.1.5
  light-nix-patch-audio-advanced-1-5 =
    let
      c = enabled {
        ojuny.patch.audio-advanced.easyeffects = lib.mkForce false;
        ojuny.patch.audio-advanced.easyeffectsAutostart = lib.mkForce true;
      };
    in
    helpers.check "patch-audio-advanced.1-5" (!(c.systemd.user.services ? easyeffects));

  # INVENTORY: patch-audio-advanced.1.6
  light-nix-patch-audio-advanced-1-6 =
    let
      c = enabled { };
      service = c.systemd.user.services.easyeffects;
    in
    helpers.check "patch-audio-advanced.1-6" (
      lib.hasInfix "--hide-window --service-mode" service.serviceConfig.ExecStart
      && lib.hasInfix "--quit" service.serviceConfig.ExecStop
      && lib.elem "pipewire.service" service.unitConfig.After
      && lib.elem "wireplumber.service" service.unitConfig.PartOf
      && service.serviceConfig.Restart == "on-failure"
    );

  # INVENTORY: patch-audio-advanced.1.7
  light-nix-patch-audio-advanced-1-7 =
    let
      carla = enabled { ojuny.patch.audio-advanced.carla = lib.mkForce true; };
      ardour = enabled { ojuny.patch.audio-advanced.ardour = lib.mkForce true; };
      plugins = enabled { ojuny.patch.audio-advanced.plugins = lib.mkForce true; };
    in
    helpers.check "patch-audio-advanced.1-7" (
      has carla "carla" && has ardour "ardour" && has plugins "calf" && has plugins "lsp-plugins"
    );

  # INVENTORY: patch-audio-advanced.1.8
  light-nix-patch-audio-advanced-1-8 =
    let
      c = enabled { ojuny.patch.audio-advanced.jack = lib.mkForce true; };
    in
    helpers.check "patch-audio-advanced.1-8" (
      c.services.pipewire.jack.enable && has c "jack2" && has c "qjackctl" && has c "qpwgraph"
    );

  # INVENTORY: patch-audio-advanced.1.9
  light-nix-patch-audio-advanced-1-9 =
    let
      c = enabled { ojuny.patch.audio-advanced.wineasio = lib.mkForce true; };
    in
    helpers.check "patch-audio-advanced.1-9" (
      if onX86 then
        c.services.pipewire.jack.enable && has c "wineasio" && has c "wine"
      else
        !(lib.all (assertion: assertion.assertion) c.assertions)
    );

  # INVENTORY: patch-audio-advanced.1.10
  light-nix-patch-audio-advanced-1-10 = helpers.check "patch-audio-advanced.1-10" (
    lib.hasInfix "WineASIO is only packaged for x86_64-linux" (
      builtins.readFile ../../modules/patches/patch-audio-advanced.nix
    )
  );

  # INVENTORY: patch-audio-advanced.1.11
  light-nix-patch-audio-advanced-1-11 =
    let
      c = enabled {
        ojuny.patch.audio-advanced.lowLatency = lib.mkForce true;
        ojuny.patch.audio-advanced.sampleRate = lib.mkForce 96000;
        ojuny.patch.audio-advanced.quantum = lib.mkForce 256;
      };
      dropin = c.services.pipewire.extraConfig.pipewire."90-ojuny-audio-advanced";
    in
    helpers.check "patch-audio-advanced.1-11" (
      dropin."context.properties"."default.clock.rate" == 96000
      && dropin."context.properties"."default.clock.allowed-rates" == [ 96000 ]
      && dropin."context.properties"."default.clock.quantum" == 256
      && dropin."context.properties"."default.clock.min-quantum" == 256
      && dropin."context.properties"."default.clock.max-quantum" == 256
    );

  # INVENTORY: patch-audio-advanced.1.12
  light-nix-patch-audio-advanced-1-12 =
    let
      source = builtins.readFile ../../modules/patches/patch-audio-advanced.nix;
    in
    helpers.check "patch-audio-advanced.1-12" (
      lib.hasInfix "lib.types.ints.between 32 2048" source
      && lib.hasInfix "44100" source
      && lib.hasInfix "96000" source
    );

  # INVENTORY: patch-audio-advanced.1.13
  light-nix-patch-audio-advanced-1-13 =
    let
      withMembers = enabled {
        ojuny.patch.audio-advanced.realtimeGroupMembers = lib.mkForce [ "alice" ];
      };
      without = enabled { };
    in
    helpers.check "patch-audio-advanced.1-13" (
      withMembers.users.groups.realtime.members == [ "alice" ]
      && lib.any (
        limit: limit.item == "memlock" && limit.value == "unlimited"
      ) withMembers.security.pam.loginLimits
      && !(without.users.groups ? realtime)
    );

  # INVENTORY: patch-audio-advanced.1.14
  light-nix-patch-audio-advanced-1-14 =
    let
      c = enabled { ojuny.patch.audio-advanced.speakerTuning = lib.mkForce true; };
      service = c.systemd.user.services.ojuny-speaker-tuning;
    in
    helpers.check "patch-audio-advanced.1-14" (
      lib.elem "pipewire.service" service.unitConfig.Requires
      && lib.hasInfix "pipewire" service.serviceConfig.ExecStart
    );

  # INVENTORY: patch-audio-advanced.1.15
  light-nix-patch-audio-advanced-1-15 =
    let
      source = builtins.readFile ../../modules/patches/patch-audio-advanced.nix;
    in
    helpers.check "patch-audio-advanced.1-15" (
      lib.hasInfix "speakerTuningTarget != \"\"" source
      && lib.hasInfix "target.object" source
      && lib.hasInfix "node.dont-move" source
      && lib.hasInfix "node.dont-fallback" source
      && lib.hasInfix "node.linger" source
    );

  # INVENTORY: patch-audio-advanced.1.16
  light-nix-patch-audio-advanced-1-16 =
    let
      c = enabled {
        ojuny.patch.audio-advanced.speakerTuning = lib.mkForce true;
        ojuny.patch.audio-advanced.easyeffects = lib.mkForce true;
        ojuny.patch.audio-advanced.easyeffectsAutostart = lib.mkForce true;
      };
    in
    helpers.check "patch-audio-advanced.1-16" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-audio-advanced.1.17
  light-nix-patch-audio-advanced-1-17 =
    let
      c = nixos {
        ojuny.patch.audio-advanced.enable = lib.mkForce true;
        services.pipewire.enable = lib.mkForce false;
      };
    in
    helpers.check "patch-audio-advanced.1-17" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-audio-advanced.1.18
  light-nix-patch-audio-advanced-1-18 =
    let
      c = enabled {
        ojuny.patch.audio-advanced.jack = lib.mkForce true;
        services.jack.jackd.enable = lib.mkForce true;
      };
    in
    helpers.check "patch-audio-advanced.1-18" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-audio-advanced.1.19
  light-nix-patch-audio-advanced-1-19 =
    let
      c = enabled { };
    in
    helpers.check "patch-audio-advanced.1-19" c.security.rtkit.enable;

  # INVENTORY: patch-audio-advanced.1.20
  light-nix-patch-audio-advanced-1-20 =
    let
      c = enabled { services.pulseaudio.enable = lib.mkForce true; };
    in
    helpers.check "patch-audio-advanced.1-20" (!(lib.all (a: a.assertion) c.assertions));
}
