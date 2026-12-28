name: SSH tools
id: patch-ssh-tools
tags: network, security, development
description: Optional OpenSSH server with port, firewall, password, root login, forwarding, SFTP and group settings, plus client host aliases, authorized keys, known hosts, keepalive defaults and the fip, dip and lip forwarding helpers backed by PID files.
dependencies:
version: 1

# SSH tools

Enabling this patch installs a configurable OpenSSH server, declarative client
host entries, known hosts, global keepalive defaults and a forwarding helper
command. The server has its own toggle and stays off even when the patch is on,
so enabling the patch alone does not expose a port. Password authentication,
root login, TCP forwarding and agent forwarding are all off or restrictive by
default, and opening the firewall is a separate opt-in. The tradeoff is that
turning on the server together with the firewall option exposes sshd on the
network, and the helper aliases use the same `fip`, `dip` and `lip` names as
`patch-shell-functions`.

## What this patch installs

- `services.openssh` with `enable = true`, the configured port, the configured
  `openFirewall` and `allowSFTP` values, and settings for
  `PasswordAuthentication`, `KbdInteractiveAuthentication`, `PermitRootLogin`,
  `PubkeyAuthentication = true`, `UseDns`, `X11Forwarding`,
  `AllowTcpForwarding` and `AllowAgentForwarding`.
- An `AllowGroups` setting only when the allowed-groups list is non-empty.
- Public keys appended to `users.users.<user>.openssh.authorizedKeys.keys` from
  the authorized keys table.
- Client entries under `programs.ssh.hosts` with `order = 100 + index`,
  `HostName`, `Port` and `ForwardAgent`, plus `User`, `IdentityFile` and
  `ProxyJump` when those fields are set.
- Entries under `programs.ssh.knownHosts` from the known hosts table.
- `programs.ssh.extraConfig` with `Host *`, `ServerAliveInterval 15`,
  `ServerAliveCountMax 3` and `ConnectTimeout 10` when keepalive is on.
- A `ojuny-ssh-forward` `writeShellApplication`, installed system-wide when the
  forwarding helpers are on, with the `fip`, `dip` and `lip` shell aliases mapped
  to its `start`, `stop` and `list` subcommands.
- Assertions that authorized keys name an existing user and are single-line,
  that host aliases are unique and simple with no whitespace in host names, and
  that known host names are unique with single-line public keys.

## Options

- `ojuny.patch.ssh-tools.enable`: turns the patch on. Default `false`.
- `ojuny.patch.ssh-tools.server.enable`: runs sshd. Default `false`.
- `ojuny.patch.ssh-tools.server.port`: TCP port sshd listens on. Default `22`.
- `ojuny.patch.ssh-tools.server.openFirewall`: opens the port in the firewall.
  Default `false`.
- `ojuny.patch.ssh-tools.server.passwordAuthentication`: allows password
  authentication. Default `false`.
- `ojuny.patch.ssh-tools.server.permitRootLogin`: one of `no`,
  `prohibit-password` or `yes`. Default `"no"`.
- `ojuny.patch.ssh-tools.server.allowTcpForwarding` and
  `ojuny.patch.ssh-tools.server.allowAgentForwarding`: allow server-side
  forwarding. Both default `false`.
- `ojuny.patch.ssh-tools.server.allowGroups`: groups allowed to log in; empty
  means all groups. Default `[ ]`.
- `ojuny.patch.ssh-tools.server.useDns` and
  `ojuny.patch.ssh-tools.server.x11Forwarding`: both default `true`.
- `ojuny.patch.ssh-tools.server.allowSftp`: allows the SFTP subsystem. Default
  `true`.
- `ojuny.patch.ssh-tools.server.kbdInteractiveAuthentication`: default `false`.
- `ojuny.patch.ssh-tools.authorizedKeys`: table of `user` and `key` pairs added
  to each user's authorized keys. Default `[ ]`.
- `ojuny.patch.ssh-tools.hosts`: table of `alias`, `hostName`, `user`, `port`,
  `identityFile`, `proxyJump` and `forwardAgent` columns. Default `[ ]`.
- `ojuny.patch.ssh-tools.knownHosts`: table of `hostName` and `publicKey`
  pairs. Default `[ ]`.
- `ojuny.patch.ssh-tools.forwardingHelpers`: installs `ojuny-ssh-forward` and
  the `fip`, `dip` and `lip` aliases. Default `true`.
- `ojuny.patch.ssh-tools.keepalive`: installs the global keepalive block.
  Default `true`.

## Requirements

- The forwarding helper stores PID files under
  `${XDG_RUNTIME_DIR:-$HOME/.cache}/ojuny-ssh-forward` and verifies each PID
  through `/proc`, so it expects a Linux procfs.
- The server settings only apply when the server toggle is on; the client
  entries, authorized keys, helper and keepalive block apply whenever the patch
  is active.
- `patch-shell-functions` also defines `fip`, `dip` and `lip`; enabling both
  patches leaves two competing definitions.
- An unknown user in `authorizedKeys`, a multi-line key, a duplicate host alias
  or a host name containing whitespace fails the assertions rather than being
  skipped.
- No extra flake inputs or unfree packages beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-ssh-tools`.
3. Rebuild again.

## Upstream

- OpenSSH, as the nixpkgs attribute `openssh`, for both `services.openssh` and
  the helper runtime.
- Coreutils, as `coreutils`, for the helper runtime.
