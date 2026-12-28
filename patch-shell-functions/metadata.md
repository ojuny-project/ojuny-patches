name: Shell functions
id: patch-shell-functions
tags: shell, development
description: Opt-in zsh and bash functions for tar.gz compress and decompress, SSH port forwarding with fip, dip and lip plus an optional reconnect wrapper, git worktree helpers ga and gd, tmux layout commands tdl, tds, tdlm and tsl, and rsync watchers rsw, lsw and dsw.
dependencies:
version: 1

# Shell functions

Enabling this patch generates one shell script of helper functions and sources
it from the interactive startup files of the selected shells. Function groups
cover tar.gz compression, SSH port forwarding, an optional `ssh` reconnect
wrapper, git worktrees, tmux layouts and rsync watchers. The patch is off by
default and each group has its own toggle, with compression, SSH forwarding,
worktrees and tmux on and the reconnect wrapper and rsync watchers off. The
functions land in a single generated file installed as
`/etc/ojuny/shell-functions.sh` and, through Home Manager, as
`~/.config/ojuny/shell-functions.sh`. The main tradeoffs are that the reconnect
toggle shadows the `ssh` command in interactive shells and that the rsync
helpers start background watchers which must be stopped with `dsw`.

## What this patch installs

- A generated script `ojuny-shell-functions.sh`, guarded so it loads only once
  per shell, and sourced from `programs.zsh.interactiveShellInit` or
  `programs.bash.interactiveShellInit` on the system side and
  `programs.zsh.initExtra` or `programs.bash.initExtra` through Home Manager.
- With compression on: the `compress` and `decompress` functions, plus
  `gnutar` and `gzip`.
- With SSH forwarding on: `fip`, `dip` and `lip`, with PID files tracked in
  `$XDG_RUNTIME_DIR/ojuny-shell-functions-<uid>`, plus `openssh`, `procps` and
  `findutils`.
- With the reconnect wrapper on: an `ssh` shell function, its `_ssh_disarm`
  terminal reset and `_ssh_interactive` option parser, plus `openssh` and
  `gnugrep`.
- With worktrees on: `ga` and `gd`, plus `git` and `gawk`.
- With tmux on: `tdl`, `tds`, `tdlm` and `tsl`, plus `tmux`, `git` and
  `findutils`.
- With rsync watchers on: `rsw`, `lsw` and `dsw`, plus `rsync`,
  `inotify-tools`, `util-linux` and `openssh`.

## Options

- `ojuny.patch.shellFunctions.enable`: turns the patch on. Default `false`.
- `ojuny.patch.shellFunctions.shells`: shells that source the generated file,
  from `zsh` and `bash`. Default `[ "zsh" ]`.
- `ojuny.patch.shellFunctions.compression.enable`: enables `compress` and
  `decompress`. Default `true`.
- `ojuny.patch.shellFunctions.sshForwarding.enable`: enables `fip`, `dip` and
  `lip`. Default `true`.
- `ojuny.patch.shellFunctions.sshReconnect.enable`: enables the `ssh` reconnect
  wrapper. Default `false`.
- `ojuny.patch.shellFunctions.worktrees.enable`: enables `ga` and `gd`. Default
  `true`.
- `ojuny.patch.shellFunctions.worktrees.verifyFlake`: runs `nix develop -c true`
  in a new worktree that contains `flake.nix`. Default `false`.
- `ojuny.patch.shellFunctions.tmux.enable`: enables the tmux layout helpers.
  Default `true`.
- `ojuny.patch.shellFunctions.tmux.editorCommand`: command sent to the tmux
  editor pane. Default `"$EDITOR ."`.
- `ojuny.patch.shellFunctions.tmux.aiCommand`: command sent to the tmux AI
  pane. Default `"opencode"`.
- `ojuny.patch.shellFunctions.tmux.diffCommand`: command sent to the tmux diff
  pane. Default `"git diff --color=always"`.
- `ojuny.patch.shellFunctions.rsync.enable`: enables `rsw`, `lsw` and `dsw`.
  Default `false`.

## Requirements

- Each function group installs its own packages, so turning a group off removes
  that group's dependencies from `environment.systemPackages` and
  `home.packages`.
- `worktrees.verifyFlake` needs a flake with a development shell; it runs
  `nix develop -c true` inside the new worktree.
- The reconnect wrapper engages only when `ssh` exits with 255, both stdout and
  stdin are terminals, the resolved destination has no `RemoteCommand`, and the
  session lasted at least 30 seconds.
- This patch defines `fip`, `dip` and `lip`; `patch-ssh-tools` exposes the same
  names as shell aliases and nothing in either module prevents both from being
  enabled.
- The rsync watchers need an inotify-capable kernel and use `setsid` from
  util-linux.
- No extra flake inputs or unfree packages beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-shell-functions`.
3. Rebuild again.

## Upstream

- GNU tar and gzip, as `gnutar` and `gzip`.
- OpenSSH, procps, findutils, gnugrep, git, gawk, tmux, rsync, inotify-tools and
  util-linux, as the nixpkgs attributes of the same names.
