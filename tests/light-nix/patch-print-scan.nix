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
  module = helpers.nixosModule "patch-print-scan" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.print-scan.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-print-scan.1.1
  light-nix-patch-print-scan-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-print-scan.1.1" (
      !c.ojuny.patch.print-scan.enable
      && c.ojuny.patch.print-scan.networkDiscovery
      && c.ojuny.patch.print-scan.printing.enable
      &&
        c.ojuny.patch.print-scan.printing.drivers == [
          pkgs.gutenprint
          pkgs.hplip
        ]
      && !c.ojuny.patch.print-scan.printing.browsed
      && !c.ojuny.patch.print-scan.printing.openFirewall
    );

  # INVENTORY: patch-print-scan.1.2
  light-nix-patch-print-scan-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-print-scan.1.2" (
      !c.ojuny.patch.print-scan.scanning.enable
      && c.ojuny.patch.print-scan.scanning.app == pkgs.simple-scan
      && c.ojuny.patch.print-scan.scanning.extraBackends == [ pkgs.sane-airscan ]
      && !c.ojuny.patch.print-scan.scanning.openFirewall
    );

  # INVENTORY: patch-print-scan.1.3
  light-nix-patch-print-scan-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-print-scan.1.3" (
      !c.services.printing.enable && !c.services.avahi.enable && !c.hardware.sane.enable
    );

  # INVENTORY: patch-print-scan.1.4
  light-nix-patch-print-scan-1-4 =
    let
      c = enabled { };
    in
    helpers.check "patch-print-scan.1.4" (
      c.services.printing.enable
      &&
        c.services.printing.drivers == [
          pkgs.gutenprint
          pkgs.hplip
        ]
      && !c.services.printing.openFirewall
    );

  # INVENTORY: patch-print-scan.1.5
  light-nix-patch-print-scan-1-5 =
    let
      browsed = enabled { ojuny.patch.print-scan.printing.browsed = lib.mkForce true; };
      noDiscovery = enabled {
        ojuny.patch.print-scan.printing.browsed = lib.mkForce true;
        ojuny.patch.print-scan.networkDiscovery = lib.mkForce false;
      };
    in
    helpers.check "patch-print-scan.1.5" (
      browsed.services.printing.browsed.enable && !noDiscovery.services.printing.browsed.enable
    );

  # INVENTORY: patch-print-scan.1.6
  light-nix-patch-print-scan-1-6 =
    let
      printing = enabled { };
      scanning = enabled { ojuny.patch.print-scan.scanning.enable = lib.mkForce true; };
    in
    helpers.check "patch-print-scan.1.6" (
      printing.services.avahi.enable
      && printing.services.avahi.nssmdns4
      && scanning.services.avahi.enable
      && scanning.services.avahi.nssmdns4
    );

  # INVENTORY: patch-print-scan.1.7
  light-nix-patch-print-scan-1-7 =
    let
      c = enabled { ojuny.patch.print-scan.scanning.enable = lib.mkForce true; };
    in
    helpers.check "patch-print-scan.1.7" (
      c.hardware.sane.enable
      && c.hardware.sane.extraBackends == [ pkgs.sane-airscan ]
      && lib.any (p: lib.getName p == "simple-scan") c.environment.systemPackages
    );

  # INVENTORY: patch-print-scan.1.8
  light-nix-patch-print-scan-1-8 =
    let
      c = enabled { };
    in
    helpers.check "patch-print-scan.1.8" (
      !c.hardware.sane.enable
      && !(lib.any (p: lib.getName p == "simple-scan") c.environment.systemPackages)
    );

  # INVENTORY: patch-print-scan.1.9
  light-nix-patch-print-scan-1-9 =
    let
      extra = {
        ojuny.patch.print-scan.scanning.enable = lib.mkForce true;
      };
      first = enabled extra;
      second = enabled extra;
    in
    helpers.check "patch-print-scan.1.9" (
      first.services.printing.enable == second.services.printing.enable
      && first.services.avahi.enable == second.services.avahi.enable
      && first.hardware.sane.enable == second.hardware.sane.enable
    );
}
