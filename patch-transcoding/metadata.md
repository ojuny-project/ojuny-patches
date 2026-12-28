name: Transcoding
id: patch-transcoding
tags: media, apps
description: Installs the ojuny-transcode command for image conversion to jpg, png and webp, video conversion to mp4, webm and gif at 4k, 1080p or 720p, and image to ASCII or block text, with an fzf interactive picker and Transcode entries in the Ojuny menu.
dependencies:
version: 1

# Transcoding

Enabling this patch installs the `ojuny-transcode` command and three Ojuny menu
triggers that launch its interactive picker in Ghostty. The command converts
images to jpg, png or webp, videos to mp4, webm or gif at 4k, 1080p or 720p, and
images to ASCII or block text. It is off by default. Output is always written
next to the input with a numeric suffix when the name is taken, so no existing
file is overwritten. The module assigns `desktop.ojuny.dankMenu.menu`
unconditionally when the patch is enabled, so the host must already declare
that option.

## What this patch installs

- A `ojuny-transcode` `writeShellApplication` in
  `environment.systemPackages`, with runtime inputs `coreutils`, `ffmpeg`,
  `findutils`, `fzf`, `gawk`, `gnugrep`, `gnused`, `imagemagick` and
  `libnotify`.
- Image mode `image <input> <jpg|png|webp> [high|medium|low]`, with quality
  values 92, 82 and 70 and a default of `medium`.
- Video mode `video <input> <mp4|webm|gif> [4k|1080p|720p]`, using libx264 and
  aac for mp4, libvpx-vp9 and libopus for webm, and a 15 fps palette pass for
  gif, all scaled to the selected height.
- Text mode `ascii <input> [--width N] [--mode ascii|block] [--output FILE]`
  with a default width of 100, an ASCII ramp or a block ramp, and a default
  output name of `<stem>.ascii.txt`.
- An `interactive [directory]` mode that picks a file with fzf, then the mode,
  format, quality, resolution, style and width.
- Desktop notifications through `notify-send` on start, success and failure.
- Ojuny menu triggers `trigger.transcode`, `trigger.transcode.media` and
  `trigger.transcode.ascii`, whose actions run
  `ghostty -e <script>/bin/ojuny-transcode interactive`.

## Options

- `ojuny.patch.transcoding.enable`: turns the patch on. Default `false`.
- There are no other Nix options. The conversion behaviour is fixed by the
  command's arguments: `--width`, `--mode` and `--output` for text mode and the
  positional format and quality or resolution arguments for image and video
  mode.

## Requirements

- The host must declare `desktop.ojuny.dankMenu.menu`, because the module
  assigns menu entries under that path whenever the patch is enabled.
- Ghostty must be available for the menu actions, which run the picker through
  `ghostty -e`.
- Interactive mode needs a terminal for fzf; explicit modes never prompt.
- The script carries its own ffmpeg, ImageMagick, fzf and libnotify runtime, so
  the template multimedia module does not need to be enabled.
- No extra flake inputs, unfree packages or conflicts beyond a standard Ojuny
  system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-transcoding`.
3. Rebuild again.

## Upstream

- FFmpeg, as `ffmpeg`, for video conversion.
- ImageMagick, as `imagemagick`, for image conversion and text rendering.
- fzf, as `fzf`, for the interactive picker.
- libnotify, as `libnotify`, for `notify-send`.
- GNU awk, GNU sed, GNU grep, findutils and coreutils, as `gawk`, `gnused`,
  `gnugrep`, `findutils` and `coreutils`.
- Ghostty, as `ghostty`, referenced by the menu actions.
