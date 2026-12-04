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
  module = helpers.nixosModule "patch-retroarch" { };
  nixos =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.retroarch.enable = lib.mkForce true; } extra);
  user = c: c.home-manager.users.test;
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) (user c).home.packages;
  packageNames = c: map lib.getName (user c).home.packages;
in
{
  # INVENTORY: patch-retroarch.1.1
  light-nix-patch-retroarch-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-retroarch.1.1" (!c.ojuny.patch.retroarch.enable);

  # INVENTORY: patch-retroarch.1.2
  light-nix-patch-retroarch-1-2 =
    let
      c = nixos { };
      baseline = nixos { };
    in
    helpers.check "patch-retroarch.1.2" (
      packageNames c == packageNames baseline && !((user c).home.file ? "Games/roms/.keep")
    );

  # INVENTORY: patch-retroarch.1.3
  light-nix-patch-retroarch-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-retroarch.1.3" (
      has c "retroarch"
      && has c "retroarch-assets"
      && has c "libretro-core-info"
      && has c "retroarch-joypad-autoconfig"
    );

  # INVENTORY: patch-retroarch.1.4
  light-nix-patch-retroarch-1-4 =
    let
      c = enabled { };
    in
    helpers.check "patch-retroarch.1.4" (
      (user c).home.file ? "Games/roms/.keep" && (user c).home.file ? "Games/bios/.keep"
    );

  # INVENTORY: patch-retroarch.1.5
  light-nix-patch-retroarch-1-5 =
    let
      c = enabled { };
      text = (user c).xdg.configFile."retroarch/retroarch.cfg".text;
    in
    helpers.check "patch-retroarch.1.5" (
      lib.hasInfix "video_driver = \"vulkan\"" text
      && lib.hasInfix "menu_driver = \"xmb\"" text
      && lib.hasInfix "libretro_directory" text
      && lib.hasInfix "system_directory = \"~/Games/bios\"" text
    );

  # INVENTORY: patch-retroarch.1.6
  light-nix-patch-retroarch-1-6 =
    let
      c = nixos {
        ojuny.patches = false;
        ojuny.patch.retroarch.enable = lib.mkForce true;
      };
      baseline = nixos { };
    in
    helpers.check "patch-retroarch.1.6" (
      packageNames c == packageNames baseline && !((user c).home.file ? "Games/roms/.keep")
    );

  # INVENTORY: patch-retroarch.1.7
  light-nix-patch-retroarch-1-7 =
    let
      first = enabled { };
      second = enabled { };
    in
    helpers.check "patch-retroarch.1.7" (
      map lib.getName (user first).home.packages == map lib.getName (user second).home.packages
      &&
        (user first).xdg.configFile."retroarch/retroarch.cfg".text == (user second)
        .xdg.configFile."retroarch/retroarch.cfg".text
    );
}
