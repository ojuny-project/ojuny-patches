{
  description = "Ojuny patch modules and catalogue checks";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  inputs.home-manager.url = "github:nix-community/home-manager";
  inputs.home-manager.inputs.nixpkgs.follows = "nixpkgs";

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;
      source = nixpkgs.lib.cleanSource ./.;
    in
    {
      apps = forAllSystems (system: {
        ci = {
          type = "app";
          program = "${
            nixpkgs.legacyPackages.${system}.writeShellApplication {
              name = "ci";
              runtimeInputs = [ nixpkgs.legacyPackages.${system}.nix ];
              text = ''
                exec nix flake check "$@"
              '';
            }
          }/bin/ci";
        };
      });

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          annotations =
            pkgs.runCommand "check-patch-annotations"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                python3 ${source}/tests/annotations.py ${source}/modules/patches
                touch $out
              '';

          embedded-python =
            pkgs.runCommand "check-embedded-python"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                python3 ${source}/tests/embedded-python.py ${source}/modules/patches/patch-ojuny-agent.nix
                touch $out
              '';

          option-scan =
            pkgs.runCommand "check-option-scan"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                python3 ${source}/tests/option-scan.py ${source}/modules/patches/patch-ojuny-agent.nix
                touch $out
              '';

          nixshell-aliases =
            pkgs.runCommand "check-nixshell-aliases"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                python3 ${source}/tests/nixshell-aliases.py ${source}/modules/patches/patch-nixshell.nix
                touch $out
              '';

          compiler-builder =
            pkgs.runCommand "check-compiler-builder"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                cd ${source}
                python3 tests/compiler-builder/test_compiler_builder.py -v
                touch $out
              '';

          agent-permissions =
            pkgs.runCommand "check-agent-permissions"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                python3 ${source}/tests/check-agent-permissions.py ${source}/modules/patches/patch-ojuny-agent.nix
                touch $out
              '';

          development-picker =
            pkgs.runCommand "check-development-picker"
              {
                nativeBuildInputs = [
                  pkgs.bash
                  pkgs.coreutils
                  pkgs.diffutils
                  pkgs.gnugrep
                  pkgs.jq
                  pkgs.procps
                  pkgs.util-linux
                ];
              }
              ''
                bash ${source}/tests/development-picker.sh
                touch $out
              '';

          virtualization-backend =
            pkgs.runCommand "check-virtualization-backend"
              {
                nativeBuildInputs = [
                  pkgs.bash
                  pkgs.coreutils
                  pkgs.gnugrep
                ];
              }
              ''
                bash ${source}/tests/virtualization-backend.sh ${source}/modules/patches/patch-virtualization.nix
                touch $out
              '';

          patch-defaults =
            pkgs.runCommand "check-patch-defaults"
              {
                nativeBuildInputs = [ pkgs.python3 ];
              }
              ''
                python3 ${source}/tests/patch-defaults.py ${source}/modules/patches
                touch $out
              '';

          catalogue =
            pkgs.runCommand "check-patch-catalogue"
              {
                nativeBuildInputs = [
                  pkgs.python3
                  pkgs.diffutils
                ];
              }
              ''
                cp -r ${source} work
                chmod -R u+w work
                cd work
                python3 scripts/gen-catalogue.py
                diff -u ${source}/CATALOGUE.md CATALOGUE.md
                touch $out
              '';

          default = pkgs.runCommand "check-patch-default" { } ''
            echo ${self.checks.${system}.annotations} >/dev/null
            echo ${self.checks.${system}.catalogue} >/dev/null
            echo ${self.checks.${system}.embedded-python} >/dev/null
            echo ${self.checks.${system}.option-scan} >/dev/null
            echo ${self.checks.${system}.nixshell-aliases} >/dev/null
            echo ${self.checks.${system}.agent-permissions} >/dev/null
            echo ${self.checks.${system}.development-picker} >/dev/null
            echo ${self.checks.${system}.virtualization-backend} >/dev/null
            echo ${self.checks.${system}.patch-defaults} >/dev/null
            touch $out
          '';

          hydra-jobs =
            assert nixpkgs.lib.assertMsg (
              builtins.attrNames self.hydraJobs == [ "x86_64-linux" ]
            ) "hydraJobs must expose only x86_64-linux";
            assert nixpkgs.lib.assertMsg (
              self.hydraJobs.x86_64-linux ? full
            ) "hydraJobs.x86_64-linux must include a full build";
            pkgs.runCommand "check-hydra-jobs" { } "touch $out";
        }
        // import ./tests/light-nix/default.nix {
          inherit
            self
            pkgs
            system
            home-manager
            nixpkgs
            ;
          inherit (nixpkgs) lib;
        }
      );

      hydraJobs = {
        x86_64-linux =
          nixpkgs.lib.filterAttrs (_: nixpkgs.lib.isDerivation) (self.packages.x86_64-linux or { })
          // {
            full = self.checks.x86_64-linux.default;
            checks = self.checks.x86_64-linux;
          };
      };
    };
}
