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
  source = builtins.readFile ../../modules/patches/patch-impermanence.nix;
in
{
  # INVENTORY: patch-impermanence.1.1
  light-nix-patch-impermanence-1-1 = helpers.check "patch-impermanence.1.1" (
    lib.hasInfix "enable = lib.mkEnableOption" source && lib.hasInfix "default = \"/persist\"" source
  );

  # INVENTORY: patch-impermanence.1.2
  light-nix-patch-impermanence-1-2 = helpers.check "patch-impermanence.1.2" (
    lib.hasInfix "hasImpermanence" source && lib.hasInfix "requires inputs.impermanence" source
  );

  # INVENTORY: patch-impermanence.1.3
  light-nix-patch-impermanence-1-3 = helpers.check "patch-impermanence.1.3" (
    lib.hasInfix "environment.persistence.\${cfg.persistPath}.hideMounts = true" source
  );

  # INVENTORY: patch-impermanence.1.4
  light-nix-patch-impermanence-1-4 = helpers.check "patch-impermanence.1.4" (
    lib.hasInfix "environment.persistence.\${cfg.persistPath}" source
  );

  # INVENTORY: patch-impermanence.1.5
  light-nix-patch-impermanence-1-5 = helpers.check "patch-impermanence.1.5" (
    lib.hasInfix "lib.mkIf (cfg.enable && hasImpermanence)" source
  );

  # INVENTORY: patch-impermanence.1.6
  light-nix-patch-impermanence-1-6 = helpers.check "patch-impermanence.1.6" (
    lib.hasInfix "lib.optional hasImpermanence inputs.impermanence.nixosModules.impermanence" source
  );
}
