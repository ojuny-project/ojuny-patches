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
  module = helpers.nixosModule "patch-emacs" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-emacs.nix;
in
{
  # INVENTORY: patch-emacs.1.1
  light-nix-patch-emacs-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-emacs.1-1" (
      !c.ojuny.patch.emacs.enable
      && c.ojuny.patch.emacs.variant == "pgtk"
      && !c.ojuny.patch.emacs.defaultEditor
      &&
        c.ojuny.patch.emacs.languages == [
          "nix"
          "python"
          "rust"
          "c"
          "cpp"
          "bash"
        ]
      && c.ojuny.patch.emacs.extraPackages == [ ]
    );

  # INVENTORY: patch-emacs.1.2
  light-nix-patch-emacs-1-2 = helpers.check "patch-emacs.1-2" (
    lib.hasInfix "config.home-manager.sharedModules = lib.mkIf" source
  );

  # INVENTORY: patch-emacs.1.3
  light-nix-patch-emacs-1-3 = helpers.check "patch-emacs.1-3" (
    lib.hasInfix "if cfg.variant == \"pgtk\" then pkgs.emacs-pgtk else pkgs.emacs" source
  );

  # INVENTORY: patch-emacs.1.4
  light-nix-patch-emacs-1-4 = helpers.check "patch-emacs.1-4" (
    lib.hasInfix "home.packages = lib.unique" source && lib.hasInfix "nixd" source
  );

  # INVENTORY: patch-emacs.1.5
  light-nix-patch-emacs-1-5 = helpers.check "patch-emacs.1-5" (
    lib.hasInfix "eglot-server-programs" source && lib.hasInfix "eglot-ensure" source
  );

  # INVENTORY: patch-emacs.1.6
  light-nix-patch-emacs-1-6 = helpers.check "patch-emacs.1-6" (
    lib.hasInfix "extraPackages = epkgs: modePackages epkgs ++ map (name: epkgs.\${name}) cfg.extraPackages" source
  );

  # INVENTORY: patch-emacs.1.7
  light-nix-patch-emacs-1-7 = helpers.check "patch-emacs.1-7" (
    lib.hasInfix "defaultEditor = lib.mkDefault cfg.defaultEditor" source
  );

  # INVENTORY: patch-emacs.1.8
  light-nix-patch-emacs-1-8 = helpers.check "patch-emacs.1-8" (
    lib.hasInfix "stylix.targets.emacs.enable = lib.mkDefault true" source
  );

  # INVENTORY: patch-emacs.1.9
  light-nix-patch-emacs-1-9 = helpers.check "patch-emacs.1-9" (lib.hasInfix "lib.types.enum" source);
}
