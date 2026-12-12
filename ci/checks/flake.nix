{
  description = "ojuny-patches checks CI target";

  inputs.target.url = "path:../..";
  inputs.nixpkgs.follows = "target/nixpkgs";
  inputs.home-manager.follows = "target/home-manager";

  outputs =
    {
      self,
      target,
      nixpkgs,
      home-manager,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      mkFull =
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          lib = pkgs.lib;
          checks = (target.checks.${system} or { }) // import ../../tests/light-nix/default.nix {
            inherit
              pkgs
              lib
              nixpkgs
              home-manager
              system
              ;
            self = target;
          };
        in
        pkgs.linkFarm "ojuny-patches-checks-full-${system}" (
          lib.mapAttrsToList (name: check: { inherit name; path = check; }) checks
        );
    in
    {
      hydraJobs = builtins.listToAttrs (
        map (system: {
          name = system;
          value = { full = mkFull system; };
        }) systems
      );
    };
}
