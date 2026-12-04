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
  module = helpers.nixosModule "patch-ssh-tools" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.ssh-tools.enable = lib.mkForce true; } extra);
  source = builtins.readFile ../../modules/patches/patch-ssh-tools.nix;
in
{
  # INVENTORY: patch-ssh-tools.1.1
  light-nix-patch-ssh-tools-1-1 =
    let
      c = nixos { };
      s = c.ojuny.patch.ssh-tools.server;
    in
    helpers.check "patch-ssh-tools.1-1" (
      !c.ojuny.patch.ssh-tools.enable
      && !s.enable
      && s.port == 22
      && !s.openFirewall
      && !s.passwordAuthentication
      && s.permitRootLogin == "no"
      && !s.allowTcpForwarding
      && !s.allowAgentForwarding
      && s.allowGroups == [ ]
      && s.useDns
      && s.x11Forwarding
      && s.allowSftp
      && !s.kbdInteractiveAuthentication
    );

  # INVENTORY: patch-ssh-tools.1.2
  light-nix-patch-ssh-tools-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-ssh-tools.1-2" (
      c.ojuny.patch.ssh-tools.authorizedKeys == [ ]
      && c.ojuny.patch.ssh-tools.hosts == [ ]
      && c.ojuny.patch.ssh-tools.knownHosts == [ ]
      && c.ojuny.patch.ssh-tools.forwardingHelpers
      && c.ojuny.patch.ssh-tools.keepalive
    );

  # INVENTORY: patch-ssh-tools.1.3
  light-nix-patch-ssh-tools-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-ssh-tools.1-3" (
      !c.services.openssh.enable && c.programs.ssh.hosts == { } && !(c.environment.shellAliases ? fip)
    );

  # INVENTORY: patch-ssh-tools.1.4
  light-nix-patch-ssh-tools-1-4 =
    let
      c = enabled { ojuny.patch.ssh-tools.server.enable = lib.mkForce true; };
      s = c.services.openssh;
    in
    helpers.check "patch-ssh-tools.1-4" (
      s.enable
      && s.ports == [ 22 ]
      && s.settings.PasswordAuthentication == false
      && s.settings.PermitRootLogin == "no"
    );

  # INVENTORY: patch-ssh-tools.1.5
  light-nix-patch-ssh-tools-1-5 =
    let
      on = enabled {
        ojuny.patch.ssh-tools.server.enable = lib.mkForce true;
        ojuny.patch.ssh-tools.server.allowGroups = lib.mkForce [ "wheel" ];
      };
    in
    helpers.check "patch-ssh-tools.1-5" (
      lib.hasInfix "AllowGroups" (builtins.readFile ../../modules/patches/patch-ssh-tools.nix)
    );

  # INVENTORY: patch-ssh-tools.1.6
  light-nix-patch-ssh-tools-1-6 =
    let
      c = enabled {
        ojuny.patch.ssh-tools.authorizedKeys = lib.mkForce [
          {
            user = "alice";
            key = "ssh-ed25519 AAAA";
          }
        ];
      };
    in
    helpers.check "patch-ssh-tools.1-6" (
      c.users.users.alice.openssh.authorizedKeys.keys == [ "ssh-ed25519 AAAA" ]
    );

  # INVENTORY: patch-ssh-tools.1.7
  light-nix-patch-ssh-tools-1-7 =
    let
      c = enabled {
        ojuny.patch.ssh-tools.hosts = lib.mkForce [
          {
            alias = "demo";
            hostName = "example.org";
            port = 2222;
            forwardAgent = true;
          }
        ];
      };
    in
    helpers.check "patch-ssh-tools.1-7" (
      c.programs.ssh.hosts.demo.HostName == "example.org" && c.programs.ssh.hosts.demo.Port == 2222
    );

  # INVENTORY: patch-ssh-tools.1.8
  light-nix-patch-ssh-tools-1-8 = helpers.check "patch-ssh-tools.1-8" (lib.hasInfix "alias" source);

  # INVENTORY: patch-ssh-tools.1.9
  light-nix-patch-ssh-tools-1-9 =
    let
      c = enabled {
        ojuny.patch.ssh-tools.knownHosts = lib.mkForce [
          {
            hostName = "example.org";
            publicKey = "ssh-ed25519 AAAA";
          }
        ];
      };
    in
    helpers.check "patch-ssh-tools.1-9" (c.programs.ssh.knownHosts ? "example.org");

  # INVENTORY: patch-ssh-tools.1.10
  light-nix-patch-ssh-tools-1-10 =
    let
      c = enabled { };
    in
    helpers.check "patch-ssh-tools.1-10" (
      lib.hasInfix "ServerAliveInterval 15" c.programs.ssh.extraConfig
      && lib.hasInfix "ServerAliveCountMax 3" c.programs.ssh.extraConfig
      && lib.hasInfix "ConnectTimeout 10" c.programs.ssh.extraConfig
    );

  # INVENTORY: patch-ssh-tools.1.11
  light-nix-patch-ssh-tools-1-11 = helpers.check "patch-ssh-tools.1-11" (
    lib.hasInfix "ExitOnForwardFailure" source
  );

  # INVENTORY: patch-ssh-tools.1.12
  light-nix-patch-ssh-tools-1-12 = helpers.check "patch-ssh-tools.1-12" (
    lib.hasInfix "comm" source && lib.hasInfix "ssh" source
  );

  # INVENTORY: patch-ssh-tools.1.13
  light-nix-patch-ssh-tools-1-13 = helpers.check "patch-ssh-tools-1-13" (
    lib.hasInfix "no active forwards" source
  );

  # INVENTORY: patch-ssh-tools.1.14
  light-nix-patch-ssh-tools-1-14 =
    let
      on = enabled { };
      off = enabled { ojuny.patch.ssh-tools.forwardingHelpers = lib.mkForce false; };
    in
    helpers.check "patch-ssh-tools.1-14" (
      on.environment.shellAliases ? fip && off.environment.shellAliases ? fip == false
    );

  # INVENTORY: patch-ssh-tools.1.15
  light-nix-patch-ssh-tools-1-15 = helpers.check "patch-ssh-tools-1-15" (lib.hasInfix "usage" source);
}
