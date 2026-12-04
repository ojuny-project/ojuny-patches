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
  module = helpers.nixosModule "patch-hooks" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled = extra: nixos (lib.recursiveUpdate { ojuny.patch.hooks.enable = lib.mkForce true; } extra);
  source = builtins.readFile ../../modules/patches/patch-hooks.nix;
in
{
  # INVENTORY: patch-hooks.1.1
  light-nix-patch-hooks-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-hooks.1-1" (
      !c.ojuny.patch.hooks.enable
      && c.ojuny.patch.hooks.events.preRebuild == { }
      && c.ojuny.patch.hooks.events.postBoot == { }
      && c.ojuny.patch.hooks.events.postUpdate == { }
      && c.ojuny.patch.hooks.logging.directory == "/var/log/ojuny/hooks"
      && c.ojuny.patch.hooks.logging.retainDays == 30
      && !c.ojuny.patch.hooks.logging.includeCommand
      && c.ojuny.patch.hooks.rollback.markDegraded
    );

  # INVENTORY: patch-hooks.1.2
  light-nix-patch-hooks-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-hooks.1-2" (
      !(c.systemd.services ? ojuny-hooks-postboot)
      && !(c.systemd.timers ? ojuny-hooks-clean)
      && !(lib.any (rule: lib.hasInfix "ojuny/hooks" rule) c.systemd.tmpfiles.rules)
    );

  # INVENTORY: patch-hooks.1.10
  light-nix-patch-hooks-1-10 = helpers.check "patch-hooks.1-10" (
    lib.hasInfix "command" source && lib.hasInfix "log" source
  );

  # INVENTORY: patch-hooks.1.19
  light-nix-patch-hooks-1-19 = helpers.check "patch-hooks.1-19" (
    lib.hasInfix "Direct nixos-rebuild" source
  );

  # INVENTORY: patch-hooks.1.20
  light-nix-patch-hooks-1-20 =
    let
      c = enabled {
        ojuny.patch.hooks.events.postBoot.demo = {
          command = [ "true" ];
          timeoutSeconds = lib.mkForce 10;
        };
      };
    in
    helpers.check "patch-hooks.1-20" (
      c.systemd.services.ojuny-hooks-postboot.wantedBy == [ "multi-user.target" ]
      && c.systemd.services.ojuny-hooks-postboot.serviceConfig.TimeoutStartSec == "70s"
    );

  # INVENTORY: patch-hooks.1.22
  light-nix-patch-hooks-1-22 = helpers.check "patch-hooks.1-22" (
    lib.hasInfix "onFailure" source && lib.hasInfix "continue" source && lib.hasInfix "abort" source
  );
}
