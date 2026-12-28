name: GeForce NOW
id: patch-geforce-now
tags: gaming
description: Enables the Flatpak service and adds the NVIDIA GeForceNOW remote with a oneshot systemd unit that installs com.nvidia.geforcenow when the app is absent; the only option is the enable switch.
dependencies:
version: 1

# GeForce NOW

Enabling this patch turns on the system Flatpak service and registers NVIDIA's
GeForce NOW remote, then installs the `com.nvidia.geforcenow` app with a oneshot
systemd unit. The unit runs at boot, waits for the network, and skips itself when
the app directory already exists, so the install happens once and later boots do
nothing. The patch is off by default. The main limitation is that the app is not
part of the Nix store: it is installed from a remote at boot, with no version
pinning and no offline path, and a failed first download leaves the app
uninstalled until the unit runs again on a later boot. The patch exposes no
option beyond the enable switch.

## What this patch installs

- `services.flatpak.enable = true`.
- The systemd unit `ojuny-geforce-now`: `Type = "oneshot"`, wanted by
  `multi-user.target`, with `wants` and `after` on `network-online.target`.
- `ConditionPathExists = "!/var/lib/flatpak/app/com.nvidia.geforcenow"`, which
  skips the unit once the app is installed.
- A script that runs `flatpak remote-add --system --if-not-exists GeForceNOW`
  with the NVIDIA repository URL, then
  `flatpak install --system -y --noninteractive GeForceNOW
  com.nvidia.geforcenow`.
- No desktop entry or package outside Flatpak; the app is installed system-wide
  under `/var/lib/flatpak`.

## Options

- `ojuny.patch.geforce-now.enable` (false): the master switch and the only
  option. The remote name, app id and repository URL are fixed in the module.

## Requirements

- Network access at the first boot after enabling the patch.
- The Flatpak service, which this patch enables. Turning the patch off disables
  `services.flatpak.enable` again, so any other Flatpak use on the host needs a
  separate enable.
- Root-owned `/var/lib/flatpak`, the default system Flatpak location.
- No GPU or driver configuration from this patch; it only installs the streaming
  client.
- No unfree package declarations and no extra flake input.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-geforce-now`.
3. Rebuild again.

The installed Flatpak app is not removed by these steps; remove it with
`flatpak uninstall --system com.nvidia.geforcenow` if it is no longer wanted.

## Upstream

- Flatpak (`pkgs.flatpak`) and the system Flatpak installation.
- NVIDIA GeForce NOW, app id `com.nvidia.geforcenow`, from the `GeForceNOW`
  remote at the NVIDIA Flatpak repository URL in the module.
