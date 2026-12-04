{
  self,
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
  flakeText = builtins.readFile ../../flake.nix;
in
{
  # INVENTORY: flake.1.1
  light-nix-flake-1-1 = helpers.check "flake.1-1" (
    lib.hasSuffix "/bin/ci" self.apps.x86_64-linux.ci.program && self.apps.x86_64-linux.ci.type == "app"
  );

  # INVENTORY: flake.1.2
  light-nix-flake-1-2 = helpers.check "flake.1-2" (
    self.apps.aarch64-linux ? ci && lib.hasSuffix "/bin/ci" self.apps.aarch64-linux.ci.program
  );

  # INVENTORY: flake.1.3
  light-nix-flake-1-3 = helpers.check "flake.1-3" (
    lib.hasInfix "exec nix flake check \"$@\"" flakeText
  );

  # INVENTORY: flake.2.2
  light-nix-flake-2-2 = helpers.check "flake.2-2" (
    lib.hasInfix "python3 ${"$"}{source}/tests/annotations.py" flakeText
  );

  # INVENTORY: flake.2.4
  light-nix-flake-2-4 = helpers.check "flake.2-4" (
    self.checks.x86_64-linux ? annotations && self.checks.aarch64-linux ? annotations
  );

  # INVENTORY: flake.3.2
  light-nix-flake-3-2 = helpers.check "flake.3-2" (lib.hasInfix "tests/embedded-python.py" flakeText);

  # INVENTORY: flake.3.3
  light-nix-flake-3-3 = helpers.check "flake.3-3" (
    lib.hasInfix "doubled backslash" (builtins.readFile ../../tests/embedded-python.py)
  );

  # INVENTORY: flake.4.2
  light-nix-flake-4-2 = helpers.check "flake.4-2" (lib.hasInfix "tests/option-scan.py" flakeText);

  # INVENTORY: flake.4.3
  light-nix-flake-4-3 = helpers.check "flake.4-3" (
    lib.hasInfix "prose" (builtins.readFile ../../tests/option-scan.py)
  );

  # INVENTORY: flake.5.2
  light-nix-flake-5-2 = helpers.check "flake.5-2" (
    lib.hasInfix "with pkgs" (builtins.readFile ../../tests/nixshell-aliases.py)
  );

  # INVENTORY: flake.6.2
  light-nix-flake-6-2 = helpers.check "flake.6-2" (lib.hasInfix "diff -u" flakeText);

  # INVENTORY: flake.6.3
  light-nix-flake-6-3 = helpers.check "flake.6-3" (
    lib.hasInfix "missing" (builtins.readFile ../../scripts/gen-catalogue.py)
  );

  # INVENTORY: flake.6.5
  light-nix-flake-6-5 = helpers.check "flake.6-5" (
    lib.hasInfix "cp -r ${"$"}{source} work" flakeText
  );

  # INVENTORY: flake.7.1
  light-nix-flake-7-1 = helpers.check "flake.7-1" (
    lib.hasInfix "self.checks.${"$"}{system}.annotations" flakeText
    && lib.hasInfix "self.checks.${"$"}{system}.catalogue" flakeText
  );

  # INVENTORY: flake.7.3
  light-nix-flake-7-3 = helpers.check "flake.7-3" (lib.hasInfix "touch $out" flakeText);

  # INVENTORY: flake.8.1
  light-nix-flake-8-1 = helpers.check "flake.8-1" (
    builtins.attrNames self.hydraJobs.x86_64-linux.checks == builtins.attrNames self.checks.x86_64-linux
  );

  # INVENTORY: flake.8.2
  light-nix-flake-8-2 = helpers.check "flake.8-2" (lib.hasInfix "checks = self.checks" flakeText);

  # INVENTORY: flake.9.1
  light-nix-flake-9-1 = helpers.check "flake.9-1" (self ? apps && self ? checks && self ? hydraJobs);

  # INVENTORY: flake.9.2
  light-nix-flake-9-2 = helpers.check "flake.9-2" (
    !(self ? nixosModules)
    && !(self ? homeManagerModules)
    && !(self ? packages)
    && !(self ? overlays)
    && !(self ? devShells)
    && !(self ? formatter)
    && !(self ? templates)
  );

  # INVENTORY: flake.9.3
  light-nix-flake-9-3 = helpers.check "flake.9-3" (
    self.apps ? x86_64-linux
    && self.apps ? aarch64-linux
    && self.checks ? x86_64-linux
    && self.checks ? aarch64-linux
  );

  # INVENTORY: flake.9.4
  light-nix-flake-9-4 = helpers.check "flake.9-4" (lib.hasInfix "cleanSource ./." flakeText);

  # INVENTORY: flake.9.5
  light-nix-flake-9-5 = helpers.check "flake.9-5" (lib.hasInfix "modules/patches" flakeText);
}
