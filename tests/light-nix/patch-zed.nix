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
  module = helpers.nixosModule "patch-zed" { };
  nixos =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
  enabled = extra: nixos (lib.recursiveUpdate { ojuny.patch.zed.enable = lib.mkForce true; } extra);
  user = c: c.home-manager.users.test;
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) (user c).home.packages;
in
{
  # INVENTORY: patch-zed.1.1
  light-nix-patch-zed-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-zed.1.1" (
      !c.ojuny.patch.zed.enable
      && !c.ojuny.patch.zed.defaultEditor
      && c.ojuny.patch.zed.userSettings.telemetry.metrics == false
      && c.ojuny.patch.zed.userSettings.vim_mode == false
      && c.ojuny.patch.zed.extensions == [ "nix" ]
      && c.ojuny.patch.zed.extraPackages == [ ]
    );

  # INVENTORY: patch-zed.1.2
  light-nix-patch-zed-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-zed.1.2" (!(((user c).programs.zed-editor or { }).enable or false));

  # INVENTORY: patch-zed.1.3
  light-nix-patch-zed-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-zed.1.3" (
      (user c).programs.zed-editor.enable
      && (user c).programs.zed-editor.userSettings.telemetry.metrics == false
      && (user c).programs.zed-editor.extensions == [ "nix" ]
    );

  # INVENTORY: patch-zed.1.4
  light-nix-patch-zed-1-4 = helpers.check "patch-zed.1.4" (
    lib.hasInfix "builtins.elem \"nix\"" (builtins.readFile ../../modules/patches/patch-zed.nix)
    && lib.hasInfix "pkgs.nixd" (builtins.readFile ../../modules/patches/patch-zed.nix)
  );

  # INVENTORY: patch-zed.1.5
  light-nix-patch-zed-1-5 =
    let
      c = enabled { ojuny.patch.zed.defaultEditor = lib.mkForce true; };
    in
    helpers.check "patch-zed.1.5" ((user c).programs.zed-editor.defaultEditor);

  # INVENTORY: patch-zed.1.6
  light-nix-patch-zed-1-6 =
    let
      c = enabled { ojuny.patch.zed.extraPackages = lib.mkForce [ pkgs.hello ]; };
    in
    helpers.check "patch-zed.1.6" (lib.elem pkgs.hello (user c).programs.zed-editor.extraPackages);

  # INVENTORY: patch-zed.1.7
  light-nix-patch-zed-1-7 =
    let
      c = enabled { };
    in
    helpers.check "patch-zed.1.7" ((user c).stylix.targets.zed.enable);

  # INVENTORY: patch-zed.1.8
  light-nix-patch-zed-1-8 =
    let
      extra = {
        ojuny.patch.zed.enable = lib.mkForce true;
      };
      first = enabled extra;
      second = enabled extra;
    in
    helpers.check "patch-zed.1-8" (
      (user first).programs.zed-editor.userSettings == (user second).programs.zed-editor.userSettings
      && (user first).programs.zed-editor.extensions == (user second).programs.zed-editor.extensions
    );
}
