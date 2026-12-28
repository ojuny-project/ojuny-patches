name: Dictation
id: patch-dictation
tags: desktop, input
description: Installs Voxtype speech-to-text with a user daemon and Whisper model download, or an external Superwhisper backend, plus wl-clipboard and ydotool, a Mango toggle hotkey, and the DMS bar privacy microphone indicator; option groups cover Backend, Voxtype, Superwhisper, Hotkey and Indicator.
dependencies:
version: 1

# Dictation

Enabling this patch installs Voxtype, a local Whisper speech-to-text engine, and
connects it to a Mango key binding and a microphone privacy indicator in the DMS
bar. The default `voxtype` backend runs as a systemd user service that records on
demand and can download a Whisper model before the daemon starts. An
`ojuny-dictation` wrapper normalises start, stop, toggle and status across
backends so the hotkey and the bar do not depend on the backend's own command
surface. A second backend, `superwhisper`, is only an adapter: this patch never
installs or fetches it. The patch is off by default; once it is on, the hotkey,
indicator and model download default to enabled. The main tradeoffs
are a dependency on the running audio stack, a model download unless a model
file is supplied, and a microphone indicator that appears only on a DMS bar.

## What this patch installs

- `ojuny-dictation`, a shell wrapper with `start`, `stop`, `toggle`, `status`,
  `available`, `backend`, `list-backends` and `doctor` subcommands.
- `wl-clipboard` and `ydotool` system packages, plus the packages of the
  selected backend (`pkgs.voxtype` by default).
- A generated `ojuny-voxtype-config.toml` that fixes the audio device, sample
  rate, maximum duration, media pausing, Whisper model, language, output mode
  and voxtype notification switches.
- The systemd user service `voxtype`, wanted by `mango-session.target` and
  ordered after `pipewire` and `wireplumber`, restarting on failure.
- A `voxtype setup --download --no-post-install` pre-start command when
  `downloadModel` is on and the backend is `voxtype`.
- The Mango binding `ojunyDictation` in the `Applications` group, running
  `ojuny-dictation toggle`.
- A `privacyIndicator` entry in the default DMS bar `rightWidgets`, with the
  microphone icon on and the camera and screen-share icons off.
- Desktop notifications for recording start, transcription start and backend
  errors through `libnotify`, each behind its own switch.

## Options

- `ojuny.patch.dictation.enable` (false): the master switch.
- `ojuny.patch.dictation.backend` (`"voxtype"`): the backend table entry to run.
- `ojuny.patch.dictation.backends` (empty): extra or overriding backends keyed
  by name, each with `packages`, `start`, `stop`, `toggle`, `status` and
  `available` argv lists. Empty argv lists fall back to
  `ojuny-dictation-<name> <verb>`.
- `ojuny.patch.dictation.voxtype.package` (`pkgs.voxtype`): the nixpkgs build;
  `pkgs.voxtype-vulkan` is the Vulkan variant.
- `ojuny.patch.dictation.voxtype.device` (`"default"`): PipeWire or PulseAudio
  source name.
- `ojuny.patch.dictation.voxtype.model` (`"base.en"`): one of `tiny.en`,
  `base.en`, `small.en`, `medium`, `large-v3-turbo`.
- `ojuny.patch.dictation.voxtype.modelFile` (null): absolute path to an existing
  model, which skips the download.
- `ojuny.patch.dictation.voxtype.downloadModel` (true): run the download step
  before the daemon starts.
- `ojuny.patch.dictation.voxtype.language` (`"en"`): Whisper language code, or
  `auto`.
- `ojuny.patch.dictation.voxtype.outputMode` (`"type"`): `type`, `clipboard` or
  `paste`.
- `ojuny.patch.dictation.voxtype.maxDurationSecs` (60, range 5 to 600): safety
  limit for one recording.
- `ojuny.patch.dictation.voxtype.pauseMedia` (true): pause MPRIS players during
  recording.
- `ojuny.patch.dictation.superwhisper.package` (null): external package that
  provides the `superwhisper` command.
- `ojuny.patch.dictation.hotkey.enable` (true), with `modifier`
  (`[ "SUPER" "CTRL" ]`) and `keys` (`[ "X" ]`).
- `ojuny.patch.dictation.indicator.barWidget`, `.notifyStart`, `.notifyStop`
  and `.notifyError`, all true by default.

## Requirements

- A PipeWire or PulseAudio source; `device = "default"` uses the system default
  microphone.
- The template's Mango desktop module and DMS bar for the hotkey and the
  indicator. The hotkey assertion needs at least one modifier or key when the
  hotkey is on.
- The `superwhisper` backend needs a package you provide; without one the
  backend is reported as unavailable and an error notification is shown.
- Network access for the model download when no `modelFile` is set.
- Nothing else beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-dictation`.
3. Rebuild again.

## Upstream

- Voxtype (`pkgs.voxtype`, alternate `pkgs.voxtype-vulkan`) and its Whisper
  models `tiny.en`, `base.en`, `small.en`, `medium` and `large-v3-turbo`.
- `wl-clipboard`, `ydotool` and `libnotify`.
- Mango and DMS from the Ojuny template.
- Superwhisper, supplied externally by the host configuration.
