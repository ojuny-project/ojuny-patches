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
  module = helpers.nixosModule "patch-cloud-storage" { };
  nixos =
    extra:
    (helpers.evalSystem {
      inherit module extra;
      withHomeManager = true;
    }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.cloud-storage.enable = lib.mkForce true; } extra);
  user = c: c.home-manager.users.test;
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) (user c).home.packages;
in
{
  # INVENTORY: patch-cloud-storage.1.1
  light-nix-patch-cloud-storage-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-cloud-storage.1-1" (
      !c.ojuny.patch.cloud-storage.enable
      && c.ojuny.patch.cloud-storage.provider == "nextcloud"
      && c.ojuny.patch.cloud-storage.keyring
      && c.ojuny.patch.cloud-storage.nextcloud.startInBackground
    );

  # INVENTORY: patch-cloud-storage.1.2
  light-nix-patch-cloud-storage-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-cloud-storage.1-2" (
      c.ojuny.patch.cloud-storage.nextcloud.serverUrl == ""
      && c.ojuny.patch.cloud-storage.nextcloud.localFolder == ""
      && c.ojuny.patch.cloud-storage.nextcloud.package == pkgs.nextcloud-client
      && c.ojuny.patch.cloud-storage.owncloud.package == pkgs.owncloud-client
      && c.ojuny.patch.cloud-storage.opencloud.package == pkgs.opencloud-desktop
      && c.ojuny.patch.cloud-storage.seafile.package == pkgs.seafile-client
      && !c.ojuny.patch.cloud-storage.opencloud.showOnStart
    );

  # INVENTORY: patch-cloud-storage.1.3
  light-nix-patch-cloud-storage-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-cloud-storage.1-3" (
      !(has c "nextcloud")
      && !(has c "owncloud")
      && !(has c "opencloud")
      && !(has c "seafile")
      && !c.services.gnome.gnome-keyring.enable
    );

  # INVENTORY: patch-cloud-storage.1.4
  light-nix-patch-cloud-storage-1-4 =
    let
      nextcloud = enabled { };
      owncloud = enabled { ojuny.patch.cloud-storage.provider = lib.mkForce "owncloud"; };
      opencloud = enabled { ojuny.patch.cloud-storage.provider = lib.mkForce "opencloud"; };
      seafile = enabled { ojuny.patch.cloud-storage.provider = lib.mkForce "seafile"; };
    in
    helpers.check "patch-cloud-storage.1-4" (
      has nextcloud "nextcloud"
      && !(has nextcloud "owncloud")
      && has owncloud "owncloud"
      && !(has owncloud "nextcloud")
      && has opencloud "opencloud"
      && !(has opencloud "nextcloud")
      && has seafile "seafile"
      && !(has seafile "nextcloud")
    );

  # INVENTORY: patch-cloud-storage.1.5
  light-nix-patch-cloud-storage-1-5 =
    let
      c = enabled { services.greetd.enable = lib.mkForce true; };
    in
    helpers.check "patch-cloud-storage.1-5" (
      c.services.gnome.gnome-keyring.enable
      && c.security.pam.services.login.enableGnomeKeyring
      && c.security.pam.services.greetd.enableGnomeKeyring
    );

  # INVENTORY: patch-cloud-storage.1.6
  light-nix-patch-cloud-storage-1-6 =
    let
      c = enabled { ojuny.patch.cloud-storage.keyring = lib.mkForce false; };
    in
    helpers.check "patch-cloud-storage.1-6" (
      !c.services.gnome.gnome-keyring.enable && !c.security.pam.services.login.enableGnomeKeyring
    );

  # INVENTORY: patch-cloud-storage.1.7
  light-nix-patch-cloud-storage-1-7 =
    let
      c = enabled { ojuny.patch.cloud-storage.nextcloud.serverUrl = lib.mkForce "ftp://example"; };
    in
    helpers.check "patch-cloud-storage.1-7" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-cloud-storage.1.8
  light-nix-patch-cloud-storage-1-8 =
    let
      c = enabled { ojuny.patch.cloud-storage.nextcloud.localFolder = lib.mkForce "relative"; };
    in
    helpers.check "patch-cloud-storage.1-8" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-cloud-storage.1.9
  light-nix-patch-cloud-storage-1-9 =
    let
      c = enabled {
        ojuny.patch.cloud-storage.nextcloud.serverUrl = lib.mkForce "https://cloud.example";
        ojuny.patch.cloud-storage.nextcloud.localFolder = lib.mkForce "/home/test/Nextcloud";
      };
      exec = lib.concatStringsSep " " (user c).systemd.user.services.nextcloud-client.Service.ExecStart;
    in
    helpers.check "patch-cloud-storage.1-9" (
      lib.hasInfix "--background" exec
      && lib.hasInfix "--overrideserverurl" exec
      && lib.hasInfix "--overridelocaldir" exec
    );

  # INVENTORY: patch-cloud-storage.1.10
  light-nix-patch-cloud-storage-1-10 =
    let
      c = enabled { };
      exec = lib.concatStringsSep " " (user c).systemd.user.services.nextcloud-client.Service.ExecStart;
    in
    helpers.check "patch-cloud-storage.1-10" (!(lib.hasInfix "--overrideserverurl" exec));

  # INVENTORY: patch-cloud-storage.1.11
  light-nix-patch-cloud-storage-1-11 =
    let
      shown = enabled {
        ojuny.patch.cloud-storage.provider = lib.mkForce "opencloud";
        ojuny.patch.cloud-storage.opencloud.showOnStart = lib.mkForce true;
      };
      hidden = enabled { ojuny.patch.cloud-storage.provider = lib.mkForce "opencloud"; };
      service = c: (user c).systemd.user.services.opencloud-client;
    in
    helpers.check "patch-cloud-storage.1-11" (
      lib.hasInfix "--show" (lib.concatStringsSep " " (service shown).Service.ExecStart)
      && !(lib.hasInfix "--show" (lib.concatStringsSep " " (service hidden).Service.ExecStart))
      && lib.hasInfix "--quit" (service shown).Service.ExecStop
    );

  # INVENTORY: patch-cloud-storage.1.12
  light-nix-patch-cloud-storage-1-12 =
    let
      c = enabled { ojuny.patch.cloud-storage.provider = lib.mkForce "seafile"; };
      service = (user c).systemd.user.services.seafile-client;
    in
    helpers.check "patch-cloud-storage.1-12" (
      lib.hasInfix "seafile-applet" (lib.concatStringsSep " " service.Service.ExecStart)
      && lib.hasInfix "-K" service.Service.ExecStop
    );

  # INVENTORY: patch-cloud-storage.1.13
  light-nix-patch-cloud-storage-1-13 =
    let
      c = enabled { ojuny.patch.cloud-storage.provider = lib.mkForce "opencloud"; };
      service = (user c).systemd.user.services.opencloud-client;
    in
    helpers.check "patch-cloud-storage.1-13" (
      service.Unit.After == [ "graphical-session.target" ]
      && lib.any (value: lib.hasInfix "PATH=" value) service.Service.Environment
      && service.Service.Restart == "on-failure"
      && service.Service.RestartSec == "5s"
      && service.Service.KillMode == "process"
      && service.Service.NoNewPrivileges
      && service.Service.RestrictRealtime
    );
}
