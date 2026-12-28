name: Battle.net
id: patch-battlenet
tags: gaming, apps
description: Installs battlenet-install, battlenet and battlenet-reset commands plus a desktop entry that run the Blizzard launcher through umu-launcher and pinned GE-Proton, with 32-bit graphics, an optional MangoHud overlay, and a configurable Wine prefix.
dependencies:
version: 1

# Battle.net

Enabling this patch installs an installer, a launcher, a reset helper, and a
desktop entry for Blizzard Battle.net. The launcher runs through umu-launcher
with the GE-Proton build pinned in nixpkgs and keeps all state in a Wine prefix
that defaults under the home directory. The patch is off by default. The first
install
downloads Blizzard's setup executable, so it needs network access, and the
prefix is stateful: reset moves it aside rather than deleting it.

## What this patch installs

- `battlenet-install`: downloads `Battle.net-Setup.exe` into
  `${XDG_CACHE_HOME:-$HOME/.cache}/ojuny/battlenet`, creates the Wine prefix,
  runs the setup wizard through umu, and refuses to continue when a partial
  prefix exists.
- `battlenet`: verifies that
  `drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe` exists, then
  starts it with `WINEPREFIX`, `PROTONPATH`, `GAMEID=umu-battlenet`, and
  `PROTON_VERB=run`.
- `battlenet-reset`: asks for confirmation and moves the prefix to
  `$prefix.bak.<timestamp>`, leaving deletion to you.
- A desktop entry named Battle.net with the `battlenet` command, the
  `applications-games` icon, category Game, and `battle.net.exe` as the startup
  window class.
- `hardware.graphics.enable` defaults to true, and 32-bit graphics are enabled
  on `x86_64-linux`.
- An optional MangoHud wrapper around the same umu command when `mangohud` is
  on.

## Options

- `ojuny.patch.battlenet.enable`: master switch, default `false`.
- `ojuny.patch.battlenet.prefix`: Wine prefix path, default
  `$HOME/Games/battlenet`. The string may expand `$HOME` at runtime.
- `ojuny.patch.battlenet.mangohud`: runs the launcher through MangoHud, default
  `false`.

## Requirements

- Network access to Blizzard's installer download host during the first
  `battlenet-install` run.
- The prefix must not exist when `battlenet-install` runs. A partial prefix must
  be moved away with `battlenet-reset` first.
- 32-bit graphics are forced only on `x86_64-linux`; on other hosts the 32-bit
  option is left untouched.
- `umu-launcher` and `proton-ge-bin.steamcompattool` come from the pinned
  nixpkgs; the patch adds no patch dependencies or extra flake inputs.
- Host assumptions: a graphical session with a working Wine prefix location in
  the home directory, and enough disk space for Battle.net and its games.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-battlenet`.
3. Rebuild again.

## Upstream

- Battle.net and the Blizzard installer.
- umu-launcher.
- GE-Proton through `proton-ge-bin.steamcompattool`.
- MangoHud.
- Wine for the prefix layout.
- NixOS `hardware.graphics` options.
