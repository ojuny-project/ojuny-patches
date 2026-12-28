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
  inputs = {
    desktop-scratchpad.packages.${system}.default = pkgs.hello;
  };
  module = helpers.nixosModule "patch-desktop-scratchpad" inputs;
  moduleWithoutInput = helpers.nixosModule "patch-desktop-scratchpad" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  missing =
    extra:
    (helpers.evalSystem {
      module = moduleWithoutInput;
      inherit extra;
    }).config;
  source = builtins.readFile ../../modules/patches/patch-desktop-scratchpad.nix;
in
{
  # INVENTORY: patch-desktop-scratchpad.1.1
  light-nix-patch-desktop-scratchpad-1-1 =
    let
      c = missing { };
    in
    helpers.check "patch-desktop-scratchpad.1.1" (
      !c.ojuny.patch.desktop-scratchpad.enable
      && c.ojuny.patch.desktop-scratchpad.modifier == [ "ALT" ]
      && c.ojuny.patch.desktop-scratchpad.keys == [ "grave" ]
    );

  # INVENTORY: patch-desktop-scratchpad.1.2
  light-nix-patch-desktop-scratchpad-1-2 =
    let
      c = missing { ojuny.patch.desktop-scratchpad.enable = lib.mkForce true; };
    in
    helpers.check "patch-desktop-scratchpad.1.2" (
      !(lib.any (p: lib.getName p == "hello") c.environment.systemPackages)
      && !(lib.all (a: a.assertion) c.assertions)
    );

  # INVENTORY: patch-desktop-scratchpad.1.3
  light-nix-patch-desktop-scratchpad-1-3 =
    let
      c = nixos { ojuny.patch.desktop-scratchpad.enable = lib.mkForce true; };
      bind = c.desktop.ojuny.mango.binds.common.ojunyDesktopScratchpad;
      rule = lib.findFirst (
        rule: (rule.app_id or "") == "org.ojuny.DesktopScratchpad"
      ) { } c.desktop.ojuny.mango.rules.window_rule;
    in
    helpers.check "patch-desktop-scratchpad.1.3" (
      lib.any (p: lib.getName p == "hello") c.environment.systemPackages
      && bind.modifier == [ "ALT" ]
      && bind.keys == [ "grave" ]
      && bind.dispatcher == "spawn"
      && lib.hasSuffix "ojuny-desktop-scratchpad-toggle" bind.args
      && rule.is_named_scratchpad == 1
    );

  # INVENTORY: patch-desktop-scratchpad.1.4
  light-nix-patch-desktop-scratchpad-1-4 =
    let
      c = nixos {
        ojuny.patch.desktop-scratchpad.enable = lib.mkForce true;
        ojuny.patch.desktop-scratchpad.modifier = lib.mkForce [ "SUPER" ];
        ojuny.patch.desktop-scratchpad.keys = lib.mkForce [ "s" ];
      };
      bind = c.desktop.ojuny.mango.binds.common.ojunyDesktopScratchpad;
    in
    helpers.check "patch-desktop-scratchpad.1.4" (
      bind.modifier == [ "SUPER" ] && bind.keys == [ "s" ]
    );

  # INVENTORY: patch-desktop-scratchpad.1.5
  light-nix-patch-desktop-scratchpad-1-5 = helpers.check "patch-desktop-scratchpad.1.5" (
    lib.hasInfix "desktop-scratchpad-toggle" source
    && lib.hasInfix "toggle_named_scratchpad" source
    && lib.hasInfix "resizewin" source
    && lib.hasInfix "movewin,$target_x,$target_y" source
    && lib.hasInfix "watch focusing-client" source
    && lib.hasInfix "desktop-scratchpad-geometry" source
    && lib.hasInfix "is_visible" source
    && lib.hasInfix "mmsg dispatch \"minimized\"" source
    && !(lib.hasInfix "move_x" source)
  );
}
