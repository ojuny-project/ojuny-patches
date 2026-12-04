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
  module = helpers.nixosModule "patch-kernel-config" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  params =
    extra:
    nixos {
      ojuny.patch.kernel-config.enable = lib.mkForce true;
      ojuny.kernel.params = lib.mkForce (extra.ojuny.kernel.params or [ ]);
    };
in
{
  # INVENTORY: patch-kernel-config.1.1
  light-nix-patch-kernel-config-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-kernel-config.1.1" (
      !c.ojuny.patch.kernel-config.enable && c.ojuny.kernel.params == [ ]
    );

  # INVENTORY: patch-kernel-config.1.2
  light-nix-patch-kernel-config-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-kernel-config.1.2" (
      !(lib.any (param: param == "iommu=pt") c.boot.kernelParams)
      && !(c.environment.etc ? "ojuny/kernel-params")
    );

  # INVENTORY: patch-kernel-config.1.3
  light-nix-patch-kernel-config-1-3 =
    let
      c = params { ojuny.kernel.params = [ "iommu=pt" ]; };
    in
    helpers.check "patch-kernel-config.1.3" (
      lib.hasInfix "iommu=pt" (lib.concatStringsSep " " c.boot.kernelParams)
    );

  # INVENTORY: patch-kernel-config.1.4
  light-nix-patch-kernel-config-1-4 =
    let
      c = params {
        ojuny.kernel.params = [
          "iommu=pt"
          "quiet"
        ];
      };
    in
    helpers.check "patch-kernel-config.1.4" (
      c.environment.etc."ojuny/kernel-params".text == c.ojuny.kernel.commandLine + "\n"
    );

  # INVENTORY: patch-kernel-config.1.5
  light-nix-patch-kernel-config-1-5 =
    let
      c = params { ojuny.kernel.params = [ "bad param" ]; };
    in
    helpers.check "patch-kernel-config.1.5" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-kernel-config.1.6
  light-nix-patch-kernel-config-1-6 =
    let
      c = params { ojuny.kernel.params = [ "root=/dev/nvme0n1p2" ]; };
    in
    helpers.check "patch-kernel-config.1.6" (
      lib.any (warning: lib.hasInfix "root=/dev/nvme0n1p2" warning) c.warnings
    );

  # INVENTORY: patch-kernel-config.1.7
  light-nix-patch-kernel-config-1-7 =
    let
      c = params { ojuny.kernel.params = [ "a=b,c:d/e@f%g+h~i=j" ]; };
    in
    helpers.check "patch-kernel-config.1.7" (c.ojuny.kernel.invalidParams == [ ]);

  # INVENTORY: patch-kernel-config.1.8
  light-nix-patch-kernel-config-1-8 =
    let
      c = params { ojuny.kernel.params = [ "iommu=pt" ]; };
    in
    helpers.check "patch-kernel-config.1.8" (
      c.ojuny.kernel.commandLine == lib.concatStringsSep " " c.boot.kernelParams
      && c.ojuny.kernel.invalidParams == [ ]
    );

  # INVENTORY: patch-kernel-config.1.9
  light-nix-patch-kernel-config-1-9 =
    let
      c = params { ojuny.kernel.params = [ "iommu=pt" ]; };
    in
    helpers.check "patch-kernel-config.1.9" (
      c.system.build.ojunyKernelCommandLine == c.ojuny.kernel.commandLine
    );

  # INVENTORY: patch-kernel-config.1.10
  light-nix-patch-kernel-config-1-10 =
    let
      c = params { };
    in
    helpers.check "patch-kernel-config.1.10" (c.warnings == [ ]);
}
