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
  module = helpers.nixosModule "patch-ojuny-agent" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-ojuny-agent.nix;
in
{
  # INVENTORY: patch-ojuny-agent.1.1
  light-nix-patch-ojuny-agent-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-ojuny-agent.1-1" (
      !c.ojuny.patch.ojuny-agent.enable && !c.ojuny.patch.ojuny-agent.runtimeActions
    );

  # INVENTORY: patch-ojuny-agent.1.2
  light-nix-patch-ojuny-agent-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-ojuny-agent.1-2" (
      !(c.environment.systemPackages != [ ] && lib.hasInfix "ojuny-agent" source == false)
      && !(c.systemd.services ? ojuny-agent)
    );

  # INVENTORY: patch-ojuny-agent.1.3
  light-nix-patch-ojuny-agent-1-3 = helpers.check "patch-ojuny-agent.1-3" (
    lib.hasInfix "patch-development" source
  );

  # INVENTORY: patch-ojuny-agent.1.4
  light-nix-patch-ojuny-agent-1-4 = helpers.check "patch-ojuny-agent.1-4" (
    lib.hasInfix "OpenCode agent" source
  );

  # INVENTORY: patch-ojuny-agent.1.5
  light-nix-patch-ojuny-agent-1-5 = helpers.check "patch-ojuny-agent.1-5" (
    lib.hasInfix ".env" source && lib.hasInfix "secret" source
  );

  # INVENTORY: patch-ojuny-agent.1.6
  light-nix-patch-ojuny-agent-1-6 = helpers.check "patch-ojuny-agent.1-6" (
    lib.hasInfix "flake.lock" source && lib.hasInfix "hardware" source
  );

  # INVENTORY: patch-ojuny-agent.1.7
  light-nix-patch-ojuny-agent-1-7 = helpers.check "patch-ojuny-agent.1-7" (
    lib.hasInfix "sudo" source && lib.hasInfix "nix build" source
  );

  # INVENTORY: patch-ojuny-agent.1.8
  light-nix-patch-ojuny-agent-1-8 = helpers.check "patch-ojuny-agent.1-8" (
    lib.hasInfix "runtimeActions" source
  );

  # INVENTORY: patch-ojuny-agent.1.29
  light-nix-patch-ojuny-agent-1-29 = helpers.check "patch-ojuny-agent.1-29" (
    lib.hasInfix "flake" source && lib.hasInfix "settings-menu" source && lib.hasInfix "CLI" source
  );

  # INVENTORY: patch-ojuny-agent.1.9
  light-nix-patch-ojuny-agent-1-9 = helpers.check "patch-ojuny-agent.1-9" (
    lib.hasInfix "ojuny-assist" source && lib.hasInfix "webfetch" source
  );
}
