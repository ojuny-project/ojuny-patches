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
  fexInput = {
    packages.aarch64-linux.fex = pkgs.hello;
  };
  module = helpers.nixosModule "patch-cross-platform-build" {
    nixpkgs-fexwrapped = fexInput;
  };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled = toggles: nixos (
    lib.recursiveUpdate {
      ojuny.patch.cross-platform-build.enable = lib.mkForce true;
    } toggles
  );
  hasFex = c: (c.boot.binfmt.registrations or { }) ? FEX-x86_64;
  emulated = c: c.boot.binfmt.emulatedSystems or [ ];
in
{
  # INVENTORY: patch-cross-platform-build.1.1
  light-nix-patch-cross-platform-build-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-cross-platform-build.1.1" (
      !c.ojuny.patch.cross-platform-build.enable
      && !c.ojuny.patch.cross-platform-build.x86_64
      && !c.ojuny.patch.cross-platform-build.aarch64
      && emulated c == [ ]
      && !(hasFex c)
    );

  # INVENTORY: patch-cross-platform-build.1.2
  light-nix-patch-cross-platform-build-1-2 =
    let
      c = enabled {
        ojuny.patch.cross-platform-build.x86_64 = lib.mkForce true;
        ojuny.patch.cross-platform-build.aarch64 = lib.mkForce true;
      };
    in
    helpers.check "patch-cross-platform-build.1.2" (
      if system == "x86_64-linux" then
        emulated c == [ "aarch64-linux" ] && !(hasFex c)
      else
        emulated c == [ ] && hasFex c
    );

  # INVENTORY: patch-cross-platform-build.1.3
  light-nix-patch-cross-platform-build-1-3 =
    let
      c = enabled {
        ojuny.patch.cross-platform-build.x86_64 = lib.mkForce true;
      };
    in
    helpers.check "patch-cross-platform-build.1.3" (
      if system == "x86_64-linux" then
        emulated c == [ ] && !(hasFex c)
      else
        emulated c == [ ]
        && hasFex c
        && builtins.elem "x86_64-linux" (c.nix.settings.extra-platforms or [ ])
        && builtins.elem "/run/binfmt" (c.nix.settings.extra-sandbox-paths or [ ])
    );

  # INVENTORY: patch-cross-platform-build.1.4
  light-nix-patch-cross-platform-build-1-4 =
    let
      c = enabled {
        ojuny.patch.cross-platform-build.aarch64 = lib.mkForce true;
      };
    in
    helpers.check "patch-cross-platform-build.1.4" (
      if system == "x86_64-linux" then
        emulated c == [ "aarch64-linux" ] && !(hasFex c)
      else
        emulated c == [ ] && !(hasFex c)
    );

  # INVENTORY: patch-cross-platform-build.1.5
  light-nix-patch-cross-platform-build-1-5 =
    let
      c = nixos {
        ojuny.patch.cross-platform-build.x86_64 = lib.mkForce true;
        ojuny.patch.cross-platform-build.aarch64 = lib.mkForce true;
      };
    in
    helpers.check "patch-cross-platform-build.1.5" (
      emulated c == [ ] && !(hasFex c)
    );
}
