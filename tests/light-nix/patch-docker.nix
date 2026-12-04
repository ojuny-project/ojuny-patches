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
  module = helpers.nixosModule "patch-docker" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.docker.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-docker.1.1
  light-nix-patch-docker-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-docker.1-1" (
      !c.ojuny.patch.docker.enable
      && c.ojuny.patch.docker.mode == "system"
      && c.ojuny.patch.docker.enableOnBoot
      && c.ojuny.patch.docker.daemonSettings == { }
      && c.ojuny.patch.docker.containers == { }
    );

  # INVENTORY: patch-docker.1.2
  light-nix-patch-docker-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-docker.1-2" (
      !c.ojuny.patch.docker.autoPrune.enable
      && c.ojuny.patch.docker.autoPrune.dates == "weekly"
      && c.ojuny.patch.docker.autoPrune.flags == [ ]
      && !c.ojuny.patch.docker.autoPrune.allVolumes
    );

  # INVENTORY: patch-docker.1.3
  light-nix-patch-docker-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-docker.1-3" (
      !c.virtualisation.docker.enable
      && (
        !(c.virtualisation.oci-containers ? backend) || c.virtualisation.oci-containers.backend != "docker"
      )
    );

  # INVENTORY: patch-docker.1.4
  light-nix-patch-docker-1-4 =
    let
      source = builtins.readFile ../../modules/patches/patch-docker.nix;
    in
    helpers.check "patch-docker.1-4" (
      lib.hasInfix "virtualisation.docker.enable = lib.mkIf" source
      && lib.hasInfix "virtualisation.docker.enableOnBoot = lib.mkIf" source
      && lib.hasInfix "cfg.daemonSettings" source
      && lib.hasInfix "cfg.autoPrune.enable" source
    );

  # INVENTORY: patch-docker.1.5
  light-nix-patch-docker-1-5 =
    let
      source = builtins.readFile ../../modules/patches/patch-docker.nix;
    in
    helpers.check "patch-docker.1-5" (
      lib.hasInfix "virtualisation.docker.rootless.enable = lib.mkIf" source
      && lib.hasInfix "virtualisation.docker.rootless.setSocketVariable = lib.mkIf" source
    );

  # INVENTORY: patch-docker.1.6
  light-nix-patch-docker-1-6 =
    let
      c = enabled {
        ojuny.patch.docker.mode = lib.mkForce "rootless";
        ojuny.patch.docker.containers = lib.mkForce {
          demo = {
            image = "hello";
          };
        };
      };
    in
    helpers.check "patch-docker.1-6" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-docker.1.7
  light-nix-patch-docker-1-7 =
    let
      source = builtins.readFile ../../modules/patches/patch-docker.nix;
    in
    helpers.check "patch-docker.1-7" (
      lib.hasInfix "allVolumes" source && lib.hasInfix "cfg.autoPrune.enable" source
    );

  # INVENTORY: patch-docker.1.8
  light-nix-patch-docker-1-8 =
    let
      c = enabled {
        ojuny.patch.docker.containers = lib.mkForce {
          demo = {
            image = "hello:latest";
            ports = [ "127.0.0.1:8080:80" ];
            volumes = [ "/tmp:/data" ];
            environment = {
              FOO = "bar";
            };
            autoStart = false;
          };
        };
      };
    in
    helpers.check "patch-docker.1-8" (
      c.virtualisation.oci-containers.backend == "docker"
      && c.virtualisation.oci-containers.containers.demo.image == "hello:latest"
      && c.virtualisation.oci-containers.containers.demo.ports == [ "127.0.0.1:8080:80" ]
      && c.virtualisation.oci-containers.containers.demo.volumes == [ "/tmp:/data" ]
      && c.virtualisation.oci-containers.containers.demo.environment.FOO == "bar"
      && !c.virtualisation.oci-containers.containers.demo.autoStart
    );

  # INVENTORY: patch-docker.1.9
  light-nix-patch-docker-1-9 =
    let
      system = enabled { ojuny.patch.docker.daemonSettings = lib.mkForce { log-level = "info"; }; };
      rootless = enabled {
        ojuny.patch.docker.mode = lib.mkForce "rootless";
        ojuny.patch.docker.daemonSettings = lib.mkForce { log-level = "debug"; };
      };
    in
    helpers.check "patch-docker.1-9" (
      system.virtualisation.docker.daemon.settings.log-level == "info"
      && rootless.virtualisation.docker.rootless.daemon.settings.log-level == "debug"
    );

  # INVENTORY: patch-docker.1.10
  light-nix-patch-docker-1-10 =
    let
      c = enabled { };
    in
    helpers.check "patch-docker.1-10" (
      !(lib.any (user: lib.elem "docker" (user.extraGroups or [ ])) (lib.attrValues c.users.users))
    );

  # INVENTORY: patch-docker.1.11
  light-nix-patch-docker-1-11 =
    let
      c = enabled { ojuny.patch.docker.mode = lib.mkForce "invalid"; };
      value = builtins.tryEval c.ojuny.patch.docker.mode;
    in
    helpers.check "patch-docker.1-11" (!value.success);

  # INVENTORY: patch-docker.1.12
  light-nix-patch-docker-1-12 =
    let
      c = enabled { };
    in
    helpers.check "patch-docker.1-12" (
      !(c.virtualisation.oci-containers ? backend) || c.virtualisation.oci-containers.backend != "docker"
    );
}
