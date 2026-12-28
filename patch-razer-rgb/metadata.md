name: Razer RGB
id: patch-razer-rgb
tags: hardware, desktop
description: Enables openRazer and the ojuny-rgb systemd user daemon, which colors Razer keyboards from Stylix palette roles, Mango keymode binds, tag and volume state, and DMS night, do-not-disturb, mute and playback probes through the openRazer matrix API. Groups cover palette, volume bar, tags, keymode, state binds and menu entries.
dependencies:
version: 1

# Razer RGB

Enabling this patch turns on openRazer and a user daemon that paints the
keyboard from Stylix palette roles. The daemon reacts to Mango keymode, tag,
monitor, and volume events, and polls DMS state for the night, do-not-disturb,
mute, and media-playing state binds. The patch is off by default. It drives
openRazer keyboard devices that expose a lighting matrix, and it requires
Stylix with the Ojuny named-colors module plus `desktop.ojuny.mango.binds`;
evaluation fails without them.

## What this patch installs

- `hardware.openrazer.enable = true`, with normal users added to the
  `openrazer` group, effect syncing disabled, and screensaver blanking
  disabled.
- The `ojuny-rgb` package: a Python 3 daemon installed by a build step and
  wrapped with a Python environment containing the openRazer library,
  WirePlumber, PulseAudio tools, and `playerctl`.
- The `ojuny-rgb` systemd user service, wanted by `default.target`, ordered
  after `openrazer-daemon.service`, restarting on failure after 2 seconds and
  restarted when the generated files change.
- Generated data: `ojuny-rgb.json` with palette, gamma, levels, device
  selection, volume bar, tags, keymode, and state binds, plus
  `ojuny-rgb-binds.json` built from `desktop.ojuny.mango.binds`.
- Runtime files under `$XDG_RUNTIME_DIR`: `ojuny-rgb.json` for status and
  `ojuny-rgb.pid` for the running daemon.
- A Dynamic RGB menu group with Toggle lighting, Reload lighting, and Lighting
  status entries, added only when `desktop.ojuny.dankMenu` exists and
  `dms.menuEntry` is on.

## Options

- `ojuny.patch.razer-rgb.enable`: master switch, default `false`.
- `ojuny.patch.razer-rgb.palette`: `ambient` defaults to `functions` and
  `unlit` to `functions`; all 16 Stylix role names are accepted. At the patch
  root, `ambientLevel` defaults to 40 and `unlitLevel` to 15. Role defaults are
  `muted` = `darkForeground`, `neutral` = `defaultForeground`, `bright` =
  `lightForeground`, `primary` = `functions`, `secondary` = `keywords`,
  `accent` = `support`, `success` = `strings`, `warning` = `classes`,
  `attention` = `integers`, `error` = `variables`, and `special` = `keywords`.
  `gamma` defaults to 2.8.
- Runtime: `ojuny.patch.razer-rgb.devices` defaults to `auto`, and also
  accepts a comma-separated list of openRazer device names, serials, or DBus
  object paths. `refreshSeconds` defaults to 60 and `stateRefreshSeconds` to 2.
- `ojuny.patch.razer-rgb.volumeBar.enable`: default `true`. `.mode` defaults
  to `solid`, with `ramp` and `heat` as alternatives. `.color` defaults to
  `functions`, `.low` to `strings`, `.mid` to `integers`, and `.high` to
  `variables`. The bar always uses F1 through F12.
- `ojuny.patch.razer-rgb.tags.enable`: default `true`. `.active` defaults to
  `functions`, `.occupied` to `defaultForeground`, `.urgent` to `variables`, and
  `.empty` to `comments`. The indicators use number keys 1 through 0.
- `ojuny.patch.razer-rgb.keymode.enable`: default `true`.
  `.modifierColor` defaults to `keywords`.
- `ojuny.patch.razer-rgb.stateBinds`: ships four enabled rows by default,
  Night mode matching `night` with probe `dms-night`, Do not disturb matching
  `inhibit` with `dms-dnd`, Muted matching `mute` with `audio-muted`, and Media
  playing matching `play` with `media-playing`. Each row has a name, match text,
  probe, color, and enabled flag.
- `ojuny.patch.razer-rgb.dms.menuEntry`: default `true`.

## Requirements

- The keyboard must be a Razer keyboard that openRazer reports as a keyboard
  with `hasMatrix()` true; the openRazer daemon must be running and the user
  must be in the `openrazer` group.
- The key map covers the standard Razer six-row matrix layout and the compact
  five-row layout. Keys absent from a device matrix are skipped.
- Stylix must be present and the Ojuny named-colors module must provide
  `flake.colors`; the palette assertion fails otherwise.
- `desktop.ojuny.mango.binds` must exist, because bind highlighting and the
  generated bind map read it.
- Enabled state rows need a non-empty match, and every probe must be one of
  `dms-night`, `dms-dnd`, `audio-muted`, or `media-playing`; both are asserted.
  `devices` must not be empty.
- The Mango IPC socket and the DMS quickshell IPC socket are optional at
  runtime. Without Mango, keymode and tag highlights stay in their fallback or
  empty state. Without DMS, the state probes report inactive. Volume reads use
  `wpctl` and fall back to `pactl`.
- The Lighting status menu action runs `ghostty -e`; `ghostty` must be on
  `PATH` for that action to work.
- No patch dependencies, extra flake inputs, or unfree packages beyond a
  standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-razer-rgb`.
3. Rebuild again.

## Upstream

- OpenRazer through `hardware.openrazer` and the `python3Packages.openrazer`
  Python library.
- Stylix named colors through `config.lib.stylix.colors`.
- Mango through `desktop.ojuny.mango.binds`.
- DMS and quickshell IPC for the state probes.
- WirePlumber `wpctl`, PulseAudio `pactl`, and `playerctl` for volume and media
  state.
- Python 3 for the daemon.
