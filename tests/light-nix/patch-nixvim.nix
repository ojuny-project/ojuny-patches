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
  module = helpers.nixosModule "patch-nixvim" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-nixvim.nix;
in
{
  # INVENTORY: patch-nixvim.1.1
  light-nix-patch-nixvim-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-nixvim.1-1" (
      !c.ojuny.patch.nixvim.enable
      && c.ojuny.patch.nixvim.engine == "auto"
      && !c.ojuny.patch.nixvim.defaultEditor
      && builtins.length c.ojuny.patch.nixvim.languages == 12
    );

  # INVENTORY: patch-nixvim.1.2
  light-nix-patch-nixvim-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-nixvim.1-2" (c.ojuny.patch.nixvim.extraPlugins == [ ]);

  # INVENTORY: patch-nixvim.1.3
  light-nix-patch-nixvim-1-3 = helpers.check "patch-nixvim.1-3" (
    lib.hasInfix "config.home-manager.sharedModules = lib.mkIf" source
  );

  # INVENTORY: patch-nixvim.1.4
  light-nix-patch-nixvim-1-4 = helpers.check "patch-nixvim.1-4" (
    lib.hasInfix "hasNixvim" source && lib.hasInfix "programs.neovim" source
  );

  # INVENTORY: patch-nixvim.1.5
  light-nix-patch-nixvim-1-5 = helpers.check "patch-nixvim.1-5" (
    lib.hasInfix "requires inputs.nixvim" source
  );

  # INVENTORY: patch-nixvim.1.6
  light-nix-patch-nixvim-1-6 = helpers.check "patch-nixvim.1-6" (
    lib.hasInfix "effectiveEngine" source && lib.hasInfix "else \"native\"" source
  );

  # INVENTORY: patch-nixvim.1.7
  light-nix-patch-nixvim-1-7 = helpers.check "patch-nixvim.1-7" (
    lib.hasInfix "languageServers" source && lib.hasInfix "pkgs" source
  );

  # INVENTORY: patch-nixvim.1.8
  light-nix-patch-nixvim-1-8 = helpers.check "patch-nixvim.1-8" (
    lib.hasInfix "telescope" source && lib.hasInfix "lualine" source && lib.hasInfix "gitsigns" source
  );

  # INVENTORY: patch-nixvim.1.9
  light-nix-patch-nixvim-1-9 = helpers.check "patch-nixvim.1-9" (
    lib.hasInfix "extraPlugins" source && lib.hasInfix "keymaps" source
  );

  # INVENTORY: patch-nixvim.1.10
  light-nix-patch-nixvim-1-10 = helpers.check "patch-nixvim.1-10" (
    lib.hasInfix "defaultEditor" source
  );

  # INVENTORY: patch-nixvim.1.11
  light-nix-patch-nixvim-1-11 = helpers.check "patch-nixvim.1-11" (
    lib.hasInfix "using native Neovim" source
  );

  # INVENTORY: patch-nixvim.1.12
  light-nix-patch-nixvim-1-12 = helpers.check "patch-nixvim.1-12" (
    lib.hasInfix "stylix.targets" source
  );

  # INVENTORY: patch-nixvim.1.13
  light-nix-patch-nixvim-1-13 = helpers.check "patch-nixvim.1-13" (
    lib.hasInfix "lib.types.enum" source
  );
}
