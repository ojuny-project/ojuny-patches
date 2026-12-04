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
  module = helpers.nixosModule "patch-databases" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  source = builtins.readFile ../../modules/patches/patch-databases.nix;
in
{
  # INVENTORY: patch-databases.1.1
  light-nix-patch-databases-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-databases.1-1" (
      !c.ojuny.patch.databases.enable
      && c.ojuny.patch.databases.postgres.enable
      && !c.ojuny.patch.databases.mariadb.enable
      && !c.ojuny.patch.databases.redis.enable
      && c.ojuny.patch.databases.credentialDir == "/var/lib/ojuny/databases"
      && c.ojuny.patch.databases.credentialGroup == "wheel"
    );

  # INVENTORY: patch-databases.1.2
  light-nix-patch-databases-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-databases.1-2" (
      c.ojuny.patch.databases.postgres.port == 5432
      && c.ojuny.patch.databases.mariadb.port == 3306
      && c.ojuny.patch.databases.redis.port == 6379
      && c.ojuny.patch.databases.postgres.user == "ojuny"
      && c.ojuny.patch.databases.postgres.database == "ojuny"
      && c.ojuny.patch.databases.postgres.passwordFile == ""
      && c.ojuny.patch.databases.postgres.image == "docker.io/library/postgres:17"
    );

  # INVENTORY: patch-databases.1.3
  light-nix-patch-databases-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-databases.1-3" (
      !(c.systemd.services ? ojuny-databases)
      && c.virtualisation.oci-containers.containers == { }
      && !(c.environment.shellAliases ? ojuny-pg)
    );

  # INVENTORY: patch-databases.1.4
  light-nix-patch-databases-1-4 = helpers.check "patch-databases.1-4" (
    lib.hasInfix "POSTGRES_USER" source
    && lib.hasInfix "POSTGRES_DB" source
    && lib.hasInfix "POSTGRES_PASSWORD_FILE" source
    && lib.hasInfix "127.0.0.1" source
  );

  # INVENTORY: patch-databases.1.5
  light-nix-patch-databases-1-5 = helpers.check "patch-databases.1-5" (
    lib.hasInfix "mariadb.enable" source && lib.hasInfix "redis.enable" source
  );

  # INVENTORY: patch-databases.1.7
  light-nix-patch-databases-1-7 = helpers.check "patch-databases.1-7" (
    lib.hasInfix "postgres.passwordFile" source
  );

  # INVENTORY: patch-databases.1.17
  light-nix-patch-databases-1-17 = helpers.check "patch-databases.1-17" (
    lib.hasInfix "oci-containers.backend == \"docker\"" source
    || lib.hasInfix "config.virtualisation.oci-containers.backend" source
  );

  # INVENTORY: patch-databases.1.18
  light-nix-patch-databases-1-18 = helpers.check "patch-databases.1-18" (
    lib.hasInfix "credentialDir" source && lib.hasInfix "passwordFile" source
  );

  # INVENTORY: patch-databases.1.19
  light-nix-patch-databases-1-19 = helpers.check "patch-databases.1-19" (
    lib.hasInfix "user" source && lib.hasInfix "database" source
  );

  # INVENTORY: patch-databases.1.20
  light-nix-patch-databases-1-20 = helpers.check "patch-databases.1-20" (
    lib.hasInfix "RequiresMountsFor" source && lib.hasInfix "before" source
  );

  # INVENTORY: patch-databases.1.21
  light-nix-patch-databases-1-21 = helpers.check "patch-databases.1-21" (
    !(lib.hasInfix "extraGroups = [ \"docker\" ]" source)
  );

  # INVENTORY: patch-databases.1.22
  light-nix-patch-databases-1-22 = helpers.check "patch-databases.1-22" (
    lib.hasInfix "MARIADB_ROOT_PASSWORD_FILE" source && lib.hasInfix "rootPasswordFile" source
  );
}
