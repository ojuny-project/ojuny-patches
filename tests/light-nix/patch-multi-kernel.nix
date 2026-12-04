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
  module = helpers.nixosModule "patch-multi-kernel" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.multi-kernel.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-multi-kernel.1.1
  light-nix-patch-multi-kernel-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-multi-kernel.1.1" (
      !c.ojuny.patch.multi-kernel.enable
      && c.ojuny.patch.multi-kernel.selected == "default"
      && !c.ojuny.patch.multi-kernel.multiBoot
      &&
        c.ojuny.patch.multi-kernel.kernels == [
          "default"
          "latest"
        ]
      && c.ojuny.patch.multi-kernel.generationLimit == 5
      && c.ojuny.patch.multi-kernel.kernelPackages ? default
      && c.ojuny.patch.multi-kernel.kernelPackages ? latest
    );

  # INVENTORY: patch-multi-kernel.1.2
  light-nix-patch-multi-kernel-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-multi-kernel.1.2" (c.specialisation == { });

  # INVENTORY: patch-multi-kernel.1.3
  light-nix-patch-multi-kernel-1-3 =
    let
      c = enabled { ojuny.patch.multi-kernel.selected = lib.mkForce "latest"; };
    in
    helpers.check "patch-multi-kernel.1.3" (
      c.boot.kernelPackages.kernel.version == pkgs.linuxPackages_latest.kernel.version
    );

  # INVENTORY: patch-multi-kernel.1.4
  light-nix-patch-multi-kernel-1-4 =
    let
      c = enabled { ojuny.patch.multi-kernel.multiBoot = lib.mkForce true; };
    in
    helpers.check "patch-multi-kernel.1.4" (c.specialisation ? "kernel-latest");

  # INVENTORY: patch-multi-kernel.1.5
  light-nix-patch-multi-kernel-1-5 =
    let
      c = enabled {
        ojuny.patch.multi-kernel.multiBoot = lib.mkForce true;
        ojuny.patch.multi-kernel.selected = lib.mkForce "latest";
      };
    in
    helpers.check "patch-multi-kernel.1.5" (!(c.specialisation ? "kernel-latest"));

  # INVENTORY: patch-multi-kernel.1.6
  light-nix-patch-multi-kernel-1-6 =
    let
      c = enabled { };
    in
    helpers.check "patch-multi-kernel.1.6" (c.specialisation == { });

  # INVENTORY: patch-multi-kernel.1.7
  light-nix-patch-multi-kernel-1-7 =
    let
      systemdBoot = enabled {
        ojuny.patch.multi-kernel.multiBoot = lib.mkForce true;
        boot.loader.systemd-boot.enable = lib.mkForce true;
      };
      grub = enabled {
        ojuny.patch.multi-kernel.multiBoot = lib.mkForce true;
        boot.loader.grub.enable = lib.mkForce true;
      };
    in
    helpers.check "patch-multi-kernel.1.7" (
      systemdBoot.boot.loader.systemd-boot.configurationLimit == 5
      && grub.boot.loader.grub.configurationLimit == 5
    );

  # INVENTORY: patch-multi-kernel.1.8
  light-nix-patch-multi-kernel-1-8 =
    let
      missing = enabled {
        ojuny.patch.multi-kernel.selected = lib.mkForce "zen";
        ojuny.patch.multi-kernel.kernelPackages = lib.mkForce { latest = pkgs.linuxPackages_latest; };
      };
      duplicate = enabled {
        ojuny.patch.multi-kernel.kernels = lib.mkForce [
          "latest"
          "latest"
        ];
      };
      limit = enabled { ojuny.patch.multi-kernel.generationLimit = lib.mkForce 0; };
    in
    helpers.check "patch-multi-kernel.1-8" (
      !(lib.all (a: a.assertion) missing.assertions)
      && !(lib.all (a: a.assertion) duplicate.assertions)
      && !(lib.all (a: a.assertion) limit.assertions)
    );

  # INVENTORY: patch-multi-kernel.1.9
  light-nix-patch-multi-kernel-1-9 =
    let
      c = enabled { };
      source = builtins.readFile ../../modules/patches/patch-multi-kernel.nix;
    in
    helpers.check "patch-multi-kernel.1-9" (
      lib.hasInfix "linuxPackages_hardened" source && lib.hasInfix "linuxPackages_6_12" source
    );

  # INVENTORY: patch-multi-kernel.1.10
  light-nix-patch-multi-kernel-1-10 =
    let
      c = enabled { ojuny.patch.multi-kernel.selected = lib.mkForce "nonexistent"; };
      value = builtins.tryEval c.ojuny.patch.multi-kernel.selected;
    in
    helpers.check "patch-multi-kernel.1-10" (!value.success);

  # INVENTORY: patch-multi-kernel.1.11
  light-nix-patch-multi-kernel-1-11 =
    let
      c = enabled {
        ojuny.patch.multi-kernel.kernelPackages = lib.mkForce {
          default = pkgs.linuxPackages_zen;
          latest = pkgs.linuxPackages_latest;
        };
      };
    in
    helpers.check "patch-multi-kernel.1-11" (
      c.boot.kernelPackages.kernel.version == pkgs.linuxPackages_zen.kernel.version
    );
}
