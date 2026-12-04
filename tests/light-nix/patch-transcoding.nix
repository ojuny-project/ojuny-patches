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
  module = helpers.nixosModule "patch-transcoding" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) c.environment.systemPackages;
in
{
  # INVENTORY: patch-transcoding.1.1
  light-nix-patch-transcoding-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-transcoding.1-1" (!c.ojuny.patch.transcoding.enable);

  # INVENTORY: patch-transcoding.1.2
  light-nix-patch-transcoding-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-transcoding.1-2" (!(has c "ojuny-transcode"));

  # INVENTORY: patch-transcoding.1.3
  light-nix-patch-transcoding-1-3 =
    let
      c = nixos { ojuny.patch.transcoding.enable = lib.mkForce true; };
      source = builtins.readFile ../../modules/patches/patch-transcoding.nix;
    in
    helpers.check "patch-transcoding.1-3" (
      has c "ojuny-transcode"
      && lib.hasInfix "Transcode Media" source
      && lib.hasInfix "Image to Text" source
    );

  # INVENTORY: patch-transcoding.1.17
  light-nix-patch-transcoding-1-17 =
    let
      c = nixos { ojuny.patch.transcoding.enable = lib.mkForce true; };
      menu = c.desktop.ojuny.dankMenu.menu;
      media = menu."trigger.transcode.media".action;
      ascii = menu."trigger.transcode.ascii".action;
    in
    helpers.check "patch-transcoding.1-17" (
      lib.hasInfix "ghostty -e" media
      && lib.hasInfix "/bin/ojuny-transcode interactive" media
      && lib.hasInfix "ghostty -e" ascii
      && lib.hasInfix "/bin/ojuny-transcode interactive" ascii
    );
}
