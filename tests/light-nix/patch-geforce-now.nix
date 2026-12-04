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
  module = helpers.nixosModule "patch-geforce-now" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.geforce-now.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-geforce-now.1.1
  light-nix-patch-geforce-now-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-geforce-now.1-1" (!c.ojuny.patch.geforce-now.enable);

  # INVENTORY: patch-geforce-now.1.2
  light-nix-patch-geforce-now-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-geforce-now.1-2" (
      !(c.systemd.services ? ojuny-geforce-now) && !c.services.flatpak.enable
    );

  # INVENTORY: patch-geforce-now.1.3
  light-nix-patch-geforce-now-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-geforce-now.1-3" (
      c.services.flatpak.enable
      && lib.elem "multi-user.target" c.systemd.services.ojuny-geforce-now.wantedBy
    );

  # INVENTORY: patch-geforce-now.1.4
  light-nix-patch-geforce-now-1-4 =
    let
      c = enabled { };
      service = c.systemd.services.ojuny-geforce-now;
    in
    helpers.check "patch-geforce-now.1-4" (
      service.serviceConfig.Type == "oneshot"
      && lib.elem "network-online.target" service.after
      && lib.elem "network-online.target" service.wants
    );

  # INVENTORY: patch-geforce-now.1.5
  light-nix-patch-geforce-now-1-5 =
    let
      c = enabled { };
    in
    helpers.check "patch-geforce-now.1-5" (
      c.systemd.services.ojuny-geforce-now.unitConfig.ConditionPathExists
      == "!/var/lib/flatpak/app/com.nvidia.geforcenow"
    );

  # INVENTORY: patch-geforce-now.1.6
  light-nix-patch-geforce-now-1-6 =
    let
      c = enabled { };
      script = c.systemd.services.ojuny-geforce-now.script;
    in
    helpers.check "patch-geforce-now.1-6" (
      lib.hasInfix "--system --if-not-exists" script && lib.hasInfix "--system -y --noninteractive" script
    );

  # INVENTORY: patch-geforce-now.1.7
  light-nix-patch-geforce-now-1-7 = helpers.check "patch-geforce-now.1-7" (
    lib.hasInfix "com.nvidia.geforcenow" (builtins.readFile ../../modules/patches/patch-geforce-now.nix)
  );
}
