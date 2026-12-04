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
  module = helpers.nixosModule "patch-distrobox" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  hasDistrobox = c: lib.any (p: lib.getName p == "distrobox") c.environment.systemPackages;
in
{
  # INVENTORY: patch-distrobox.1.1
  light-nix-patch-distrobox-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-distrobox.1.1" (
      !c.ojuny.patch.distrobox.enable && c.ojuny.patch.distrobox.dockerCompat
    );

  # INVENTORY: patch-distrobox.1.2
  light-nix-patch-distrobox-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-distrobox.1.2" (!c.virtualisation.podman.enable && !(hasDistrobox c));

  # INVENTORY: patch-distrobox.1.3
  light-nix-patch-distrobox-1-3 =
    let
      c = nixos { ojuny.patch.distrobox.enable = lib.mkForce true; };
    in
    helpers.check "patch-distrobox.1.3" (
      c.virtualisation.podman.enable && c.virtualisation.podman.dockerCompat && hasDistrobox c
    );

  # INVENTORY: patch-distrobox.1.4
  light-nix-patch-distrobox-1-4 =
    let
      c = nixos {
        ojuny.patch.distrobox.enable = lib.mkForce true;
        ojuny.patch.distrobox.dockerCompat = lib.mkForce false;
      };
    in
    helpers.check "patch-distrobox.1.4" (!c.virtualisation.podman.dockerCompat);

  # INVENTORY: patch-distrobox.1.5
  light-nix-patch-distrobox-1-5 =
    let
      c = nixos { ojuny.patch.distrobox.enable = lib.mkForce true; };
    in
    helpers.check "patch-distrobox.1.5" (!c.virtualisation.docker.enable);

  # INVENTORY: patch-distrobox.1.6
  light-nix-patch-distrobox-1-6 =
    let
      extra = {
        ojuny.patch.distrobox.enable = lib.mkForce true;
      };
      first = nixos extra;
      second = nixos extra;
    in
    helpers.check "patch-distrobox.1.6" (
      first.virtualisation.podman.enable == second.virtualisation.podman.enable
      && hasDistrobox first == hasDistrobox second
    );
}
