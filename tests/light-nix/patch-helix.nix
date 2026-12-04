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
  module = helpers.nixosModule "patch-helix" { };
  nixos =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
  enabled = extra: nixos (lib.recursiveUpdate { ojuny.patch.helix.enable = lib.mkForce true; } extra);
  user = c: c.home-manager.users.test;
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) (user c).home.packages;
in
{
  # INVENTORY: patch-helix.1.1
  light-nix-patch-helix-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-helix.1.1" (
      !c.ojuny.patch.helix.enable
      && !c.ojuny.patch.helix.defaultEditor
      && c.ojuny.patch.helix.settings.editor.line-number == "relative"
      && c.ojuny.patch.helix.settings.editor.lsp.display-messages
      &&
        c.ojuny.patch.helix.languages == [
          "nix"
          "python"
          "rust"
          "bash"
        ]
    );

  # INVENTORY: patch-helix.1.2
  light-nix-patch-helix-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-helix.1-2" (c.ojuny.patch.helix.extraPackages == [ ]);

  # INVENTORY: patch-helix.1.3
  light-nix-patch-helix-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-helix.1-3" (!(((user c).programs.helix or { }).enable or false));

  # INVENTORY: patch-helix.1.4
  light-nix-patch-helix-1-4 =
    let
      c = enabled { };
    in
    helpers.check "patch-helix.1-4" (
      (user c).programs.helix.languages.language-server.nix.command != ""
      && (user c).programs.helix.languages.language-server.python.command != ""
    );

  # INVENTORY: patch-helix.1.5
  light-nix-patch-helix-1-5 =
    let
      c = enabled { };
    in
    helpers.check "patch-helix.1-5" (
      lib.hasInfix "nixd" (builtins.readFile ../../modules/patches/patch-helix.nix)
      && lib.hasInfix "pyright" (builtins.readFile ../../modules/patches/patch-helix.nix)
    );

  # INVENTORY: patch-helix.1.6
  light-nix-patch-helix-1-6 =
    let
      c = enabled { ojuny.patch.helix.defaultEditor = lib.mkForce true; };
    in
    helpers.check "patch-helix.1-6" ((user c).programs.helix.defaultEditor);

  # INVENTORY: patch-helix.1.7
  light-nix-patch-helix-1-7 =
    let
      c = enabled { ojuny.patch.helix.settings = lib.mkForce { editor.line-number = "absolute"; }; };
    in
    helpers.check "patch-helix.1-7" ((user c).programs.helix.settings.editor.line-number == "absolute");

  # INVENTORY: patch-helix.1.8
  light-nix-patch-helix-1-8 =
    let
      c = enabled { ojuny.patch.helix.extraPackages = lib.mkForce [ pkgs.hello ]; };
    in
    helpers.check "patch-helix.1-8" (lib.elem pkgs.hello (user c).programs.helix.extraPackages);

  # INVENTORY: patch-helix.1.9
  light-nix-patch-helix-1-9 =
    let
      c = enabled { };
    in
    helpers.check "patch-helix.1-9" ((user c).stylix.targets.helix.enable);

  # INVENTORY: patch-helix.1.10
  light-nix-patch-helix-1-10 = helpers.check "patch-helix.1-10" (
    lib.hasInfix "lib.types.enum languageNames" (
      builtins.readFile ../../modules/patches/patch-helix.nix
    )
  );

  # INVENTORY: patch-helix.1.11
  light-nix-patch-helix-1-11 =
    let
      c = enabled { ojuny.patch.helix.languages = lib.mkForce [ ]; };
    in
    helpers.check "patch-helix.1-11" (
      (user c).programs.helix.languages.language-server == { }
      && (user c).programs.helix.languages.language == [ ]
    );
}
