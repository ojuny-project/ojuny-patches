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
  module = helpers.nixosModule "patch-shell-functions" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-shell-functions.nix;
in
{
  # INVENTORY: patch-shell-functions.1.1
  light-nix-patch-shell-functions-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-shell-functions.1-1" (
      !c.ojuny.patch.shellFunctions.enable
      && c.ojuny.patch.shellFunctions.shells == [ "zsh" ]
      && c.ojuny.patch.shellFunctions.compression.enable
      && c.ojuny.patch.shellFunctions.sshForwarding.enable
      && c.ojuny.patch.shellFunctions.worktrees.enable
      && c.ojuny.patch.shellFunctions.tmux.enable
      && !c.ojuny.patch.shellFunctions.sshReconnect.enable
      && !c.ojuny.patch.shellFunctions.rsync.enable
    );

  # INVENTORY: patch-shell-functions.1.2
  light-nix-patch-shell-functions-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-shell-functions.1-2" (
      c.ojuny.patch.shellFunctions.tmux.editorCommand == "$EDITOR ."
      && c.ojuny.patch.shellFunctions.tmux.aiCommand == "opencode"
      && c.ojuny.patch.shellFunctions.tmux.diffCommand == "git diff --color=always"
    );

  # INVENTORY: patch-shell-functions.1.3
  light-nix-patch-shell-functions-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-shell-functions.1-3" (!(c.environment.etc ? "ojuny/shell-functions.sh"));

  # INVENTORY: patch-shell-functions.1.18
  light-nix-patch-shell-functions-1-18 = helpers.check "patch-shell-functions.1-18" (
    lib.hasInfix "shell-functions.sh" source
  );

  # INVENTORY: patch-shell-functions.1.19
  light-nix-patch-shell-functions-1-19 = helpers.check "patch-shell-functions.1-19" (
    lib.hasInfix "inotify-tools" source && lib.hasInfix "openssh" source
  );

  # INVENTORY: patch-shell-functions.1.20
  light-nix-patch-shell-functions-1-20 = helpers.check "patch-shell-functions.1-20" (
    lib.hasInfix "verifyFlake" source && lib.hasInfix "nix develop -c true" source
  );

  # INVENTORY: patch-shell-functions.1.21
  light-nix-patch-shell-functions-1-21 = helpers.check "patch-shell-functions.1-21" (
    lib.hasInfix "editorCommand" source && lib.hasInfix "aiCommand" source
  );
}
