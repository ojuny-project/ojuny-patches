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
  module = helpers.nixosModule "patch-home-snapshots" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.home-snapshots.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-home-snapshots.1.1
  light-nix-patch-home-snapshots-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-home-snapshots.1-1" (
      !c.ojuny.patch.home-snapshots.enable
      && c.ojuny.patch.home-snapshots.repository == "/var/lib/ojuny/home-restic"
      && c.ojuny.patch.home-snapshots.passwordFile == "/var/lib/ojuny/home-restic-password"
    );

  # INVENTORY: patch-home-snapshots.1.2
  light-nix-patch-home-snapshots-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-home-snapshots.1-2" (
      c.ojuny.patch.home-snapshots.paths == [ "/home" ]
      &&
        c.ojuny.patch.home-snapshots.exclude == [
          "**/.cache"
          "**/.local/share/Trash"
          "**/node_modules"
          "**/.gradle"
          "**/.npm"
        ]
      && c.ojuny.patch.home-snapshots.schedule == "daily"
      && c.ojuny.patch.home-snapshots.keepDaily == 7
      && c.ojuny.patch.home-snapshots.keepWeekly == 4
      && c.ojuny.patch.home-snapshots.keepMonthly == 6
    );

  # INVENTORY: patch-home-snapshots.1.3
  light-nix-patch-home-snapshots-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-home-snapshots.1-3" (
      !(c.systemd.services ? restic-home) && !(c.systemd.timers ? restic-home)
    );

  # INVENTORY: patch-home-snapshots.1.4
  light-nix-patch-home-snapshots-1-4 =
    let
      c = enabled { };
      service = c.systemd.services.restic-home;
    in
    helpers.check "patch-home-snapshots.1-4" (
      service.environment.RESTIC_REPOSITORY == c.ojuny.patch.home-snapshots.repository
      && service.environment.RESTIC_PASSWORD_FILE == c.ojuny.patch.home-snapshots.passwordFile
      && service.serviceConfig.Type == "oneshot"
    );

  # INVENTORY: patch-home-snapshots.1-5
  light-nix-patch-home-snapshots-1-5 =
    let
      c = enabled { };
      pre = c.systemd.services.restic-home.preStart;
    in
    helpers.check "patch-home-snapshots.1-5" (
      lib.hasInfix "install -d -m 700" pre && lib.hasInfix "base64" pre
    );

  # INVENTORY: patch-home-snapshots.1-6
  light-nix-patch-home-snapshots-1-6 =
    let
      c = enabled { };
      script = c.systemd.services.restic-home.script;
    in
    helpers.check "patch-home-snapshots.1-6" (
      lib.hasInfix "restic init" script
      && lib.hasInfix "backup --tag ojuny-home" script
      && lib.hasInfix "--keep-daily" script
      && lib.hasInfix "--keep-weekly" script
      && lib.hasInfix "--keep-monthly" script
      && lib.hasInfix "--prune" script
    );

  # INVENTORY: patch-home-snapshots.1.7
  light-nix-patch-home-snapshots-1-7 =
    let
      hourly = enabled { ojuny.patch.home-snapshots.schedule = lib.mkForce "hourly"; };
      weekly = enabled { ojuny.patch.home-snapshots.schedule = lib.mkForce "weekly"; };
    in
    helpers.check "patch-home-snapshots.1-7" (
      hourly.systemd.timers.restic-home.timerConfig.OnCalendar == "hourly"
      && hourly.systemd.timers.restic-home.timerConfig.Persistent
      && weekly.systemd.timers.restic-home.timerConfig.OnCalendar == "weekly"
    );

  # INVENTORY: patch-home-snapshots.1.8
  light-nix-patch-home-snapshots-1-8 =
    let
      c = enabled {
        ojuny.patch.home-snapshots.repository = lib.mkForce "";
        ojuny.patch.home-snapshots.passwordFile = lib.mkForce "";
      };
    in
    helpers.check "patch-home-snapshots.1-8" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-home-snapshots.1.9
  light-nix-patch-home-snapshots-1-9 =
    let
      c = enabled { ojuny.patch.home-snapshots.paths = lib.mkForce [ "/srv" ]; };
    in
    helpers.check "patch-home-snapshots.1-9" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-home-snapshots.1.10
  light-nix-patch-home-snapshots-1-10 =
    let
      c = enabled { ojuny.patch.home-snapshots.schedule = lib.mkForce "yearly"; };
      value = builtins.tryEval c.ojuny.patch.home-snapshots.schedule;
    in
    helpers.check "patch-home-snapshots.1-10" (!value.success);

  # INVENTORY: patch-home-snapshots.1.11
  light-nix-patch-home-snapshots-1-11 =
    let
      c = enabled { };
      pre = c.systemd.services.restic-home.preStart;
    in
    helpers.check "patch-home-snapshots.1-11" (lib.hasInfix "if [ ! -f" pre);
}
