name: Transcoding
id: patch-transcoding
description: Installs the ojuny-transcode command for image conversion to jpg, png and webp, video conversion to mp4, webm and gif at 4k, 1080p or 720p, and image to ASCII or block text, with an fzf interactive picker and Transcode entries in the Ojuny menu.
dependencies:
version: 1

## Entry point

`ojuny-transcode` is the entry point. The patch installs it system-wide and
adds Transcode rows to the Ojuny menu when `desktop.ojuny.dankMenu.menu` is
available.

## Explicit use

```sh
ojuny-transcode image photo.png jpg high
ojuny-transcode video clip.mkv mp4 1080p
ojuny-transcode ascii logo.svg --width 100 --mode block
```

`ojuny-transcode interactive [directory]` opens an fzf picker. Explicit modes
never prompt.

Output is written next to the input with a collision suffix. The script uses
its own ffmpeg, ImageMagick, fzf, and libnotify runtime, so it does not depend
on the template multimedia module being enabled.
