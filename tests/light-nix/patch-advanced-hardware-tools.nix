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
  module = helpers.nixosModule "patch-advanced-hardware-tools" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra:
    nixos (
      lib.recursiveUpdate { ojuny.patch.advanced-hardware-tools.enable = lib.mkForce true; } extra
    );
  facter = product: {
    hardware.facter.report = lib.mkForce {
      smbios.system.product = product;
      hardware.cpu = [ ];
    };
  };
  facterVendor = vendor: {
    hardware.facter.report = lib.mkForce {
      hardware.cpu = [ { vendor_name = vendor; } ];
      smbios.system.product = "";
    };
  };
  onX86 = system == "x86_64-linux";
in
{
  # INVENTORY: patch-advanced-hardware-tools.1.1
  light-nix-patch-advanced-hardware-tools-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-advanced-hardware-tools.1-1" (
      !c.ojuny.patch.advanced-hardware-tools.enable
      && !c.ojuny.patch.advanced-hardware-tools.cpu.enable
      && !c.ojuny.patch.advanced-hardware-tools.haptics.enable
      && !c.ojuny.patch.advanced-hardware-tools.fan.enable
      && c.ojuny.patch.advanced-hardware-tools.cpu.governor == "schedutil"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.2
  light-nix-patch-advanced-hardware-tools-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-advanced-hardware-tools.1-2" (
      c.ojuny.patch.advanced-hardware-tools.cpu.epp == "default"
      && c.ojuny.patch.advanced-hardware-tools.haptics.device == "auto"
      && c.ojuny.patch.advanced-hardware-tools.haptics.package == null
      && c.ojuny.patch.advanced-hardware-tools.haptics.strength == "mid"
      && c.ojuny.patch.advanced-hardware-tools.fan.mode == "thermald"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.3
  light-nix-patch-advanced-hardware-tools-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-advanced-hardware-tools.1-3" (
      c.powerManagement.cpuFreqGovernor == null
      && !c.services.thermald.enable
      && !c.hardware.fancontrol.enable
      && !(c.systemd.services ? ojuny-cpu-epp)
      && !(c.systemd.services ? ojuny-haptics)
    );

  # INVENTORY: patch-advanced-hardware-tools.1.4
  light-nix-patch-advanced-hardware-tools-1-4 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.cpu.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.cpu.governor = lib.mkForce "schedutil";
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-4" (
      c.powerManagement.cpuFreqGovernor == "schedutil"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.5
  light-nix-patch-advanced-hardware-tools-1-5 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.cpu.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.cpu.governor = lib.mkForce "kernel";
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-5" (c.powerManagement.cpuFreqGovernor == null);

  # INVENTORY: patch-advanced-hardware-tools.1.6
  light-nix-patch-advanced-hardware-tools-1-6 =
    let
      c = enabled { ojuny.patch.advanced-hardware-tools.cpu.enable = lib.mkForce true; };
    in
    helpers.check "patch-advanced-hardware-tools.1-6" (!(c.systemd.services ? ojuny-cpu-epp));

  # INVENTORY: patch-advanced-hardware-tools.1.7
  light-nix-patch-advanced-hardware-tools-1-7 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.cpu.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.cpu.epp = lib.mkForce "performance";
      };
      service = c.systemd.services.ojuny-cpu-epp;
    in
    helpers.check "patch-advanced-hardware-tools.1-7" (
      service.serviceConfig.Type == "oneshot"
      && lib.hasInfix "energy_performance_preference" service.script
      && lib.hasInfix "|| true" service.script
    );

  # INVENTORY: patch-advanced-hardware-tools.1.8
  light-nix-patch-advanced-hardware-tools-1-8 =
    let
      conflict =
        setting:
        enabled (
          lib.recursiveUpdate {
            ojuny.patch.advanced-hardware-tools.cpu.enable = lib.mkForce true;
          } setting
        );
      ppd = conflict { services.power-profiles-daemon.enable = lib.mkForce true; };
      auto = conflict { services.auto-cpufreq.enable = lib.mkForce true; };
      tlp = conflict { services.tlp.enable = lib.mkForce true; };
    in
    helpers.check "patch-advanced-hardware-tools.1-8" (
      !(lib.all (a: a.assertion) ppd.assertions)
      && !(lib.all (a: a.assertion) auto.assertions)
      && !(lib.all (a: a.assertion) tlp.assertions)
    );

  # INVENTORY: patch-advanced-hardware-tools.1.9
  light-nix-patch-advanced-hardware-tools-1-9 =
    let
      xps = enabled (facter "XPS 13");
      asus = enabled (facter "H7407BA");
      plain = enabled (facter "ThinkPad");
    in
    helpers.check "patch-advanced-hardware-tools.1-9" (
      xps.ojuny.patch.advanced-hardware-tools.haptics.detected == "dell-xps"
      && asus.ojuny.patch.advanced-hardware-tools.haptics.detected == "asus-proart-p14"
      && plain.ojuny.patch.advanced-hardware-tools.haptics.detected == "none"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.10
  light-nix-patch-advanced-hardware-tools-1-10 =
    let
      c = enabled (
        lib.recursiveUpdate (facter "XPS") {
          ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "asus-proart-p14";
        }
      );
    in
    helpers.check "patch-advanced-hardware-tools.1-10" (
      c.ojuny.patch.advanced-hardware-tools.haptics.detected == "asus-proart-p14"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.11
  light-nix-patch-advanced-hardware-tools-1-11 =
    let
      dell = enabled { ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "dell-xps"; };
      asus = enabled {
        ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "asus-proart-p14";
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-11" (
      !dell.ojuny.patch.advanced-hardware-tools.haptics.ready
      && asus.ojuny.patch.advanced-hardware-tools.haptics.ready
    );

  # INVENTORY: patch-advanced-hardware-tools.1.12
  light-nix-patch-advanced-hardware-tools-1-12 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.haptics.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "none";
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-12" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-advanced-hardware-tools.1.13
  light-nix-patch-advanced-hardware-tools-1-13 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.haptics.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "asus-proart-p14";
      };
      text = c.environment.etc."libinput/local-overrides.quirks".text;
    in
    helpers.check "patch-advanced-hardware-tools.1-13" (
      lib.hasInfix "0x093A" text
      && lib.hasInfix "0x4F02" text
      && lib.hasInfix "H7407BA" text
      && lib.hasInfix "+INPUT_PROP_PRESSUREPAD" text
    );

  # INVENTORY: patch-advanced-hardware-tools.1.14
  light-nix-patch-advanced-hardware-tools-1-14 =
    let
      strength =
        value:
        enabled {
          ojuny.patch.advanced-hardware-tools.haptics.enable = lib.mkForce true;
          ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "dell-xps";
          ojuny.patch.advanced-hardware-tools.haptics.strength = lib.mkForce value;
          ojuny.patch.advanced-hardware-tools.haptics.package = lib.mkForce pkgs.hello;
        };
    in
    helpers.check "patch-advanced-hardware-tools.1-14" (
      lib.hasInfix "INTENSITY=10" (strength "low").environment.etc."ojuny-dell-haptic.conf".text
      && lib.hasInfix "INTENSITY=50" (strength "mid").environment.etc."ojuny-dell-haptic.conf".text
      && lib.hasInfix "INTENSITY=100" (strength "high").environment.etc."ojuny-dell-haptic.conf".text
    );

  # INVENTORY: patch-advanced-hardware-tools.1.15
  light-nix-patch-advanced-hardware-tools-1-15 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.haptics.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "dell-xps";
        ojuny.patch.advanced-hardware-tools.haptics.package = lib.mkForce pkgs.hello;
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-15" (
      lib.hasInfix "power/control" c.services.udev.extraRules
      && lib.any (rule: lib.hasInfix "dell-haptic.conf" rule) c.systemd.tmpfiles.rules
    );

  # INVENTORY: patch-advanced-hardware-tools.1.16
  light-nix-patch-advanced-hardware-tools-1-16 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.haptics.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.haptics.device = lib.mkForce "dell-xps";
        ojuny.patch.advanced-hardware-tools.haptics.package = lib.mkForce pkgs.hello;
      };
      service = c.systemd.services.ojuny-haptics;
    in
    helpers.check "patch-advanced-hardware-tools.1-16" (
      service.unitConfig.ConditionPathExists == "/sys/bus/i2c/devices/i2c-VEN_06CB:00"
      && service.serviceConfig.Restart == "on-failure"
      && lib.hasInfix "dell-xps-touchpad-haptics-daemon" service.serviceConfig.ExecStart
      && service.environment.DELL_XPS_TOUCHPAD_HAPTICS_HOME == "/var/lib/ojuny-haptics"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.17
  light-nix-patch-advanced-hardware-tools-1-17 =
    let
      c = enabled (
        lib.recursiveUpdate (facterVendor "AuthenticAMD") {
          ojuny.patch.advanced-hardware-tools.fan.enable = lib.mkForce true;
        }
      );
    in
    helpers.check "patch-advanced-hardware-tools.1-17" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-advanced-hardware-tools.1.18
  light-nix-patch-advanced-hardware-tools-1-18 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.fan.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.fan.mode = lib.mkForce "fancontrol";
        ojuny.patch.advanced-hardware-tools.fan.fancontrolConfig = lib.mkForce "";
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-18" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-advanced-hardware-tools.1.19
  light-nix-patch-advanced-hardware-tools-1-19 =
    let
      c = enabled {
        ojuny.patch.advanced-hardware-tools.fan.enable = lib.mkForce true;
        ojuny.patch.advanced-hardware-tools.fan.mode = lib.mkForce "fancontrol";
        ojuny.patch.advanced-hardware-tools.fan.fancontrolConfig = lib.mkForce "INTERVAL=10\n";
      };
    in
    helpers.check "patch-advanced-hardware-tools.1-19" (
      c.hardware.fancontrol.enable && c.hardware.fancontrol.config == "INTERVAL=10\n"
    );

  # INVENTORY: patch-advanced-hardware-tools.1.20
  light-nix-patch-advanced-hardware-tools-1-20 =
    let
      c = enabled (
        lib.recursiveUpdate (facterVendor "GenuineIntel") {
          ojuny.patch.advanced-hardware-tools.fan.enable = lib.mkForce true;
          ojuny.patch.advanced-hardware-tools.fan.ignoreCpuidCheck = lib.mkForce true;
        }
      );
    in
    helpers.check "patch-advanced-hardware-tools.1-20" (
      !onX86
      || (
        c.services.thermald.enable
        && c.services.thermald.ignoreCpuidCheck
        && c.systemd.services.thermald.serviceConfig ? ExecCondition
      )
    );

  # INVENTORY: patch-advanced-hardware-tools.1.21
  light-nix-patch-advanced-hardware-tools-1-21 =
    let
      empty = enabled { };
      intel = enabled (facterVendor "GenuineIntel");
      amd = enabled (facterVendor "AuthenticAMD");
    in
    helpers.check "patch-advanced-hardware-tools.1-21" (
      empty.ojuny.patch.advanced-hardware-tools.fan.detected
      && intel.ojuny.patch.advanced-hardware-tools.fan.detected
      && !amd.ojuny.patch.advanced-hardware-tools.fan.detected
    );
}
