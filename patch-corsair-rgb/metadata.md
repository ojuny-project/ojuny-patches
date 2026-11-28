name: Corsair RGB
id: patch-corsair-rgb
description: Enables ckb-next and the ojuny-rgb systemd user daemon, which colors the keyboard from Stylix palette roles, Mango keymode binds, tag and volume state, and DMS night, do-not-disturb, mute and playback probes. Groups cover palette, volume bar, tags, keymode, state binds and menu entries.
dependencies:
version: 1

## Requirements

The keyboard must expose `rgb` in its ckb-next `/dev/input/ckb*/features`
file. Bind highlighting reads `desktop.ojuny.mango.binds`, and the patch
asserts that this option exists.
