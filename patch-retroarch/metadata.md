name: RetroArch
id: patch-retroarch
tags: gaming
description: Installs RetroArch with assets, core info, joypad autoconfiguration and libretro cores for Game Boy Advance, SNES, Game Boy, Genesis, NES, PlayStation, Nintendo 64, PlayStation Portable, GameCube, Dreamcast and arcade, configured for Vulkan and the XMB menu.
dependencies:
version: 1

# RetroArch

Enabling this patch installs RetroArch, its shared assets, core metadata and
joypad autoconfiguration into the Home Manager profile, together with eleven
libretro cores. It also writes a generated `retroarch.cfg` that selects the
Vulkan video driver, the XMB menu, and the packaged core and info directories.
The patch is off by default and does nothing until
`ojuny.patch.retroarch.enable` is true. The core list is fixed in the module, so
adding another system means editing the installed module rather than changing an
option. ROMs and BIOS files are not provided; the patch only creates empty
`~/Games/roms` and `~/Games/bios` directories.

## What this patch installs

- `retroarch`, `retroarch-assets`, `libretro-core-info` and
  `retroarch-joypad-autoconfig` as Home Manager packages.
- Libretro cores: `libretro.mgba` for Game Boy Advance, `libretro.snes9x` for
  SNES, `libretro.gambatte` for Game Boy, `libretro.genesis-plus-gx` for
  Genesis, and `libretro.nestopia` for NES.
- Libretro cores: `libretro.beetle-psx` for PlayStation,
  `libretro.mupen64plus` for Nintendo 64, `libretro.ppsspp` for PlayStation
  Portable, `libretro.dolphin` for GameCube, `libretro.flycast` for Dreamcast,
  and `libretro.mame` for arcade.
- Empty placeholder files `~/Games/roms/.keep` and `~/Games/bios/.keep`.
- `~/.config/retroarch/retroarch.cfg` with `video_driver = "vulkan"`,
  `menu_driver = "xmb"`, `libretro_directory` pointing at
  `${pkgs.retroarch}/lib/libretro`, `libretro_info_path` pointing at
  `${pkgs.libretro-core-info}/share/libretro/info`,
  `rgui_browser_directory = "~/Games/roms"` and
  `system_directory = "~/Games/bios"`.

## Options

- `ojuny.patch.retroarch.enable`: turns the whole patch on. Default `false`.
- The Home Manager module is imported only when this option is true and
  `ojuny.patches` is true; `ojuny.patches` falls back to `true` when the host
  does not define it.
- There are no other options. The core list, the generated configuration and
  the ROM and BIOS paths are fixed in the module.

## Requirements

- A working Vulkan driver, because the generated configuration sets
  `video_driver = "vulkan"`.
- Game ROMs and BIOS files supplied by the user in `~/Games/roms` and
  `~/Games/bios`.
- No extra flake inputs, core services, unfree packages or conflicts beyond a
  standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-retroarch`.
3. Rebuild again.

## Upstream

- RetroArch, with the nixpkgs attributes `retroarch` and `retroarch-assets`.
- Libretro core info and joypad autoconfig data, as `libretro-core-info` and
  `retroarch-joypad-autoconfig`.
- The libretro cores listed above, as the `libretro.mgba`, `libretro.snes9x`,
  `libretro.gambatte`, `libretro.genesis-plus-gx`, `libretro.nestopia`,
  `libretro.beetle-psx`, `libretro.mupen64plus`, `libretro.ppsspp`,
  `libretro.dolphin`, `libretro.flycast` and `libretro.mame` attributes.
