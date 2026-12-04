{ source, system }:
let
  flake = builtins.getFlake ("path:" + source);
  nixpkgs = flake.inputs.nixpkgs;
  home-manager = flake.inputs.home-manager;
  helpers = import (source + "/tests/light-nix/lib.nix") {
    pkgs = nixpkgs.legacyPackages.${system};
    lib = nixpkgs.lib;
    inherit nixpkgs system home-manager;
  };
  module = helpers.nixosModule "patch-ai-apps" { };
  config = (
    helpers.evalSystem {
      inherit module;
      extra = {
        ojuny.patch.ai-apps.enable = nixpkgs.lib.mkForce true;
        ojuny.patch.ai-apps.chatgpt = nixpkgs.lib.mkForce true;
        nixpkgs.config.allowUnfree = false;
      };
    }
  ).config;
in
map (package: package.drvPath) config.environment.systemPackages
