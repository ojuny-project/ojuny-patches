{
  pkgs,
  lib,
  nixpkgs,
  home-manager,
  system,
}:
let
  patchSet =
    name: inputs:
    let
      imported = (import ../../modules/patches/${name}.nix) {
        self = selfSet;
        inherit inputs;
      };
      selfSet = {
        modules = {
          nixos = imported.flake.modules.nixos or { };
          homeManager = imported.flake.modules.homeManager or { };
        };
      };
    in
    imported;

  baseline = [
    ./stubs.nix
    {
      nixpkgs.hostPlatform = system;
      system.stateVersion = "24.11";
    }
  ];

  hmUser = {
    home.username = "test";
    home.homeDirectory = "/home/test";
    home.stateVersion = "24.11";
  };

  evalSystem =
    {
      module,
      inputs ? { },
      extra ? { },
      withHomeManager ? false,
      user ? hmUser,
    }:
    nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        module
      ]
      ++ baseline
      ++ lib.optional (!withHomeManager) ./home-manager-stub.nix
      ++ lib.optionals withHomeManager [
        home-manager.nixosModules.home-manager
        {
          home-manager.users.test = user;
          home-manager.sharedModules = [ ./inputs/hm-stubs.nix ];
          users.users.test = {
            isNormalUser = true;
            home = "/home/test";
          };
        }
      ]
      ++ lib.optional (extra != { }) extra;
    };

  evalHome =
    {
      module,
      inputs ? { },
      extra ? { },
      osConfig ? { },
    }:
    home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.${system};
      modules = [
        module
        hmUser
        {
          _module.args.osConfig = osConfig;
        }
      ]
      ++ lib.optional (extra != { }) extra;
    };
in
{
  check =
    id: condition:
    assert condition;
    pkgs.runCommand "check-light-nix-${id}" { } ''
      touch $out
    '';

  fails =
    id: expression:
    pkgs.runCommand "check-light-nix-${id}"
      {
        nativeBuildInputs = [ pkgs.nix ];
      }
      ''
        if nix eval --impure --extra-experimental-features 'nix-command flakes' --expr ${lib.escapeShellArg expression} >/dev/null 2>&1; then
          echo "expected evaluation to fail" >&2
          exit 1
        fi
        touch $out
      '';

  source = ../../.;

  inherit
    patchSet
    evalSystem
    evalHome
    baseline
    hmUser
    ;
  nixosModule = name: inputs: (patchSet name inputs).flake.modules.nixos.${name};
  homeModule = name: inputs: (patchSet name inputs).flake.modules.homeManager.${name};
}
