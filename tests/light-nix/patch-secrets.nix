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
  inputs = {
    sops-nix.nixosModules.sops = import ./inputs/sops.nix;
  };
  module = helpers.nixosModule "patch-secrets" inputs;
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.secrets.enable = lib.mkForce true; } extra);
  hasAge = c: lib.any (p: lib.getName p == "age") c.environment.systemPackages;
  moduleNoSops = helpers.nixosModule "patch-secrets" { };
  nixosNoSops =
    extra:
    (helpers.evalSystem {
      module = moduleNoSops;
      extra = extra;
    }).config;
  enabledNoSops =
    extra: nixosNoSops (lib.recursiveUpdate { ojuny.patch.secrets.enable = lib.mkForce true; } extra);
  failingMessages =
    c:
    map (assertion: assertion.message) (builtins.filter (assertion: !assertion.assertion) c.assertions);
  failsWith = c: text: lib.any (message: lib.hasInfix text message) (failingMessages c);
in
{
  # INVENTORY: patch-secrets.1.1
  light-nix-patch-secrets-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-secrets.1-1" (
      !c.ojuny.patch.secrets.enable
      && c.ojuny.patch.secrets.backend == "age"
      && c.ojuny.patch.secrets.keyFile == "/var/lib/ojuny-age/keys.txt"
      && c.ojuny.patch.secrets.sopsFile == null
      && c.ojuny.patch.secrets.sopsFormat == "yaml"
      && c.ojuny.patch.secrets.destination == "/run/secrets"
    );

  # INVENTORY: patch-secrets.1.2
  light-nix-patch-secrets-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-secrets.1-2" (
      c.ojuny.patch.secrets.sopsSecrets == { } && c.ojuny.patch.secrets.files == { }
    );

  # INVENTORY: patch-secrets.1.3
  light-nix-patch-secrets-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-secrets.1-3" (
      !(hasAge c) && !(c.systemd.services ? ojuny-secrets) && !(c.systemd.targets ? ojuny-secrets)
    );

  # INVENTORY: patch-secrets.1.4
  light-nix-patch-secrets-1-4 =
    let
      c = enabled {
        ojuny.patch.secrets.files.demo = {
          source = ./stubs.nix;
        };
      };
      service = c.systemd.services.ojuny-secrets;
    in
    helpers.check "patch-secrets.1-4" (
      lib.elem "multi-user.target" service.wantedBy
      && lib.elem "multi-user.target" service.before
      && lib.elem "local-fs.target" service.after
      && lib.hasInfix "keys.txt" service.unitConfig.RequiresMountsFor
      && service.serviceConfig.Type == "oneshot"
      && service.serviceConfig.RemainAfterExit
      && lib.hasInfix "0077" (toString service.serviceConfig.UMask)
    );

  # INVENTORY: patch-secrets.1.5
  light-nix-patch-secrets-1-5 =
    let
      c = enabled {
        ojuny.patch.secrets.files.demo = {
          source = ./stubs.nix;
        };
      };
      script = c.systemd.services.ojuny-secrets.script;
    in
    helpers.check "patch-secrets.1-5" (
      lib.hasInfix "key file not found" script && lib.hasInfix "must be mode 0400 or 0600" script
    );

  # INVENTORY: patch-secrets.1-6
  light-nix-patch-secrets-1-6 =
    let
      c = enabled {
        ojuny.patch.secrets.files.demo = {
          source = ./stubs.nix;
        };
      };
      script = c.systemd.services.ojuny-secrets.script;
    in
    helpers.check "patch-secrets.1-6" (
      lib.hasInfix "install -d -m 0700" script
      && lib.hasInfix "trap" script
      && lib.hasInfix "age --decrypt" script
      && lib.hasInfix "install -m" script
    );

  # INVENTORY: patch-secrets.1.7
  light-nix-patch-secrets-1-7 =
    let
      withFiles = enabled {
        ojuny.patch.secrets.files.demo = {
          source = ./stubs.nix;
        };
      };
      without = enabled { };
    in
    helpers.check "patch-secrets.1-7" (
      withFiles.systemd.targets.ojuny-secrets.requires == [ "ojuny-secrets.service" ]
      && without.systemd.targets.ojuny-secrets.requires == [ ]
    );

  # INVENTORY: patch-secrets.1.8
  light-nix-patch-secrets-1-8 =
    let
      relative = enabled { ojuny.patch.secrets.keyFile = lib.mkForce "keys"; };
      store = enabled { ojuny.patch.secrets.keyFile = lib.mkForce "/nix/store/x"; };
      destination = enabled { ojuny.patch.secrets.destination = lib.mkForce "/"; };
      name = enabled { ojuny.patch.secrets.files."bad name".source = ./stubs.nix; };
      source = enabled {
        ojuny.patch.secrets.files.demo.source = lib.mkForce "relative.age";
      };
      mode = enabled {
        ojuny.patch.secrets.files.demo.source = ./stubs.nix;
        ojuny.patch.secrets.files.demo.mode = lib.mkForce "999";
      };
    in
    helpers.check "patch-secrets.1-8" (
      failsWith relative "must be an absolute path"
      && failsWith store "must not point into the Nix store"
      && failsWith destination "must be an absolute directory other than /"
      && failsWith name "secret names may contain only"
      && failsWith source "source paths must resolve to an absolute path"
      && failsWith mode "secret modes must be three or four octal digits"
    );

  # INVENTORY: patch-secrets.1.9
  light-nix-patch-secrets-1-9 =
    let
      withoutInput = builtins.tryEval (enabledNoSops {
        ojuny.patch.secrets.backend = lib.mkForce "sops";
      });
      withoutFile = enabled { ojuny.patch.secrets.backend = lib.mkForce "sops"; };
      invalidName = enabled {
        ojuny.patch.secrets.backend = lib.mkForce "sops";
        ojuny.patch.secrets.sopsFile = lib.mkForce ./stubs.nix;
        ojuny.patch.secrets.sopsSecrets."bad name" = { };
      };
      invalidMode = enabled {
        ojuny.patch.secrets.backend = lib.mkForce "sops";
        ojuny.patch.secrets.sopsFile = lib.mkForce ./stubs.nix;
        ojuny.patch.secrets.sopsSecrets.demo.mode = lib.mkForce "999";
      };
    in
    helpers.check "patch-secrets.1-9" (
      !withoutInput.success
      && failsWith withoutFile "sopsFile must be set"
      && failsWith invalidName "sops secret names may contain only"
      && failsWith invalidMode "sops secret modes must be three or four octal digits"
    );

  # INVENTORY: patch-secrets.1.10
  light-nix-patch-secrets-1-10 =
    let
      c = enabled {
        ojuny.patch.secrets.backend = lib.mkForce "sops";
        ojuny.patch.secrets.sopsFile = lib.mkForce ./stubs.nix;
        ojuny.patch.secrets.sopsSecrets.demo = {
          key = lib.mkForce "demo-key";
          owner = lib.mkForce "alice";
          group = lib.mkForce "users";
          mode = lib.mkForce "0400";
        };
        ojuny.patch.secrets.sopsSecrets.other = {
          mode = lib.mkForce "0600";
        };
      };
      demo = c.sops.secrets.demo;
      other = c.sops.secrets.other;
    in
    helpers.check "patch-secrets.1-10" (
      demo.key == "demo-key"
      && demo.sopsFile == ./stubs.nix
      && demo.owner == "alice"
      && demo.group == "users"
      && demo.mode == "0400"
      && other.key == "other"
      && other.sopsFile == ./stubs.nix
      && other.owner == "root"
      && other.group == "root"
      && other.mode == "0600"
    );

  # INVENTORY: patch-secrets.1.11
  light-nix-patch-secrets-1-11 =
    let
      withInput = enabled {
        ojuny.patch.secrets.backend = lib.mkForce "sops";
        ojuny.patch.secrets.sopsFile = lib.mkForce ./stubs.nix;
      };
      withoutInput = builtins.tryEval (enabledNoSops {
        ojuny.patch.secrets.backend = lib.mkForce "sops";
      });
    in
    helpers.check "patch-secrets.1-11" (withInput ? sops && !withoutInput.success);

  # INVENTORY: patch-secrets.1.12
  light-nix-patch-secrets-1-12 =
    let
      c = enabled { };
    in
    helpers.check "patch-secrets.1-12" (hasAge c);

  # INVENTORY: patch-secrets.1-13
  light-nix-patch-secrets-1-13 =
    let
      source = builtins.readFile ../../modules/patches/patch-secrets.nix;
    in
    helpers.check "patch-secrets.1-13" (lib.hasInfix "rm -f" source && lib.hasInfix "rm -rf" source);
}
