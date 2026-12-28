name: Advanced audio
id: patch-audio-advanced
tags: audio, media
description: Adds opt-in EasyEffects with a user service, Carla, Ardour and LV2 plugin bundles, PipeWire JACK emulation with qjackctl and qpwgraph, WineASIO, a fixed-rate low-latency PipeWire profile, and a bass/treble speaker tuning filter-chain.
dependencies:
version: 2

# Advanced audio

Enabling this patch adds a professional audio stack on top of the core PipeWire
sound server. EasyEffects and its user service are enabled by default once the
patch is on, while Carla, Ardour, plugin bundles, JACK compatibility, WineASIO,
the low-latency profile, and speaker tuning are opt-in. The patch itself is off
by default. The low-latency profile fixes one sample rate and quantum for the
whole system, which raises CPU use and the risk of xruns, and the speaker tuning
sink cannot run alongside the EasyEffects autostart service.

## What this patch installs

- EasyEffects (`pkgs.easyeffects`) plus the `easyeffects` systemd user service,
  which runs `--hide-window --service-mode` and quits with `--quit`.
- Carla (`pkgs.carla`) and Ardour (`pkgs.ardour`) when their switches are on.
- LV2 plugin bundles: `pkgs.calf`, `pkgs.lsp-plugins`, `pkgs.mda_lv2`,
  `pkgs.x42-plugins`, and `pkgs.zam-plugins`.
- JACK compatibility: `services.pipewire.jack.enable`, plus `pkgs.jack2`,
  `pkgs.qjackctl`, and `pkgs.qpwgraph`.
- WineASIO: `pkgs.wineWow64Packages.stable` and `pkgs.wineasio`, with JACK
  compatibility turned on implicitly.
- Low-latency profile: a PipeWire drop-in named `90-ojuny-audio-advanced` that
  sets the default clock rate, a single allowed rate, and equal minimum,
  default, and maximum quantum.
- Speaker tuning: a generated filter-chain configuration and the
  `ojuny-speaker-tuning` systemd user service. The chain applies a 120 Hz
  low-shelf and a 6 kHz high-shelf, creates an `Audio/Sink`, and feeds a
  passive output node.
- `security.rtkit.enable = true`, and when realtime users are listed, a
  `realtime` group with `rtprio 95` and unlimited `memlock` PAM limits.

## Options

- `ojuny.patch.audio-advanced.enable`: master switch, default `false`.
- `ojuny.patch.audio-advanced.easyeffects`: installs EasyEffects, default
  `true`. `.easyeffectsAutostart` adds the user service, default `true`.
- `ojuny.patch.audio-advanced.carla`, `.ardour`, and `.plugins`: host and plugin
  switches, all default `false`.
- `ojuny.patch.audio-advanced.jack`: JACK emulation and tools, default `false`.
  `.wineasio` installs WineASIO and Wine, defaults to `false`, and implies JACK.
- `ojuny.patch.audio-advanced.lowLatency`: fixed system-wide rate and quantum,
  default `false`. `.sampleRate` defaults to `48000` and accepts 44100, 48000,
  88200, or 96000. `.quantum` defaults to `128`, range 32 to 2048.
- `ojuny.patch.audio-advanced.realtimeGroupMembers`: users added to the
  realtime group, default empty, which leaves rtkit as the only realtime path.
- `ojuny.patch.audio-advanced.speakerTuning`: enables the filter-chain service,
  default `false`. `.speakerTuningBass` defaults to `2.0` dB and
  `.speakerTuningTreble` to `-1.0` dB, both from -12 to 12.
  `.speakerTuningTarget` defaults to empty, which follows the current default
  sink; setting a physical sink name prevents a feedback loop when the tuning
  sink becomes the default.

## Requirements

- `services.pipewire.enable` must be true and `services.pulseaudio.enable` must
  be false; both are asserted.
- The `services.jack.jackd` service must stay disabled when JACK compatibility
  or WineASIO is on.
- WineASIO is only packaged for `x86_64-linux`; the assertion fails on other
  platforms.
- `speakerTuning` cannot be combined with `easyeffects` and
  `easyeffectsAutostart` active together; the assertion requires one of them
  off.
- The low-latency profile applies to every PipeWire client and sets a single
  allowed rate. The speaker tuning sink is selectable but does not change DMS
  device routing.
- No patch dependencies, extra flake inputs, or unfree packages beyond a
  standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-audio-advanced`.
3. Rebuild again.

## Upstream

- PipeWire, including its JACK emulation and filter-chain modules.
- EasyEffects, Carla, and Ardour.
- JACK through `jack2`, with `qjackctl` and `qpwgraph`.
- WineASIO and Wine.
- LSP, Calf, x42, Zam, and MDA plugin bundles.
- rtkit through `security.rtkit`.
