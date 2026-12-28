name: Cloud Storage
id: patch-cloud-storage
tags: storage, apps
description: Installs one FOSS desktop client for Nextcloud, ownCloud, OpenCloud or Seafile, starts it under graphical-session.target, optionally prefills the Nextcloud server URL and local folder, and enables GNOME Keyring as the Secret Service.
dependencies:
version: 1

# Cloud Storage

Enabling this patch installs exactly one free desktop sync client for the
provider you choose. The patch is off by default and defaults to Nextcloud. It
also adds a Home Manager module that runs the client as a user service tied to
`graphical-session.target`, and enables GNOME Keyring for stored credentials.
The Nextcloud server URL and local folder can be prefilled; the other providers
have no prefill. Only one provider can be active at a time.

## What this patch installs

- One client package: `pkgs.nextcloud-client`, `pkgs.owncloud-client`,
  `pkgs.opencloud-desktop`, or `pkgs.seafile-client`, added to the Home Manager
  packages.
- Nextcloud: the Home Manager `services.nextcloud-client` service with the
  background option. When a URL or folder is set, the service start command is
  overridden to add `--background`, `--overrideserverurl`, and
  `--overridelocaldir` as needed.
- ownCloud: the Home Manager `services.owncloud-client` service.
- OpenCloud: the `opencloud-client` systemd user service running the `opencloud`
  binary, with optional `--show` and `--quit` arguments.
- Seafile: the `seafile-client` systemd user service running `seafile-applet`,
  with `-K` as the stop argument.
- GNOME Keyring as the Secret Service: the system keyring service, PAM keyring
  for login, PAM keyring for greetd when greetd is enabled, and the Home Manager
  keyring service.
- The OpenCloud and Seafile user units defined by the patch are ordered after,
  part of, and wanted by `graphical-session.target`, restart on failure after
  5 seconds, and set `NoNewPrivileges` and `RestrictRealtime`.

## Options

- `ojuny.patch.cloud-storage.enable`: master switch, default `false`.
- `ojuny.patch.cloud-storage.provider`: `nextcloud`, `owncloud`, `opencloud`,
  or `seafile`, default `nextcloud`.
- `ojuny.patch.cloud-storage.keyring`: enables GNOME Keyring, default `true`.
- `ojuny.patch.cloud-storage.nextcloud.startInBackground`: starts the client
  without its window, default `true`. `.nextcloud.serverUrl` and
  `.nextcloud.localFolder` default to empty strings and only prefill the next
  account setup. `.nextcloud.package` defaults to `pkgs.nextcloud-client`.
- `ojuny.patch.cloud-storage.owncloud.package`,
  `.opencloud.package`, and `.seafile.package` override the client packages.
  `.opencloud.showOnStart` opens the window instead of starting in the
  background, default `false`.

## Requirements

- Home Manager must be part of the system configuration; the patch injects a
  shared Home Manager module only while it is enabled.
- `nextcloud.serverUrl` must be empty or start with `http://` or `https://`.
  `nextcloud.localFolder` must be empty or an absolute path; both are asserted.
- greetd keyring integration is added only when `services.greetd` exists and is
  enabled.
- Only one provider is installed at a time; selecting a provider does not
  install the others.
- No patch dependencies, extra flake inputs, unfree packages, or service
  conflicts beyond a standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-cloud-storage`.
3. Rebuild again.

## Upstream

- Nextcloud desktop client, ownCloud desktop client, OpenCloud desktop, and
  Seafile client from nixpkgs.
- GNOME Keyring through NixOS and Home Manager services.
- Home Manager client services and systemd user units.
